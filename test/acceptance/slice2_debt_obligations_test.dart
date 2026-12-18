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
  DateTime fixedClock() => DateTime.utc(2027, 2, 15, 8, 0, 0);

  late BadyetDatabase db;
  late LedgerCommandService service;

  setUp(() {
    db = BadyetDatabase(openBadyetInMemoryExecutor());
    service = LedgerCommandService(db, clock: fixedClock);
  });

  tearDown(() async {
    await db.close();
  });

  group('Schema v2 Invariants & Append-Only Triggers', () {
    test('schemaVersion matches currentSchemaVersion, no mutable principal/paid/reserved columns, triggers block UPDATE/DELETE on Slice 2 append-only tables', () async {
      expect(db.schemaVersion, BadyetDatabase.currentSchemaVersion);

      final fkRows = await db.customSelect('PRAGMA foreign_keys;').get();
      expect(fkRows.single.read<int>('foreign_keys'), 1);

      final liabilityCols =
          await db.customSelect('PRAGMA table_info(liabilities);').get();
      expect(
        liabilityCols.map((r) => r.read<String>('name')).contains('outstanding_principal'),
        isFalse,
      );

      final occCols = await db
          .customSelect('PRAGMA table_info(obligation_occurrences);')
          .get();
      final occColNames = occCols.map((r) => r.read<String>('name')).toSet();
      expect(occColNames.contains('paid_amount'), isFalse);
      expect(occColNames.contains('paid_amount_centavos'), isFalse);
      expect(occColNames.contains('status'), isFalse);

      // Seed one account, liability, obligation, reservation, and payment.
      await service.execute(
        OpenAccountCommand(
          commandId: 'trig-acc',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        RecognizeOpeningDebtCommand(
          commandId: 'trig-debt',
          liabilityId: 'loan-1',
          name: 'Personal Loan',
          openingPrincipal: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateObligationCommand(
          commandId: 'trig-ob',
          templateId: 'ob-1',
          name: 'Electric Bill',
          amount: Money.parsePhp('500.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.oneTime,
            anchorDate: LocalDate(2027, 2, 15),
          ),
          timezone: tzManila,
          occurrenceIds: const <String>['occ-1'],
        ),
      );
      await service.execute(
        ReserveForObligationCommand(
          commandId: 'trig-res',
          occurrenceId: 'occ-1',
          accountId: 'cash',
          amount: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2027, 2, 2),
          timezone: tzManila,
        ),
      );
      await service.execute(
        PayObligationCommand(
          commandId: 'trig-pay',
          occurrenceId: 'occ-1',
          accountId: 'cash',
          paidAmount: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2027, 2, 15),
          timezone: tzManila,
        ),
      );

      // Direct UPDATE/DELETE on debt_effects, payment_applications, reservation_movements must abort.
      for (final stmt in const <String>[
        "UPDATE debt_effects SET signed_principal_centavos = 0 WHERE liability_id = 'loan-1';",
        "DELETE FROM debt_effects WHERE liability_id = 'loan-1';",
        "UPDATE payment_applications SET signed_amount_centavos = 0 WHERE occurrence_id = 'occ-1';",
        "DELETE FROM payment_applications WHERE occurrence_id = 'occ-1';",
        "UPDATE reservation_movements SET signed_amount_centavos = 0 WHERE occurrence_id = 'occ-1';",
        "DELETE FROM reservation_movements WHERE occurrence_id = 'occ-1';",
      ]) {
        await expectLater(db.customStatement(stmt), throwsA(anything));
      }
    });
  });

  group('AT-05: Debt recognition, borrowing (not income), and repayment split', () {
    test('Cash ₱2,000; debt ₱1,500; repay ₱1,100 (principal ₱1,000 + interest ₱100) => cash ₱900, debt ₱500, principal not spending', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at05-cash',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );

      // RecognizeOpeningDebt: ₱1,500 principal without fabricating cash or income (I-06).
      await service.execute(
        RecognizeOpeningDebtCommand(
          commandId: 'at05-open-debt',
          liabilityId: 'loan-a',
          name: 'Emergency Loan',
          openingPrincipal: Money.parsePhp('1500.00'),
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );

      // BorrowMoney with disbursement to a separate account: increases debt + cash, NEVER income (I-06).
      await service.execute(
        OpenAccountCommand(
          commandId: 'at05-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.zero,
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        BorrowMoneyCommand(
          commandId: 'at05-borrow',
          liabilityId: 'loan-b',
          name: 'Cash Loan',
          principal: Money.parsePhp('3000.00'),
          disburseToAccountId: 'bank',
          effectiveLocalDate: LocalDate(2027, 2, 2),
          timezone: tzManila,
        ),
      );

      // Reject mismatched repayment split (I-07).
      await expectLater(
        service.execute(
          RepayDebtCommand(
            commandId: 'at05-bad-split',
            liabilityId: 'loan-a',
            accountId: 'cash',
            totalCashPaid: Money.parsePhp('1100.00'),
            principalAmount: Money.parsePhp('1000.00'),
            interestAmount: Money.parsePhp('50.00'),
            effectiveLocalDate: LocalDate(2027, 2, 10),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.repaymentSplitMismatch,
          ),
        ),
      );

      // Reject principal repayment exceeding outstanding debt (I-07).
      await expectLater(
        service.execute(
          RepayDebtCommand(
            commandId: 'at05-over-repay',
            liabilityId: 'loan-a',
            accountId: 'cash',
            totalCashPaid: Money.parsePhp('1600.00'),
            principalAmount: Money.parsePhp('1600.00'),
            effectiveLocalDate: LocalDate(2027, 2, 10),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.overRepayment,
          ),
        ),
      );

      // Valid AT-05 repayment: ₱1,100 = ₱1,000 principal + ₱100 interest.
      final repayRes = await service.execute(
        RepayDebtCommand(
          commandId: 'at05-repay',
          eventId: 'evt-repay-1',
          liabilityId: 'loan-a',
          accountId: 'cash',
          totalCashPaid: Money.parsePhp('1100.00'),
          principalAmount: Money.parsePhp('1000.00'),
          interestAmount: Money.parsePhp('100.00'),
          effectiveLocalDate: LocalDate(2027, 2, 10),
          timezone: tzManila,
        ),
      );
      expect(repayRes.data['principalCentavos'], 100000);
      expect(repayRes.data['interestCentavos'], 10000);

      final snapshot = await db.readSnapshot();
      final ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 2, 15),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2027, 2, 1),
          endInclusive: LocalDate(2027, 2, 28),
        ),
        committedRevision: snapshot.committedRevision,
      );

      final replay = replayEngine.project(snapshot, ctx);
      final income = incomeEngine.project(snapshot, ctx);
      final spending = spendingEngine.project(snapshot, ctx);
      final debt = debtEngine.project(snapshot, ctx);

      expect(replay.balanceOf('cash').centavos, 90000); // ₱2,000 - ₱1,100 = ₱900
      expect(replay.balanceOf('bank').centavos, 300000); // disbursed loan ₱3,000
      expect(debt.outstandingOf('loan-a').centavos, 50000); // ₱1,500 - ₱1,000 = ₱500
      expect(debt.outstandingOf('loan-b').centavos, 300000);
      expect(debt.totalInterestInWindow.centavos, 10000); // ₱100 financing charge
      expect(income.totalReceivedIncome.centavos, 0); // Borrowing is NEVER income
      expect(spending.totalExpenditure.centavos, 0); // Principal excluded from ordinary spending

      // Reversing RepayDebt via CorrectEvent restores BOTH cash and debt principal atomically.
      await service.execute(
        CorrectEventCommand(
          commandId: 'at05-reverse-repay',
          targetEventId: 'evt-repay-1',
        ),
      );
      final afterRev = await db.readSnapshot();
      final revCtx = ProjectionContext(
        evaluationDate: LocalDate(2027, 2, 15),
        timezone: tzManila,
        window: ctx.window,
        committedRevision: afterRev.committedRevision,
      );
      expect(replayEngine.project(afterRev, revCtx).balanceOf('cash').centavos, 200000);
      expect(debtEngine.project(afterRev, revCtx).outstandingOf('loan-a').centavos, 150000);
      expect(debtEngine.project(afterRev, revCtx).totalInterestInWindow.centavos, 0);
    });
  });

  group('AT-06: Partial obligation payment, reservation release, settlement & over-application guard', () {
    test('Bill ₱2,400 reserve ₱2,000; pay ₱1,000 => unpaid ₱1,400 & reserve ₱1,000; second payment ₱1,400 settles', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at06-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        OpenAccountCommand(
          commandId: 'at06-cash',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('3000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );

      // CreateObligation: zero cash effect.
      await service.execute(
        CreateObligationCommand(
          commandId: 'at06-ob',
          templateId: 'bill-elec',
          name: 'Meralco',
          amount: Money.parsePhp('2400.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.oneTime,
            anchorDate: LocalDate(2027, 2, 20),
          ),
          timezone: tzManila,
          occurrenceIds: const <String>['occ-feb'],
        ),
      );

      // Reserve ₱2,000 on Bank: zero cash effect.
      await service.execute(
        ReserveForObligationCommand(
          commandId: 'at06-res',
          occurrenceId: 'occ-feb',
          accountId: 'bank',
          amount: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 5),
          timezone: tzManila,
        ),
      );

      var snapshot = await db.readSnapshot();
      var ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 2, 5),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2027, 2, 1),
          endInclusive: LocalDate(2027, 2, 28),
        ),
        committedRevision: snapshot.committedRevision,
      );
      expect(replayEngine.project(snapshot, ctx).balanceOf('bank').centavos, 500000);

      // First partial payment: ₱1,000 from Bank.
      final pay1 = await service.execute(
        PayObligationCommand(
          commandId: 'at06-pay1',
          occurrenceId: 'occ-feb',
          accountId: 'bank',
          paidAmount: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 10),
          timezone: tzManila,
        ),
      );
      expect(pay1.data['releasedReservationCentavos'], 100000);
      expect(pay1.data['unpaidAfterCentavos'], 140000);

      snapshot = await db.readSnapshot();
      ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 2, 10),
        timezone: tzManila,
        window: ctx.window,
        committedRevision: snapshot.committedRevision,
      );
      var obReport = obligationEngine.project(snapshot, ctx);
      var feb = obReport.occurrenceOf('occ-feb');
      expect(feb.status, ObligationStatus.partial);
      expect(feb.paidAmount.centavos, 100000);
      expect(feb.unpaidAmount.centavos, 140000);
      expect(feb.reservedOnAccount('bank').centavos, 100000);
      expect(replayEngine.project(snapshot, ctx).balanceOf('bank').centavos, 400000);

      // Over-application guard (I-08): applying ₱1,500 > unpaid ₱1,400 rejected.
      await expectLater(
        service.execute(
          PayObligationCommand(
            commandId: 'at06-over-pay',
            occurrenceId: 'occ-feb',
            accountId: 'bank',
            paidAmount: Money.parsePhp('1500.00'),
            effectiveLocalDate: LocalDate(2027, 2, 15),
            timezone: tzManila,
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

      // Second payment: ₱1,400 from Bank settles occurrence and releases remaining ₱1,000 reserve.
      final pay2 = await service.execute(
        PayObligationCommand(
          commandId: 'at06-pay2',
          occurrenceId: 'occ-feb',
          accountId: 'bank',
          paidAmount: Money.parsePhp('1400.00'),
          effectiveLocalDate: LocalDate(2027, 2, 15),
          timezone: tzManila,
        ),
      );
      expect(pay2.data['releasedReservationCentavos'], 100000);
      expect(pay2.data['unpaidAfterCentavos'], 0);

      snapshot = await db.readSnapshot();
      ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 2, 15),
        timezone: tzManila,
        window: ctx.window,
        committedRevision: snapshot.committedRevision,
      );
      obReport = obligationEngine.project(snapshot, ctx);
      feb = obReport.occurrenceOf('occ-feb');
      expect(feb.status, ObligationStatus.settled);
      expect(feb.paidAmount.centavos, 240000);
      expect(feb.unpaidAmount.centavos, 0);
      expect(feb.totalReserved.centavos, 0);
      expect(replayEngine.project(snapshot, ctx).balanceOf('bank').centavos, 260000);
    });

    test('paying from a different account does NOT implicitly transfer or release reservation on another account', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'diff-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        OpenAccountCommand(
          commandId: 'diff-cash',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateObligationCommand(
          commandId: 'diff-ob',
          name: 'Internet',
          amount: Money.parsePhp('1500.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.oneTime,
            anchorDate: LocalDate(2027, 2, 15),
          ),
          timezone: tzManila,
          occurrenceIds: const <String>['occ-net'],
        ),
      );
      await service.execute(
        ReserveForObligationCommand(
          commandId: 'diff-res',
          occurrenceId: 'occ-net',
          accountId: 'bank',
          amount: Money.parsePhp('1500.00'),
          effectiveLocalDate: LocalDate(2027, 2, 2),
          timezone: tzManila,
        ),
      );

      // Pay from Cash while reservation is on Bank.
      final payRes = await service.execute(
        PayObligationCommand(
          commandId: 'diff-pay',
          occurrenceId: 'occ-net',
          accountId: 'cash',
          paidAmount: Money.parsePhp('1500.00'),
          effectiveLocalDate: LocalDate(2027, 2, 15),
          timezone: tzManila,
        ),
      );
      expect(payRes.data['releasedReservationCentavos'], 0);

      final snapshot = await db.readSnapshot();
      final ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 2, 15),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2027, 2, 1),
          endInclusive: LocalDate(2027, 2, 28),
        ),
        committedRevision: snapshot.committedRevision,
      );
      final occ = obligationEngine.project(snapshot, ctx).occurrenceOf('occ-net');
      expect(occ.status, ObligationStatus.settled);
      expect(occ.reservedOnAccount('bank').centavos, 150000); // untouched!
    });
  });

  group('AT-14: LocalDate due-date matching at 00:01 and 23:59 & independent monthly occurrences', () {
    test('Feb bill due today at 00:01 and 23:59 Asia/Manila; paying Feb leaves March unpaid', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at14-cash',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateObligationCommand(
          commandId: 'at14-ob',
          templateId: 'bill-water',
          name: 'Water Bill',
          amount: Money.parsePhp('800.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.monthly,
            anchorDate: LocalDate(2027, 2, 15),
            nominalDay1: 15,
          ),
          timezone: tzManila,
          materializeCount: 2,
          occurrenceIds: const <String>['occ-feb', 'occ-mar'],
        ),
      );

      final snapshotBefore = await db.readSnapshot();
      final febWindow = LocalDateWindow(
        startInclusive: LocalDate(2027, 2, 1),
        endInclusive: LocalDate(2027, 2, 28),
      );

      // Evaluate at 2027-02-15 00:01 Asia/Manila (2027-02-14T16:01:00Z).
      final report0001 = obligationEngine.projectAtInstant(
        snapshotBefore,
        instantUtc: DateTime.utc(2027, 2, 14, 16, 1),
        timezone: tzManila,
        window: febWindow,
        committedRevision: snapshotBefore.committedRevision,
      );
      // Evaluate at 2027-02-15 23:59 Asia/Manila (2027-02-15T15:59:00Z).
      final report2359 = obligationEngine.projectAtInstant(
        snapshotBefore,
        instantUtc: DateTime.utc(2027, 2, 15, 15, 59),
        timezone: tzManila,
        window: febWindow,
        committedRevision: snapshotBefore.committedRevision,
      );

      expect(report0001.dueTodayOccurrences.map((o) => o.occurrenceId), <String>['occ-feb']);
      expect(report2359.dueTodayOccurrences.map((o) => o.occurrenceId), <String>['occ-feb']);
      expect(report0001.occurrenceOf('occ-mar').isDueToday, isFalse);

      // Pay February occurrence.
      await service.execute(
        PayObligationCommand(
          commandId: 'at14-pay-feb',
          occurrenceId: 'occ-feb',
          accountId: 'cash',
          paidAmount: Money.parsePhp('800.00'),
          effectiveLocalDate: LocalDate(2027, 2, 15),
          timezone: tzManila,
        ),
      );

      final snapshotAfter = await db.readSnapshot();
      final reportAfter = obligationEngine.projectAtInstant(
        snapshotAfter,
        instantUtc: DateTime.utc(2027, 2, 15, 15, 59),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2027, 2, 1),
          endInclusive: LocalDate(2027, 3, 31),
        ),
        committedRevision: snapshotAfter.committedRevision,
      );

      expect(reportAfter.occurrenceOf('occ-feb').status, ObligationStatus.settled);
      expect(reportAfter.occurrenceOf('occ-feb').unpaidAmount.centavos, 0);
      expect(reportAfter.occurrenceOf('occ-mar').status, ObligationStatus.unpaid);
      expect(reportAfter.occurrenceOf('occ-mar').unpaidAmount.centavos, 80000);
      expect(reportAfter.occurrenceOf('occ-mar').dueLocalDate, LocalDate(2027, 3, 15));
    });
  });

  group('Q-01: Versioned Financial Rhythm & Schedule Edit Preserves Existing Occurrence IDs/Revision', () {
    test('ConfigureFinancialRhythm has zero cash/income effect and UpdateObligationSchedule preserves materialized occurrences', () async {
      await service.execute(
        ConfigureFinancialRhythmCommand(
          commandId: 'q01-rhythm-1',
          rhythmId: 'payday-main',
          name: '15/30 Payroll',
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.twiceMonthly,
            anchorDate: LocalDate(2027, 1, 15),
            nominalDay1: 15,
            nominalDay2: 30,
          ),
          timezone: tzManila,
        ),
      );

      // Create recurring monthly bill with 2 initial occurrences (rev 1).
      await service.execute(
        CreateObligationCommand(
          commandId: 'q01-ob-create',
          templateId: 'ob-rent',
          name: 'Rent',
          kind: ObligationKind.rent,
          amount: Money.parsePhp('10000.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.monthly,
            anchorDate: LocalDate(2027, 1, 30),
            nominalDay1: 30,
          ),
          timezone: tzManila,
          materializeCount: 2,
          occurrenceIds: const <String>['rent-jan', 'rent-feb'],
        ),
      );

      // Edit schedule & amount to ₱12,000 starting March (rev 2).
      final updateRes = await service.execute(
        UpdateObligationScheduleCommand(
          commandId: 'q01-ob-update',
          templateId: 'ob-rent',
          newAmount: Money.parsePhp('12000.00'),
          newSchedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.monthly,
            anchorDate: LocalDate(2027, 1, 30),
            nominalDay1: 30,
          ),
          materializeFrom: LocalDate(2027, 1, 30),
          materializeCount: 3, // Jan & Feb already exist -> only Mar newly created!
        ),
      );
      expect(updateRes.data['scheduleRevision'], 2);

      final snapshot = await db.readSnapshot();
      expect(snapshot.events, isEmpty);
      expect(snapshot.cashEffects, isEmpty);
      expect(snapshot.financialRhythms.single.scheduleRevision, 1);

      final occs = snapshot.obligationOccurrences;
      expect(occs.length, 3);
      final jan = occs.singleWhere((o) => o.occurrenceKey == '2027-01-30');
      final feb = occs.singleWhere((o) => o.occurrenceKey == '2027-02-28');
      final mar = occs.singleWhere((o) => o.occurrenceKey == '2027-03-30');

      // Existing materialized occurrences retained exact stable IDs, old amount, and old revision 1.
      expect(jan.id, 'rent-jan');
      expect(jan.scheduleRevision, 1);
      expect(jan.dueAmount.centavos, 1000000);
      expect(feb.id, 'rent-feb');
      expect(feb.scheduleRevision, 1);
      expect(feb.dueAmount.centavos, 1000000);

      // Newly materialized March occurrence uses new revision 2 & updated amount ₱12,000.
      expect(mar.scheduleRevision, 2);
      expect(mar.dueAmount.centavos, 1200000);
    });
  });

  group('Q-02 (OD-04): Reversing Partial Bill Payment Does NOT Restore Released Reservation', () {
    test('reverse partial bill payment => cash restored, unpaid restored, released reservation stays released', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'q02-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateObligationCommand(
          commandId: 'q02-ob',
          name: 'Electricity',
          amount: Money.parsePhp('2400.00'),
          schedule: RecurrenceSchedule(
            frequency: RecurrenceFrequency.oneTime,
            anchorDate: LocalDate(2027, 2, 20),
          ),
          timezone: tzManila,
          occurrenceIds: const <String>['occ-q02'],
        ),
      );
      await service.execute(
        ReserveForObligationCommand(
          commandId: 'q02-res',
          occurrenceId: 'occ-q02',
          accountId: 'bank',
          amount: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 5),
          timezone: tzManila,
        ),
      );
      await service.execute(
        PayObligationCommand(
          commandId: 'q02-pay1',
          eventId: 'evt-q02-pay1',
          occurrenceId: 'occ-q02',
          accountId: 'bank',
          paidAmount: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2027, 2, 10),
          timezone: tzManila,
        ),
      );

      // Reverse the partial payment via CorrectEvent.
      await service.execute(
        CorrectEventCommand(
          commandId: 'q02-reverse',
          targetEventId: 'evt-q02-pay1',
          note: 'Bank reversed payment',
        ),
      );

      final snapshot = await db.readSnapshot();
      final ctx = ProjectionContext(
        evaluationDate: LocalDate(2027, 2, 15),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2027, 2, 1),
          endInclusive: LocalDate(2027, 2, 28),
        ),
        committedRevision: snapshot.committedRevision,
      );

      final replay = replayEngine.project(snapshot, ctx);
      final obReport = obligationEngine.project(snapshot, ctx);
      final occ = obReport.occurrenceOf('occ-q02');

      // Cash restored back to ₱5,000.00.
      expect(replay.balanceOf('bank').centavos, 500000);
      // Unpaid restored back to full ₱2,400.00 (`unpaid`).
      expect(occ.status, ObligationStatus.unpaid);
      expect(occ.paidAmount.centavos, 0);
      expect(occ.unpaidAmount.centavos, 240000);
      // Released ₱1,000 reservation is NOT automatically restored (stays at ₱1,000, not ₱2,000!).
      expect(occ.reservedOnAccount('bank').centavos, 100000);
      expect(occ.totalReserved.centavos, 100000);
    });
  });

  group('Schema Migration 1 -> 2 & v2 Backup/Restore (AT-13)', () {
    test('non-destructive 1 -> 2 migration preserves all v1 rows/triggers, enables Slice 2, and round-trips encrypted backup', () async {
      final tempDir = Directory.systemTemp.createTempSync('badyet_mig_1_to_2_');
      try {
        final dbPath = p.join(tempDir.path, 'legacy_v1.sqlite');
        final backupPath = p.join(tempDir.path, 'migrated_v2.enc.json');
        const passphrase = 'slice2-migration-passphrase';

        // 1. Construct a genuine schemaVersion = 1 SQLite database on disk (exact v1 DDL + rows).
        _createPopulatedSchemaV1Database(dbPath);

        // 2. Migrate v1 -> v2 via MigrationRecoveryManager (takes pre-migration snapshot first).
        final manager = MigrationRecoveryManager(clock: fixedClock);
        final handle = await manager.openWithRecovery(
          dbPath: dbPath,
          targetSchemaVersion: 2,
        );
        var migratedDb = handle.database;

        try {
          expect(handle.accessMode, DatabaseAccessMode.readWrite);
          expect(handle.preMigrationSnapshotPath, isNotNull);
          expect(File(handle.preMigrationSnapshotPath!).existsSync(), isTrue);

          final userVer = await migratedDb
              .customSelect('PRAGMA user_version;')
              .getSingle();
          expect(userVer.data.values.first, 2);

          // 3. Verify 100% of v1 data & replay balances survived migration intact.
          final snapAfterMig = await migratedDb.readSnapshot();
          expect(snapAfterMig.committedRevision, 4);
          expect(snapAfterMig.accounts.length, 2);
          expect(snapAfterMig.events.length, 4); // exp + rev + rep + inc
          expect(snapAfterMig.cashEffects.length, 4);

          final migCtx = ProjectionContext(
            evaluationDate: LocalDate(2026, 12, 31),
            timezone: tzManila,
            window: LocalDateWindow(
              startInclusive: LocalDate(2026, 12, 1),
              endInclusive: LocalDate(2026, 12, 31),
            ),
            committedRevision: snapAfterMig.committedRevision,
          );
          final v1Replay = replayEngine.project(snapAfterMig, migCtx);
          final v1Income = incomeEngine.project(snapAfterMig, migCtx);
          final v1Spending = spendingEngine.project(snapAfterMig, migCtx);
          // Cash: 2000 - 800 + 800 - 80 = 1920.00 (192000)
          // Bank: 500 + 1000 = 1500.00 (150000)
          expect(v1Replay.balanceOf('v1-cash').centavos, 192000);
          expect(v1Replay.balanceOf('v1-bank').centavos, 150000);
          expect(v1Income.totalReceivedIncome.centavos, 100000);
          expect(v1Spending.totalExpenditure.centavos, 8000);

          // Verify v1 append-only triggers survived migration.
          await expectLater(
            migratedDb.customStatement(
              "DELETE FROM ledger_events WHERE id = 'v1-exp-800';",
            ),
            throwsA(anything),
          );

          // 4. Execute Slice 2 commands on the migrated v2 database.
          final v2Service = LedgerCommandService(migratedDb, clock: fixedClock);
          await v2Service.execute(
            RecognizeOpeningDebtCommand(
              commandId: 'mig-debt-1',
              liabilityId: 'mig-loan',
              name: 'Laptop Loan',
              openingPrincipal: Money.parsePhp('1500.00'),
              effectiveLocalDate: LocalDate(2027, 2, 1),
              timezone: tzManila,
            ),
          );
          await v2Service.execute(
            RepayDebtCommand(
              commandId: 'mig-repay-1',
              liabilityId: 'mig-loan',
              accountId: 'v1-cash',
              totalCashPaid: Money.parsePhp('600.00'),
              principalAmount: Money.parsePhp('500.00'),
              interestAmount: Money.parsePhp('100.00'),
              effectiveLocalDate: LocalDate(2027, 2, 10),
              timezone: tzManila,
            ),
          );
          await v2Service.execute(
            CreateObligationCommand(
              commandId: 'mig-ob-1',
              templateId: 'mig-bill',
              name: 'Phone Plan',
              amount: Money.parsePhp('999.00'),
              schedule: RecurrenceSchedule(
                frequency: RecurrenceFrequency.monthly,
                anchorDate: LocalDate(2027, 2, 15),
                nominalDay1: 15,
              ),
              timezone: tzManila,
              occurrenceIds: const <String>['mig-occ-1'],
            ),
          );
          await v2Service.execute(
            ReserveForObligationCommand(
              commandId: 'mig-res-1',
              occurrenceId: 'mig-occ-1',
              accountId: 'v1-bank',
              amount: Money.parsePhp('999.00'),
              effectiveLocalDate: LocalDate(2027, 2, 10),
              timezone: tzManila,
            ),
          );
          await v2Service.execute(
            PayObligationCommand(
              commandId: 'mig-pay-1',
              occurrenceId: 'mig-occ-1',
              accountId: 'v1-bank',
              paidAmount: Money.parsePhp('500.00'),
              effectiveLocalDate: LocalDate(2027, 2, 15),
              timezone: tzManila,
            ),
          );

          final preBackupSnap = await migratedDb.readSnapshot();

          // 5. AT-13 Encrypted Backup & Staged Restore round-trip at schemaVersion = 2.
          final backupService = BackupRestoreService(clock: fixedClock);
          final manifest = await backupService.exportEncryptedBackup(
            db: migratedDb,
            outputPath: backupPath,
            passphrase: passphrase,
          );
          expect(manifest.schemaVersion, 2);
          expect(manifest.committedRevision, preBackupSnap.committedRevision);

          // Mutate live DB after backup.
          await v2Service.execute(
            RecordIncomeCommand(
              commandId: 'mig-post-backup-inc',
              accountId: 'v1-cash',
              amount: Money.parsePhp('777.00'),
              effectiveLocalDate: LocalDate(2027, 2, 16),
              timezone: tzManila,
            ),
          );
          expect(
            await migratedDb.readCommittedRevision(),
            preBackupSnap.committedRevision + 1,
          );

          // Restore from v2 backup and verify exact Slice 1 + Slice 2 parity.
          final restored = await backupService.restoreEncryptedBackup(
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

          final v2Ctx = ProjectionContext(
            evaluationDate: LocalDate(2027, 2, 15),
            timezone: tzManila,
            window: LocalDateWindow(
              startInclusive: LocalDate(2027, 2, 1),
              endInclusive: LocalDate(2027, 2, 28),
            ),
            committedRevision: restoredSnap.committedRevision,
          );
          final rReplay = replayEngine.project(restoredSnap, v2Ctx);
          final rDebt = debtEngine.project(restoredSnap, v2Ctx);
          final rOb = obligationEngine.project(restoredSnap, v2Ctx);

          expect(rReplay.balanceOf('v1-cash').centavos, 192000 - 60000);
          expect(rReplay.balanceOf('v1-bank').centavos, 150000 - 50000);
          expect(rDebt.outstandingOf('mig-loan').centavos, 100000);
          expect(rOb.occurrenceOf('mig-occ-1').unpaidAmount.centavos, 49900);
          expect(rOb.occurrenceOf('mig-occ-1').reservedOnAccount('v1-bank').centavos, 49900);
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

/// Seeds a genuine schemaVersion = 1 SQLite database matching Slice 1A/1B DDL & triggers.
void _createPopulatedSchemaV1Database(String dbPath) {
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
        CHECK (event_type IN ('income', 'expense', 'transfer', 'reconciliation_adjustment', 'correction_reversal')),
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
    ''');

    raw.execute('''
      CREATE TRIGGER trg_ledger_events_no_update BEFORE UPDATE ON ledger_events
      BEGIN SELECT RAISE(ABORT, 'ledger_events is append-only: UPDATE is forbidden'); END;
      CREATE TRIGGER trg_ledger_events_no_delete BEFORE DELETE ON ledger_events
      BEGIN SELECT RAISE(ABORT, 'ledger_events is append-only: DELETE is forbidden'); END;
      CREATE TRIGGER trg_cash_effects_no_update BEFORE UPDATE ON cash_effects
      BEGIN SELECT RAISE(ABORT, 'cash_effects is append-only: UPDATE is forbidden'); END;
      CREATE TRIGGER trg_cash_effects_no_delete BEFORE DELETE ON cash_effects
      BEGIN SELECT RAISE(ABORT, 'cash_effects is append-only: DELETE is forbidden'); END;
      CREATE TRIGGER trg_opening_checkpoints_no_update BEFORE UPDATE ON opening_checkpoints
      BEGIN SELECT RAISE(ABORT, 'opening_checkpoints is append-only: UPDATE is forbidden'); END;
      CREATE TRIGGER trg_opening_checkpoints_no_delete BEFORE DELETE ON opening_checkpoints
      BEGIN SELECT RAISE(ABORT, 'opening_checkpoints is append-only: DELETE is forbidden'); END;
    ''');

    // Insert representative v1 data (2 accounts, 1 income, 1 expense + correction).
    raw.execute('''
      INSERT INTO ledger_revisions (id, committed_revision, updated_at_utc)
      VALUES (1, 4, '2026-12-19T00:00:00Z');

      INSERT INTO command_receipts VALUES
        ('v1-c1', 'OpenAccount', 'fp1', '{}', 1, '2026-12-01T00:00:00Z'),
        ('v1-c2', 'OpenAccount', 'fp2', '{}', 2, '2026-12-01T00:00:00Z'),
        ('v1-c3', 'RecordExpense', 'fp3', '{}', 3, '2026-12-05T00:00:00Z'),
        ('v1-c4', 'CorrectEvent', 'fp4', '{}', 4, '2026-12-06T00:00:00Z');

      INSERT INTO financial_accounts VALUES
        ('v1-cash', 'Cash', 'cash', 1, NULL, '2026-12-01T00:00:00Z'),
        ('v1-bank', 'Bank', 'bank', 1, NULL, '2026-12-01T00:00:00Z');

      INSERT INTO opening_checkpoints VALUES
        ('v1-oc1', 'v1-cash', 200000, 'PHP', '2026-12-01', 'Asia/Manila', 'v1-c1', '2026-12-01T00:00:00Z'),
        ('v1-oc2', 'v1-bank', 50000, 'PHP', '2026-12-01', 'Asia/Manila', 'v1-c2', '2026-12-01T00:00:00Z');

      INSERT INTO ledger_events VALUES
        ('v1-exp-800', 'expense', '2026-12-05', 'Asia/Manila', '2026-12-05T00:00:00Z', 'v1-c3', NULL, NULL, NULL, NULL, 'Orig'),
        ('v1-rev-800', 'correction_reversal', '2026-12-05', 'Asia/Manila', '2026-12-06T00:00:00Z', 'v1-c4', NULL, NULL, 'grp1', 'v1-exp-800', 'Fix'),
        ('v1-rep-80', 'expense', '2026-12-05', 'Asia/Manila', '2026-12-06T00:00:00Z', 'v1-c4', NULL, NULL, 'grp1', NULL, 'Fix'),
        ('v1-inc-1000', 'income', '2026-12-06', 'Asia/Manila', '2026-12-06T00:00:00Z', 'v1-c4', NULL, NULL, NULL, NULL, 'Side gig');

      INSERT INTO cash_effects VALUES
        ('v1-ce1', 'v1-exp-800', 'v1-cash', -80000, 'PHP'),
        ('v1-ce2', 'v1-rev-800', 'v1-cash', 80000, 'PHP'),
        ('v1-ce3', 'v1-rep-80', 'v1-cash', -8000, 'PHP'),
        ('v1-ce4', 'v1-inc-1000', 'v1-bank', 100000, 'PHP');

      PRAGMA user_version = 1;
    ''');
  } finally {
    raw.close();
  }
}
