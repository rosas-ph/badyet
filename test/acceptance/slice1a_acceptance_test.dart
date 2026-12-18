import 'dart:math';

import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/engines/engines.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const tzManila = 'Asia/Manila';
  const replayEngine = LedgerReplayEngine();
  const incomeEngine = IncomeProjectionEngine();
  const spendingEngine = SpendingProjectionEngine();

  late BadyetDatabase db;
  late LedgerCommandService service;

  setUp(() {
    db = BadyetDatabase(openBadyetInMemoryExecutor());
    service = LedgerCommandService(
      db,
      clock: () => DateTime.utc(2026, 12, 19, 10, 0, 0),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('Schema v1, Foreign Keys, and Append-Only Triggers', () {
    test('schemaVersion matches currentSchemaVersion, foreign_keys ON, no mutable balance column, triggers block UPDATE/DELETE', () async {
      expect(db.schemaVersion, BadyetDatabase.currentSchemaVersion);

      final fkRows = await db.customSelect('PRAGMA foreign_keys;').get();
      expect(fkRows.single.read<int>('foreign_keys'), 1);

      final accountCols =
          await db.customSelect('PRAGMA table_info(financial_accounts);').get();
      final colNames = accountCols.map((r) => r.read<String>('name')).toSet();
      expect(colNames.contains('balance'), isFalse);
      expect(colNames.contains('balance_centavos'), isFalse);

      // Seed one account + one income event to test append-only triggers & CHECK constraints.
      final openRes = await service.execute(
        OpenAccountCommand(
          commandId: 'cmd-open-trigger',
          accountId: 'acc-1',
          name: 'Cash Wallet',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );
      expect(openRes.committedRevision, 1);

      final incRes = await service.execute(
        RecordIncomeCommand(
          commandId: 'cmd-inc-trigger',
          eventId: 'evt-1',
          accountId: 'acc-1',
          amount: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2026, 12, 2),
          timezone: tzManila,
        ),
      );
      expect(incRes.committedRevision, 2);

      // Direct UPDATE/DELETE on ledger_events must abort via SQLite trigger.
      await expectLater(
        db.customStatement(
          "UPDATE ledger_events SET note = 'tampered' WHERE id = 'evt-1';",
        ),
        throwsA(anything),
      );
      await expectLater(
        db.customStatement("DELETE FROM ledger_events WHERE id = 'evt-1';"),
        throwsA(anything),
      );

      // Direct UPDATE/DELETE on cash_effects must abort via SQLite trigger.
      await expectLater(
        db.customStatement(
          "UPDATE cash_effects SET signed_amount_centavos = 999999 WHERE event_id = 'evt-1';",
        ),
        throwsA(anything),
      );
      await expectLater(
        db.customStatement("DELETE FROM cash_effects WHERE event_id = 'evt-1';"),
        throwsA(anything),
      );

      // Direct UPDATE/DELETE on opening_checkpoints must abort via SQLite trigger.
      await expectLater(
        db.customStatement(
          "UPDATE opening_checkpoints SET amount_centavos = 0 WHERE account_id = 'acc-1';",
        ),
        throwsA(anything),
      );
      await expectLater(
        db.customStatement(
          "DELETE FROM opening_checkpoints WHERE account_id = 'acc-1';",
        ),
        throwsA(anything),
      );

      // CHECK (currency = 'PHP') rejects non-PHP rows in cash_effects.
      await expectLater(
        db.customStatement(
          "INSERT INTO cash_effects (id, event_id, account_id, signed_amount_centavos, currency) "
          "VALUES ('ce-bad', 'evt-1', 'acc-1', 100, 'USD');",
        ),
        throwsA(anything),
      );
    });
  });

  group('AT-01: Opening checkpoint is not income; expected salary has zero effect', () {
    test('Opening ₱5,000 => balance ₱5,000, received income ₱0; expected salary no effect', () async {
      final openRes = await service.execute(
        OpenAccountCommand(
          commandId: 'at01-open',
          accountId: 'cash',
          name: 'Cash on Hand',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('₱5,000'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );
      expect(openRes.committedRevision, 1);

      final srcRes = await service.execute(
        CreateIncomeSourceCommand(
          commandId: 'at01-src',
          sourceId: 'salary',
          name: 'Monthly Salary',
          expectedFrequency: 'monthly',
          expectedAmount: Money.parsePhp('₱25,000.00'),
        ),
      );
      expect(srcRes.committedRevision, 2);

      final snapshot = await db.readSnapshot();
      final context = ProjectionContext(
        evaluationDate: LocalDate(2026, 12, 15),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2026, 12, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );

      final replay = replayEngine.project(snapshot, context);
      final income = incomeEngine.project(snapshot, context);
      final spending = spendingEngine.project(snapshot, context);

      expect(replay.balanceOf('cash').centavos, 500000);
      expect(income.totalReceivedIncome.centavos, 0);
      expect(spending.totalExpenditure.centavos, 0);
      expect(snapshot.events, isEmpty);
      expect(snapshot.cashEffects, isEmpty);
      expect(snapshot.incomeSources.length, 1);
    });
  });

  group('AT-02: Exact centavo accumulation in DB', () {
    test('Opening ₱1.00 + receipts ₱0.10 + ₱0.20 + ₱0.30 => exact ₱1.60', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at02-open',
          accountId: 'wallet',
          name: 'Wallet',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('1.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        RecordIncomeCommand(
          commandId: 'at02-r1',
          accountId: 'wallet',
          amount: Money.parsePhp('0.10'),
          effectiveLocalDate: LocalDate(2026, 12, 2),
          timezone: tzManila,
        ),
      );
      await service.execute(
        RecordIncomeCommand(
          commandId: 'at02-r2',
          accountId: 'wallet',
          amount: Money.parsePhp('0.20'),
          effectiveLocalDate: LocalDate(2026, 12, 3),
          timezone: tzManila,
        ),
      );
      await service.execute(
        RecordIncomeCommand(
          commandId: 'at02-r3',
          accountId: 'wallet',
          amount: Money.parsePhp('0.30'),
          effectiveLocalDate: LocalDate(2026, 12, 4),
          timezone: tzManila,
        ),
      );

      final snapshot = await db.readSnapshot();
      final context = ProjectionContext(
        evaluationDate: LocalDate(2026, 12, 4),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2026, 12, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );

      final replay = replayEngine.project(snapshot, context);
      final income = incomeEngine.project(snapshot, context);

      expect(replay.balanceOf('wallet').centavos, 160);
      expect(replay.balanceOf('wallet').formatPhp(), '₱1.60');
      expect(income.totalReceivedIncome.centavos, 60);
    });
  });

  group('AT-03 & Q-07: Transfer atomicity, idempotent retry, conflict rejection, rollback', () {
    test('Cash ₱2,000, bank ₱500; transfer ₱750 => both ₱1,250; retry no duplicate; conflict rejects', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at03-cash',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        OpenAccountCommand(
          commandId: 'at03-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );

      final transferCmd = TransferCashCommand(
        commandId: 'at03-xfer',
        fromAccountId: 'cash',
        toAccountId: 'bank',
        amount: Money.parsePhp('750.00'),
        effectiveLocalDate: LocalDate(2026, 12, 5),
        timezone: tzManila,
        note: 'Deposit to bank',
      );

      final first = await service.execute(transferCmd);
      expect(first.wasIdempotentReplay, isFalse);
      expect(first.committedRevision, 3);

      // Identical retry returns original result with zero duplicates (I-01, Q-07).
      final retry = await service.execute(transferCmd);
      expect(retry.wasIdempotentReplay, isTrue);
      expect(retry.committedRevision, first.committedRevision);
      expect(retry.data['eventId'], first.data['eventId']);

      // Conflicting payload with same commandId rejects (I-01, Q-07).
      await expectLater(
        service.execute(
          TransferCashCommand(
            commandId: 'at03-xfer',
            fromAccountId: 'cash',
            toAccountId: 'bank',
            amount: Money.parsePhp('751.00'),
            effectiveLocalDate: LocalDate(2026, 12, 5),
            timezone: tzManila,
            note: 'Deposit to bank',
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

      final snapshot = await db.readSnapshot();
      expect(snapshot.committedRevision, 3);
      expect(snapshot.events.length, 1);
      expect(snapshot.cashEffects.length, 2);

      // Verify exact zero-sum transfer effects (I-03).
      final transferSum = snapshot.cashEffects.fold<Money>(
        Money.zero,
        (acc, e) => acc + e.signedAmount,
      );
      expect(transferSum, Money.zero);

      final context = ProjectionContext(
        evaluationDate: LocalDate(2026, 12, 5),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2026, 12, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );
      final replay = replayEngine.project(snapshot, context);
      final income = incomeEngine.project(snapshot, context);
      final spending = spendingEngine.project(snapshot, context);

      expect(replay.balanceOf('cash').centavos, 125000);
      expect(replay.balanceOf('bank').centavos, 125000);
      expect(income.totalReceivedIncome.centavos, 0);
      expect(spending.totalExpenditure.centavos, 0);
    });
  });

  group('AT-04 & AN-03: Correction preserves original, updates effective spending, blocks double reversal', () {
    test('Expense ₱800 corrected to ₱80 from ₱2,000 => cash ₱1,920, effective spending ₱80; double reversal rejected', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at04-open',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CreateSpendingCategoryCommand(
          commandId: 'at04-cat',
          categoryId: 'food',
          name: 'Food',
          isEssential: true,
        ),
      );
      final expRes = await service.execute(
        RecordExpenseCommand(
          commandId: 'at04-exp',
          eventId: 'exp-800',
          accountId: 'cash',
          amount: Money.parsePhp('800.00'),
          effectiveLocalDate: LocalDate(2026, 12, 10),
          timezone: tzManila,
          categoryId: 'food',
        ),
      );
      expect(expRes.data['eventId'], 'exp-800');

      final corrRes = await service.execute(
        CorrectEventCommand(
          commandId: 'at04-corr',
          targetEventId: 'exp-800',
          replacement: EventReplacement(
            amount: Money.parsePhp('80.00'),
          ),
          note: 'Typo: ₱80 not ₱800',
        ),
      );
      expect(corrRes.data['targetEventId'], 'exp-800');
      expect(corrRes.data['reversalEventId'], isNotNull);
      expect(corrRes.data['replacementEventId'], isNotNull);
      expect(corrRes.data['correctionGroupId'], isNotNull);

      // AN-03: attempting to reverse the same event a second time MUST reject.
      await expectLater(
        service.execute(
          CorrectEventCommand(
            commandId: 'at04-corr-twice',
            targetEventId: 'exp-800',
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.eventAlreadyReversed,
          ),
        ),
      );

      final snapshot = await db.readSnapshot();
      // Original + reversal + replacement all preserved (no hard delete).
      expect(snapshot.events.length, 3);
      expect(snapshot.events.any((e) => e.id == 'exp-800'), isTrue);

      final context = ProjectionContext(
        evaluationDate: LocalDate(2026, 12, 15),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2026, 12, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );
      final replay = replayEngine.project(snapshot, context);
      final spending = spendingEngine.project(snapshot, context);

      expect(replay.balanceOf('cash').centavos, 192000);
      expect(spending.totalExpenditure.centavos, 8000);
      expect(spending.byCategoryId['food']?.centavos, 8000);
    });

    test('pure reversal without replacement voids original expense', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'void-open',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        RecordExpenseCommand(
          commandId: 'void-exp',
          eventId: 'exp-void',
          accountId: 'cash',
          amount: Money.parsePhp('250.00'),
          effectiveLocalDate: LocalDate(2026, 12, 3),
          timezone: tzManila,
        ),
      );
      await service.execute(
        CorrectEventCommand(
          commandId: 'void-corr',
          targetEventId: 'exp-void',
        ),
      );

      final snapshot = await db.readSnapshot();
      final context = ProjectionContext(
        evaluationDate: LocalDate(2026, 12, 5),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2026, 12, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );
      expect(replayEngine.project(snapshot, context).balanceOf('cash').centavos, 100000);
      expect(spendingEngine.project(snapshot, context).totalExpenditure.centavos, 0);
    });
  });

  group('AT-11: Effective local date governs reporting period; backdated correction rebuilds Dec only', () {
    test('Dec 31 expense corrected in Jan rebuilds Dec without leaking into Jan 1 event', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at11-open',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('5000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        RecordExpenseCommand(
          commandId: 'at11-dec31',
          eventId: 'evt-dec31',
          accountId: 'cash',
          amount: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2026, 12, 31),
          timezone: tzManila,
        ),
      );
      await service.execute(
        RecordExpenseCommand(
          commandId: 'at11-jan1',
          eventId: 'evt-jan1',
          accountId: 'cash',
          amount: Money.parsePhp('300.00'),
          effectiveLocalDate: LocalDate(2027, 1, 1),
          timezone: tzManila,
        ),
      );

      // Post backdated correction on Jan 5, 2027 (wall clock in Jan) for Dec 31 expense.
      final janClockService = LedgerCommandService(
        db,
        clock: () => DateTime.utc(2027, 1, 5, 1, 0, 0),
      );
      await janClockService.execute(
        CorrectEventCommand(
          commandId: 'at11-corr-dec31',
          targetEventId: 'evt-dec31',
          replacement: EventReplacement(
            amount: Money.parsePhp('120.00'),
          ),
        ),
      );

      final snapshot = await db.readSnapshot();
      final decContext = ProjectionContext(
        evaluationDate: LocalDate(2027, 1, 5),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2026, 12, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );
      final janContext = ProjectionContext(
        evaluationDate: LocalDate(2027, 1, 5),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2027, 1, 1),
          endInclusive: LocalDate(2027, 1, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );

      final decSpending = spendingEngine.project(snapshot, decContext);
      final janSpending = spendingEngine.project(snapshot, janContext);
      final replay = replayEngine.project(snapshot, janContext);

      expect(decSpending.totalExpenditure.centavos, 12000);
      expect(janSpending.totalExpenditure.centavos, 30000);
      expect(replay.balanceOf('cash').centavos, 500000 - 12000 - 30000);

      // Mixed revision guard (I-12).
      expect(
        () => replayEngine.project(
          snapshot,
          ProjectionContext(
            evaluationDate: LocalDate(2027, 1, 5),
            timezone: tzManila,
            window: janContext.window,
            committedRevision: snapshot.committedRevision - 1,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.revisionMismatch,
          ),
        ),
      );
    });
  });

  group('AT-12: Forced mid-transaction interruption commits all or zero', () {
    test('interrupted TransferCash and CorrectEvent leave zero partial rows and succeed cleanly on retry', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'at12-cash',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('2000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        OpenAccountCommand(
          commandId: 'at12-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        RecordExpenseCommand(
          commandId: 'at12-exp',
          eventId: 'at12-exp-evt',
          accountId: 'cash',
          amount: Money.parsePhp('200.00'),
          effectiveLocalDate: LocalDate(2026, 12, 2),
          timezone: tzManila,
        ),
      );

      final revBefore = await db.readCommittedRevision();
      final eventsBefore = (await db.select(db.ledgerEvents).get()).length;
      final effectsBefore = (await db.select(db.cashEffects).get()).length;
      final receiptsBefore = (await db.select(db.commandReceipts).get()).length;

      // Fault-injected service simulates crash right before commit after rows are inserted.
      final crashingService = LedgerCommandService(
        db,
        beforeCommitHook: (String type, String id) async {
          throw StateError('Simulated power loss before commit ($type:$id)');
        },
      );

      final transferCmd = TransferCashCommand(
        commandId: 'at12-xfer',
        fromAccountId: 'cash',
        toAccountId: 'bank',
        amount: Money.parsePhp('300.00'),
        effectiveLocalDate: LocalDate(2026, 12, 3),
        timezone: tzManila,
      );

      await expectLater(
        crashingService.execute(transferCmd),
        throwsA(isA<StateError>()),
      );

      // Verify zero partial rows after interrupted TransferCash.
      expect(await db.readCommittedRevision(), revBefore);
      expect((await db.select(db.ledgerEvents).get()).length, eventsBefore);
      expect((await db.select(db.cashEffects).get()).length, effectsBefore);
      expect((await db.select(db.commandReceipts).get()).length, receiptsBefore);

      // Also test forced interruption on multi-event CorrectEvent (reversal + replacement).
      await expectLater(
        crashingService.execute(
          CorrectEventCommand(
            commandId: 'at12-corr',
            targetEventId: 'at12-exp-evt',
            replacement: EventReplacement(amount: Money.parsePhp('150.00')),
          ),
        ),
        throwsA(isA<StateError>()),
      );

      expect(await db.readCommittedRevision(), revBefore);
      expect((await db.select(db.ledgerEvents).get()).length, eventsBefore);
      expect((await db.select(db.cashEffects).get()).length, effectsBefore);
      expect((await db.select(db.commandReceipts).get()).length, receiptsBefore);

      // Re-submitting the interrupted TransferCash with the same commandId succeeds cleanly once.
      final recovered = await service.execute(transferCmd);
      expect(recovered.wasIdempotentReplay, isFalse);
      expect(recovered.committedRevision, revBefore + 1);
      expect((await db.select(db.ledgerEvents).get()).length, eventsBefore + 1);
      expect((await db.select(db.cashEffects).get()).length, effectsBefore + 2);

      final snapshot = await db.readSnapshot();
      final context = ProjectionContext(
        evaluationDate: LocalDate(2026, 12, 3),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2026, 12, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );
      final replay = replayEngine.project(snapshot, context);
      expect(replay.balanceOf('cash').centavos, 150000); // 2000 - 200 - 300
      expect(replay.balanceOf('bank').centavos, 80000); // 500 + 300
    });
  });

  group('OD-02: Overdraft rejection vs factual ReconcileBalance', () {
    test('ordinary expense/transfer overdraft rejected; ReconcileBalance allows factual negative without affecting income/spending', () async {
      await service.execute(
        OpenAccountCommand(
          commandId: 'od02-cash',
          accountId: 'cash',
          name: 'Cash',
          accountType: AccountType.cash,
          openingBalance: Money.parsePhp('1000.00'),
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );
      await service.execute(
        OpenAccountCommand(
          commandId: 'od02-bank',
          accountId: 'bank',
          name: 'Bank',
          accountType: AccountType.bank,
          openingBalance: Money.zero,
          effectiveLocalDate: LocalDate(2026, 12, 1),
          timezone: tzManila,
        ),
      );

      // Ordinary expense > derived balance rejected.
      await expectLater(
        service.execute(
          RecordExpenseCommand(
            commandId: 'od02-exp-over',
            accountId: 'cash',
            amount: Money.parsePhp('1000.01'),
            effectiveLocalDate: LocalDate(2026, 12, 2),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.insufficientFunds,
          ),
        ),
      );

      // Ordinary transfer > derived balance rejected.
      await expectLater(
        service.execute(
          TransferCashCommand(
            commandId: 'od02-xfer-over',
            fromAccountId: 'cash',
            toAccountId: 'bank',
            amount: Money.parsePhp('1000.01'),
            effectiveLocalDate: LocalDate(2026, 12, 2),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.insufficientFunds,
          ),
        ),
      );

      // Factual ReconcileBalance to negative balance (-₱250.00) is allowed (D2, OD-02).
      final recNeg = await service.execute(
        ReconcileBalanceCommand(
          commandId: 'od02-rec-neg',
          accountId: 'cash',
          observedBalance: Money.parsePhp('-250.00'),
          effectiveLocalDate: LocalDate(2026, 12, 3),
          timezone: tzManila,
          note: 'Historical fee discrepancy',
        ),
      );
      expect(recNeg.data['adjustmentCentavos'], -125000);

      // Ordinary expense while negative is rejected.
      await expectLater(
        service.execute(
          RecordExpenseCommand(
            commandId: 'od02-exp-while-neg',
            accountId: 'cash',
            amount: Money.parsePhp('1.00'),
            effectiveLocalDate: LocalDate(2026, 12, 4),
            timezone: tzManila,
          ),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.insufficientFunds,
          ),
        ),
      );

      var snapshot = await db.readSnapshot();
      var context = ProjectionContext(
        evaluationDate: LocalDate(2026, 12, 4),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2026, 12, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );
      expect(replayEngine.project(snapshot, context).balanceOf('cash').centavos, -25000);
      expect(incomeEngine.project(snapshot, context).totalReceivedIncome.centavos, 0);
      expect(spendingEngine.project(snapshot, context).totalExpenditure.centavos, 0);

      // Upward ReconcileBalance to +₱500.00 posts +₱750.00 adjustment (NOT income).
      final recPos = await service.execute(
        ReconcileBalanceCommand(
          commandId: 'od02-rec-pos',
          accountId: 'cash',
          observedBalance: Money.parsePhp('500.00'),
          effectiveLocalDate: LocalDate(2026, 12, 5),
          timezone: tzManila,
        ),
      );
      expect(recPos.data['adjustmentCentavos'], 75000);

      snapshot = await db.readSnapshot();
      context = ProjectionContext(
        evaluationDate: LocalDate(2026, 12, 5),
        timezone: tzManila,
        window: context.window,
        committedRevision: snapshot.committedRevision,
      );
      expect(replayEngine.project(snapshot, context).balanceOf('cash').centavos, 50000);
      expect(incomeEngine.project(snapshot, context).totalReceivedIncome.centavos, 0);
      expect(spendingEngine.project(snapshot, context).totalExpenditure.centavos, 0);
    });
  });

  group('AN-01: Randomized valid event replay equals independent signed-effect sum', () {
    test('150 randomized Slice 1 commands match independent balance, income, and spending oracles', () async {
      final rng = Random(20261219);
      const accountIds = <String>['cash', 'bank', 'gcash', 'maya'];
      const types = <AccountType>[
        AccountType.cash,
        AccountType.bank,
        AccountType.eWallet,
        AccountType.eWallet,
      ];

      final oracleBalance = <String, int>{};
      var oracleDecIncome = 0;
      var oracleDecSpending = 0;

      // Track reversible events for random CorrectEvent commands.
      final reversibleEvents = <_OracleEvent>[];
      var cmdSeq = 0;

      // Open 4 accounts with random opening balances.
      for (var i = 0; i < accountIds.length; i++) {
        final id = accountIds[i];
        final opening = (rng.nextInt(5000) + 1000) * 100; // ₱1,000..₱5,999
        await service.execute(
          OpenAccountCommand(
            commandId: 'an01-${++cmdSeq}',
            accountId: id,
            name: 'Account $id',
            accountType: types[i],
            openingBalance: Money.fromCentavos(opening),
            effectiveLocalDate: LocalDate(2026, 12, 1),
            timezone: tzManila,
          ),
        );
        oracleBalance[id] = opening;
      }

      // Execute 150 randomized valid commands across Dec 2026.
      for (var step = 0; step < 150; step++) {
        final day = 1 + rng.nextInt(31);
        final date = LocalDate(2026, 12, day);
        final action = rng.nextInt(5); // 0=income, 1=expense, 2=transfer, 3=correct, 4=reconcile

        if (action == 0) {
          final acc = accountIds[rng.nextInt(accountIds.length)];
          final amt = 1 + rng.nextInt(250000); // ₱0.01 .. ₱2,500.00
          final res = await service.execute(
            RecordIncomeCommand(
              commandId: 'an01-${++cmdSeq}',
              accountId: acc,
              amount: Money.fromCentavos(amt),
              effectiveLocalDate: date,
              timezone: tzManila,
            ),
          );
          oracleBalance[acc] = oracleBalance[acc]! + amt;
          oracleDecIncome += amt;
          reversibleEvents.add(
            _OracleEvent(
              id: res.data['eventId']! as String,
              type: LedgerEventType.income,
              fromOrAccountId: acc,
              amountCentavos: amt,
            ),
          );
        } else if (action == 1) {
          final eligibleAccounts = accountIds
              .where((id) => oracleBalance[id]! > 0)
              .toList();
          if (eligibleAccounts.isEmpty) continue;
          final acc = eligibleAccounts[rng.nextInt(eligibleAccounts.length)];
          final maxSpend = min(oracleBalance[acc]!, 100000);
          final amt = 1 + rng.nextInt(maxSpend);
          final res = await service.execute(
            RecordExpenseCommand(
              commandId: 'an01-${++cmdSeq}',
              accountId: acc,
              amount: Money.fromCentavos(amt),
              effectiveLocalDate: date,
              timezone: tzManila,
            ),
          );
          oracleBalance[acc] = oracleBalance[acc]! - amt;
          oracleDecSpending += amt;
          reversibleEvents.add(
            _OracleEvent(
              id: res.data['eventId']! as String,
              type: LedgerEventType.expense,
              fromOrAccountId: acc,
              amountCentavos: amt,
            ),
          );
        } else if (action == 2) {
          final eligibleAccounts = accountIds
              .where((id) => oracleBalance[id]! > 0)
              .toList();
          if (eligibleAccounts.isEmpty) continue;
          final from = eligibleAccounts[rng.nextInt(eligibleAccounts.length)];
          final others = accountIds.where((id) => id != from).toList();
          final to = others[rng.nextInt(others.length)];
          final maxXfer = min(oracleBalance[from]!, 100000);
          final amt = 1 + rng.nextInt(maxXfer);
          final res = await service.execute(
            TransferCashCommand(
              commandId: 'an01-${++cmdSeq}',
              fromAccountId: from,
              toAccountId: to,
              amount: Money.fromCentavos(amt),
              effectiveLocalDate: date,
              timezone: tzManila,
            ),
          );
          oracleBalance[from] = oracleBalance[from]! - amt;
          oracleBalance[to] = oracleBalance[to]! + amt;
          reversibleEvents.add(
            _OracleEvent(
              id: res.data['eventId']! as String,
              type: LedgerEventType.transfer,
              fromOrAccountId: from,
              toAccountId: to,
              amountCentavos: amt,
            ),
          );
        } else if (action == 3 && reversibleEvents.isNotEmpty) {
          final idx = rng.nextInt(reversibleEvents.length);
          final target = reversibleEvents.removeAt(idx);
          final withReplacement = rng.nextBool();
          final replacementAmt = withReplacement ? (1 + rng.nextInt(50000)) : null;

          final res = await service.execute(
            CorrectEventCommand(
              commandId: 'an01-${++cmdSeq}',
              targetEventId: target.id,
              replacement: replacementAmt == null
                  ? null
                  : EventReplacement(amount: Money.fromCentavos(replacementAmt)),
            ),
          );

          // Reverse original in oracle.
          switch (target.type) {
            case LedgerEventType.income:
              oracleBalance[target.fromOrAccountId] =
                  oracleBalance[target.fromOrAccountId]! - target.amountCentavos;
              oracleDecIncome -= target.amountCentavos;
              if (replacementAmt != null) {
                oracleBalance[target.fromOrAccountId] =
                    oracleBalance[target.fromOrAccountId]! + replacementAmt;
                oracleDecIncome += replacementAmt;
                reversibleEvents.add(
                  _OracleEvent(
                    id: res.data['replacementEventId']! as String,
                    type: LedgerEventType.income,
                    fromOrAccountId: target.fromOrAccountId,
                    amountCentavos: replacementAmt,
                  ),
                );
              }
            case LedgerEventType.expense:
              oracleBalance[target.fromOrAccountId] =
                  oracleBalance[target.fromOrAccountId]! + target.amountCentavos;
              oracleDecSpending -= target.amountCentavos;
              if (replacementAmt != null) {
                oracleBalance[target.fromOrAccountId] =
                    oracleBalance[target.fromOrAccountId]! - replacementAmt;
                oracleDecSpending += replacementAmt;
                reversibleEvents.add(
                  _OracleEvent(
                    id: res.data['replacementEventId']! as String,
                    type: LedgerEventType.expense,
                    fromOrAccountId: target.fromOrAccountId,
                    amountCentavos: replacementAmt,
                  ),
                );
              }
            case LedgerEventType.transfer:
              oracleBalance[target.fromOrAccountId] =
                  oracleBalance[target.fromOrAccountId]! + target.amountCentavos;
              oracleBalance[target.toAccountId!] =
                  oracleBalance[target.toAccountId!]! - target.amountCentavos;
              if (replacementAmt != null) {
                oracleBalance[target.fromOrAccountId] =
                    oracleBalance[target.fromOrAccountId]! - replacementAmt;
                oracleBalance[target.toAccountId!] =
                    oracleBalance[target.toAccountId!]! + replacementAmt;
                reversibleEvents.add(
                  _OracleEvent(
                    id: res.data['replacementEventId']! as String,
                    type: LedgerEventType.transfer,
                    fromOrAccountId: target.fromOrAccountId,
                    toAccountId: target.toAccountId,
                    amountCentavos: replacementAmt,
                  ),
                );
              }
            case LedgerEventType.reconciliationAdjustment:
            case LedgerEventType.correctionReversal:
            case LedgerEventType.debtOpening:
            case LedgerEventType.debtBorrowing:
            case LedgerEventType.debtRepayment:
            case LedgerEventType.obligationPayment:
              break;
          }
        } else {
          final acc = accountIds[rng.nextInt(accountIds.length)];
          final observed = rng.nextInt(400000) - 20000; // -₱200.00 .. +₱3,799.99
          await service.execute(
            ReconcileBalanceCommand(
              commandId: 'an01-${++cmdSeq}',
              accountId: acc,
              observedBalance: Money.fromCentavos(observed),
              effectiveLocalDate: date,
              timezone: tzManila,
            ),
          );
          oracleBalance[acc] = observed;
        }
      }

      final snapshot = await db.readSnapshot();
      final context = ProjectionContext(
        evaluationDate: LocalDate(2026, 12, 31),
        timezone: tzManila,
        window: LocalDateWindow(
          startInclusive: LocalDate(2026, 12, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        committedRevision: snapshot.committedRevision,
      );

      final replay = replayEngine.project(snapshot, context);
      final income = incomeEngine.project(snapshot, context);
      final spending = spendingEngine.project(snapshot, context);

      // Independent signed-effect sum directly over raw SQLite rows.
      for (final id in accountIds) {
        final expected = oracleBalance[id]!;
        expect(replay.balanceOf(id).centavos, expected);

        final checkpoint = snapshot.openingCheckpoints
            .singleWhere((c) => c.accountId == id)
            .amount
            .centavos;
        final effectSum = snapshot.cashEffects
            .where((e) => e.accountId == id)
            .fold<int>(0, (sum, e) => sum + e.signedAmount.centavos);
        expect(checkpoint + effectSum, expected);
      }

      expect(income.totalReceivedIncome.centavos, oracleDecIncome);
      expect(spending.totalExpenditure.centavos, oracleDecSpending);
    });
  });
}

class _OracleEvent {
  const _OracleEvent({
    required this.id,
    required this.type,
    required this.fromOrAccountId,
    required this.amountCentavos,
    this.toAccountId,
  });

  final String id;
  final LedgerEventType type;
  final String fromOrAccountId;
  final String? toAccountId;
  final int amountCentavos;
}
