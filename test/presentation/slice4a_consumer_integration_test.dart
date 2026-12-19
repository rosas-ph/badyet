import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/main.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:badyet/presentation/screens/badyet_shell.dart';
import 'package:badyet/presentation/state/badyet_app_state.dart';
import 'package:badyet/presentation/widgets/status_banners.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  DateTime fixedClock() => DateTime.utc(2027, 3, 15, 8, 0, 0);

  Future<({BadyetDatabase db, BadyetAppState state})> createTestAppState({
    DatabaseAccessMode accessMode = DatabaseAccessMode.readWrite,
    String? recoveryReason,
    bool readOnlyDb = false,
  }) async {
    final db = BadyetDatabase(
      openBadyetInMemoryExecutor(),
      readOnly: readOnlyDb,
    );
    final state = BadyetAppState(
      handle: ManagedDatabaseHandle(
        database: db,
        accessMode: accessMode,
        recoveryReason: recoveryReason,
      ),
      clock: fixedClock,
    );
    await state.refresh();
    return (db: db, state: state);
  }

  group('Progressive First-Earnings Setup (OD-01, AT-01)', () {
    testWidgets('Money I already have => L ₱5,000.00, STS ₱5,000.00, received income ₱0.00', (
      WidgetTester tester,
    ) async {
      final env = await createTestAppState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      expect(find.text('Start Your Bádyet'), findsOneWidget);
      // CR-1: Account naming clarity & pre-filled 'Cash Wallet' (no personal Display Name).
      expect(find.text('Where is this money kept?'), findsOneWidget);
      expect(find.text('e.g., Cash Wallet, GCash, BPI'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('setup_account_name')))
            .controller!
            .text,
        'Cash Wallet',
      );
      expect(find.textContaining('Display Name'), findsNothing);

      await tester.enterText(find.byKey(const Key('setup_amount_field')), '5000');
      await tester.tap(find.byKey(const Key('setup_choice_existing')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('setup_submit_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('setup_submit_button')));
      await tester.pumpAndSettle();

      // Home screen now rendered from committed revision 1.
      expect(find.byKey(const Key('home_sts_value')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('home_sts_value'))).data,
        '₱5,000.00',
      );
      expect(env.state.bundle!.safeToSpend.eligibleLiquidity.centavos, 500000);
      expect(env.state.bundle!.safeToSpend.safeToSpend.centavos, 500000);
      expect(env.state.bundle!.income.totalReceivedIncome.centavos, 0);
      expect(env.state.bundle!.snapshot.events, isEmpty);
    });

    testWidgets('Newly received income => L ₱5,000.00 and received income ₱5,000.00 (no double-posting)', (
      WidgetTester tester,
    ) async {
      final env = await createTestAppState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('setup_amount_field')), '5000');
      await tester.ensureVisible(find.byKey(const Key('setup_choice_income')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('setup_choice_income')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('setup_submit_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('setup_submit_button')));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(const Key('home_sts_value'))).data,
        '₱5,000.00',
      );
      expect(env.state.bundle!.safeToSpend.eligibleLiquidity.centavos, 500000);
      expect(env.state.bundle!.income.totalReceivedIncome.centavos, 500000);
      expect(env.state.bundle!.snapshot.events.length, 1);
    });
  });

  group('AN-06: Single Committed Revision Across Home, Journal, and Goals', () {
    testWidgets('after posting expense and fund allocation, Home, Journal, and Goals show identical committedRevision and consistent Money', (
      WidgetTester tester,
    ) async {
      final env = await createTestAppState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await env.state.submitCommand(
        OpenAccountCommand(
          commandId: 'an06-open',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('10000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: 'Asia/Manila',
        ),
      );
      await env.state.submitCommand(
        RecordExpenseCommand(
          commandId: 'an06-exp',
          accountId: 'bank',
          amount: Money.parsePhp('1200.00'),
          effectiveLocalDate: LocalDate(2027, 3, 5),
          timezone: 'Asia/Manila',
        ),
      );
      await env.state.submitCommand(
        CreateFundCommand(
          commandId: 'an06-fund',
          fundId: 'ef',
          name: 'Emergency Fund',
        ),
      );
      await env.state.submitCommand(
        AllocateFundingCommand(
          commandId: 'an06-alloc',
          fundId: 'ef',
          accountId: 'bank',
          amount: Money.parsePhp('3000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 6),
          timezone: 'Asia/Manila',
        ),
      );

      final expectedRev = env.state.bundle!.committedRevision;
      expect(expectedRev, 4);

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      // Home tab: Rev #4 (via non-visual CommittedRevisionTag), title Bádyet, STS = ₱5,800.00.
      expect(find.text('Bádyet'), findsOneWidget);
      expect(find.textContaining('Rev #'), findsNothing);
      expect(
        tester
            .widget<CommittedRevisionTag>(
              find.byKey(const Key('home_revision_tag')),
            )
            .committedRevision,
        expectedRev,
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('home_sts_value'))).data,
        '₱5,800.00',
      );

      // Switch to Journal tab: exact same Rev #4 and -₱1,200.00 expense.
      await tester.tap(find.byKey(const Key('nav_dest_journal')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Rev #'), findsNothing);
      expect(
        tester
            .widget<CommittedRevisionTag>(
              find.byKey(const Key('journal_revision_tag')),
            )
            .committedRevision,
        expectedRev,
      );
      expect(find.text('-₱1,200.00'), findsOneWidget);

      // Switch to Goals tab: exact same Rev #4 and ₱3,000.00 fund allocation.
      await tester.tap(find.byKey(const Key('nav_dest_goals')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Rev #'), findsNothing);
      expect(
        tester
            .widget<CommittedRevisionTag>(
              find.byKey(const Key('goals_revision_tag')),
            )
            .committedRevision,
        expectedRev,
      );
      expect(find.text('Emergency Fund'), findsOneWidget);
      expect(find.text('₱3,000.00'), findsWidgets);
    });
  });

  group('AN-07: Repeated Taps Commit Once With Exact Parsed Centavos', () {
    testWidgets('rapid double-tap on expense submit persists exactly one ledger_events row with 12550 centavos', (
      WidgetTester tester,
    ) async {
      final env = await createTestAppState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await env.state.submitCommand(
        OpenAccountCommand(
          commandId: 'an07-open',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: 'Asia/Manila',
        ),
      );

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      // Navigate to Journal, expand speed-dial FAB, and open Expense dialog.
      await tester.tap(find.byKey(const Key('nav_dest_journal')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('journal_speed_dial_fab')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('journal_add_expense_btn')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('expense_amount_field')),
        '125.50',
      );

      // Rapid double-tap before settling.
      final submitBtn = find.byKey(const Key('expense_submit_button'));
      await tester.tap(submitBtn);
      await tester.tap(submitBtn, warnIfMissed: false);
      await tester.pumpAndSettle();

      final events = await env.db.select(env.db.ledgerEvents).get();
      final effects = await env.db.select(env.db.cashEffects).get();
      expect(events.length, 1);
      expect(effects.length, 1);
      expect(effects.single.signedAmountCentavos, -12550);
      expect(
        env.state.bundle!.replay.balanceOf('cash').centavos,
        100000 - 12550,
      );
    });
  });

  group('Release-First UX (AT-08)', () {
    testWidgets('backing violation surfaces clear message without mutating state; explicit release in Goals unblocks expense', (
      WidgetTester tester,
    ) async {
      final env = await createTestAppState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      await env.state.submitCommand(
        OpenAccountCommand(
          commandId: 'ux08-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: 'Asia/Manila',
        ),
      );
      await env.state.submitCommand(
        CreateFundCommand(
          commandId: 'ux08-fund',
          fundId: 'ef',
          name: 'Emergency Fund',
        ),
      );
      await env.state.submitCommand(
        AllocateFundingCommand(
          commandId: 'ux08-alloc',
          fundId: 'ef',
          accountId: 'bank',
          amount: Money.parsePhp('4000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 2),
          timezone: 'Asia/Manila',
        ),
      );

      await tester.pumpWidget(BadyetApp(injectedState: env.state));
      await tester.pumpAndSettle();

      // Attempt ₱2,000 expense in Journal -> must be rejected cleanly with error banner.
      await tester.tap(find.byKey(const Key('nav_dest_journal')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('journal_speed_dial_fab')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('journal_add_expense_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('expense_amount_field')),
        '2000',
      );
      await tester.tap(find.byKey(const Key('expense_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('shell_error_banner')), findsOneWidget);
      expect(env.state.lastErrorCode, DomainErrorCode.claimBackingViolation);
      expect(env.state.bundle!.replay.balanceOf('bank').centavos, 500000);

      // Go to Goals and explicitly release ₱1,000.
      await tester.tap(find.byKey(const Key('nav_dest_goals')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('goals_release_ef')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('goals_release_ef')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('release_amount_field')),
        '1000',
      );
      await tester.tap(find.byKey(const Key('release_submit_button')));
      await tester.pumpAndSettle();

      expect(
        env.state.bundle!.funding.fundOf('ef').totalAllocated.centavos,
        300000,
      );

      // Retry ₱2,000 expense in Journal -> succeeds cleanly!
      await tester.tap(find.byKey(const Key('nav_dest_journal')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('journal_speed_dial_fab')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('journal_add_expense_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('expense_amount_field')),
        '2000',
      );
      await tester.tap(find.byKey(const Key('expense_submit_button')));
      await tester.pumpAndSettle();

      expect(env.state.bundle!.replay.balanceOf('bank').centavos, 300000);
      expect(
        env.state.bundle!.funding.fundOf('ef').totalAllocated.centavos,
        300000,
      );
    });
  });

  group('Read-Only Recovery UX (AN-05)', () {
    testWidgets('shows persistent recovery banner, preserves readable balances, and blocks mutations', (
      WidgetTester tester,
    ) async {
      // Seed an account first, then wrap DB in readOnlyRecovery mode.
      final db = BadyetDatabase(openBadyetInMemoryExecutor());
      final rwSvc = LedgerCommandService(db, clock: fixedClock);
      await rwSvc.execute(
        OpenAccountCommand(
          commandId: 'ro-open',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('3500.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: 'Asia/Manila',
        ),
      );

      final state = BadyetAppState(
        handle: ManagedDatabaseHandle(
          database: db,
          accessMode: DatabaseAccessMode.readOnlyRecovery,
          recoveryReason: 'Simulated v3 -> v4 migration failure',
        ),
        clock: fixedClock,
      );
      await state.refresh();
      addTearDown(() async {
        await state.disposeDatabase();
        state.dispose();
      });

      await tester.pumpWidget(BadyetApp(injectedState: state));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('shell_recovery_banner')), findsOneWidget);
      expect(find.text('Read-Only Recovery Mode'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('home_sts_value'))).data,
        '₱3,500.00',
      );

      // Submitting any mutating command fails with readOnlyRecovery & surfaces ErrorBanner.
      final res = await state.submitCommand(
        RecordExpenseCommand(
          commandId: 'ro-blocked',
          accountId: 'cash',
          amount: Money.parsePhp('100.00'),
          effectiveLocalDate: LocalDate(2027, 3, 15),
          timezone: 'Asia/Manila',
        ),
      );
      await tester.pumpAndSettle();

      expect(res, isNull);
      expect(state.lastErrorCode, DomainErrorCode.readOnlyRecovery);
      expect(find.byKey(const Key('shell_error_banner')), findsOneWidget);
      expect(state.bundle!.replay.balanceOf('cash').centavos, 350000);
    });
  });

  group('AN-08: Narrow-Screen (320x640) & 1.5x Text Scale Legibility', () {
    testWidgets('all 5 destinations render at 320x640 with TextScaler.linear(1.5) with zero RenderFlex overflows and clear semantics', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final env = await createTestAppState();
      addTearDown(() async {
        await env.state.disposeDatabase();
        env.state.dispose();
      });

      // Seed rich data across all 5 destinations.
      await env.state.submitCommand(
        OpenAccountCommand(
          commandId: 'an08-bank',
          accountId: 'bank',
          name: 'Primary Savings Account',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('12500.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: 'Asia/Manila',
        ),
      );
      await env.state.submitCommand(
        CreateSpendingCategoryCommand(
          commandId: 'an08-cat',
          categoryId: 'food',
          name: 'Groceries & Food',
          isEssential: true,
        ),
      );
      await env.state.submitCommand(
        RecordExpenseCommand(
          commandId: 'an08-exp',
          accountId: 'bank',
          amount: Money.parsePhp('950.50'),
          effectiveLocalDate: LocalDate(2027, 3, 5),
          timezone: 'Asia/Manila',
          categoryId: 'food',
          note: 'Weekly market run',
        ),
      );
      await env.state.submitCommand(
        CreateFundCommand(
          commandId: 'an08-fund',
          fundId: 'ef',
          name: 'Emergency Reserve Fund',
        ),
      );
      await env.state.submitCommand(
        AllocateFundingCommand(
          commandId: 'an08-alloc',
          fundId: 'ef',
          accountId: 'bank',
          amount: Money.parsePhp('4000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 6),
          timezone: 'Asia/Manila',
        ),
      );

      final overflowErrors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (FlutterErrorDetails details) {
        overflowErrors.add(details);
      };

      try {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.5),
            ),
            child: BadyetApp(injectedState: env.state),
          ),
        );
        await tester.pumpAndSettle();

        // Verify all 5 destinations pump cleanly at 320x640 with 1.5x text scale.
        for (final entry in const <({String key, String label})>[
          (key: 'nav_dest_home', label: 'Home'),
          (key: 'nav_dest_spending', label: 'Spending'),
          (key: 'nav_dest_journal', label: 'Journal'),
          (key: 'nav_dest_goals', label: 'Goals'),
          (key: 'nav_dest_you', label: 'You'),
        ]) {
          final dest = find.byKey(Key(entry.key));
          expect(find.byTooltip(entry.label), findsOneWidget);
          await tester.tap(dest);
          await tester.pumpAndSettle();
          expect(find.byType(BadyetBottomNavBar), findsOneWidget);
        }
      } finally {
        FlutterError.onError = oldHandler;
      }

      expect(
        overflowErrors,
        isEmpty,
        reason: 'Unexpected layout/overflow errors at 320x640 @ 1.5x: '
            '${overflowErrors.map((e) => e.exceptionAsString()).join('; ')}',
      );
    });
  });
}
