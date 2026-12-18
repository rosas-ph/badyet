import '../domain/domain.dart';
import 'funding_projection_engine.dart';
import 'ledger_replay_engine.dart';
import 'projection_context.dart';

/// Per-account protection backing breakdown at one committed revision (D2, OD-06, I-09).
class AccountProtectionSummary {
  const AccountProtectionSummary({
    required this.accountId,
    required this.isEligible,
    required this.signedBalance,
    required this.activeFundClaims,
    required this.activeObligationReservations,
    required this.totalActiveClaims,
    required this.unassignedCash,
    required this.underbackedDeficit,
    required this.isIneligiblePlacement,
  });

  final String accountId;
  final bool isEligible;
  final Money signedBalance;
  final Money activeFundClaims;
  final Money activeObligationReservations;
  final Money totalActiveClaims;
  final Money unassignedCash;
  final Money underbackedDeficit;
  final bool isIneligiblePlacement;

  bool get isUnderbacked => underbackedDeficit.isPositive;
}

/// Complete account-level protection diagnostics report (OD-06, AT-09, AT-10, Q-04, Q-05).
class ProtectionDiagnosticsReport {
  const ProtectionDiagnosticsReport({
    required this.context,
    required this.accountsById,
    required this.underbackedDiagnostics,
    required this.ineligiblePlacementDiagnostics,
    required this.totalUnderbackedDeficit,
  });

  final ProjectionContext context;
  final Map<String, AccountProtectionSummary> accountsById;
  final List<AccountProtectionDiagnostic> underbackedDiagnostics;
  final List<AccountProtectionDiagnostic> ineligiblePlacementDiagnostics;
  final Money totalUnderbackedDeficit;

  AccountProtectionSummary accountOf(String accountId) {
    final summary = accountsById[accountId];
    if (summary == null) {
      throw DomainException(
        DomainErrorCode.accountNotFound,
        'Account "$accountId" not found in protection diagnostics report.',
      );
    }
    return summary;
  }
}

/// Pure engine evaluating account-level claim backing, `UNDERBACKED` deficits
/// (`max(0, activeClaims - max(0, signedBalance))`), and `INELIGIBLE_PLACEMENT`
/// diagnostics for restricted accounts (OD-06, AT-09, AT-10, Q-04, Q-05).
class ProtectionDiagnosticsEngine {
  const ProtectionDiagnosticsEngine();

  ProtectionDiagnosticsReport project(
    LedgerSnapshot snapshot,
    ProjectionContext context,
  ) {
    context.assertMatchesSnapshot(snapshot);

    final replay = const LedgerReplayEngine().project(snapshot, context);
    final funding = const FundingProjectionEngine().project(snapshot, context);

    final obligationReservationsByAccount = <String, Money>{};
    for (final move in snapshot.reservationMovements) {
      obligationReservationsByAccount[move.accountId] =
          (obligationReservationsByAccount[move.accountId] ?? Money.zero) +
              move.signedAmount;
    }

    final summaries = <String, AccountProtectionSummary>{};
    final underbacked = <AccountProtectionDiagnostic>[];
    final ineligible = <AccountProtectionDiagnostic>[];
    var totalDeficit = Money.zero;

    for (final account in snapshot.accounts) {
      final balance = replay.balanceOf(account.id);
      final positiveBalance = balance.isPositive ? balance : Money.zero;
      final fundClaims = funding.claimsOnAccount(account.id);
      final obResRaw = obligationReservationsByAccount[account.id] ?? Money.zero;
      final obRes = obResRaw.isPositive ? obResRaw : Money.zero;
      final totalClaims = fundClaims + obRes;

      final rawUnassigned = positiveBalance - totalClaims;
      final unassignedCash = (account.isEligible && rawUnassigned.isPositive)
          ? rawUnassigned
          : Money.zero;

      // UNDERBACKED diagnostic: max(0, activeClaims - max(0, signedBalance)).
      final rawDeficit = totalClaims - positiveBalance;
      final deficit = rawDeficit.isPositive ? rawDeficit : Money.zero;

      final hasIneligiblePlacement = !account.isEligible && totalClaims.isPositive;

      summaries[account.id] = AccountProtectionSummary(
        accountId: account.id,
        isEligible: account.isEligible,
        signedBalance: balance,
        activeFundClaims: fundClaims,
        activeObligationReservations: obRes,
        totalActiveClaims: totalClaims,
        unassignedCash: unassignedCash,
        underbackedDeficit: deficit,
        isIneligiblePlacement: hasIneligiblePlacement,
      );

      if (deficit.isPositive) {
        totalDeficit = totalDeficit + deficit;
        underbacked.add(
          AccountProtectionDiagnostic(
            accountId: account.id,
            kind: ProtectionDiagnosticKind.underbacked,
            signedBalance: balance,
            activeFundClaims: fundClaims,
            activeObligationReservations: obRes,
            totalActiveClaims: totalClaims,
            deficit: deficit,
          ),
        );
      }

      if (hasIneligiblePlacement) {
        ineligible.add(
          AccountProtectionDiagnostic(
            accountId: account.id,
            kind: ProtectionDiagnosticKind.ineligiblePlacement,
            signedBalance: balance,
            activeFundClaims: fundClaims,
            activeObligationReservations: obRes,
            totalActiveClaims: totalClaims,
            deficit: totalClaims,
          ),
        );
      }
    }

    return ProtectionDiagnosticsReport(
      context: context,
      accountsById: Map<String, AccountProtectionSummary>.unmodifiable(summaries),
      underbackedDiagnostics:
          List<AccountProtectionDiagnostic>.unmodifiable(underbacked),
      ineligiblePlacementDiagnostics:
          List<AccountProtectionDiagnostic>.unmodifiable(ineligible),
      totalUnderbackedDeficit: totalDeficit,
    );
  }
}
