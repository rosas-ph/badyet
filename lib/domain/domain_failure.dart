/// Typed domain error codes aligned with Bádyet v1 invariants.
enum DomainErrorCode {
  invalidAmountFormat,
  invalidAmountPrecision,
  amountOverflow,
  unsupportedCurrency,
  nonPositiveAmount,
  negativeOpeningBalance,
  invalidDate,
  invalidDateRange,
  invalidTimezone,
  invalidInput,
  accountNotFound,
  accountAlreadyExists,
  accountArchived,
  sameAccountTransfer,
  insufficientFunds,
  eventNotFound,
  eventAlreadyReversed,
  eventNotCorrectable,
  idempotencyConflict,
  categoryNotFound,
  incomeSourceNotFound,
  revisionMismatch,
  readOnlyRecovery,
  invalidBackupArchive,
  backupDecryptionFailed,
  restoreValidationFailed,
  liabilityNotFound,
  liabilityAlreadyExists,
  liabilityArchived,
  repaymentSplitMismatch,
  overRepayment,
  obligationNotFound,
  obligationAlreadyExists,
  occurrenceNotFound,
  overApplication,
  insufficientReservation,
  scheduleCollision,
  invalidSchedule,
  fundNotFound,
  fundAlreadyExists,
  fundArchived,
  insufficientUnassignedCash,
  insufficientFundAllocation,
  accountNotEligible,
  claimBackingViolation,
  sameFundMove,
  sameAccountReassign,
}

/// Immutable typed domain exception thrown when an invariant or input contract fails.
class DomainException implements Exception {
  const DomainException(
    this.code,
    this.message, {
    this.details = const <String, Object?>{},
  });

  final DomainErrorCode code;
  final String message;
  final Map<String, Object?> details;

  @override
  String toString() => 'DomainException(${code.name}): $message';
}
