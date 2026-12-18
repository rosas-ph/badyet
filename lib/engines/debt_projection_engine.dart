import '../domain/domain.dart';
import 'projection_context.dart';

/// Derived debt projection for a single liability at one committed revision (I-06, I-07).
class LiabilityProjection {
  const LiabilityProjection({
    required this.liabilityId,
    required this.name,
    required this.outstandingPrincipal,
    required this.interestInWindow,
    required this.feesInWindow,
    this.lenderName,
  });

  final String liabilityId;
  final String name;
  final String? lenderName;
  final Money outstandingPrincipal;
  final Money interestInWindow;
  final Money feesInWindow;

  Money get totalFinancingChargesInWindow => interestInWindow + feesInWindow;
}

/// Complete debt projection report tagged with one committed revision (I-06, I-07, I-12).
class DebtProjectionReport {
  const DebtProjectionReport({
    required this.context,
    required this.liabilitiesById,
    required this.totalOutstandingDebt,
    required this.totalInterestInWindow,
    required this.totalFeesInWindow,
  });

  final ProjectionContext context;
  final Map<String, LiabilityProjection> liabilitiesById;
  final Money totalOutstandingDebt;
  final Money totalInterestInWindow;
  final Money totalFeesInWindow;

  Money outstandingOf(String liabilityId) {
    final projection = liabilitiesById[liabilityId];
    if (projection == null) {
      throw DomainException(
        DomainErrorCode.liabilityNotFound,
        'Liability "$liabilityId" not found in debt projection report.',
      );
    }
    return projection.outstandingPrincipal;
  }
}

/// Pure, stateless engine deriving outstanding debt principal and window financing
/// charges from append-only `debt_effects` (I-06, I-07, I-12).
class DebtProjectionEngine {
  const DebtProjectionEngine();

  DebtProjectionReport project(
    LedgerSnapshot snapshot,
    ProjectionContext context,
  ) {
    context.assertMatchesSnapshot(snapshot);

    final eventsById = <String, LedgerEventRecord>{
      for (final event in snapshot.events) event.id: event,
    };

    final principalByLiability = <String, Money>{};
    final interestByLiability = <String, Money>{};
    final feesByLiability = <String, Money>{};

    for (final effect in snapshot.debtEffects) {
      principalByLiability[effect.liabilityId] =
          (principalByLiability[effect.liabilityId] ?? Money.zero) +
              effect.signedPrincipal;

      final event = eventsById[effect.eventId];
      if (event != null && context.window.contains(event.effectiveLocalDate)) {
        interestByLiability[effect.liabilityId] =
            (interestByLiability[effect.liabilityId] ?? Money.zero) +
                effect.interest;
        feesByLiability[effect.liabilityId] =
            (feesByLiability[effect.liabilityId] ?? Money.zero) + effect.fees;
      }
    }

    final projections = <String, LiabilityProjection>{};
    var totalDebt = Money.zero;
    var totalInterest = Money.zero;
    var totalFees = Money.zero;

    for (final liability in snapshot.liabilities) {
      final outstanding = principalByLiability[liability.id] ?? Money.zero;
      final interest = interestByLiability[liability.id] ?? Money.zero;
      final fees = feesByLiability[liability.id] ?? Money.zero;

      projections[liability.id] = LiabilityProjection(
        liabilityId: liability.id,
        name: liability.name,
        lenderName: liability.lenderName,
        outstandingPrincipal: outstanding,
        interestInWindow: interest,
        feesInWindow: fees,
      );

      totalDebt = totalDebt + outstanding;
      totalInterest = totalInterest + interest;
      totalFees = totalFees + fees;
    }

    return DebtProjectionReport(
      context: context,
      liabilitiesById: Map<String, LiabilityProjection>.unmodifiable(projections),
      totalOutstandingDebt: totalDebt,
      totalInterestInWindow: totalInterest,
      totalFeesInWindow: totalFees,
    );
  }
}
