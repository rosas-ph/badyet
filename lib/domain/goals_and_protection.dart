import 'domain_failure.dart';
import 'local_date.dart';
import 'money.dart';

/// Append-only funding claim movement classifications (D1, I-10, OD-05).
enum FundingMovementType {
  allocate('allocate'),
  release('release'),
  moveIn('move_in'),
  moveOut('move_out'),
  reassignIn('reassign_in'),
  reassignOut('reassign_out');

  const FundingMovementType(this.dbValue);

  final String dbValue;

  static FundingMovementType fromDbValue(String value) {
    for (final item in FundingMovementType.values) {
      if (item.dbValue == value) return item;
    }
    throw DomainException(
      DomainErrorCode.invalidInput,
      'Unknown FundingMovementType "$value".',
    );
  }
}

/// Account-level protection diagnostic codes (OD-06, AT-09, AT-10, Q-04, Q-05).
enum ProtectionDiagnosticKind {
  underbacked('UNDERBACKED'),
  ineligiblePlacement('INELIGIBLE_PLACEMENT');

  const ProtectionDiagnosticKind(this.code);

  final String code;
}

/// Immutable savings fund purpose metadata. Contains NO mutable saved-amount field (I-10).
class SavingsFundRecord {
  const SavingsFundRecord({
    required this.id,
    required this.name,
    required this.createdAtUtc,
    this.archivedAtUtc,
  });

  final String id;
  final String name;
  final String createdAtUtc;
  final String? archivedAtUtc;

  bool get isArchived => archivedAtUtc != null;
}

/// Append-only savings target revision for a [SavingsFundRecord] (zero cash effect).
class SavingsTargetRecord {
  const SavingsTargetRecord({
    required this.id,
    required this.fundId,
    required this.targetAmount,
    required this.effectiveAtUtc,
    required this.commandId,
    this.targetLocalDate,
  });

  final String id;
  final String fundId;
  final Money targetAmount;
  final LocalDate? targetLocalDate;
  final String effectiveAtUtc;
  final String commandId;
}

/// Append-only signed funding claim movement placed on one account (D1, I-10, OD-05).
class FundingMovementRecord {
  const FundingMovementRecord({
    required this.id,
    required this.movementType,
    required this.fundId,
    required this.accountId,
    required this.signedAmount,
    required this.effectiveLocalDate,
    required this.timezone,
    required this.postedAtUtc,
    required this.commandId,
    this.groupId,
    this.note,
  });

  final String id;
  final FundingMovementType movementType;
  final String fundId;
  final String accountId;
  final Money signedAmount;
  final String? groupId;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String postedAtUtc;
  final String commandId;
  final String? note;
}

/// Append-only audit entry recording an account eligibility policy change (OD-06, AT-10).
class AccountEligibilityAuditRecord {
  const AccountEligibilityAuditRecord({
    required this.id,
    required this.accountId,
    required this.previousIsEligible,
    required this.newIsEligible,
    required this.effectiveLocalDate,
    required this.timezone,
    required this.postedAtUtc,
    required this.commandId,
    this.reason,
  });

  final String id;
  final String accountId;
  final bool previousIsEligible;
  final bool newIsEligible;
  final String? reason;
  final LocalDate effectiveLocalDate;
  final String timezone;
  final String postedAtUtc;
  final String commandId;
}

/// Protection diagnostic emitted when an account is underbacked or restricted with claims (OD-06).
class AccountProtectionDiagnostic {
  const AccountProtectionDiagnostic({
    required this.accountId,
    required this.kind,
    required this.signedBalance,
    required this.activeFundClaims,
    required this.activeObligationReservations,
    required this.totalActiveClaims,
    required this.deficit,
  });

  final String accountId;
  final ProtectionDiagnosticKind kind;
  final Money signedBalance;
  final Money activeFundClaims;
  final Money activeObligationReservations;
  final Money totalActiveClaims;

  /// For `UNDERBACKED`: `max(0, totalActiveClaims - max(0, signedBalance))`.
  /// For `INELIGIBLE_PLACEMENT`: `totalActiveClaims` placed on the restricted account.
  final Money deficit;
}

/// Complete Safe-to-Spend breakdown at one committed revision and window (D1, D5, §5, AT-07, AT-10).
///
/// Formula: `STS = L - F - R - U` (negative `L` and negative `STS` remain negative).
class SafeToSpendBreakdown {
  const SafeToSpendBreakdown({
    required this.committedRevision,
    required this.evaluationDate,
    required this.timezone,
    required this.window,
    required this.eligibleLiquidity,
    required this.eligibleFundClaims,
    required this.eligibleObligationReservations,
    required this.uncoveredDueObligations,
    required this.safeToSpend,
    required this.ineligibleFundClaims,
    required this.ineligibleObligationReservations,
    required this.underbackedDiagnostics,
    required this.ineligiblePlacementDiagnostics,
  });

  final int committedRevision;
  final LocalDate evaluationDate;
  final String timezone;
  final LocalDateWindow window;

  /// `L`: signed sum of eligible liquid account balances.
  final Money eligibleLiquidity;

  /// `F`: sum of active fund claims placed on eligible accounts.
  final Money eligibleFundClaims;

  /// `R`: sum of active obligation reservations placed on eligible accounts.
  final Money eligibleObligationReservations;

  /// `U`: unpaid due obligations in [window] not covered by eligible reservations.
  final Money uncoveredDueObligations;

  /// `STS = L - F - R - U`.
  final Money safeToSpend;

  /// Fund claims retained on restricted accounts (excluded from `F`).
  final Money ineligibleFundClaims;

  /// Obligation reservations retained on restricted accounts (excluded from `R` and `U` coverage).
  final Money ineligibleObligationReservations;

  final List<AccountProtectionDiagnostic> underbackedDiagnostics;
  final List<AccountProtectionDiagnostic> ineligiblePlacementDiagnostics;
}
