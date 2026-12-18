import 'package:drift/drift.dart';

/// Singleton revision counter for consistent projection reads (I-12).
class LedgerRevisions extends Table {
  IntColumn get id => integer()();
  IntColumn get committedRevision => integer().withDefault(const Constant(0))();
  TextColumn get updatedAtUtc => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        'CHECK (id = 1)',
      ];
}

/// Durable command idempotency receipts (I-01, Q-07).
class CommandReceipts extends Table {
  TextColumn get commandId => text()();
  TextColumn get commandType => text()();
  TextColumn get payloadFingerprint => text()();
  TextColumn get resultJson => text()();
  IntColumn get committedRevision => integer()();
  TextColumn get createdAtUtc => text()();

  @override
  Set<Column> get primaryKey => {commandId};
}

/// Financial accounts metadata. Strictly contains NO mutable balance column (I-02).
class FinancialAccounts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get accountType => text()();
  BoolColumn get isEligible => boolean().withDefault(const Constant(true))();
  TextColumn get archivedAtUtc => text().nullable()();
  TextColumn get createdAtUtc => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (account_type IN ('cash', 'bank', 'e_wallet'))",
      ];
}

/// Immutable opening balance checkpoints, one per account (D3, OD-01, I-02).
class OpeningCheckpoints extends Table {
  TextColumn get id => text()();
  TextColumn get accountId =>
      text().unique().references(FinancialAccounts, #id)();
  IntColumn get amountCentavos => integer()();
  TextColumn get currency => text().withDefault(const Constant('PHP'))();
  TextColumn get effectiveLocalDate => text()();
  TextColumn get timezone => text()();
  TextColumn get commandId => text().references(CommandReceipts, #commandId)();
  TextColumn get createdAtUtc => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (currency = 'PHP')",
      ];
}

/// Spending category labels (no cash postings).
class SpendingCategories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isEssential => boolean().withDefault(const Constant(false))();
  TextColumn get archivedAtUtc => text().nullable()();
  TextColumn get createdAtUtc => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Income source labels and optional expected cadence metadata (no cash postings; I-04).
class IncomeSources extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get expectedFrequency => text().nullable()();
  IntColumn get expectedAmountCentavos => integer().nullable()();
  TextColumn get expectedCurrency =>
      text().withDefault(const Constant('PHP'))();
  TextColumn get archivedAtUtc => text().nullable()();
  TextColumn get createdAtUtc => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (expected_currency = 'PHP')",
      ];
}

/// Append-only financial ledger events (I-11, I-14, AN-03).
class LedgerEvents extends Table {
  TextColumn get id => text()();
  TextColumn get eventType => text()();
  TextColumn get effectiveLocalDate => text()();
  TextColumn get timezone => text()();
  TextColumn get postedAtUtc => text()();
  TextColumn get commandId => text().references(CommandReceipts, #commandId)();
  TextColumn get categoryId =>
      text().nullable().references(SpendingCategories, #id)();
  TextColumn get incomeSourceId =>
      text().nullable().references(IncomeSources, #id)();
  TextColumn get correctionGroupId => text().nullable()();
  TextColumn get reversesEventId => text().nullable().unique()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (event_type IN ('income', 'expense', 'transfer', 'reconciliation_adjustment', 'correction_reversal'))",
        'FOREIGN KEY (reverses_event_id) REFERENCES ledger_events(id)',
      ];
}

/// Append-only signed PHP centavo cash effects (I-02, I-03, I-13).
class CashEffects extends Table {
  TextColumn get id => text()();
  TextColumn get eventId => text().references(LedgerEvents, #id)();
  TextColumn get accountId => text().references(FinancialAccounts, #id)();
  IntColumn get signedAmountCentavos => integer()();
  TextColumn get currency => text().withDefault(const Constant('PHP'))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (currency = 'PHP')",
      ];
}
