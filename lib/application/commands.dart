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
