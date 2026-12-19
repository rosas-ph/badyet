import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/engines/engines.dart';
import 'package:badyet/main.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:badyet/presentation/state/badyet_app_state.dart';
import 'package:badyet/presentation/widgets/money_input_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  DateTime fixedClock() => DateTime.utc(2026, 12, 10, 8, 0, 0);

  group('RC-1 P0: Atomic First-Earnings Setup (OpenAccountWithInitialIncome)', () {
    test('forced beforeCommitHook interruption rolls back completely with zero orphaned accounts or events', () async {
      final db = BadyetDatabase(openBadyetInMemoryExecutor());
      addTearDown(db.close);

      final failingService = LedgerCommandService(
        db,
        clock: fixedClock,
        beforeCommitHook: (String commandType, String commandId) async {
          if (commandType == 'OpenAccountWithInitialIncome') {
            throw StateError('Simulated crash before commit');
          }
        },
      );

      await expectLater(
        () => failingService.execute(
          OpenAccountWithInitialIncomeCommand(
            commandId: 'rc1-p0-crash',
            accountId: 'cash-1',
            name: 'Cash Wallet',
            accountType: AccountType.cash,
            initialIncomeAmount: Money.parsePhp('5000.00'),
            effectiveLocalDate: LocalDate(2026, 12, 10),
            timezone: 'Asia/Manila',
            note: 'First earnings',
          ),
        ),
        throwsA(isA<StateError>()),
      );

      final snap = await db.readSnapshot();
      final receipts = await db.select(db.commandReceipts).get();
      expect(snap.committedRevision, 0);
      expect(snap.accounts, isEmpty);
      expect(snap.openingCheckpoints, isEmpty);
      expect(snap.events, isEmpty);
      expect(snap.cashEffects, isEmpty);
      expect(receipts, isEmpty);
    });

    test('posts ₱0 checkpoint + income in ONE revision; identical retry replays; conflicting payload rejects', () async {
      final db = BadyetDatabase(openBadyetInMemoryExecutor());
      addTearDown(db.close);
      final service = LedgerCommandService(db, clock: fixedClock);

      final cmd = OpenAccountWithInitialIncomeCommand(
        commandId: 'rc1-p0-atomic-1',
        accountId: 'bank-1',
        name: 'BPI Savings',
        accountType: AccountType.bank,
        initialIncomeAmount: Money.parsePhp('5000.00'),
        effectiveLocalDate: LocalDate(2026, 12, 10),
        timezone: 'Asia/Manila',
        note: 'First earnings',
      );

      final first = await service.execute(cmd);
      expect(first.wasIdempotentReplay, isFalse);
      expect(first.committedRevision, 1);
      expect(first.data['accountId'], 'bank-1');
      expect(first.data['openingBalanceCentavos'], 0);
      expect(first.data['initialIncomeCentavos'], 500000);

      final snap = await db.readSnapshot();
      expect(snap.committedRevision, 1);
      expect(snap.accounts.length, 1);
      expect(snap.openingCheckpoints.length, 1);
      expect(snap.openingCheckpoints.single.amount.centavos, 0);
      expect(snap.events.length, 1);
      expect(snap.events.single.eventType, LedgerEventType.income);
      expect(snap.cashEffects.length, 1);
      expect(snap.cashEffects.single.signedAmount.centavos, 500000);

      final ctx = ProjectionContext(
        evaluationDate: LocalDate(2026, 12, 10),
        timezone: 'Asia/Manila',
        window: LocalDateWindow(
          startInclusive: LocalDate(2026, 12, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        committedRevision: snap.committedRevision,
      );
      expect(
        const LedgerReplayEngine().project(snap, ctx).balanceOf('bank-1').centavos,
        500000,
      );
      expect(
        const IncomeProjectionEngine().project(snap, ctx).totalReceivedIncome.centavos,
        500000,
      );

      // Identical retry returns original result with zero duplicate rows.
      final replay = await service.execute(cmd);
      expect(replay.wasIdempotentReplay, isTrue);
      expect(replay.committedRevision, 1);
      expect(replay.data['eventId'], first.data['eventId']);

      final snapAfterReplay = await db.readSnapshot();
      expect(snapAfterReplay.committedRevision, 1);
      expect(snapAfterReplay.accounts.length, 1);
      expect(snapAfterReplay.events.length, 1);

      // Same commandId with conflicting payload rejects.
      await expectLater(
        () => service.execute(
          OpenAccountWithInitialIncomeCommand(
            commandId: 'rc1-p0-atomic-1',
            accountId: 'bank-1',
            name: 'BPI Savings',
            accountType: AccountType.bank,
            initialIncomeAmount: Money.parsePhp('6000.00'),
            effectiveLocalDate: LocalDate(2026, 12, 10),
            timezone: 'Asia/Manila',
            note: 'First earnings',
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.idempotencyConflict,
          ),
        ),
      );
    });

    test('BadyetAppState.submitFirstEarningsSetup(isNewlyReceivedIncome: true) commits in exactly ONE revision', () async {
      final db = BadyetDatabase(openBadyetInMemoryExecutor());
      final state = BadyetAppState(
        handle: ManagedDatabaseHandle(
          database: db,
          accessMode: DatabaseAccessMode.readWrite,
        ),
        clock: fixedClock,
      );
      addTearDown(() async {
        await state.disposeDatabase();
        state.dispose();
      });

      final ok = await state.submitFirstEarningsSetup(
        intentId: 'rc1-ui-first-income',
        accountName: 'Salary Bank',
        accountType: AccountType.bank,
        amount: Money.parsePhp('12000.00'),
        isNewlyReceivedIncome: true,
      );
      expect(ok, isTrue);
      expect(state.bundle!.committedRevision, 1);
      expect(state.bundle!.safeToSpend.eligibleLiquidity.centavos, 1200000);
      expect(state.bundle!.income.totalReceivedIncome.centavos, 1200000);
      expect(state.bundle!.snapshot.openingCheckpoints.single.amount.centavos, 0);
      expect(state.bundle!.snapshot.events.length, 1);
    });
  });

  group('RC-1 Engine Gate: Overdue Prior-Window Bills Included in U', () {
    test('unpaid bill due 2026-11-25 remains in U during 2026-12-01..2026-12-31 and drops to ₱0 once settled', () async {
      final db = BadyetDatabase(openBadyetInMemoryExecutor());
      addTearDown(db.close);
      final service = LedgerCommandService(db, clock: fixedClock);

      await service.execute(
        OpenAccountCommand(
          commandId: 'ov-open-bank',
          accountId: 'bank',
          name: 'Main Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('10000.00'),
          effectiveLocalDate: LocalDate(2026, 11, 1),
          timezone: 'Asia/Manila',
        ),
      );

      // Overdue bill due 2026-11-25 (₱1,500) + current-window bill due 2026-12-25 (₱1,500)
      // + future bill due 2027-01-25 (₱1,500 — must NOT enter Dec U).
      await service.execute(
        CreateObligationCommand(
          commandId: 'ov-bill-recurring',
          templateId: 'internet',
          name: 'Fiber Internet',
          amount: Money.parsePhp('1500.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.monthly,
            anchorDate: LocalDate(2026, 11, 25),
            nominalDay1: 25,
          ),
          timezone: 'Asia/Manila',
          materializeCount: 3,
          occurrenceIds: const <String>['occ-nov', 'occ-dec', 'occ-jan'],
        ),
      );

      final decWindow = LocalDateWindow(
        startInclusive: LocalDate(2026, 12, 1),
        endInclusive: LocalDate(2026, 12, 31),
      );

      var snap = await db.readSnapshot();
      var sts = const SafeToSpendEngine().project(
        snap,
        ProjectionContext(
          evaluationDate: LocalDate(2026, 12, 10),
          timezone: 'Asia/Manila',
          window: decWindow,
          committedRevision: snap.committedRevision,
        ),
      );

      // L = 10,000; U = 1,500 (overdue Nov 25) + 1,500 (due Dec 25) = 3,000; Jan 25 excluded.
      // STS = 10,000 - 3,000 = 7,000.
      expect(sts.eligibleLiquidity.centavos, 1000000);
      expect(sts.uncoveredDueObligations.centavos, 300000);
      expect(sts.safeToSpend.centavos, 700000);

      // Settle overdue Nov 25 bill -> L = 8,500; U = 1,500 (only Dec 25 remains); STS stays 7,000.
      await service.execute(
        PayObligationCommand(
          commandId: 'ov-pay-nov',
          occurrenceId: 'occ-nov',
          accountId: 'bank',
          paidAmount: Money.parsePhp('1500.00'),
          effectiveLocalDate: LocalDate(2026, 12, 10),
          timezone: 'Asia/Manila',
        ),
      );

      snap = await db.readSnapshot();
      sts = const SafeToSpendEngine().project(
        snap,
        ProjectionContext(
          evaluationDate: LocalDate(2026, 12, 10),
          timezone: 'Asia/Manila',
          window: decWindow,
          committedRevision: snap.committedRevision,
        ),
      );
      expect(sts.eligibleLiquidity.centavos, 850000);
      expect(sts.uncoveredDueObligations.centavos, 150000);
      expect(sts.safeToSpend.centavos, 700000);

      // Settle Dec 25 bill -> U drops to ₱0.
      await service.execute(
        PayObligationCommand(
          commandId: 'ov-pay-dec',
          occurrenceId: 'occ-dec',
          accountId: 'bank',
          paidAmount: Money.parsePhp('1500.00'),
          effectiveLocalDate: LocalDate(2026, 12, 10),
          timezone: 'Asia/Manila',
        ),
      );

      snap = await db.readSnapshot();
      sts = const SafeToSpendEngine().project(
        snap,
        ProjectionContext(
          evaluationDate: LocalDate(2026, 12, 10),
          timezone: 'Asia/Manila',
          window: decWindow,
          committedRevision: snap.committedRevision,
        ),
      );
      expect(sts.eligibleLiquidity.centavos, 700000);
      expect(sts.uncoveredDueObligations.centavos, 0);
      expect(sts.safeToSpend.centavos, 700000);
    });
  });

  group('RC-1 P1: Goals Dialog Error Recovery & Zero-Eligible-Account Feedback', () {
    testWidgets('failed allocation keeps dialog open with input intact; editing and retrying succeeds without idempotencyConflict', (
      WidgetTester tester,
    ) async {
      final db = BadyetDatabase(openBadyetInMemoryExecutor());
      final state = BadyetAppState(
        handle: ManagedDatabaseHandle(
          database: db,
          accessMode: DatabaseAccessMode.readWrite,
        ),
        clock: fixedClock,
      );
      addTearDown(() async {
        await state.disposeDatabase();
        state.dispose();
      });

      await state.submitCommand(
        OpenAccountCommand(
          commandId: 'p1-open-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: 'Asia/Manila',
        ),
      );
      await state.submitCommand(
        CreateFundCommand(
          commandId: 'p1-fund',
          fundId: 'ef',
          name: 'Emergency Fund',
        ),
      );

      await tester.pumpWidget(BadyetApp(injectedState: state));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_dest_goals')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('goals_allocate_ef')));
      await tester.pumpAndSettle();

      // Enter ₱5,000 (> ₱1,000 available) -> must fail, keep dialog open, preserve '5000', show error.
      await tester.enterText(
        find.byKey(const Key('allocate_amount_field')),
        '5000',
      );
      await tester.tap(find.byKey(const Key('allocate_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('allocate_amount_field')), findsOneWidget);
      expect(find.byKey(const Key('dialog_error_message')), findsOneWidget);
      expect(state.lastErrorCode, DomainErrorCode.insufficientUnassignedCash);
      expect(
        tester
            .widget<MoneyInputField>(
              find.byKey(const Key('allocate_amount_field')),
            )
            .controller
            .text,
        '5000',
      );

      // Edit to valid ₱600 and retry -> fresh commandId, succeeds cleanly, closes dialog.
      await tester.enterText(
        find.byKey(const Key('allocate_amount_field')),
        '600',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('allocate_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('allocate_amount_field')), findsNothing);
      expect(state.lastErrorCode, isNull);
      expect(
        state.bundle!.funding.fundOf('ef').totalAllocated.centavos,
        60000,
      );
    });

    testWidgets('tapping Allocate when all accounts are restricted surfaces clear actionable dialog instead of dead tap', (
      WidgetTester tester,
    ) async {
      final db = BadyetDatabase(openBadyetInMemoryExecutor());
      final state = BadyetAppState(
        handle: ManagedDatabaseHandle(
          database: db,
          accessMode: DatabaseAccessMode.readWrite,
        ),
        clock: fixedClock,
      );
      addTearDown(() async {
        await state.disposeDatabase();
        state.dispose();
      });

      await state.submitCommand(
        OpenAccountCommand(
          commandId: 'p1-res-bank',
          accountId: 'bank',
          name: 'Restricted Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: 'Asia/Manila',
          isEligible: false,
        ),
      );
      await state.submitCommand(
        CreateFundCommand(
          commandId: 'p1-res-fund',
          fundId: 'ef',
          name: 'Emergency Fund',
        ),
      );

      await tester.pumpWidget(BadyetApp(injectedState: state));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_dest_goals')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('goals_allocate_ef')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('goals_no_eligible_accounts_dialog')),
        findsOneWidget,
      );
      expect(find.text('No Eligible Accounts'), findsOneWidget);
    });
  });

  group('RC-1 Gate 4: PayObligation UI Pre-fill & Overpayment Cap + Engine Boundaries', () {
    testWidgets('Pay Bill dialog pre-fills 1400.00, blocks 1500.00 without DB mutation, and settles at 1400.00', (
      WidgetTester tester,
    ) async {
      final db = BadyetDatabase(openBadyetInMemoryExecutor());
      final state = BadyetAppState(
        handle: ManagedDatabaseHandle(
          database: db,
          accessMode: DatabaseAccessMode.readWrite,
        ),
        clock: fixedClock,
      );
      addTearDown(() async {
        await state.disposeDatabase();
        state.dispose();
      });

      await state.submitCommand(
        OpenAccountCommand(
          commandId: 'payui-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: 'Asia/Manila',
        ),
      );
      await state.submitCommand(
        CreateObligationCommand(
          commandId: 'payui-bill',
          templateId: 'rent',
          name: 'Electric Bill',
          amount: Money.parsePhp('2400.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.oneTime,
            anchorDate: LocalDate(2026, 12, 15),
          ),
          timezone: 'Asia/Manila',
          occurrenceIds: const <String>['occ-electric'],
        ),
      );
      // Partial payment of ₱1,000 leaves ₱1,400 unpaid.
      await state.submitCommand(
        PayObligationCommand(
          commandId: 'payui-partial',
          occurrenceId: 'occ-electric',
          accountId: 'bank',
          paidAmount: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 10),
          timezone: 'Asia/Manila',
        ),
      );

      final revBeforeDialog = state.bundle!.committedRevision;
      final eventsBeforeDialog = state.bundle!.snapshot.events.length;

      await tester.pumpWidget(BadyetApp(injectedState: state));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_dest_spending')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('spending_tab_commitments')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('commitments_pay_bill_btn')));
      await tester.pumpAndSettle();

      // Pre-filled with remaining unpaid '1400.00'.
      final amountField = tester.widget<TextFormField>(
        find.byKey(const Key('commitment_pay_amount_field')),
      );
      expect(amountField.controller!.text, '1400.00');

      // Enter 1500.00 (> 1400.00 unpaid) -> blocked by form validator with zero DB mutation.
      await tester.enterText(
        find.byKey(const Key('commitment_pay_amount_field')),
        '1500.00',
      );
      await tester.tap(find.byKey(const Key('commitment_pay_submit_button')));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Amount cannot exceed remaining unpaid'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('commitment_pay_amount_field')),
        findsOneWidget,
      );
      expect(state.bundle!.committedRevision, revBeforeDialog);
      expect(state.bundle!.snapshot.events.length, eventsBeforeDialog);
      expect(state.bundle!.replay.balanceOf('bank').centavos, 400000);

      // Correct to 1400.00 and submit -> settles occurrence cleanly.
      await tester.enterText(
        find.byKey(const Key('commitment_pay_amount_field')),
        '1400.00',
      );
      await tester.tap(find.byKey(const Key('commitment_pay_submit_button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('commitment_pay_amount_field')),
        findsNothing,
      );
      expect(
        state.bundle!.obligations.occurrenceOf('occ-electric').unpaidAmount.centavos,
        0,
      );
      expect(state.bundle!.replay.balanceOf('bank').centavos, 260000);
    });

    test('engine preserves strict overApplication rejection (I-08) and explicit RepayDebt boundary (I-07)', () async {
      final db = BadyetDatabase(openBadyetInMemoryExecutor());
      addTearDown(db.close);
      final service = LedgerCommandService(db, clock: fixedClock);

      await service.execute(
        OpenAccountCommand(
          commandId: 'eng-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('10000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: 'Asia/Manila',
        ),
      );
      await service.execute(
        RecognizeOpeningDebtCommand(
          commandId: 'eng-debt',
          liabilityId: 'loan-1',
          name: 'Bike Loan',
          openingPrincipal: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: 'Asia/Manila',
        ),
      );
      await service.execute(
        CreateObligationCommand(
          commandId: 'eng-bill',
          templateId: 'loan-bill',
          name: 'Bike Loan Monthly Due',
          kind: ObligationKind.debtInstallment,
          liabilityId: 'loan-1',
          amount: Money.parsePhp('1000.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.oneTime,
            anchorDate: LocalDate(2026, 12, 15),
          ),
          timezone: 'Asia/Manila',
          occurrenceIds: const <String>['occ-loan-1'],
        ),
      );

      // Strict overApplication rejection (I-08).
      await expectLater(
        () => service.execute(
          PayObligationCommand(
            commandId: 'eng-overpay',
            occurrenceId: 'occ-loan-1',
            accountId: 'bank',
            paidAmount: Money.parsePhp('1200.00'),
            effectiveLocalDate: LocalDate(2026, 12, 10),
            timezone: 'Asia/Manila',
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.overApplication,
          ),
        ),
      );

      // PayObligation settles the obligation but does NOT silently reduce debt principal (I-07).
      await service.execute(
        PayObligationCommand(
          commandId: 'eng-pay-exact',
          occurrenceId: 'occ-loan-1',
          accountId: 'bank',
          paidAmount: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 10),
          timezone: 'Asia/Manila',
        ),
      );

      final snap = await db.readSnapshot();
      final debtReport = const DebtProjectionEngine().project(
        snap,
        ProjectionContext(
          evaluationDate: LocalDate(2026, 12, 10),
          timezone: 'Asia/Manila',
          window: LocalDateWindow(
            startInclusive: LocalDate(2026, 12, 1),
            endInclusive: LocalDate(2026, 12, 31),
          ),
          committedRevision: snap.committedRevision,
        ),
      );
      expect(debtReport.outstandingOf('loan-1').centavos, 500000);
    });
  });
}
