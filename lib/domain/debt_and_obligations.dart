import 'domain_failure.dart';
import 'financial_rhythm.dart';
import 'local_date.dart';
import 'money.dart';

/// Derived settlement status of an obligation occurrence (I-08).
enum ObligationStatus {
  unpaid,
  partial,
  settled,
}

/// Classification of an obligation template (§7).
enum ObligationKind {
  bill('bill'),
  rent('rent'),
  subscription('subscription'),
  padala('padala'),
  debtInstallment('debt_installment'),
  other('other');

  const ObligationKind(this.dbValue);

  final String dbValue;

  static ObligationKind fromDbValue(String value) {
    for (final item in ObligationKind.values) {
      if (item.dbValue == value) return item;
    }
    throw DomainException(
      DomainErrorCode.invalidInput,
      'Unknown ObligationKind "$value".',
    );
  }
}

/// Immutable liability metadata. Strictly contains NO mutable principal column (I-06, I-07).
class LiabilityRecord {
  const LiabilityRecord({
    required this.id,
    required this.name,
    required this.createdAtUtc,
    this.lenderName,
    this.archivedAtUtc,
  });

  final String id;
  final String name;
  final String? lenderName;
  final String createdAtUtc;
  final String? archivedAtUtc;

  bool get isArchived => archivedAtUtc != null;
}

/// Append-only debt effect linked to a ledger event (I-06, I-07).
class DebtEffectRecord {
  const DebtEffectRecord({
    required this.id,
    required this.eventId,
    required this.liabilityId,
    required this.signedPrincipal,
    required this.interest,
    required this.fees,
  });

  final String id;
  final String eventId;
  final String liabilityId;

  /// Positive increases debt principal (opening/borrowing); negative reduces principal (repayment).
  final Money signedPrincipal;

  /// Signed interest financing charge (positive on repayment, negative on reversal).
  final Money interest;

  /// Signed fee financing charge (positive on repayment, negative on reversal).
  final Money fees;
}

/// Versioned obligation template defining due amount and recurrence schedule (OD-03, Q-01).
class ObligationTemplateRecord {
  const ObligationTemplateRecord({
    required this.id,
    required this.name,
    required this.kind,
    required this.amount,
    required this.schedule,
    required this.scheduleRevision,
    required this.timezone,
    required this.createdAtUtc,
    this.liabilityId,
    this.categoryId,
    this.archivedAtUtc,
  });

  final String id;
  final String name;
  final ObligationKind kind;
  final Money amount;
  final RecurrenceSchedule schedule;
  final int scheduleRevision;
  final String timezone;
  final String? liabilityId;
  final String? categoryId;
  final String createdAtUtc;
  final String? archivedAtUtc;
}

/// Materialized occurrence retaining stable ID and schedule revision (I-08, Q-01).
/// Strictly contains NO mutable `paidAmount` or `status` field.
class ObligationOccurrenceRecord {
  const ObligationOccurrenceRecord({
    required this.id,
    required this.templateId,
    required this.occurrenceKey,
    required this.scheduleRevision,
    required this.dueLocalDate,
    required this.dueAmount,
    required this.createdAtUtc,
  });

  final String id;
  final String templateId;
  final String occurrenceKey;
  final int scheduleRevision;
  final LocalDate dueLocalDate;
  final Money dueAmount;
  final String createdAtUtc;
}

/// Append-only payment application linking a payment/reversal event to an occurrence (I-08).
class PaymentApplicationRecord {
  const PaymentApplicationRecord({
    required this.id,
    required this.eventId,
    required this.occurrenceId,
    required this.signedAmount,
  });

  final String id;
  final String eventId;
  final String occurrenceId;

  /// Positive applies payment; negative reverses an application during CorrectEvent.
  final Money signedAmount;
}

/// Append-only obligation reservation movement on an account (AT-06, OD-04, Q-02).
class ReservationMovementRecord {
  const ReservationMovementRecord({
    required this.id,
    required this.occurrenceId,
    required this.accountId,
    required this.signedAmount,
    required this.commandId,
    required this.effectiveLocalDate,
    required this.timezone,
    required this.postedAtUtc,
    this.eventId,
    this.note,
  });

  final String id;
  final String occurrenceId;
  final String accountId;

  /// Positive reserves funds; negative releases reservation.
  final Money signedAmount;
  final String? eventId;
  final String commandId;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String postedAtUtc;
  final String? note;
}

/// Versioned financial rhythm (payday schedule) record (OD-03, Q-01).
class FinancialRhythmRecord {
  const FinancialRhythmRecord({
    required this.id,
    required this.name,
    required this.scheduleRevision,
    required this.schedule,
    required this.timezone,
    required this.isActive,
    required this.createdAtUtc,
  });

  final String id;
  final String name;
  final int scheduleRevision;
  final RecurrenceSchedule schedule;
  final String timezone;
  final bool isActive;
  final String createdAtUtc;
}
