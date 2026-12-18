import 'debt_and_obligations.dart';
import 'domain_failure.dart';
import 'goals_and_protection.dart';
import 'local_date.dart';
import 'money.dart';

/// Account categories supported in Bádyet v1 (D5).
enum AccountType {
  cash('cash'),
  bank('bank'),
  eWallet('e_wallet');

  const AccountType(this.dbValue);

  final String dbValue;

  static AccountType fromDbValue(String value) {
    for (final item in AccountType.values) {
      if (item.dbValue == value) return item;
    }
    throw DomainException(
      DomainErrorCode.invalidInput,
      'Unknown AccountType "$value".',
    );
  }
}

/// Immutable ledger event classifications for Slices 1–2.
enum LedgerEventType {
  income('income'),
  expense('expense'),
  transfer('transfer'),
  reconciliationAdjustment('reconciliation_adjustment'),
  correctionReversal('correction_reversal'),
  debtOpening('debt_opening'),
  debtBorrowing('debt_borrowing'),
  debtRepayment('debt_repayment'),
  obligationPayment('obligation_payment');

  const LedgerEventType(this.dbValue);

  final String dbValue;

  static LedgerEventType fromDbValue(String value) {
    for (final item in LedgerEventType.values) {
      if (item.dbValue == value) return item;
    }
    throw DomainException(
      DomainErrorCode.invalidInput,
      'Unknown LedgerEventType "$value".',
    );
  }
}

/// Immutable financial account metadata (NO authoritative balance field; I-02).
class FinancialAccountRecord {
  const FinancialAccountRecord({
    required this.id,
    required this.name,
    required this.accountType,
    required this.isEligible,
    required this.createdAtUtc,
    this.archivedAtUtc,
  });

  final String id;
  final String name;
  final AccountType accountType;
  final bool isEligible;
  final String createdAtUtc;
  final String? archivedAtUtc;

  bool get isArchived => archivedAtUtc != null;
}

/// Immutable opening balance checkpoint for an account (D3, OD-01, I-02).
class OpeningCheckpointRecord {
  const OpeningCheckpointRecord({
    required this.id,
    required this.accountId,
    required this.amount,
    required this.effectiveLocalDate,
    required this.timezone,
    required this.commandId,
    required this.createdAtUtc,
  });

  final String id;
  final String accountId;
  final Money amount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String commandId;
  final String createdAtUtc;
}

/// Spending category label metadata (no cash postings).
class SpendingCategoryRecord {
  const SpendingCategoryRecord({
    required this.id,
    required this.name,
    required this.isEssential,
    required this.createdAtUtc,
    this.archivedAtUtc,
  });

  final String id;
  final String name;
  final bool isEssential;
  final String createdAtUtc;
  final String? archivedAtUtc;
}

/// Income source label and optional expected cadence metadata (no cash postings; I-04).
class IncomeSourceRecord {
  const IncomeSourceRecord({
    required this.id,
    required this.name,
    required this.createdAtUtc,
    this.expectedFrequency,
    this.expectedAmount,
    this.archivedAtUtc,
  });

  final String id;
  final String name;
  final String? expectedFrequency;
  final Money? expectedAmount;
  final String createdAtUtc;
  final String? archivedAtUtc;
}

/// Append-only ledger event record (I-11, I-14).
class LedgerEventRecord {
  const LedgerEventRecord({
    required this.id,
    required this.eventType,
    required this.effectiveLocalDate,
    required this.timezone,
    required this.postedAtUtc,
    required this.commandId,
    this.categoryId,
    this.incomeSourceId,
    this.correctionGroupId,
    this.reversesEventId,
    this.note,
  });

  final String id;
  final LedgerEventType eventType;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String postedAtUtc;
  final String commandId;
  final String? categoryId;
  final String? incomeSourceId;
  final String? correctionGroupId;
  final String? reversesEventId;
  final String? note;
}

/// Append-only signed cash effect attached to a [LedgerEventRecord] (I-02, I-03).
class CashEffectRecord {
  const CashEffectRecord({
    required this.id,
    required this.eventId,
    required this.accountId,
    required this.signedAmount,
  });

  final String id;
  final String eventId;
  final String accountId;
  final Money signedAmount;
}

/// Consistent read snapshot of all ledger records at one committed revision (I-12).
class LedgerSnapshot {
  const LedgerSnapshot({
    required this.committedRevision,
    required this.accounts,
    required this.openingCheckpoints,
    required this.events,
    required this.cashEffects,
    required this.spendingCategories,
    required this.incomeSources,
    this.liabilities = const <LiabilityRecord>[],
    this.debtEffects = const <DebtEffectRecord>[],
    this.obligationTemplates = const <ObligationTemplateRecord>[],
    this.obligationOccurrences = const <ObligationOccurrenceRecord>[],
    this.paymentApplications = const <PaymentApplicationRecord>[],
    this.reservationMovements = const <ReservationMovementRecord>[],
    this.financialRhythms = const <FinancialRhythmRecord>[],
    this.savingsFunds = const <SavingsFundRecord>[],
    this.savingsTargets = const <SavingsTargetRecord>[],
    this.fundingMovements = const <FundingMovementRecord>[],
    this.accountEligibilityAudits = const <AccountEligibilityAuditRecord>[],
  });

  final int committedRevision;
  final List<FinancialAccountRecord> accounts;
  final List<OpeningCheckpointRecord> openingCheckpoints;
  final List<LedgerEventRecord> events;
  final List<CashEffectRecord> cashEffects;
  final List<SpendingCategoryRecord> spendingCategories;
  final List<IncomeSourceRecord> incomeSources;
  final List<LiabilityRecord> liabilities;
  final List<DebtEffectRecord> debtEffects;
  final List<ObligationTemplateRecord> obligationTemplates;
  final List<ObligationOccurrenceRecord> obligationOccurrences;
  final List<PaymentApplicationRecord> paymentApplications;
  final List<ReservationMovementRecord> reservationMovements;
  final List<FinancialRhythmRecord> financialRhythms;
  final List<SavingsFundRecord> savingsFunds;
  final List<SavingsTargetRecord> savingsTargets;
  final List<FundingMovementRecord> fundingMovements;
  final List<AccountEligibilityAuditRecord> accountEligibilityAudits;
}
