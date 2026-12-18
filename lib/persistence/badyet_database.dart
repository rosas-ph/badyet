import 'package:drift/drift.dart';

import '../domain/domain.dart';
import 'tables.dart';

part 'badyet_database.g.dart';

/// Bádyet Drift/SQLite persistence layer at `schemaVersion = 1`.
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
  ],
)
class BadyetDatabase extends _$BadyetDatabase {
  BadyetDatabase(super.e, {this.readOnly = false});

  /// When true, the connection enforces SQLite `PRAGMA query_only = ON`
  /// for safe inspection in read-only recovery mode (AN-05).
  final bool readOnly;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _seedInitialRevision();
          await _createIndexes();
          await _createAppendOnlyTriggers();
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

  Future<void> _createIndexes() async {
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

  Future<void> _createAppendOnlyTriggers() async {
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
      );
  }
}
