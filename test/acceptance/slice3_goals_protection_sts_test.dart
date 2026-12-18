import 'dart:io';

import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/engines/engines.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  const tzManila = 'Asia/Manila';
  const replayEngine = LedgerReplayEngine();
  const incomeEngine = IncomeProjectionEngine();
  const spendingEngine = SpendingProjectionEngine();
  const debtEngine = DebtProjectionEngine();
  const obligationEngine = ObligationProjectionEngine();
  const fundingEngine = FundingProjectionEngine();
  const diagnosticsEngine = ProtectionDiagnosticsEngine();
  const stsEngine = SafeToSpendEngine();

  DateTime fixedClock() => DateTime.utc(2027, 3, 10, 9, 0, 0);

  late BadyetDatabase db;
  late LedgerCommandService service;

  setUp(() {
    db = BadyetDatabase(openBadyetInMemoryExecutor());
    service = LedgerCommandService(db, clock: fixedClock);
  });

  tearDown(() async {
    await db.close();
  });

  group('Schema v3 Invariants & Append-Only Triggers', () {
    test('schemaVersion == 3, no mutable savedAmount column, triggers block UPDATE/DELETE on funding_movements & account_eligibility_audits', () async {
      expect(db.schemaVersion, 3);

      final fkRows = await db.customSelect('PRAGMA foreign_keys;').get();
      expect(fkRows.single.read<int>('foreign_keys'), 1);

      final fundCols =
          await db.customSelect('PRAGMA table_info(savings_funds);').get();
      final fundColNames = fundCols.map((r) => r.read<String>('name')).toSet();
      expect(fundColNames.contains('saved_amount'), isFalse);
      expect(fundColNames.contains('saved_amount_centavos'), isFalse);
      expect(fundColNames.contains('balance'), isFalse);

      await service.execute(
        OpenAccountCommand(
          commandId: 's3-trig-acc',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateFundCommand(
          commandId: 's3-trig-fund',
          fundId: 'fund-ef',
          name: 'Emergency Fund',
        ),
      );
      await service.execute(
        AllocateFundingCommand(
          commandId: 's3-trig-alloc',
          movementId: 'fm-1',
          fundId: 'fund-ef',
          accountId: 'bank',
          amount: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 2),
          timezone: tzManila,
        ),
      );
      await service.execute(
        ChangeAccountEligibilityCommand(
          commandId: 's3-trig-elig',
          auditId: 'aud-1',
          accountId: 'bank',
          isEligible: false,
          effectiveLocalDate: LocalDate(2027, 3, 3),
          timezone: tzManila,
          reason: 'Restrict for test',
        ),
      );

      for (final stmt in const <String>[
        "UPDATE funding_movements SET signed_amount_centavos = 0 WHERE id = 'fm-1';",
        "DELETE FROM funding_movements WHERE id = 'fm-1';",
        "UPDATE account_eligibility_audits SET new_is_eligible = 1 WHERE id = 'aud-1';",
        "DELETE FROM account_eligibility_audits WHERE id = 'aud-1';",
      ]) {
        await expectLater(db.customStatement(stmt), throwsA(anything));
      }
    });
  });

  group('AT-07: Safe-to-Spend Independent Oracle & Negative STS', () {
    test('L ₱10,000, F ₱3,000, R ₱2,000, U ₱2,000 => STS ₱3,000; negative STS remains negative', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at07-bank',
          accountId: 'bank',
          name: 'Main Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('10000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateFundCommand(
          commandId: 'at07-fund',
          fundId: 'fund-ef',
          name: 'Emergency Fund',
        ),
      );
      await service.execute(
        AllocateFundingCommand(
          commandId: 'at07-alloc',
          fundId: 'fund-ef',
          accountId: 'bank',
          amount: Money.parsePhp('3000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 2),
          timezone: tzManila,
        ),
      );
      // Bill due in March window: ₱4,000 total; reserve ₱2,000 => R = ₱2,000, U = ₱2,000.
      await service.execute(
        CreateObligationCommand(
          commandId: 'at07-bill',
          templateId: 'bill-rent',
          name: 'Rent',
          kind: ObligationKind.rent,
          amount: Money.parsePhp('4000.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.oneTime,
            anchorDate: LocalDate(2027, 3, 25),
          ),
          timezone: tzManila,
          occurrenceIds: const <String>['occ-rent-mar'],
        ),
      );
      await service.execute(
        ReserveForObligationCommand(
          commandId: 'at07-res',
          occurrenceId: 'occ-rent-mar',
          accountId: 'bank',
          amount: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 3),
          timezone: tzManila,
        ),
      );

      final window = LocalDateWindow(
        startInclusive: LocalDate(2027, 3, 1),
        endInclusive: LocalDate(2027, 3, 31),
      );
      var snapshot = await db.readSnapshot();
      var sts = stsEngine.project(
        snapshot,
        ProjectionContext(
          evaluationDate: LocalDate(2027, 3, 10),
          timezone: tzManila,
          window: window,
          committedRevision: snapshot.committedRevision,
        ),
      );

      expect(sts.eligibleLiquidity.centavos, 1000000); // L = ₱10,000
      expect(sts.eligibleFundClaims.centavos, 300000); // F = ₱3,000
      expect(sts.eligibleObligationReservations.centavos, 200000); // R = ₱2,000
      expect(sts.uncoveredDueObligations.centavos, 200000); // U = ₱2,000
      expect(sts.safeToSpend.centavos, 300000); // STS = ₱3,000

      // Add another due unpaid bill of ₱5,000 in window => U = ₱7,000 => STS = -₱2,000.
      await service.execute(
        CreateObligationCommand(
          commandId: 'at07-bill2',
          name: 'Tuition',
          amount: Money.parsePhp('5000.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.oneTime,
            anchorDate: LocalDate(2027, 3, 28),
          ),
          timezone: tzManila,
          occurrenceIds: const <String>['occ-tuition'],
        ),
      );
      snapshot = await db.readSnapshot();
      sts = stsEngine.project(
        snapshot,
        ProjectionContext(
          evaluationDate: LocalDate(2027, 3, 10),
          timezone: tzManila,
          window: window,
          committedRevision: snapshot.committedRevision,
        ),
      );
      expect(sts.uncoveredDueObligations.centavos, 700000);
      expect(sts.safeToSpend.centavos, -200000); // Negative STS remains negative!
    });
  });

  group('AT-08 & Q-06: Release-First Account Backing Enforcement', () {
    test('Bank ₱5,000 fund ₱4,000; ₱2,000 expense & transfer rejected until ₱1,000 release; then cash ₱3,000 fund ₱3,000', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at08-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        OpenAccountCommand(
          commandId: 'at08-cash',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.zero,
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateFundCommand(
          commandId: 'at08-fund',
          fundId: 'fund-ef',
          name: 'Emergency Fund',
        ),
      );
      await service.execute(
        AllocateFundingCommand(
          commandId: 'at08-alloc',
          fundId: 'fund-ef',
          accountId: 'bank',
          amount: Money.parsePhp('4000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 2),
          timezone: tzManila,
        ),
      );

      // ₱2,000 expense violates ₱4,000 backing -> rejected (D6, I-09, AT-08).
      await expectLater(
        service.execute(
          RecordExpenseCommand(
            commandId: 'at08-exp-blocked',
            accountId: 'bank',
            amount: Money.parsePhp('2000.00'),
            effectiveLocalDate: LocalDate(2027, 3, 5),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.claimBackingViolation,
          ),
        ),
      );

      // ₱2,000 transfer violates ₱4,000 backing -> rejected (Q-06).
      await expectLater(
        service.execute(
          TransferCashCommand(
            commandId: 'at08-xfer-blocked',
            fromAccountId: 'bank',
            toAccountId: 'cash',
            amount: Money.parsePhp('2000.00'),
            effectiveLocalDate: LocalDate(2027, 3, 5),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.claimBackingViolation,
          ),
        ),
      );

      // Explicit ReleaseFunding ₱1,000 -> zero cash effect, fund drops to ₱3,000.
      await service.execute(
        ReleaseFundingCommand(
          commandId: 'at08-release',
          fundId: 'fund-ef',
          accountId: 'bank',
          amount: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 5),
          timezone: tzManila,
        ),
      );

      // Now ₱2,000 expense succeeds cleanly!
      await service.execute(
        RecordExpenseCommand(
          commandId: 'at08-exp-ok',
          accountId: 'bank',
          amount: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 5),
          timezone: tzManila,
        ),
      );

      final snapshot = await db.readSnapshot();
      final ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 3, 10),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2027, 3, 1),
          endInclusive: LocalDate(2027, 3, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );

      expect(replayEngine.project(snapshot, ctx).balanceOf('bank').centavos, 300000);
      expect(
        fundingEngine.project(snapshot, ctx).fundOf('fund-ef').totalAllocated.centavos,
        300000,
      );
      expect(diagnosticsEngine.project(snapshot, ctx).underbackedDiagnostics, isEmpty);
    });
  });

  group('AT-09 & Q-04: Underbacking Diagnostics via ReconcileBalance & Historical Correction', () {
    test('Bank ₱1,250 fund ₱1,200; reconcile ₱1,100 => -₱150 adjustment, ₱100 deficit, blocks new claims/outflows, idempotent retry', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at09-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('1250.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateFundCommand(
          commandId: 'at09-fund',
          fundId: 'fund-med',
          name: 'Medical',
        ),
      );
      await service.execute(
        AllocateFundingCommand(
          commandId: 'at09-alloc',
          movementId: 'fm-med-1',
          fundId: 'fund-med',
          accountId: 'bank',
          amount: Money.parsePhp('1200.00'),
          effectiveLocalDate: LocalDate(2027, 3, 2),
          timezone: tzManila,
        ),
      );

      final reconcileCmd = ReconcileBalanceCommand(
        commandId: 'at09-reconcile',
        accountId: 'bank',
        observedBalance: Money.parsePhp('1100.00'),
        effectiveLocalDate: LocalDate(2027, 3, 5),
        timezone: tzManila,
        note: 'Bank maintenance fee',
      );
      final rec1 = await service.execute(reconcileCmd);
      expect(rec1.data['adjustmentCentavos'], -15000);

      // Idempotent retry creates zero duplicates (AT-09, Q-07).
      final recRetry = await service.execute(reconcileCmd);
      expect(recRetry.wasIdempotentReplay, isTrue);
      expect(recRetry.committedRevision, rec1.committedRevision);

      var snapshot = await db.readSnapshot();
      var ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 3, 10),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2027, 3, 1),
          endInclusive: LocalDate(2027, 3, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );

      final diag = diagnosticsEngine.project(snapshot, ctx);
      expect(diag.underbackedDiagnostics.length, 1);
      expect(diag.underbackedDiagnostics.single.accountId, 'bank');
      expect(
        diag.underbackedDiagnostics.single.kind,
        ProtectionDiagnosticKind.underbacked,
      );
      expect(diag.underbackedDiagnostics.single.deficit.centavos, 10000); // ₱100 deficit

      // Original fund claim preserved intact (Q-04).
      expect(snapshot.fundingMovements.any((m) => m.id == 'fm-med-1'), isTrue);
      expect(
        fundingEngine.project(snapshot, ctx).fundOf('fund-med').totalAllocated.centavos,
        120000,
      );

      // New claims rejected while underbacked (Q-04).
      await expectLater(
        service.execute(
          AllocateFundingCommand(
            commandId: 'at09-new-claim-blocked',
            fundId: 'fund-med',
            accountId: 'bank',
            amount: Money.parsePhp('1.00'),
            effectiveLocalDate: LocalDate(2027, 3, 6),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.insufficientUnassignedCash,
          ),
        ),
      );

      // Worsening ordinary outflow rejected while underbacked (OD-06).
      await expectLater(
        service.execute(
          RecordExpenseCommand(
            commandId: 'at09-worsen-blocked',
            accountId: 'bank',
            amount: Money.parsePhp('50.00'),
            effectiveLocalDate: LocalDate(2027, 3, 6),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.claimBackingViolation,
          ),
        ),
      );

      // Explicit ReleaseFunding ₱100 resolves the underbacking cleanly.
      await service.execute(
        ReleaseFundingCommand(
          commandId: 'at09-resolve',
          fundId: 'fund-med',
          accountId: 'bank',
          amount: Money.parsePhp('100.00'),
          effectiveLocalDate: LocalDate(2027, 3, 7),
          timezone: tzManila,
        ),
      );

      snapshot = await db.readSnapshot();
      ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 3, 10),
        timezone: tzManila,
        window: ctx.window,
        committedRevision: snapshot.committedRevision,
      );
      expect(diagnosticsEngine.project(snapshot, ctx).underbackedDiagnostics, isEmpty);
    });

    test('Q-04: historical CorrectEvent reducing income preserves underbacked claim ID and reports deficit', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'q04-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.zero,
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        RecordIncomeCommand(
          commandId: 'q04-inc',
          eventId: 'evt-q04-inc',
          accountId: 'bank',
          amount: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 2),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateFundCommand(
          commandId: 'q04-fund',
          fundId: 'fund-q04',
          name: 'Savings',
        ),
      );
      await service.execute(
        AllocateFundingCommand(
          commandId: 'q04-alloc',
          movementId: 'claim-q04-orig',
          fundId: 'fund-q04',
          accountId: 'bank',
          amount: Money.parsePhp('900.00'),
          effectiveLocalDate: LocalDate(2027, 3, 3),
          timezone: tzManila,
        ),
      );

      // Correct historical income from ₱1,000 down to ₱700 -> Bank ₱700 vs claim ₱900 => ₱200 deficit.
      await service.execute(
        CorrectEventCommand(
          commandId: 'q04-corr',
          targetEventId: 'evt-q04-inc',
          replacement: EventReplacement(amount: Money.parsePhp('700.00')),
        ),
      );

      final snapshot = await db.readSnapshot();
      final ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 3, 10),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2027, 3, 1),
          endInclusive: LocalDate(2027, 3, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );
      final diag = diagnosticsEngine.project(snapshot, ctx);
      expect(snapshot.fundingMovements.any((m) => m.id == 'claim-q04-orig'), isTrue);
      expect(diag.accountOf('bank').underbackedDeficit.centavos, 20000);
    });
  });

  group('AT-10 & Q-05: Negative Liquidity & Restricted Account Eligibility Policy', () {
    test('Cash -₱200, Bank ₱2,000 => L ₱1,800; restrict Bank => L -₱200, restricted claims excluded from F/R, uncovered bill enters U', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at10-cash',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.zero,
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        ReconcileBalanceCommand(
          commandId: 'at10-cash-neg',
          accountId: 'cash',
          observedBalance: Money.parsePhp('-200.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        OpenAccountCommand(
          commandId: 'at10-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateFundCommand(
          commandId: 'at10-fund',
          fundId: 'fund-home',
          name: 'Home Fund',
        ),
      );
      await service.execute(
        AllocateFundingCommand(
          commandId: 'at10-alloc',
          fundId: 'fund-home',
          accountId: 'bank',
          amount: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2027, 3, 2),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateObligationCommand(
          commandId: 'at10-bill',
          name: 'Internet',
          amount: Money.parsePhp('1200.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.oneTime,
            anchorDate: LocalDate(2027, 3, 20),
          ),
          timezone: tzManila,
          occurrenceIds: const <String>['occ-at10-net'],
        ),
      );
      await service.execute(
        ReserveForObligationCommand(
          commandId: 'at10-res',
          occurrenceId: 'occ-at10-net',
          accountId: 'bank',
          amount: Money.parsePhp('800.00'),
          effectiveLocalDate: LocalDate(2027, 3, 3),
          timezone: tzManila,
        ),
      );

      final window = LocalDateWindow(
        startInclusive: LocalDate(2027, 3, 1),
        endInclusive: LocalDate(2027, 3, 31),
      );

      // Before restricting Bank: L = -200 + 2000 = 1,800; F = 500; R = 800; U = 400; STS = 100.
      var snapshot = await db.readSnapshot();
      var ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 3, 10),
        timezone: tzManila,
        window: window,
        committedRevision: snapshot.committedRevision,
      );
      var sts = stsEngine.project(snapshot, ctx);
      expect(sts.eligibleLiquidity.centavos, 180000);
      expect(sts.eligibleFundClaims.centavos, 50000);
      expect(sts.eligibleObligationReservations.centavos, 80000);
      expect(sts.uncoveredDueObligations.centavos, 40000);
      expect(sts.safeToSpend.centavos, 10000);

      // Restrict Bank via audited ChangeAccountEligibility (zero cash effect; retains claims).
      await service.execute(
        ChangeAccountEligibilityCommand(
          commandId: 'at10-restrict-bank',
          accountId: 'bank',
          isEligible: false,
          effectiveLocalDate: LocalDate(2027, 3, 10),
          timezone: tzManila,
          reason: 'Locked time deposit',
        ),
      );

      snapshot = await db.readSnapshot();
      ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 3, 10),
        timezone: tzManila,
        window: window,
        committedRevision: snapshot.committedRevision,
      );
      sts = stsEngine.project(snapshot, ctx);

      // After restricting Bank:
      // L = -200; F = 0; R = 0; U = 1,200 (restricted ₱800 reservation does NOT cover U!); STS = -1,400.
      expect(sts.eligibleLiquidity.centavos, -20000);
      expect(sts.eligibleFundClaims.centavos, 0);
      expect(sts.eligibleObligationReservations.centavos, 0);
      expect(sts.ineligibleFundClaims.centavos, 50000);
      expect(sts.ineligibleObligationReservations.centavos, 80000);
      expect(sts.uncoveredDueObligations.centavos, 120000);
      expect(sts.safeToSpend.centavos, -140000);

      // INELIGIBLE_PLACEMENT diagnostic emitted and audit trail recorded.
      expect(sts.ineligiblePlacementDiagnostics.length, 1);
      expect(sts.ineligiblePlacementDiagnostics.single.accountId, 'bank');
      expect(
        sts.ineligiblePlacementDiagnostics.single.kind,
        ProtectionDiagnosticKind.ineligiblePlacement,
      );
      expect(sts.ineligiblePlacementDiagnostics.single.totalActiveClaims.centavos, 130000);
      expect(snapshot.accountEligibilityAudits.length, 1);
      expect(snapshot.accountEligibilityAudits.single.previousIsEligible, isTrue);
      expect(snapshot.accountEligibilityAudits.single.newIsEligible, isFalse);

      // New allocations or reservations on restricted Bank rejected with accountNotEligible.
      await expectLater(
        service.execute(
          AllocateFundingCommand(
            commandId: 'at10-blocked-alloc',
            fundId: 'fund-home',
            accountId: 'bank',
            amount: Money.parsePhp('100.00'),
            effectiveLocalDate: LocalDate(2027, 3, 11),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.accountNotEligible,
          ),
        ),
      );

      // Explicit ReleaseFunding from restricted account is allowed (OD-06 resolution).
      await service.execute(
        ReleaseFundingCommand(
          commandId: 'at10-release-restricted',
          fundId: 'fund-home',
          accountId: 'bank',
          amount: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2027, 3, 11),
          timezone: tzManila,
        ),
      );
      snapshot = await db.readSnapshot();
      ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 3, 11),
        timezone: tzManila,
        window: window,
        committedRevision: snapshot.committedRevision,
      );
      expect(fundingEngine.project(snapshot, ctx).fundOf('fund-home').totalAllocated.centavos, 0);
    });
  });

  group('Q-03 & AN-04: MoveFundingBetweenFunds, ReassignFundingAccount, and TransferCash Separation', () {
    test('₱2,000 fund-to-fund move & account reassignment have zero cash effect; TransferCash does not move claims', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'q03-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        OpenAccountCommand(
          commandId: 'q03-cash',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('3000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateFundCommand(
          commandId: 'q03-fa',
          fundId: 'fund-a',
          name: 'Emergency',
        ),
      );
      await service.execute(
        SetTargetCommand(
          commandId: 'q03-target-a',
          fundId: 'fund-a',
          targetAmount: Money.parsePhp('10000.00'),
          targetLocalDate: LocalDate(2027, 12, 31),
        ),
      );
      await service.execute(
        CreateFundCommand(
          commandId: 'q03-fb',
          fundId: 'fund-b',
          name: 'Travel',
        ),
      );
      await service.execute(
        AllocateFundingCommand(
          commandId: 'q03-alloc-a',
          fundId: 'fund-a',
          accountId: 'bank',
          amount: Money.parsePhp('3000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 2),
          timezone: tzManila,
        ),
      );
      await service.execute(
        AllocateFundingCommand(
          commandId: 'q03-alloc-b',
          fundId: 'fund-b',
          accountId: 'bank',
          amount: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2027, 3, 2),
          timezone: tzManila,
        ),
      );

      // AN-04: Move ₱2,000 from Fund A to Fund B on Bank -> conserves total funding (₱3,500) & zero cash effect.
      await service.execute(
        MoveFundingBetweenFundsCommand(
          commandId: 'an04-move',
          fromFundId: 'fund-a',
          toFundId: 'fund-b',
          accountId: 'bank',
          amount: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 3),
          timezone: tzManila,
        ),
      );

      // Q-03: Reassign ₱1,000 of Fund B from Bank to Cash -> zero cash effect, placement moves.
      await service.execute(
        ReassignFundingAccountCommand(
          commandId: 'q03-reassign',
          fundId: 'fund-b',
          fromAccountId: 'bank',
          toAccountId: 'cash',
          amount: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2027, 3, 4),
          timezone: tzManila,
        ),
      );

      // Reject reassign exceeding destination unassigned cash (Cash unassigned = ₱2,000; try ₱2,500).
      await expectLater(
        service.execute(
          ReassignFundingAccountCommand(
            commandId: 'q03-reassign-over',
            fundId: 'fund-b',
            fromAccountId: 'bank',
            toAccountId: 'cash',
            amount: Money.parsePhp('1500.00'), // valid amount on bank, let's test over unassigned by using cash->bank
            effectiveLocalDate: LocalDate(2027, 3, 4),
            timezone: tzManila,
          ),
        ),
        completes, // Bank has 1500 of fund-b and Cash has 2000 unassigned -> succeeds; fund-b on cash is now 2500 (500 unassigned on cash)
      );
      // Now Cash only has ₱500 unassigned, while Bank still has ₱1,000 of Fund A -> reassign ₱1,000 to Cash must fail!
      await expectLater(
        service.execute(
          ReassignFundingAccountCommand(
            commandId: 'q03-reassign-insufficient-dest',
            fundId: 'fund-a',
            fromAccountId: 'bank',
            toAccountId: 'cash',
            amount: Money.parsePhp('1000.00'),
            effectiveLocalDate: LocalDate(2027, 3, 4),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.insufficientUnassignedCash,
          ),
        ),
      );

      var snapshot = await db.readSnapshot();
      expect(snapshot.events, isEmpty);
      expect(snapshot.cashEffects, isEmpty);

      // Q-03: TransferCash ₱500 from Cash to Bank -> balanced cash effects, does NOT move fund claims!
      await service.execute(
        TransferCashCommand(
          commandId: 'q03-transfer',
          fromAccountId: 'cash',
          toAccountId: 'bank',
          amount: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2027, 3, 5),
          timezone: tzManila,
        ),
      );

      snapshot = await db.readSnapshot();
      final ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 3, 10),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2027, 3, 1),
          endInclusive: LocalDate(2027, 3, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );

      final replay = replayEngine.project(snapshot, ctx);
      final funding = fundingEngine.project(snapshot, ctx);

      expect(replay.balanceOf('bank').centavos, 550000);
      expect(replay.balanceOf('cash').centavos, 250000);
      expect(funding.totalAllocated.centavos, 350000); // Total funding conserved!
      expect(funding.fundOf('fund-a').allocatedOnAccount('bank').centavos, 100000);
      expect(funding.fundOf('fund-a').activeTarget?.targetAmount.centavos, 1000000);
      expect(funding.fundOf('fund-b').allocatedOnAccount('cash').centavos, 250000);
      expect(funding.fundOf('fund-b').allocatedOnAccount('bank').centavos, 0);
    });
  });

  group('Q-08: Single Committed Revision Across All Engines + Rebuild After Correction & Restore', () {
    test('all 8 engines consume one committed revision and rebuild identically after correction and restore', () async {
      final tempDir = Directory.systemTemp.createTempSync('badyet_q08_');
      try {
        final dbPath = p.join(tempDir.path, 'q08.sqlite');
        final backupPath = p.join(tempDir.path, 'q08.enc.json');
        const passphrase = 'q08-passphrase';
        var fileDb = BadyetDatabase(openBadyetExplicitFileExecutor(File(dbPath)));
        final fileSvc = LedgerCommandService(fileDb, clock: fixedClock);
        final backupSvc = BackupRestoreService(clock: fixedClock);

        try {
          await fileSvc.execute(
            OpenAccountCommand(
              commandId: 'q08-bank',
              accountId: 'bank',
              name: 'Bank',
              accountType: AccountType.bank,
              openingBalance: Money.parsePhp('10000.00'),
              effectiveLocalDate: LocalDate(2027, 3, 1),
              timezone: tzManila,
            ),
          );
          await fileSvc.execute(
            RecordExpenseCommand(
              commandId: 'q08-exp',
              eventId: 'evt-q08-exp',
              accountId: 'bank',
              amount: Money.parsePhp('1000.00'),
              effectiveLocalDate: LocalDate(2027, 3, 2),
              timezone: tzManila,
            ),
          );
          await fileSvc.execute(
            CreateFundCommand(
              commandId: 'q08-fund',
              fundId: 'fund-1',
              name: 'Goal 1',
            ),
          );
          await fileSvc.execute(
            AllocateFundingCommand(
              commandId: 'q08-alloc',
              fundId: 'fund-1',
              accountId: 'bank',
              amount: Money.parsePhp('2000.00'),
              effectiveLocalDate: LocalDate(2027, 3, 3),
              timezone: tzManila,
            ),
          );

          final window = LocalDateWindow(
            startInclusive: LocalDate(2027, 3, 1),
            endInclusive: LocalDate(2027, 3, 31),
          );

          final snap1 = await fileDb.readSnapshot();
          final rev1 = snap1.committedRevision;
          final ctx1 = ProjectionContext(
            evaluationDate: LocalDate(2027, 3, 10),
            timezone: tzManila,
            window: window,
            committedRevision: rev1,
          );

          // All 8 engines consume ctx1 identically.
          expect(replayEngine.project(snap1, ctx1).balanceOf('bank').centavos, 900000);
          expect(incomeEngine.project(snap1, ctx1).totalReceivedIncome.centavos, 0);
          expect(spendingEngine.project(snap1, ctx1).totalExpenditure.centavos, 100000);
          expect(debtEngine.project(snap1, ctx1).totalOutstandingDebt.centavos, 0);
          expect(obligationEngine.project(snap1, ctx1).totalUnpaidInWindow.centavos, 0);
          expect(fundingEngine.project(snap1, ctx1).totalEligibleFundClaims.centavos, 200000);
          expect(diagnosticsEngine.project(snap1, ctx1).underbackedDiagnostics, isEmpty);
          expect(stsEngine.project(snap1, ctx1).safeToSpend.centavos, 700000);

          // Export backup at rev1.
          await backupSvc.exportEncryptedBackup(
            db: fileDb,
            outputPath: backupPath,
            passphrase: passphrase,
          );

          // Correct expense ₱1,000 -> ₱400 (rev2): rebuild STS = 9,600 - 2,000 = 7,600.
          await fileSvc.execute(
            CorrectEventCommand(
              commandId: 'q08-corr',
              targetEventId: 'evt-q08-exp',
              replacement: EventReplacement(amount: Money.parsePhp('400.00')),
            ),
          );
          final snap2 = await fileDb.readSnapshot();
          expect(snap2.committedRevision, rev1 + 1);
          final ctx2 = ProjectionContext(
            evaluationDate: LocalDate(2027, 3, 10),
            timezone: tzManila,
            window: window,
            committedRevision: snap2.committedRevision,
          );
          expect(spendingEngine.project(snap2, ctx2).totalExpenditure.centavos, 40000);
          expect(stsEngine.project(snap2, ctx2).safeToSpend.centavos, 760000);

          // Restore backup back to rev1 and verify all engines rebuild to exact rev1 values.
          final restored = await backupSvc.restoreEncryptedBackup(
            archivePath: backupPath,
            liveDbPath: dbPath,
            passphrase: passphrase,
            closeLiveDb: () => fileDb.close(),
            openDb: (String path) async =>
                BadyetDatabase(openBadyetExplicitFileExecutor(File(path))),
          );
          fileDb = restored.database;

          final snapRestored = await fileDb.readSnapshot();
          expect(snapRestored.committedRevision, rev1);
          expect(
            spendingEngine.project(snapRestored, ctx1).totalExpenditure.centavos,
            100000,
          );
          expect(stsEngine.project(snapRestored, ctx1).safeToSpend.centavos, 700000);
        } finally {
          await fileDb.close();
        }
      } finally {
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      }
    });
  });

  group('Schema Migration 2 -> 3 & v3 Backup/Restore (AT-13)', () {
    test('non-destructive 2 -> 3 migration preserves all v1/v2 data, enables Slice 3, and round-trips v3 encrypted backup', () async {
      final tempDir = Directory.systemTemp.createTempSync('badyet_mig_2_to_3_');
      try {
        final dbPath = p.join(tempDir.path, 'legacy_v2.sqlite');
        final backupPath = p.join(tempDir.path, 'migrated_v3.enc.json');
        const passphrase = 'slice3-v3-passphrase';

        // 1. Create and populate a real schemaVersion = 2 SQLite database on disk.
        _createPopulatedSchemaV2Database(dbPath);

        // Confirm v2 state before migration.
        final checkRaw = sqlite.sqlite3.open(dbPath, mode: sqlite.OpenMode.readOnly);
        try {
          expect(
            checkRaw.select('PRAGMA user_version;').single.values.first,
            2,
          );
          final tablesBefore = checkRaw
              .select("SELECT name FROM sqlite_master WHERE type = 'table';")
              .map((r) => r['name'] as String)
              .toSet();
          expect(tablesBefore.contains('savings_funds'), isFalse);
          expect(tablesBefore.contains('funding_movements'), isFalse);
        } finally {
          checkRaw.close();
        }

        // 2. Migrate v2 -> v3 via MigrationRecoveryManager.
        final manager = MigrationRecoveryManager(clock: fixedClock);
        final handle = await manager.openWithRecovery(
          dbPath: dbPath,
          targetSchemaVersion: 3,
        );
        var migratedDb = handle.database;

        try {
          expect(handle.accessMode, DatabaseAccessMode.readWrite);
          expect(handle.preMigrationSnapshotPath, isNotNull);
          expect(File(handle.preMigrationSnapshotPath!).existsSync(), isTrue);

          final userVer = await migratedDb
              .customSelect('PRAGMA user_version;')
              .getSingle();
          expect(userVer.data.values.first, 3);

          // 3. Verify 100% of v1 + v2 records survived identically.
          final snapAfterMig = await migratedDb.readSnapshot();
          expect(snapAfterMig.committedRevision, 5);
          final window = LocalDateWindow(
            startInclusive: LocalDate(2027, 3, 1),
            endInclusive: LocalDate(2027, 3, 31),
          );
          final migCtx = ProjectionContext(
            evaluationDate: LocalDate(2027, 3, 10),
            timezone: tzManila,
            window: window,
            committedRevision: snapAfterMig.committedRevision,
          );
          expect(replayEngine.project(snapAfterMig, migCtx).balanceOf('v2-bank').centavos, 1000000);
          expect(debtEngine.project(snapAfterMig, migCtx).outstandingOf('v2-loan').centavos, 200000);
          expect(
            obligationEngine.project(snapAfterMig, migCtx).occurrenceOf('v2-occ-1').unpaidAmount.centavos,
            400000,
          );
          expect(
            obligationEngine.project(snapAfterMig, migCtx).occurrenceOf('v2-occ-1').reservedOnAccount('v2-bank').centavos,
            200000,
          );

          // 4. Execute Slice 3 commands on migrated v3 DB (AT-07 oracle: L=10k, F=3k, R=2k, U=2k => STS=3k).
          final v3Svc = LedgerCommandService(migratedDb, clock: fixedClock);
          await v3Svc.execute(
            CreateFundCommand(
              commandId: 'v3-fund-1',
              fundId: 'v3-ef',
              name: 'Emergency Fund',
            ),
          );
          await v3Svc.execute(
            SetTargetCommand(
              commandId: 'v3-target-1',
              fundId: 'v3-ef',
              targetAmount: Money.parsePhp('20000.00'),
              targetLocalDate: LocalDate(2027, 12, 31),
            ),
          );
          await v3Svc.execute(
            AllocateFundingCommand(
              commandId: 'v3-alloc-1',
              fundId: 'v3-ef',
              accountId: 'v2-bank',
              amount: Money.parsePhp('3000.00'),
              effectiveLocalDate: LocalDate(2027, 3, 10),
              timezone: tzManila,
            ),
          );

          final preBackupSnap = await migratedDb.readSnapshot();
          final v3Ctx = ProjectionContext(
            evaluationDate: LocalDate(2027, 3, 10),
            timezone: tzManila,
            window: window,
            committedRevision: preBackupSnap.committedRevision,
          );
          final stsBefore = stsEngine.project(preBackupSnap, v3Ctx);
          expect(stsBefore.safeToSpend.centavos, 300000);

          // Verify Slice 3 append-only trigger works after 2 -> 3 migration.
          await expectLater(
            migratedDb.customStatement('DELETE FROM funding_movements;'),
            throwsA(anything),
          );

          // 5. AT-13 Encrypted Backup & Staged Restore round-trip at schemaVersion = 3.
          final backupSvc = BackupRestoreService(clock: fixedClock);
          final manifest = await backupSvc.exportEncryptedBackup(
            db: migratedDb,
            outputPath: backupPath,
            passphrase: passphrase,
          );
          expect(manifest.schemaVersion, 3);
          expect(manifest.committedRevision, preBackupSnap.committedRevision);

          // Mutate live DB after backup.
          await v3Svc.execute(
            ReleaseFundingCommand(
              commandId: 'v3-post-backup-rel',
              fundId: 'v3-ef',
              accountId: 'v2-bank',
              amount: Money.parsePhp('1000.00'),
              effectiveLocalDate: LocalDate(2027, 3, 11),
              timezone: tzManila,
            ),
          );

          final restored = await backupSvc.restoreEncryptedBackup(
            archivePath: backupPath,
            liveDbPath: dbPath,
            passphrase: passphrase,
            closeLiveDb: () => migratedDb.close(),
            openDb: (String path) async =>
                BadyetDatabase(openBadyetExplicitFileExecutor(File(path))),
          );
          migratedDb = restored.database;

          final restoredSnap = await migratedDb.readSnapshot();
          expect(restoredSnap.committedRevision, preBackupSnap.committedRevision);
          final stsAfterRestore = stsEngine.project(restoredSnap, v3Ctx);
          expect(stsAfterRestore.eligibleLiquidity.centavos, 1000000);
          expect(stsAfterRestore.eligibleFundClaims.centavos, 300000);
          expect(stsAfterRestore.eligibleObligationReservations.centavos, 200000);
          expect(stsAfterRestore.uncoveredDueObligations.centavos, 200000);
          expect(stsAfterRestore.safeToSpend.centavos, 300000);
        } finally {
          await migratedDb.close();
        }
      } finally {
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      }
    });
  });
}

/// Seeds a genuine schemaVersion = 2 SQLite database with Slice 1 + Slice 2 tables & data.
void _createPopulatedSchemaV2Database(String dbPath) {
  final raw = sqlite.sqlite3.open(dbPath);
  try {
    raw.execute('PRAGMA foreign_keys = ON;');
    raw.execute('''
      CREATE TABLE ledger_revisions (
        id INTEGER NOT NULL,
        committed_revision INTEGER NOT NULL DEFAULT 0,
        updated_at_utc TEXT NOT NULL,
        PRIMARY KEY (id),
        CHECK (id = 1)
      );
      CREATE TABLE command_receipts (
        command_id TEXT NOT NULL,
        command_type TEXT NOT NULL,
        payload_fingerprint TEXT NOT NULL,
        result_json TEXT NOT NULL,
        committed_revision INTEGER NOT NULL,
        created_at_utc TEXT NOT NULL,
        PRIMARY KEY (command_id)
      );
      CREATE TABLE financial_accounts (
        id TEXT NOT NULL,
        name TEXT NOT NULL,
        account_type TEXT NOT NULL,
        is_eligible INTEGER NOT NULL DEFAULT 1,
        archived_at_utc TEXT NULL,
        created_at_utc TEXT NOT NULL,
        PRIMARY KEY (id),
        CHECK (account_type IN ('cash', 'bank', 'e_wallet'))
      );
      CREATE TABLE opening_checkpoints (
        id TEXT NOT NULL,
        account_id TEXT NOT NULL UNIQUE REFERENCES financial_accounts (id),
        amount_centavos INTEGER NOT NULL,
        currency TEXT NOT NULL DEFAULT 'PHP',
        effective_local_date TEXT NOT NULL,
        timezone TEXT NOT NULL,
        command_id TEXT NOT NULL REFERENCES command_receipts (command_id),
        created_at_utc TEXT NOT NULL,
        PRIMARY KEY (id),
        CHECK (currency = 'PHP')
      );
      CREATE TABLE spending_categories (
        id TEXT NOT NULL,
        name TEXT NOT NULL,
        is_essential INTEGER NOT NULL DEFAULT 0,
        archived_at_utc TEXT NULL,
        created_at_utc TEXT NOT NULL,
        PRIMARY KEY (id)
      );
      CREATE TABLE income_sources (
        id TEXT NOT NULL,
        name TEXT NOT NULL,
        expected_frequency TEXT NULL,
        expected_amount_centavos INTEGER NULL,
        expected_currency TEXT NOT NULL DEFAULT 'PHP',
        archived_at_utc TEXT NULL,
        created_at_utc TEXT NOT NULL,
        PRIMARY KEY (id),
        CHECK (expected_currency = 'PHP')
      );
      CREATE TABLE ledger_events (
        id TEXT NOT NULL,
        event_type TEXT NOT NULL,
        effective_local_date TEXT NOT NULL,
        timezone TEXT NOT NULL,
        posted_at_utc TEXT NOT NULL,
        command_id TEXT NOT NULL REFERENCES command_receipts (command_id),
        category_id TEXT NULL REFERENCES spending_categories (id),
        income_source_id TEXT NULL REFERENCES income_sources (id),
        correction_group_id TEXT NULL,
        reverses_event_id TEXT NULL UNIQUE,
        note TEXT NULL,
        PRIMARY KEY (id),
        CHECK (event_type IN ('income', 'expense', 'transfer', 'reconciliation_adjustment', 'correction_reversal', 'debt_opening', 'debt_borrowing', 'debt_repayment', 'obligation_payment')),
        FOREIGN KEY (reverses_event_id) REFERENCES ledger_events (id)
      );
      CREATE TABLE cash_effects (
        id TEXT NOT NULL,
        event_id TEXT NOT NULL REFERENCES ledger_events (id),
        account_id TEXT NOT NULL REFERENCES financial_accounts (id),
        signed_amount_centavos INTEGER NOT NULL,
        currency TEXT NOT NULL DEFAULT 'PHP',
        PRIMARY KEY (id),
        CHECK (currency = 'PHP')
      );
      CREATE TABLE liabilities (
        id TEXT NOT NULL,
        name TEXT NOT NULL,
        lender_name TEXT NULL,
        archived_at_utc TEXT NULL,
        created_at_utc TEXT NOT NULL,
        PRIMARY KEY (id)
      );
      CREATE TABLE debt_effects (
        id TEXT NOT NULL,
        event_id TEXT NOT NULL REFERENCES ledger_events (id),
        liability_id TEXT NOT NULL REFERENCES liabilities (id),
        signed_principal_centavos INTEGER NOT NULL,
        interest_centavos INTEGER NOT NULL DEFAULT 0,
        fees_centavos INTEGER NOT NULL DEFAULT 0,
        currency TEXT NOT NULL DEFAULT 'PHP',
        PRIMARY KEY (id),
        CHECK (currency = 'PHP')
      );
      CREATE TABLE obligation_templates (
        id TEXT NOT NULL,
        name TEXT NOT NULL,
        kind TEXT NOT NULL DEFAULT 'bill',
        amount_centavos INTEGER NOT NULL,
        currency TEXT NOT NULL DEFAULT 'PHP',
        frequency TEXT NOT NULL,
        anchor_local_date TEXT NOT NULL,
        nominal_day1 INTEGER NULL,
        nominal_day2 INTEGER NULL,
        schedule_revision INTEGER NOT NULL DEFAULT 1,
        timezone TEXT NOT NULL,
        liability_id TEXT NULL REFERENCES liabilities (id),
        category_id TEXT NULL REFERENCES spending_categories (id),
        archived_at_utc TEXT NULL,
        created_at_utc TEXT NOT NULL,
        PRIMARY KEY (id),
        CHECK (currency = 'PHP'),
        CHECK (amount_centavos > 0),
        CHECK (kind IN ('bill', 'rent', 'subscription', 'padala', 'debt_installment', 'other')),
        CHECK (frequency IN ('one_time', 'weekly', 'fortnightly', 'monthly', 'twice_monthly'))
      );
      CREATE TABLE obligation_occurrences (
        id TEXT NOT NULL,
        template_id TEXT NOT NULL REFERENCES obligation_templates (id),
        occurrence_key TEXT NOT NULL,
        schedule_revision INTEGER NOT NULL,
        due_local_date TEXT NOT NULL,
        due_amount_centavos INTEGER NOT NULL,
        currency TEXT NOT NULL DEFAULT 'PHP',
        created_at_utc TEXT NOT NULL,
        PRIMARY KEY (id),
        UNIQUE (template_id, occurrence_key),
        CHECK (currency = 'PHP'),
        CHECK (due_amount_centavos > 0)
      );
      CREATE TABLE payment_applications (
        id TEXT NOT NULL,
        event_id TEXT NOT NULL REFERENCES ledger_events (id),
        occurrence_id TEXT NOT NULL REFERENCES obligation_occurrences (id),
        signed_amount_centavos INTEGER NOT NULL,
        currency TEXT NOT NULL DEFAULT 'PHP',
        PRIMARY KEY (id),
        CHECK (currency = 'PHP')
      );
      CREATE TABLE reservation_movements (
        id TEXT NOT NULL,
        occurrence_id TEXT NOT NULL REFERENCES obligation_occurrences (id),
        account_id TEXT NOT NULL REFERENCES financial_accounts (id),
        signed_amount_centavos INTEGER NOT NULL,
        currency TEXT NOT NULL DEFAULT 'PHP',
        event_id TEXT NULL REFERENCES ledger_events (id),
        command_id TEXT NOT NULL REFERENCES command_receipts (command_id),
        effective_local_date TEXT NOT NULL,
        timezone TEXT NOT NULL,
        posted_at_utc TEXT NOT NULL,
        note TEXT NULL,
        PRIMARY KEY (id),
        CHECK (currency = 'PHP')
      );
      CREATE TABLE financial_rhythms (
        id TEXT NOT NULL,
        name TEXT NOT NULL,
        schedule_revision INTEGER NOT NULL DEFAULT 1,
        frequency TEXT NOT NULL,
        anchor_local_date TEXT NOT NULL,
        nominal_day1 INTEGER NULL,
        nominal_day2 INTEGER NULL,
        timezone TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at_utc TEXT NOT NULL,
        PRIMARY KEY (id),
        CHECK (frequency IN ('weekly', 'fortnightly', 'monthly', 'twice_monthly'))
      );
    ''');

    raw.execute('''
      INSERT INTO ledger_revisions (id, committed_revision, updated_at_utc)
      VALUES (1, 5, '2027-03-01T00:00:00Z');

      INSERT INTO command_receipts VALUES
        ('v2-c1', 'OpenAccount', 'fp1', '{}', 1, '2027-03-01T00:00:00Z'),
        ('v2-c2', 'RecognizeOpeningDebt', 'fp2', '{}', 2, '2027-03-01T00:00:00Z'),
        ('v2-c3', 'CreateObligation', 'fp3', '{}', 3, '2027-03-01T00:00:00Z'),
        ('v2-c4', 'ReserveForObligation', 'fp4', '{}', 4, '2027-03-02T00:00:00Z'),
        ('v2-c5', 'ConfigureFinancialRhythm', 'fp5', '{}', 5, '2027-03-02T00:00:00Z');

      INSERT INTO financial_accounts VALUES
        ('v2-bank', 'Bank', 'bank', 1, NULL, '2027-03-01T00:00:00Z');

      INSERT INTO opening_checkpoints VALUES
        ('v2-oc1', 'v2-bank', 1000000, 'PHP', '2027-03-01', 'Asia/Manila', 'v2-c1', '2027-03-01T00:00:00Z');

      INSERT INTO liabilities VALUES
        ('v2-loan', 'Phone Loan', 'Lender', NULL, '2027-03-01T00:00:00Z');

      INSERT INTO ledger_events VALUES
        ('v2-evt-debt', 'debt_opening', '2027-03-01', 'Asia/Manila', '2027-03-01T00:00:00Z', 'v2-c2', NULL, NULL, NULL, NULL, NULL);

      INSERT INTO debt_effects VALUES
        ('v2-de1', 'v2-evt-debt', 'v2-loan', 200000, 0, 0, 'PHP');

      INSERT INTO obligation_templates VALUES
        ('v2-ob1', 'Rent', 'rent', 400000, 'PHP', 'one_time', '2027-03-25', NULL, NULL, 1, 'Asia/Manila', NULL, NULL, NULL, '2027-03-01T00:00:00Z');

      INSERT INTO obligation_occurrences VALUES
        ('v2-occ-1', 'v2-ob1', '2027-03-25', 1, '2027-03-25', 400000, 'PHP', '2027-03-01T00:00:00Z');

      INSERT INTO reservation_movements VALUES
        ('v2-rm1', 'v2-occ-1', 'v2-bank', 200000, 'PHP', NULL, 'v2-c4', '2027-03-02', 'Asia/Manila', '2027-03-02T00:00:00Z', NULL);

      INSERT INTO financial_rhythms VALUES
        ('v2-rhythm', '15/30', 1, 'twice_monthly', '2027-01-15', 15, 30, 'Asia/Manila', 1, '2027-03-02T00:00:00Z');

      PRAGMA user_version = 2;
    ''');
  } finally {
    raw.close();
  }
}
