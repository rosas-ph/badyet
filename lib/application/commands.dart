import '../domain/domain.dart';

/// Base contract for every Slice 1 application command.
sealed class LedgerCommand {
  const LedgerCommand({required this.commandId});

  final String commandId;
  String get commandType;
  Map<String, Object?> toCanonicalPayload();
}

/// Opens a new financial account and records its opening checkpoint without posting income (D3, OD-01).
class OpenAccountCommand extends LedgerCommand {
  const OpenAccountCommand({
    required super.commandId,
    required this.name,
    required this.accountType,
    required this.openingBalance,
    required this.effectiveLocalDate,
    required this.timezone,
    this.accountId,
    this.isEligible = true,
  });

  final String? accountId;
  final String name;
  final AccountType accountType;
  final Money openingBalance;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final bool isEligible;

  @override
  String get commandType => 'OpenAccount';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'accountId': accountId,
        'name': name.trim(),
        'accountType': accountType.dbValue,
        'openingBalanceCentavos': openingBalance.centavos,
        'currency': openingBalance.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'isEligible': isEligible,
      };
}

/// Atomically opens a new financial account at a ₱0 opening checkpoint AND records
/// its initial received income event + cash effect in ONE SQLite transaction and
/// ONE committed revision (OD-01, I-04, AT-12).
class OpenAccountWithInitialIncomeCommand extends LedgerCommand {
  const OpenAccountWithInitialIncomeCommand({
    required super.commandId,
    required this.name,
    required this.accountType,
    required this.initialIncomeAmount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.accountId,
    this.eventId,
    this.isEligible = true,
    this.incomeSourceId,
    this.note,
  });

  final String? accountId;
  final String? eventId;
  final String name;
  final AccountType accountType;
  final Money initialIncomeAmount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final bool isEligible;
  final String? incomeSourceId;
  final String? note;

  @override
  String get commandType => 'OpenAccountWithInitialIncome';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'accountId': accountId,
        'eventId': eventId,
        'name': name.trim(),
        'accountType': accountType.dbValue,
        'initialIncomeCentavos': initialIncomeAmount.centavos,
        'currency': initialIncomeAmount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'isEligible': isEligible,
        'incomeSourceId': incomeSourceId,
        'note': note,
      };
}

/// Creates a spending category label with zero cash effect.
class CreateSpendingCategoryCommand extends LedgerCommand {
  const CreateSpendingCategoryCommand({
    required super.commandId,
    required this.name,
    this.categoryId,
    this.isEssential = false,
  });

  final String? categoryId;
  final String name;
  final bool isEssential;

  @override
  String get commandType => 'CreateSpendingCategory';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'categoryId': categoryId,
        'name': name.trim(),
        'isEssential': isEssential,
      };
}

/// Creates an income source label and optional expected schedule metadata with zero cash/income effect (I-04).
class CreateIncomeSourceCommand extends LedgerCommand {
  const CreateIncomeSourceCommand({
    required super.commandId,
    required this.name,
    this.sourceId,
    this.expectedFrequency,
    this.expectedAmount,
  });

  final String? sourceId;
  final String name;
  final String? expectedFrequency;
  final Money? expectedAmount;

  @override
  String get commandType => 'CreateIncomeSource';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'sourceId': sourceId,
        'name': name.trim(),
        'expectedFrequency': expectedFrequency?.trim(),
        'expectedAmountCentavos': expectedAmount?.centavos,
        'expectedCurrency': expectedAmount?.currency,
      };
}

/// Records an actual income receipt and positive cash effect once (I-04).
class RecordIncomeCommand extends LedgerCommand {
  const RecordIncomeCommand({
    required super.commandId,
    required this.accountId,
    required this.amount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.eventId,
    this.incomeSourceId,
    this.note,
  });

  final String? eventId;
  final String accountId;
  final Money amount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? incomeSourceId;
  final String? note;

  @override
  String get commandType => 'RecordIncome';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'eventId': eventId,
        'accountId': accountId,
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'incomeSourceId': incomeSourceId,
        'note': note,
      };
}

/// Records an ordinary classified expense, debiting cash once without overdraft (I-05, OD-02).
class RecordExpenseCommand extends LedgerCommand {
  const RecordExpenseCommand({
    required super.commandId,
    required this.accountId,
    required this.amount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.eventId,
    this.categoryId,
    this.note,
  });

  final String? eventId;
  final String accountId;
  final Money amount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? categoryId;
  final String? note;

  @override
  String get commandType => 'RecordExpense';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'eventId': eventId,
        'accountId': accountId,
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'categoryId': categoryId,
        'note': note,
      };
}

/// Atomically transfers PHP cash between two distinct accounts with zero net sum (I-03, OD-02).
class TransferCashCommand extends LedgerCommand {
  const TransferCashCommand({
    required super.commandId,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.eventId,
    this.note,
  });

  final String? eventId;
  final String fromAccountId;
  final String toAccountId;
  final Money amount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'TransferCash';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'eventId': eventId,
        'fromAccountId': fromAccountId,
        'toAccountId': toAccountId,
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Replacement payload for [CorrectEventCommand] when replacing a reversed event (I-11).
class EventReplacement {
  const EventReplacement({
    required this.amount,
    this.effectiveLocalDate,
    this.timezone,
    this.accountId,
    this.fromAccountId,
    this.toAccountId,
    this.categoryId,
    this.incomeSourceId,
    this.note,
  });

  final Money amount;
  final LocalDate? effectiveLocalDate;
  final String? timezone;
  final String? accountId;
  final String? fromAccountId;
  final String? toAccountId;
  final String? categoryId;
  final String? incomeSourceId;
  final String? note;

  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'effectiveLocalDate': effectiveLocalDate?.toIsoString(),
        'timezone': timezone?.trim(),
        'accountId': accountId,
        'fromAccountId': fromAccountId,
        'toAccountId': toAccountId,
        'categoryId': categoryId,
        'incomeSourceId': incomeSourceId,
        'note': note,
      };
}

/// Atomically appends an inverse reversal event and optional replacement event (I-11, AN-03).
class CorrectEventCommand extends LedgerCommand {
  const CorrectEventCommand({
    required super.commandId,
    required this.targetEventId,
    this.replacement,
    this.reversalEventId,
    this.replacementEventId,
    this.correctionGroupId,
    this.note,
  });

  final String targetEventId;
  final EventReplacement? replacement;
  final String? reversalEventId;
  final String? replacementEventId;
  final String? correctionGroupId;
  final String? note;

  @override
  String get commandType => 'CorrectEvent';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'targetEventId': targetEventId,
        'replacement': replacement?.toCanonicalPayload(),
        'reversalEventId': reversalEventId,
        'replacementEventId': replacementEventId,
        'correctionGroupId': correctionGroupId,
        'note': note,
      };
}

/// Posts an explicit adjustment equal to `observedBalance - derivedBalance` (D3, OD-02).
class ReconcileBalanceCommand extends LedgerCommand {
  const ReconcileBalanceCommand({
    required super.commandId,
    required this.accountId,
    required this.observedBalance,
    required this.effectiveLocalDate,
    required this.timezone,
    this.eventId,
    this.note,
  });

  final String? eventId;
  final String accountId;
  final Money observedBalance;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'ReconcileBalance';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'eventId': eventId,
        'accountId': accountId,
        'observedBalanceCentavos': observedBalance.centavos,
        'currency': observedBalance.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

// =============================================================================
// Slice 2 Commands: Debt, Obligations, Reservations & Financial Rhythm
// =============================================================================

/// Recognizes existing liability principal without creating cash or income (I-06).
class RecognizeOpeningDebtCommand extends LedgerCommand {
  const RecognizeOpeningDebtCommand({
    required super.commandId,
    required this.name,
    required this.openingPrincipal,
    required this.effectiveLocalDate,
    required this.timezone,
    this.liabilityId,
    this.eventId,
    this.lenderName,
    this.note,
  });

  final String? liabilityId;
  final String? eventId;
  final String name;
  final String? lenderName;
  final Money openingPrincipal;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'RecognizeOpeningDebt';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'liabilityId': liabilityId,
        'eventId': eventId,
        'name': name.trim(),
        'lenderName': lenderName?.trim(),
        'openingPrincipalCentavos': openingPrincipal.centavos,
        'currency': openingPrincipal.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Borrows money: increases debt principal; posts cash effect ONLY if disbursed; never income (I-06).
class BorrowMoneyCommand extends LedgerCommand {
  const BorrowMoneyCommand({
    required super.commandId,
    required this.principal,
    required this.effectiveLocalDate,
    required this.timezone,
    this.liabilityId,
    this.name,
    this.lenderName,
    this.disburseToAccountId,
    this.eventId,
    this.note,
  });

  final String? liabilityId;
  final String? eventId;
  final String? name;
  final String? lenderName;
  final Money principal;
  final String? disburseToAccountId;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'BorrowMoney';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'liabilityId': liabilityId,
        'eventId': eventId,
        'name': name?.trim(),
        'lenderName': lenderName?.trim(),
        'principalCentavos': principal.centavos,
        'currency': principal.currency,
        'disburseToAccountId': disburseToAccountId,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Repays debt: cash outflow MUST equal principal + interest + fees; only principal reduces debt (I-07).
class RepayDebtCommand extends LedgerCommand {
  const RepayDebtCommand({
    required super.commandId,
    required this.liabilityId,
    required this.accountId,
    required this.totalCashPaid,
    required this.principalAmount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.interestAmount = Money.zero,
    this.feesAmount = Money.zero,
    this.eventId,
    this.note,
  });

  final String? eventId;
  final String liabilityId;
  final String accountId;
  final Money totalCashPaid;
  final Money principalAmount;
  final Money interestAmount;
  final Money feesAmount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'RepayDebt';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'eventId': eventId,
        'liabilityId': liabilityId,
        'accountId': accountId,
        'totalCashPaidCentavos': totalCashPaid.centavos,
        'principalCentavos': principalAmount.centavos,
        'interestCentavos': interestAmount.centavos,
        'feesCentavos': feesAmount.centavos,
        'currency': totalCashPaid.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Creates an obligation template and materializes initial occurrences with zero cash effect (I-08, OD-03).
class CreateObligationCommand extends LedgerCommand {
  const CreateObligationCommand({
    required super.commandId,
    required this.name,
    required this.amount,
    required this.schedule,
    required this.timezone,
    this.kind = ObligationKind.bill,
    this.materializeCount = 1,
    this.templateId,
    this.liabilityId,
    this.categoryId,
    this.occurrenceIds,
  });

  final String? templateId;
  final String name;
  final ObligationKind kind;
  final Money amount;
  final RecurrenceSchedule schedule;
  final String timezone;
  final int materializeCount;
  final String? liabilityId;
  final String? categoryId;
  final List<String>? occurrenceIds;

  @override
  String get commandType => 'CreateObligation';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'templateId': templateId,
        'name': name.trim(),
        'kind': kind.dbValue,
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'frequency': schedule.frequency.dbValue,
        'anchorLocalDate': schedule.anchorDate.toIsoString(),
        'nominalDay1': schedule.nominalDay1,
        'nominalDay2': schedule.nominalDay2,
        'timezone': timezone.trim(),
        'materializeCount': materializeCount,
        'liabilityId': liabilityId,
        'categoryId': categoryId,
        'occurrenceIds': occurrenceIds,
      };
}

/// Updates an obligation template schedule/amount and increments `scheduleRevision` while
/// preserving existing materialized occurrence IDs and old revisions (Q-01).
class UpdateObligationScheduleCommand extends LedgerCommand {
  const UpdateObligationScheduleCommand({
    required super.commandId,
    required this.templateId,
    this.newAmount,
    this.newSchedule,
    this.materializeFrom,
    this.materializeCount = 0,
  });

  final String templateId;
  final Money? newAmount;
  final RecurrenceSchedule? newSchedule;
  final LocalDate? materializeFrom;
  final int materializeCount;

  @override
  String get commandType => 'UpdateObligationSchedule';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'templateId': templateId,
        'newAmountCentavos': newAmount?.centavos,
        'newFrequency': newSchedule?.frequency.dbValue,
        'newAnchorLocalDate': newSchedule?.anchorDate.toIsoString(),
        'newNominalDay1': newSchedule?.nominalDay1,
        'newNominalDay2': newSchedule?.nominalDay2,
        'materializeFrom': materializeFrom?.toIsoString(),
        'materializeCount': materializeCount,
      };
}

/// Reserves eligible cash on an account for a specific obligation occurrence with zero cash effect (AT-06).
class ReserveForObligationCommand extends LedgerCommand {
  const ReserveForObligationCommand({
    required super.commandId,
    required this.occurrenceId,
    required this.accountId,
    required this.amount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.movementId,
    this.note,
  });

  final String? movementId;
  final String occurrenceId;
  final String accountId;
  final Money amount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'ReserveForObligation';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'movementId': movementId,
        'occurrenceId': occurrenceId,
        'accountId': accountId,
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Explicitly releases obligation reservation on an account with zero cash effect.
class ReleaseObligationReservationCommand extends LedgerCommand {
  const ReleaseObligationReservationCommand({
    required super.commandId,
    required this.occurrenceId,
    required this.accountId,
    required this.amount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.movementId,
    this.note,
  });

  final String? movementId;
  final String occurrenceId;
  final String accountId;
  final Money amount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'ReleaseObligationReservation';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'movementId': movementId,
        'occurrenceId': occurrenceId,
        'accountId': accountId,
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Atomically pays an obligation occurrence, applies payment, and releases applicable
/// reservation on the paying account (I-08, AT-06).
class PayObligationCommand extends LedgerCommand {
  const PayObligationCommand({
    required super.commandId,
    required this.occurrenceId,
    required this.accountId,
    required this.paidAmount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.appliedAmount,
    this.eventId,
    this.note,
  });

  final String? eventId;
  final String occurrenceId;
  final String accountId;
  final Money paidAmount;

  /// Defaults to [paidAmount] when omitted; must satisfy `0 < appliedAmount <= paidAmount`.
  final Money? appliedAmount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'PayObligation';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'eventId': eventId,
        'occurrenceId': occurrenceId,
        'accountId': accountId,
        'paidAmountCentavos': paidAmount.centavos,
        'appliedAmountCentavos': (appliedAmount ?? paidAmount).centavos,
        'currency': paidAmount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Configures a versioned local-date financial rhythm (payday schedule) with zero cash/income effect (OD-03, Q-01).
class ConfigureFinancialRhythmCommand extends LedgerCommand {
  const ConfigureFinancialRhythmCommand({
    required super.commandId,
    required this.name,
    required this.schedule,
    required this.timezone,
    this.rhythmId,
  });

  final String? rhythmId;
  final String name;
  final RecurrenceSchedule schedule;
  final String timezone;

  @override
  String get commandType => 'ConfigureFinancialRhythm';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'rhythmId': rhythmId,
        'name': name.trim(),
        'frequency': schedule.frequency.dbValue,
        'anchorLocalDate': schedule.anchorDate.toIsoString(),
        'nominalDay1': schedule.nominalDay1,
        'nominalDay2': schedule.nominalDay2,
        'timezone': timezone.trim(),
      };
}

// =============================================================================
// Slice 3 Commands: Savings Funds, Targets, Funding Claims & Eligibility Policy
// =============================================================================

/// Creates a savings fund purpose with zero cash effect (I-10).
class CreateFundCommand extends LedgerCommand {
  const CreateFundCommand({
    required super.commandId,
    required this.name,
    this.fundId,
  });

  final String? fundId;
  final String name;

  @override
  String get commandType => 'CreateFund';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'fundId': fundId,
        'name': name.trim(),
      };
}

/// Sets an optional savings target amount/date for an existing fund with zero cash effect.
class SetTargetCommand extends LedgerCommand {
  const SetTargetCommand({
    required super.commandId,
    required this.fundId,
    required this.targetAmount,
    this.targetLocalDate,
    this.targetId,
  });

  final String? targetId;
  final String fundId;
  final Money targetAmount;
  final LocalDate? targetLocalDate;

  @override
  String get commandType => 'SetTarget';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'targetId': targetId,
        'fundId': fundId,
        'targetAmountCentavos': targetAmount.centavos,
        'currency': targetAmount.currency,
        'targetLocalDate': targetLocalDate?.toIsoString(),
      };
}

/// Allocates unassigned eligible cash on [accountId] to [fundId] with zero cash effect (D1, I-09, I-10).
class AllocateFundingCommand extends LedgerCommand {
  const AllocateFundingCommand({
    required super.commandId,
    required this.fundId,
    required this.accountId,
    required this.amount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.movementId,
    this.note,
  });

  final String? movementId;
  final String fundId;
  final String accountId;
  final Money amount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'AllocateFunding';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'movementId': movementId,
        'fundId': fundId,
        'accountId': accountId,
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Explicitly releases savings funding on [accountId] for [fundId] with zero cash effect (D6, I-10).
class ReleaseFundingCommand extends LedgerCommand {
  const ReleaseFundingCommand({
    required super.commandId,
    required this.fundId,
    required this.accountId,
    required this.amount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.movementId,
    this.note,
  });

  final String? movementId;
  final String fundId;
  final String accountId;
  final Money amount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'ReleaseFunding';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'movementId': movementId,
        'fundId': fundId,
        'accountId': accountId,
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Moves funding purpose between two funds on the SAME account placement; conserves total funding and zero cash effect (OD-05, Q-03, AN-04).
class MoveFundingBetweenFundsCommand extends LedgerCommand {
  const MoveFundingBetweenFundsCommand({
    required super.commandId,
    required this.fromFundId,
    required this.toFundId,
    required this.accountId,
    required this.amount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.groupId,
    this.note,
  });

  final String? groupId;
  final String fromFundId;
  final String toFundId;
  final String accountId;
  final Money amount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'MoveFundingBetweenFunds';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'groupId': groupId,
        'fromFundId': fromFundId,
        'toFundId': toFundId,
        'accountId': accountId,
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Reassigns claim placement for [fundId] from [fromAccountId] to eligible [toAccountId] with zero cash effect (OD-05, Q-03).
class ReassignFundingAccountCommand extends LedgerCommand {
  const ReassignFundingAccountCommand({
    required super.commandId,
    required this.fundId,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    required this.effectiveLocalDate,
    required this.timezone,
    this.groupId,
    this.note,
  });

  final String? groupId;
  final String fundId;
  final String fromAccountId;
  final String toAccountId;
  final Money amount;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String? note;

  @override
  String get commandType => 'ReassignFundingAccount';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'groupId': groupId,
        'fundId': fundId,
        'fromAccountId': fromAccountId,
        'toAccountId': toAccountId,
        'amountCentavos': amount.centavos,
        'currency': amount.currency,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
        'note': note,
      };
}

/// Audited policy change updating an account's Safe-to-Spend eligibility with zero cash effect; retains existing claims (OD-06, AT-10, Q-05).
class ChangeAccountEligibilityCommand extends LedgerCommand {
  const ChangeAccountEligibilityCommand({
    required super.commandId,
    required this.accountId,
    required this.isEligible,
    required this.effectiveLocalDate,
    required this.timezone,
    this.reason,
    this.auditId,
  });

  final String? auditId;
  final String accountId;
  final bool isEligible;
  final String? reason;
  final LocalDate effectiveLocalDate;
  final String timezone;

  @override
  String get commandType => 'ChangeAccountEligibility';

  @override
  Map<String, Object?> toCanonicalPayload() => <String, Object?>{
        'auditId': auditId,
        'accountId': accountId,
        'isEligible': isEligible,
        'reason': reason,
        'effectiveLocalDate': effectiveLocalDate.toIsoString(),
        'timezone': timezone.trim(),
      };
}
