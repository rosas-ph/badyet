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
        "CHECK (event_type IN ('income', 'expense', 'transfer', 'reconciliation_adjustment', 'correction_reversal', 'debt_opening', 'debt_borrowing', 'debt_repayment', 'obligation_payment'))",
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

// =============================================================================
// Slice 2 Tables (schemaVersion = 2): Debt, Obligations, Reservations & Rhythm
// =============================================================================

/// Liability metadata. Strictly contains NO mutable outstandingPrincipal column (I-06, I-07).
class Liabilities extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get lenderName => text().nullable()();
  TextColumn get archivedAtUtc => text().nullable()();
  TextColumn get createdAtUtc => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Append-only debt principal and financing charge effects (I-06, I-07).
class DebtEffects extends Table {
  TextColumn get id => text()();
  TextColumn get eventId => text().references(LedgerEvents, #id)();
  TextColumn get liabilityId => text().references(Liabilities, #id)();
  IntColumn get signedPrincipalCentavos => integer()();
  IntColumn get interestCentavos => integer().withDefault(const Constant(0))();
  IntColumn get feesCentavos => integer().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('PHP'))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (currency = 'PHP')",
      ];
}

/// Versioned obligation templates (OD-03, Q-01).
class ObligationTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get kind => text().withDefault(const Constant('bill'))();
  IntColumn get amountCentavos => integer()();
  TextColumn get currency => text().withDefault(const Constant('PHP'))();
  TextColumn get frequency => text()();
  TextColumn get anchorLocalDate => text()();
  IntColumn get nominalDay1 => integer().nullable()();
  IntColumn get nominalDay2 => integer().nullable()();
  IntColumn get scheduleRevision => integer().withDefault(const Constant(1))();
  TextColumn get timezone => text()();
  TextColumn get liabilityId =>
      text().nullable().references(Liabilities, #id)();
  TextColumn get categoryId =>
      text().nullable().references(SpendingCategories, #id)();
  TextColumn get archivedAtUtc => text().nullable()();
  TextColumn get createdAtUtc => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (currency = 'PHP')",
        'CHECK (amount_centavos > 0)',
        "CHECK (kind IN ('bill', 'rent', 'subscription', 'padala', 'debt_installment', 'other'))",
        "CHECK (frequency IN ('one_time', 'weekly', 'fortnightly', 'monthly', 'twice_monthly'))",
      ];
}

/// Materialized obligation occurrences with stable IDs and schedule revisions (I-08, Q-01).
/// Strictly contains NO mutable `paid_amount` or `status` column.
class ObligationOccurrences extends Table {
  TextColumn get id => text()();
  TextColumn get templateId =>
      text().references(ObligationTemplates, #id)();
  TextColumn get occurrenceKey => text()();
  IntColumn get scheduleRevision => integer()();
  TextColumn get dueLocalDate => text()();
  IntColumn get dueAmountCentavos => integer()();
  TextColumn get currency => text().withDefault(const Constant('PHP'))();
  TextColumn get createdAtUtc => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        'UNIQUE (template_id, occurrence_key)',
        "CHECK (currency = 'PHP')",
        'CHECK (due_amount_centavos > 0)',
      ];
}

/// Append-only signed payment applications linking payment/reversal events to occurrences (I-08).
class PaymentApplications extends Table {
  TextColumn get id => text()();
  TextColumn get eventId => text().references(LedgerEvents, #id)();
  TextColumn get occurrenceId =>
      text().references(ObligationOccurrences, #id)();
  IntColumn get signedAmountCentavos => integer()();
  TextColumn get currency => text().withDefault(const Constant('PHP'))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (currency = 'PHP')",
      ];
}

/// Append-only obligation reservation movements (reserve `+`, release `-`) (AT-06, OD-04, Q-02).
class ReservationMovements extends Table {
  TextColumn get id => text()();
  TextColumn get occurrenceId =>
      text().references(ObligationOccurrences, #id)();
  TextColumn get accountId => text().references(FinancialAccounts, #id)();
  IntColumn get signedAmountCentavos => integer()();
  TextColumn get currency => text().withDefault(const Constant('PHP'))();
  TextColumn get eventId => text().nullable().references(LedgerEvents, #id)();
  TextColumn get commandId => text().references(CommandReceipts, #commandId)();
  TextColumn get effectiveLocalDate => text()();
  TextColumn get timezone => text()();
  TextColumn get postedAtUtc => text()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (currency = 'PHP')",
      ];
}

/// Versioned financial rhythm (payday schedule) configuration (OD-03, Q-01).
class FinancialRhythms extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get scheduleRevision => integer().withDefault(const Constant(1))();
  TextColumn get frequency => text()();
  TextColumn get anchorLocalDate => text()();
  IntColumn get nominalDay1 => integer().nullable()();
  IntColumn get nominalDay2 => integer().nullable()();
  TextColumn get timezone => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get createdAtUtc => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (frequency IN ('weekly', 'fortnightly', 'monthly', 'twice_monthly'))",
      ];
}

// =============================================================================
// Slice 3 Tables (schemaVersion = 3): Goals, Funding Claims & Eligibility Audit
// =============================================================================

/// Savings fund purpose metadata. Strictly contains NO mutable saved-amount column (I-10).
class SavingsFunds extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get archivedAtUtc => text().nullable()();
  TextColumn get createdAtUtc => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Append-only savings target revisions for a [SavingsFunds] entry (zero cash effect).
class SavingsTargets extends Table {
  TextColumn get id => text()();
  TextColumn get fundId => text().references(SavingsFunds, #id)();
  IntColumn get targetAmountCentavos => integer()();
  TextColumn get currency => text().withDefault(const Constant('PHP'))();
  TextColumn get targetLocalDate => text().nullable()();
  TextColumn get effectiveAtUtc => text()();
  TextColumn get commandId => text().references(CommandReceipts, #commandId)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (currency = 'PHP')",
        'CHECK (target_amount_centavos > 0)',
      ];
}

/// Append-only exclusive funding claim movements placed on one account (D1, I-10, OD-05).
class FundingMovements extends Table {
  TextColumn get id => text()();
  TextColumn get movementType => text()();
  TextColumn get fundId => text().references(SavingsFunds, #id)();
  TextColumn get accountId => text().references(FinancialAccounts, #id)();
  IntColumn get signedAmountCentavos => integer()();
  TextColumn get currency => text().withDefault(const Constant('PHP'))();
  TextColumn get groupId => text().nullable()();
  TextColumn get effectiveLocalDate => text()();
  TextColumn get timezone => text()();
  TextColumn get postedAtUtc => text()();
  TextColumn get commandId => text().references(CommandReceipts, #commandId)();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => const <String>[
        "CHECK (currency = 'PHP')",
        "CHECK (movement_type IN ('allocate', 'release', 'move_in', 'move_out', 'reassign_in', 'reassign_out'))",
      ];
}

/// Append-only audit trail for account eligibility policy changes (OD-06, AT-10).
class AccountEligibilityAudits extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text().references(FinancialAccounts, #id)();
  BoolColumn get previousIsEligible => boolean()();
  BoolColumn get newIsEligible => boolean()();
  TextColumn get reason => text().nullable()();
  TextColumn get effectiveLocalDate => text()();
  TextColumn get timezone => text()();
  TextColumn get postedAtUtc => text()();
  TextColumn get commandId => text().references(CommandReceipts, #commandId)();

  @override
  Set<Column> get primaryKey => {id};
}
