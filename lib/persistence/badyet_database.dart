import 'package:drift/drift.dart';

import '../domain/domain.dart';
import 'tables.dart';

part 'badyet_database.g.dart';

/// Bádyet Drift/SQLite persistence layer at `schemaVersion = 3`.
@DriftDatabase(
  tables: <Type>[
    LedgerRevisions,
    CommandReceipts,
    FinancialAccounts,
    OpeningCheckpoints,
    SpendingCategories,
    IncomeSources,
    LedgerEvents,
    CashEffects,
    Liabilities,
    DebtEffects,
    ObligationTemplates,
    ObligationOccurrences,
    PaymentApplications,
    ReservationMovements,
    FinancialRhythms,
    SavingsFunds,
    SavingsTargets,
    FundingMovements,
    AccountEligibilityAudits,
  ],
)
class BadyetDatabase extends _$BadyetDatabase {
  BadyetDatabase(
    super.e, {
    this.readOnly = false,
    this.schemaVersionOverride,
  });

  /// Current approved schema version (Slice 3: Goals, Protection & Safe-to-Spend).
  static const int currentSchemaVersion = 3;

  /// When true, the connection enforces SQLite `PRAGMA query_only = ON`
  /// for safe inspection in read-only recovery mode (AN-05).
  final bool readOnly;
  final int? schemaVersionOverride;

  @override
  int get schemaVersion => schemaVersionOverride ?? currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _seedInitialRevision();
          await _createSlice1Indexes();
          await _createSlice2Indexes();
          await _createSlice3Indexes();
          await _createSlice1AppendOnlyTriggers();
          await _createSlice2AppendOnlyTriggers();
          await _createSlice3AppendOnlyTriggers();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2 && to >= 2) {
            await _migrateV1ToV2(m);
          }
          if (from < 3 && to >= 3) {
            await _migrateV2ToV3(m);
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
          if (readOnly) {
            await customStatement('PRAGMA query_only = ON;');
          } else {
            await customStatement('PRAGMA journal_mode = WAL;');
            await _seedInitialRevision();
          }
        },
      );

  /// Non-destructive additive migration from `schemaVersion = 1` to `schemaVersion = 2`.
  ///
  /// Preserves 100% of v1 rows, IDs, foreign keys, and append-only triggers:
  /// 1. Widens `ledger_events.event_type` CHECK constraint using an atomic shadow-table
  ///    copy (`ledger_events_v2`) with exact row-count verification before swap.
  /// 2. Creates the 7 new Slice 2 tables (`liabilities`, `debt_effects`,
  ///    `obligation_templates`, `obligation_occurrences`, `payment_applications`,
  ///    `reservation_movements`, `financial_rhythms`), indexes, and append-only triggers.
  Future<void> _migrateV1ToV2(Migrator m) async {
    // 1. Non-destructive shadow-table rebuild of ledger_events to widen CHECK(event_type).
    // Runs inside Drift's onUpgrade transaction BEFORE beforeOpen enables foreign_keys,
    // so cash_effects foreign keys remain intact and verified immediately afterward.
    final v1CountRow =
        await customSelect('SELECT COUNT(*) AS cnt FROM ledger_events;').getSingle();
    final v1Count = v1CountRow.read<int>('cnt');

    await customStatement('DROP TRIGGER IF EXISTS trg_ledger_events_no_update;');
    await customStatement('DROP TRIGGER IF EXISTS trg_ledger_events_no_delete;');

    await customStatement('''
      CREATE TABLE ledger_events_v2 (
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
        CHECK (event_type IN (
          'income',
          'expense',
          'transfer',
          'reconciliation_adjustment',
          'correction_reversal',
          'debt_opening',
          'debt_borrowing',
          'debt_repayment',
          'obligation_payment'
        )),
        FOREIGN KEY (reverses_event_id) REFERENCES ledger_events (id)
      );
    ''');

    await customStatement('''
      INSERT INTO ledger_events_v2 (
        id, event_type, effective_local_date, timezone, posted_at_utc,
        command_id, category_id, income_source_id, correction_group_id,
        reverses_event_id, note
      )
      SELECT
        id, event_type, effective_local_date, timezone, posted_at_utc,
        command_id, category_id, income_source_id, correction_group_id,
        reverses_event_id, note
      FROM ledger_events;
    ''');

    final v2CountRow = await customSelect(
      'SELECT COUNT(*) AS cnt FROM ledger_events_v2;',
    ).getSingle();
    final v2Count = v2CountRow.read<int>('cnt');
    if (v1Count != v2Count) {
      throw StateError(
        'Migration 1->2 row count mismatch on ledger_events: v1=$v1Count, v2=$v2Count',
      );
    }

    await customStatement('DROP TABLE ledger_events;');
    await customStatement('ALTER TABLE ledger_events_v2 RENAME TO ledger_events;');

    // Recreate ledger_events indexes & append-only triggers.
    await _createSlice1Indexes();
    await _createSlice1AppendOnlyTriggers();

    // 2. Create additive Slice 2 tables, indexes, and append-only triggers.
    await m.createTable(liabilities);
    await m.createTable(debtEffects);
    await m.createTable(obligationTemplates);
    await m.createTable(obligationOccurrences);
    await m.createTable(paymentApplications);
    await m.createTable(reservationMovements);
    await m.createTable(financialRhythms);

    await _createSlice2Indexes();
    await _createSlice2AppendOnlyTriggers();
  }

  /// Non-destructive additive migration from `schemaVersion = 2` to `schemaVersion = 3`.
  ///
  /// Adds `savings_funds`, `savings_targets`, `funding_movements`, and
  /// `account_eligibility_audits` with indexes and append-only triggers without
  /// touching any existing v1/v2 table or row.
  Future<void> _migrateV2ToV3(Migrator m) async {
    await m.createTable(savingsFunds);
    await m.createTable(savingsTargets);
    await m.createTable(fundingMovements);
    await m.createTable(accountEligibilityAudits);

    await _createSlice3Indexes();
    await _createSlice3AppendOnlyTriggers();
  }

  Future<void> _seedInitialRevision() async {
    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await into(ledgerRevisions).insert(
      LedgerRevisionsCompanion.insert(
        id: const Value<int>(1),
        committedRevision: const Value<int>(0),
        updatedAtUtc: nowUtc,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> _createSlice1Indexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_ledger_events_effective_date '
      'ON ledger_events(effective_local_date);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_ledger_events_command_id '
      'ON ledger_events(command_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_ledger_events_correction_group '
      'ON ledger_events(correction_group_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_cash_effects_event_id '
      'ON cash_effects(event_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_cash_effects_account_id '
      'ON cash_effects(account_id);',
    );
  }

  Future<void> _createSlice2Indexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_debt_effects_liability_id '
      'ON debt_effects(liability_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_debt_effects_event_id '
      'ON debt_effects(event_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_obligation_occurrences_template_due '
      'ON obligation_occurrences(template_id, due_local_date);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_payment_applications_occurrence_id '
      'ON payment_applications(occurrence_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_payment_applications_event_id '
      'ON payment_applications(event_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_reservation_movements_occ_acc '
      'ON reservation_movements(occurrence_id, account_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_reservation_movements_event_id '
      'ON reservation_movements(event_id);',
    );
  }

  Future<void> _createSlice3Indexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_savings_targets_fund_id '
      'ON savings_targets(fund_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_funding_movements_fund_account '
      'ON funding_movements(fund_id, account_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_funding_movements_account_id '
      'ON funding_movements(account_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_funding_movements_group_id '
      'ON funding_movements(group_id);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_account_eligibility_audits_account_id '
      'ON account_eligibility_audits(account_id);',
    );
  }

  Future<void> _createSlice1AppendOnlyTriggers() async {
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_ledger_events_no_update
      BEFORE UPDATE ON ledger_events
      BEGIN
        SELECT RAISE(ABORT, 'ledger_events is append-only: UPDATE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_ledger_events_no_delete
      BEFORE DELETE ON ledger_events
      BEGIN
        SELECT RAISE(ABORT, 'ledger_events is append-only: DELETE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_cash_effects_no_update
      BEFORE UPDATE ON cash_effects
      BEGIN
        SELECT RAISE(ABORT, 'cash_effects is append-only: UPDATE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_cash_effects_no_delete
      BEFORE DELETE ON cash_effects
      BEGIN
        SELECT RAISE(ABORT, 'cash_effects is append-only: DELETE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_opening_checkpoints_no_update
      BEFORE UPDATE ON opening_checkpoints
      BEGIN
        SELECT RAISE(ABORT, 'opening_checkpoints is append-only: UPDATE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_opening_checkpoints_no_delete
      BEFORE DELETE ON opening_checkpoints
      BEGIN
        SELECT RAISE(ABORT, 'opening_checkpoints is append-only: DELETE is forbidden');
      END;
    ''');
  }

  Future<void> _createSlice2AppendOnlyTriggers() async {
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_debt_effects_no_update
      BEFORE UPDATE ON debt_effects
      BEGIN
        SELECT RAISE(ABORT, 'debt_effects is append-only: UPDATE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_debt_effects_no_delete
      BEFORE DELETE ON debt_effects
      BEGIN
        SELECT RAISE(ABORT, 'debt_effects is append-only: DELETE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_payment_applications_no_update
      BEFORE UPDATE ON payment_applications
      BEGIN
        SELECT RAISE(ABORT, 'payment_applications is append-only: UPDATE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_payment_applications_no_delete
      BEFORE DELETE ON payment_applications
      BEGIN
        SELECT RAISE(ABORT, 'payment_applications is append-only: DELETE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_reservation_movements_no_update
      BEFORE UPDATE ON reservation_movements
      BEGIN
        SELECT RAISE(ABORT, 'reservation_movements is append-only: UPDATE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_reservation_movements_no_delete
      BEFORE DELETE ON reservation_movements
      BEGIN
        SELECT RAISE(ABORT, 'reservation_movements is append-only: DELETE is forbidden');
      END;
    ''');
  }

  Future<void> _createSlice3AppendOnlyTriggers() async {
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_funding_movements_no_update
      BEFORE UPDATE ON funding_movements
      BEGIN
        SELECT RAISE(ABORT, 'funding_movements is append-only: UPDATE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_funding_movements_no_delete
      BEFORE DELETE ON funding_movements
      BEGIN
        SELECT RAISE(ABORT, 'funding_movements is append-only: DELETE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_account_eligibility_audits_no_update
      BEFORE UPDATE ON account_eligibility_audits
      BEGIN
        SELECT RAISE(ABORT, 'account_eligibility_audits is append-only: UPDATE is forbidden');
      END;
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_account_eligibility_audits_no_delete
      BEFORE DELETE ON account_eligibility_audits
      BEGIN
        SELECT RAISE(ABORT, 'account_eligibility_audits is append-only: DELETE is forbidden');
      END;
    ''');
  }

  /// Reads the current committed revision monotonically tracked in `ledger_revisions`.
  Future<int> readCommittedRevision() async {
    final row = await (select(ledgerRevisions)
          ..where((t) => t.id.equals(1)))
        .getSingle();
    return row.committedRevision;
  }

  /// Increments and returns the next committed revision. Must be called inside a transaction.
  Future<int> incrementCommittedRevision(String updatedAtUtc) async {
    final current = await readCommittedRevision();
    final next = current + 1;
    await (update(ledgerRevisions)..where((t) => t.id.equals(1))).write(
      LedgerRevisionsCompanion(
        committedRevision: Value<int>(next),
        updatedAtUtc: Value<String>(updatedAtUtc),
      ),
    );
    return next;
  }

  Future<CommandReceipt?> findCommandReceipt(String commandId) {
    return (select(commandReceipts)..where((t) => t.commandId.equals(commandId)))
        .getSingleOrNull();
  }

  Future<FinancialAccount?> findAccountById(String accountId) {
    return (select(financialAccounts)..where((t) => t.id.equals(accountId)))
        .getSingleOrNull();
  }

  Future<SpendingCategory?> findSpendingCategoryById(String categoryId) {
    return (select(spendingCategories)..where((t) => t.id.equals(categoryId)))
        .getSingleOrNull();
  }

  Future<IncomeSource?> findIncomeSourceById(String incomeSourceId) {
    return (select(incomeSources)..where((t) => t.id.equals(incomeSourceId)))
        .getSingleOrNull();
  }

  Future<LedgerEvent?> findLedgerEventById(String eventId) {
    return (select(ledgerEvents)..where((t) => t.id.equals(eventId)))
        .getSingleOrNull();
  }

  Future<List<CashEffect>> findCashEffectsForEvent(String eventId) {
    return (select(cashEffects)
          ..where((t) => t.eventId.equals(eventId))
          ..orderBy(<OrderingTerm Function(CashEffects)>[
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Future<LedgerEvent?> findReversalForEvent(String targetEventId) {
    return (select(ledgerEvents)
          ..where((t) => t.reversesEventId.equals(targetEventId)))
        .getSingleOrNull();
  }

  Future<Liability?> findLiabilityById(String liabilityId) {
    return (select(liabilities)..where((t) => t.id.equals(liabilityId)))
        .getSingleOrNull();
  }

  Future<List<DebtEffect>> findDebtEffectsForEvent(String eventId) {
    return (select(debtEffects)
          ..where((t) => t.eventId.equals(eventId))
          ..orderBy(<OrderingTerm Function(DebtEffects)>[
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Future<ObligationTemplate?> findObligationTemplateById(String templateId) {
    return (select(obligationTemplates)..where((t) => t.id.equals(templateId)))
        .getSingleOrNull();
  }

  Future<ObligationOccurrence?> findObligationOccurrenceById(
    String occurrenceId,
  ) {
    return (select(obligationOccurrences)
          ..where((t) => t.id.equals(occurrenceId)))
        .getSingleOrNull();
  }

  Future<ObligationOccurrence?> findObligationOccurrenceByKey(
    String templateId,
    String occurrenceKey,
  ) {
    return (select(obligationOccurrences)
          ..where(
            (t) =>
                t.templateId.equals(templateId) &
                t.occurrenceKey.equals(occurrenceKey),
          ))
        .getSingleOrNull();
  }

  Future<List<PaymentApplication>> findPaymentApplicationsForEvent(
    String eventId,
  ) {
    return (select(paymentApplications)
          ..where((t) => t.eventId.equals(eventId))
          ..orderBy(<OrderingTerm Function(PaymentApplications)>[
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Future<FinancialRhythm?> findFinancialRhythmById(String rhythmId) {
    return (select(financialRhythms)..where((t) => t.id.equals(rhythmId)))
        .getSingleOrNull();
  }

  Future<SavingsFund?> findSavingsFundById(String fundId) {
    return (select(savingsFunds)..where((t) => t.id.equals(fundId)))
        .getSingleOrNull();
  }

  /// Authoritatively derives active fund allocation for ([fundId], [accountId]).
  Future<Money> deriveFundAllocationOnAccount({
    required String fundId,
    required String accountId,
  }) async {
    if (schemaVersion < 3) return Money.zero;
    final rows = await (select(fundingMovements)
          ..where(
            (t) => t.fundId.equals(fundId) & t.accountId.equals(accountId),
          ))
        .get();
    var total = Money.zero;
    for (final row in rows) {
      total = total +
          Money.fromCentavos(row.signedAmountCentavos, currency: row.currency);
    }
    return total;
  }

  /// Authoritatively derives total active savings fund claims placed on [accountId].
  Future<Money> deriveTotalActiveFundClaimsOnAccount(String accountId) async {
    if (schemaVersion < 3) return Money.zero;
    final rows = await (select(fundingMovements)
          ..where((t) => t.accountId.equals(accountId)))
        .get();
    var total = Money.zero;
    for (final row in rows) {
      total = total +
          Money.fromCentavos(row.signedAmountCentavos, currency: row.currency);
    }
    return total;
  }

  /// Authoritatively derives total active claims (fund allocations + obligation reservations)
  /// placed on [accountId] (D1, I-09).
  Future<Money> deriveTotalActiveClaimsOnAccount(String accountId) async {
    final fundClaims = await deriveTotalActiveFundClaimsOnAccount(accountId);
    final obligationRes = schemaVersion >= 2
        ? await deriveTotalActiveReservationsOnAccount(accountId)
        : Money.zero;
    return fundClaims + obligationRes;
  }

  /// Authoritatively derives unassigned cash on [accountId]:
  /// `max(0, max(0, signedBalance) - activeFundClaims - activeObligationReservations)` (D2, I-09).
  Future<Money> deriveAccountUnassignedCash(String accountId) async {
    final signedBalance = await deriveAccountBalance(accountId);
    final positiveBalance = signedBalance.isPositive ? signedBalance : Money.zero;
    final activeClaims = await deriveTotalActiveClaimsOnAccount(accountId);
    final raw = positiveBalance - activeClaims;
    return raw.isPositive ? raw : Money.zero;
  }

  /// Authoritatively derives an account's current balance from opening checkpoint
  /// plus all persisted signed cash effects using checked int64 [Money] arithmetic (I-02).
  Future<Money> deriveAccountBalance(String accountId) async {
    final checkpoint = await (select(openingCheckpoints)
          ..where((t) => t.accountId.equals(accountId)))
        .getSingleOrNull();
    var total = checkpoint == null
        ? Money.zero
        : Money.fromCentavos(
            checkpoint.amountCentavos,
            currency: checkpoint.currency,
          );

    final effects = await (select(cashEffects)
          ..where((t) => t.accountId.equals(accountId)))
        .get();
    for (final effect in effects) {
      total = total +
          Money.fromCentavos(
            effect.signedAmountCentavos,
            currency: effect.currency,
          );
    }
    return total;
  }

  /// Authoritatively derives outstanding debt principal for [liabilityId] from `debt_effects` (I-06, I-07).
  Future<Money> deriveLiabilityOutstandingPrincipal(String liabilityId) async {
    final effects = await (select(debtEffects)
          ..where((t) => t.liabilityId.equals(liabilityId)))
        .get();
    var total = Money.zero;
    for (final effect in effects) {
      total = total +
          Money.fromCentavos(
            effect.signedPrincipalCentavos,
            currency: effect.currency,
          );
    }
    return total;
  }

  /// Authoritatively derives `(paid, unpaid)` for [occurrenceId] from `payment_applications` (I-08).
  Future<({Money paid, Money unpaid})> deriveOccurrenceSettlement(
    String occurrenceId,
  ) async {
    final occ = await findObligationOccurrenceById(occurrenceId);
    if (occ == null) {
      throw DomainException(
        DomainErrorCode.occurrenceNotFound,
        'ObligationOccurrence "$occurrenceId" does not exist.',
      );
    }
    final due = Money.fromCentavos(occ.dueAmountCentavos, currency: occ.currency);
    final apps = await (select(paymentApplications)
          ..where((t) => t.occurrenceId.equals(occurrenceId)))
        .get();
    var paid = Money.zero;
    for (final app in apps) {
      paid = paid +
          Money.fromCentavos(app.signedAmountCentavos, currency: app.currency);
    }
    return (paid: paid, unpaid: due - paid);
  }

  /// Authoritatively derives active reservation for ([occurrenceId], [accountId]).
  Future<Money> deriveActiveReservation({
    required String occurrenceId,
    required String accountId,
  }) async {
    final movements = await (select(reservationMovements)
          ..where(
            (t) =>
                t.occurrenceId.equals(occurrenceId) &
                t.accountId.equals(accountId),
          ))
        .get();
    var total = Money.zero;
    for (final m in movements) {
      total = total +
          Money.fromCentavos(m.signedAmountCentavos, currency: m.currency);
    }
    return total;
  }

  /// Authoritatively derives total active obligation reservations held on [accountId].
  Future<Money> deriveTotalActiveReservationsOnAccount(String accountId) async {
    final movements = await (select(reservationMovements)
          ..where((t) => t.accountId.equals(accountId)))
        .get();
    var total = Money.zero;
    for (final m in movements) {
      total = total +
          Money.fromCentavos(m.signedAmountCentavos, currency: m.currency);
    }
    return total;
  }

  /// Authoritatively derives total active obligation reservations for [occurrenceId] across all accounts.
  Future<Money> deriveTotalActiveReservationsForOccurrence(
    String occurrenceId,
  ) async {
    final movements = await (select(reservationMovements)
          ..where((t) => t.occurrenceId.equals(occurrenceId)))
        .get();
    var total = Money.zero;
    for (final m in movements) {
      total = total +
          Money.fromCentavos(m.signedAmountCentavos, currency: m.currency);
    }
    return total;
  }

  /// Reads a consistent [LedgerSnapshot] at one committed revision (I-12).
  ///
  /// Uses a transaction when read-write; when [readOnly] (`PRAGMA query_only = ON`),
  /// reads directly because Drift's default `BEGIN IMMEDIATE` requires write locks.
  Future<LedgerSnapshot> readSnapshot() {
    if (readOnly) {
      return _readSnapshotInternal();
    }
    return transaction<LedgerSnapshot>(_readSnapshotInternal);
  }

  Future<LedgerSnapshot> _readSnapshotInternal() async {
    final revision = await readCommittedRevision();
    final accountRows = await (select(financialAccounts)
          ..orderBy(<OrderingTerm Function(FinancialAccounts)>[
            (t) => OrderingTerm.asc(t.createdAtUtc),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
    final checkpointRows = await select(openingCheckpoints).get();
    final eventRows = await (select(ledgerEvents)
          ..orderBy(<OrderingTerm Function(LedgerEvents)>[
            (t) => OrderingTerm.asc(t.effectiveLocalDate),
            (t) => OrderingTerm.asc(t.postedAtUtc),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
    final effectRows = await (select(cashEffects)
          ..orderBy(<OrderingTerm Function(CashEffects)>[
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
    final categoryRows = await select(spendingCategories).get();
    final sourceRows = await select(incomeSources).get();

    // Only query Slice 2 tables if this connection's schema is v2+.
    final includeV2 = schemaVersion >= 2;
    final liabilityRows =
        includeV2 ? await select(liabilities).get() : const <Liability>[];
    final debtEffectRows =
        includeV2 ? await select(debtEffects).get() : const <DebtEffect>[];
    final templateRows = includeV2
        ? await select(obligationTemplates).get()
        : const <ObligationTemplate>[];
    final occurrenceRows = includeV2
        ? await (select(obligationOccurrences)
              ..orderBy(<OrderingTerm Function(ObligationOccurrences)>[
                (t) => OrderingTerm.asc(t.dueLocalDate),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get()
        : const <ObligationOccurrence>[];
    final appRows = includeV2
        ? await select(paymentApplications).get()
        : const <PaymentApplication>[];
    final resRows = includeV2
        ? await select(reservationMovements).get()
        : const <ReservationMovement>[];
    final rhythmRows = includeV2
        ? await select(financialRhythms).get()
        : const <FinancialRhythm>[];

    // Only query Slice 3 tables if this connection's schema is v3+.
    final includeV3 = schemaVersion >= 3;
    final fundRows =
        includeV3 ? await select(savingsFunds).get() : const <SavingsFund>[];
    final targetRows = includeV3
        ? await (select(savingsTargets)
              ..orderBy(<OrderingTerm Function(SavingsTargets)>[
                (t) => OrderingTerm.asc(t.effectiveAtUtc),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get()
        : const <SavingsTarget>[];
    final fundingMoveRows = includeV3
        ? await (select(fundingMovements)
              ..orderBy(<OrderingTerm Function(FundingMovements)>[
                (t) => OrderingTerm.asc(t.effectiveLocalDate),
                (t) => OrderingTerm.asc(t.postedAtUtc),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get()
        : const <FundingMovement>[];
    final eligibilityAuditRows = includeV3
        ? await (select(accountEligibilityAudits)
              ..orderBy(<OrderingTerm Function(AccountEligibilityAudits)>[
                (t) => OrderingTerm.asc(t.postedAtUtc),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get()
        : const <AccountEligibilityAudit>[];

    return LedgerSnapshot(
      committedRevision: revision,
      accounts: accountRows
          .map(
            (r) => FinancialAccountRecord(
              id: r.id,
              name: r.name,
              accountType: AccountType.fromDbValue(r.accountType),
              isEligible: r.isEligible,
              createdAtUtc: r.createdAtUtc,
              archivedAtUtc: r.archivedAtUtc,
            ),
          )
          .toList(growable: false),
      openingCheckpoints: checkpointRows
          .map(
            (r) => OpeningCheckpointRecord(
              id: r.id,
              accountId: r.accountId,
              amount: Money.fromCentavos(r.amountCentavos, currency: r.currency),
              effectiveLocalDate: LocalDate.parse(r.effectiveLocalDate),
              timezone: r.timezone,
              commandId: r.commandId,
              createdAtUtc: r.createdAtUtc,
            ),
          )
          .toList(growable: false),
      events: eventRows
          .map(
            (r) => LedgerEventRecord(
              id: r.id,
              eventType: LedgerEventType.fromDbValue(r.eventType),
              effectiveLocalDate: LocalDate.parse(r.effectiveLocalDate),
              timezone: r.timezone,
              postedAtUtc: r.postedAtUtc,
              commandId: r.commandId,
              categoryId: r.categoryId,
              incomeSourceId: r.incomeSourceId,
              correctionGroupId: r.correctionGroupId,
              reversesEventId: r.reversesEventId,
              note: r.note,
            ),
          )
          .toList(growable: false),
      cashEffects: effectRows
          .map(
            (r) => CashEffectRecord(
              id: r.id,
              eventId: r.eventId,
              accountId: r.accountId,
              signedAmount: Money.fromCentavos(
                r.signedAmountCentavos,
                currency: r.currency,
              ),
            ),
          )
          .toList(growable: false),
      spendingCategories: categoryRows
          .map(
            (r) => SpendingCategoryRecord(
              id: r.id,
              name: r.name,
              isEssential: r.isEssential,
              createdAtUtc: r.createdAtUtc,
              archivedAtUtc: r.archivedAtUtc,
            ),
          )
          .toList(growable: false),
      incomeSources: sourceRows
          .map(
            (r) => IncomeSourceRecord(
              id: r.id,
              name: r.name,
              expectedFrequency: r.expectedFrequency,
              expectedAmount: r.expectedAmountCentavos == null
                  ? null
                  : Money.fromCentavos(
                      r.expectedAmountCentavos!,
                      currency: r.expectedCurrency,
                    ),
              createdAtUtc: r.createdAtUtc,
              archivedAtUtc: r.archivedAtUtc,
            ),
          )
          .toList(growable: false),
      liabilities: liabilityRows
          .map(
            (r) => LiabilityRecord(
              id: r.id,
              name: r.name,
              lenderName: r.lenderName,
              createdAtUtc: r.createdAtUtc,
              archivedAtUtc: r.archivedAtUtc,
            ),
          )
          .toList(growable: false),
      debtEffects: debtEffectRows
          .map(
            (r) => DebtEffectRecord(
              id: r.id,
              eventId: r.eventId,
              liabilityId: r.liabilityId,
              signedPrincipal: Money.fromCentavos(
                r.signedPrincipalCentavos,
                currency: r.currency,
              ),
              interest: Money.fromCentavos(
                r.interestCentavos,
                currency: r.currency,
              ),
              fees: Money.fromCentavos(
                r.feesCentavos,
                currency: r.currency,
              ),
            ),
          )
          .toList(growable: false),
      obligationTemplates: templateRows
          .map(
            (r) => ObligationTemplateRecord(
              id: r.id,
              name: r.name,
              kind: ObligationKind.fromDbValue(r.kind),
              amount: Money.fromCentavos(r.amountCentavos, currency: r.currency),
              schedule: RecurrenceSchedule(
                frequency: RecurrenceFrequency.fromDbValue(r.frequency),
                anchorDate: LocalDate.parse(r.anchorLocalDate),
                nominalDay1: r.nominalDay1,
                nominalDay2: r.nominalDay2,
              ),
              scheduleRevision: r.scheduleRevision,
              timezone: r.timezone,
              liabilityId: r.liabilityId,
              categoryId: r.categoryId,
              createdAtUtc: r.createdAtUtc,
              archivedAtUtc: r.archivedAtUtc,
            ),
          )
          .toList(growable: false),
      obligationOccurrences: occurrenceRows
          .map(
            (r) => ObligationOccurrenceRecord(
              id: r.id,
              templateId: r.templateId,
              occurrenceKey: r.occurrenceKey,
              scheduleRevision: r.scheduleRevision,
              dueLocalDate: LocalDate.parse(r.dueLocalDate),
              dueAmount: Money.fromCentavos(
                r.dueAmountCentavos,
                currency: r.currency,
              ),
              createdAtUtc: r.createdAtUtc,
            ),
          )
          .toList(growable: false),
      paymentApplications: appRows
          .map(
            (r) => PaymentApplicationRecord(
              id: r.id,
              eventId: r.eventId,
              occurrenceId: r.occurrenceId,
              signedAmount: Money.fromCentavos(
                r.signedAmountCentavos,
                currency: r.currency,
              ),
            ),
          )
          .toList(growable: false),
      reservationMovements: resRows
          .map(
            (r) => ReservationMovementRecord(
              id: r.id,
              occurrenceId: r.occurrenceId,
              accountId: r.accountId,
              signedAmount: Money.fromCentavos(
                r.signedAmountCentavos,
                currency: r.currency,
              ),
              eventId: r.eventId,
              commandId: r.commandId,
              effectiveLocalDate: LocalDate.parse(r.effectiveLocalDate),
              timezone: r.timezone,
              postedAtUtc: r.postedAtUtc,
              note: r.note,
            ),
          )
          .toList(growable: false),
      financialRhythms: rhythmRows
          .map(
            (r) => FinancialRhythmRecord(
              id: r.id,
              name: r.name,
              scheduleRevision: r.scheduleRevision,
              schedule: RecurrenceSchedule(
                frequency: RecurrenceFrequency.fromDbValue(r.frequency),
                anchorDate: LocalDate.parse(r.anchorLocalDate),
                nominalDay1: r.nominalDay1,
                nominalDay2: r.nominalDay2,
              ),
              timezone: r.timezone,
              isActive: r.isActive,
              createdAtUtc: r.createdAtUtc,
            ),
          )
          .toList(growable: false),
      savingsFunds: fundRows
          .map(
            (r) => SavingsFundRecord(
              id: r.id,
              name: r.name,
              createdAtUtc: r.createdAtUtc,
              archivedAtUtc: r.archivedAtUtc,
            ),
          )
          .toList(growable: false),
      savingsTargets: targetRows
          .map(
            (r) => SavingsTargetRecord(
              id: r.id,
              fundId: r.fundId,
              targetAmount: Money.fromCentavos(
                r.targetAmountCentavos,
                currency: r.currency,
              ),
              targetLocalDate: r.targetLocalDate == null
                  ? null
                  : LocalDate.parse(r.targetLocalDate!),
              effectiveAtUtc: r.effectiveAtUtc,
              commandId: r.commandId,
            ),
          )
          .toList(growable: false),
      fundingMovements: fundingMoveRows
          .map(
            (r) => FundingMovementRecord(
              id: r.id,
              movementType: FundingMovementType.fromDbValue(r.movementType),
              fundId: r.fundId,
              accountId: r.accountId,
              signedAmount: Money.fromCentavos(
                r.signedAmountCentavos,
                currency: r.currency,
              ),
              groupId: r.groupId,
              effectiveLocalDate: LocalDate.parse(r.effectiveLocalDate),
              timezone: r.timezone,
              postedAtUtc: r.postedAtUtc,
              commandId: r.commandId,
              note: r.note,
            ),
          )
          .toList(growable: false),
      accountEligibilityAudits: eligibilityAuditRows
          .map(
            (r) => AccountEligibilityAuditRecord(
              id: r.id,
              accountId: r.accountId,
              previousIsEligible: r.previousIsEligible,
              newIsEligible: r.newIsEligible,
              reason: r.reason,
              effectiveLocalDate: LocalDate.parse(r.effectiveLocalDate),
              timezone: r.timezone,
              postedAtUtc: r.postedAtUtc,
              commandId: r.commandId,
            ),
          )
          .toList(growable: false),
    );
  }
}
