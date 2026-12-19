import '../domain/domain.dart';
import 'funding_projection_engine.dart';
import 'ledger_replay_engine.dart';
import 'obligation_projection_engine.dart';
import 'projection_context.dart';
import 'protection_diagnostics_engine.dart';

/// Pure Safe-to-Spend engine implementing the frozen Bádyet v1 contract (D1, D5, §5, AT-07, AT-10, Q-05).
///
/// Formula:
/// - `L` = signed sum of eligible liquid account balances (negative `L` remains negative).
/// - `F` = active fund claims placed on eligible accounts.
/// - `R` = active obligation reservations placed on eligible accounts.
/// - `U` = sum across unpaid obligations due on or before `context.window.endInclusive`
///         (both due-in-window and overdue prior-window unpaid obligations) of
///         `max(0, unpaidOccurrenceAmount - eligibleReservationsForThatOccurrence)`.
/// - `STS = L - F - R - U` (negative `STS` remains negative; never double-protects).
class SafeToSpendEngine {
  const SafeToSpendEngine();

  SafeToSpendBreakdown project(
    LedgerSnapshot snapshot,
    ProjectionContext context,
  ) {
    context.assertMatchesSnapshot(snapshot);

    final replay = const LedgerReplayEngine().project(snapshot, context);
    final funding = const FundingProjectionEngine().project(snapshot, context);
    final obligations =
        const ObligationProjectionEngine().project(snapshot, context);
    final diagnostics =
        const ProtectionDiagnosticsEngine().project(snapshot, context);

    final accountEligibilityById = <String, bool>{
      for (final a in snapshot.accounts) a.id: a.isEligible,
    };

    // L: signed sum of eligible liquid account balances.
    final eligibleLiquidity = replay.eligibleDerivedBalance;

    // F: eligible fund claims (restricted claims excluded).
    final eligibleFundClaims = funding.totalEligibleFundClaims;
    final ineligibleFundClaims = funding.totalIneligibleFundClaims;

    // R (eligible obligation reservations) & U (uncovered unpaid due obligations in window).
    var eligibleObligationReservations = Money.zero;
    var ineligibleObligationReservations = Money.zero;
    var uncoveredDueObligations = Money.zero;

    for (final occ in obligations.occurrencesById.values) {
      var eligibleResForOcc = Money.zero;
      var ineligibleResForOcc = Money.zero;

      for (final entry in occ.reservedByAccountId.entries) {
        final isEligible = accountEligibilityById[entry.key] ?? false;
        if (isEligible) {
          eligibleResForOcc = eligibleResForOcc + entry.value;
        } else {
          ineligibleResForOcc = ineligibleResForOcc + entry.value;
        }
      }

      eligibleObligationReservations =
          eligibleObligationReservations + eligibleResForOcc;
      ineligibleObligationReservations =
          ineligibleObligationReservations + ineligibleResForOcc;

      // Include both due-in-window AND overdue prior-window unpaid obligations
      // (`dueLocalDate <= context.window.endInclusive`) so missed bills never
      // artificially inflate STS on cycle rollover (RC-1 Spec §5 Amendment).
      final isDueOrOverdueByWindowEnd =
          occ.dueLocalDate <= context.window.endInclusive;
      if (isDueOrOverdueByWindowEnd && occ.unpaidAmount.isPositive) {
        // Restricted reservations do NOT cover U (Q-05).
        final rawUncovered = occ.unpaidAmount - eligibleResForOcc;
        if (rawUncovered.isPositive) {
          uncoveredDueObligations = uncoveredDueObligations + rawUncovered;
        }
      }
    }

    // STS = L - F - R - U (checked int64 centavos; negative remains negative).
    final sts = eligibleLiquidity -
        eligibleFundClaims -
        eligibleObligationReservations -
        uncoveredDueObligations;

    return SafeToSpendBreakdown(
      committedRevision: context.committedRevision,
      evaluationDate: context.evaluationDate,
      timezone: context.timezone,
      window: context.window,
      eligibleLiquidity: eligibleLiquidity,
      eligibleFundClaims: eligibleFundClaims,
      eligibleObligationReservations: eligibleObligationReservations,
      uncoveredDueObligations: uncoveredDueObligations,
      safeToSpend: sts,
      ineligibleFundClaims: ineligibleFundClaims,
      ineligibleObligationReservations: ineligibleObligationReservations,
      underbackedDiagnostics: diagnostics.underbackedDiagnostics,
      ineligiblePlacementDiagnostics: diagnostics.ineligiblePlacementDiagnostics,
    );
  }
}
