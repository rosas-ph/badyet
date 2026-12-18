import '../domain/domain.dart';
import 'projection_context.dart';

/// Derived funding balance and target status for one savings fund (I-10, OD-05).
class SavingsFundProjection {
  const SavingsFundProjection({
    required this.fundId,
    required this.name,
    required this.allocatedByAccountId,
    required this.totalAllocated,
    required this.eligibleAllocated,
    required this.ineligibleAllocated,
    this.activeTarget,
  });

  final String fundId;
  final String name;
  final Map<String, Money> allocatedByAccountId;
  final Money totalAllocated;
  final Money eligibleAllocated;
  final Money ineligibleAllocated;
  final SavingsTargetRecord? activeTarget;

  Money allocatedOnAccount(String accountId) =>
      allocatedByAccountId[accountId] ?? Money.zero;
}

/// Complete funding projection report at one committed revision (I-10, I-12).
class FundingProjectionReport {
  const FundingProjectionReport({
    required this.context,
    required this.fundsById,
    required this.totalAllocated,
    required this.totalEligibleFundClaims,
    required this.totalIneligibleFundClaims,
    required this.activeFundClaimsByAccountId,
  });

  final ProjectionContext context;
  final Map<String, SavingsFundProjection> fundsById;
  final Money totalAllocated;
  final Money totalEligibleFundClaims;
  final Money totalIneligibleFundClaims;
  final Map<String, Money> activeFundClaimsByAccountId;

  SavingsFundProjection fundOf(String fundId) {
    final fund = fundsById[fundId];
    if (fund == null) {
      throw DomainException(
        DomainErrorCode.fundNotFound,
        'SavingsFund "$fundId" not found in funding projection report.',
      );
    }
    return fund;
  }

  Money claimsOnAccount(String accountId) =>
      activeFundClaimsByAccountId[accountId] ?? Money.zero;
}

/// Pure, stateless engine deriving savings fund allocations, placements, and
/// eligible vs restricted totals from append-only `funding_movements` (I-10, Q-03, Q-05).
class FundingProjectionEngine {
  const FundingProjectionEngine();

  FundingProjectionReport project(
    LedgerSnapshot snapshot,
    ProjectionContext context,
  ) {
    context.assertMatchesSnapshot(snapshot);

    final accountEligibilityById = <String, bool>{
      for (final a in snapshot.accounts) a.id: a.isEligible,
    };

    // Active target per fund is the latest target record (ordered ascending in snapshot).
    final latestTargetByFund = <String, SavingsTargetRecord>{};
    for (final target in snapshot.savingsTargets) {
      latestTargetByFund[target.fundId] = target;
    }

    final byFundAndAccount = <String, Map<String, Money>>{};
    for (final move in snapshot.fundingMovements) {
      final perAccount = byFundAndAccount.putIfAbsent(
        move.fundId,
        () => <String, Money>{},
      );
      perAccount[move.accountId] =
          (perAccount[move.accountId] ?? Money.zero) + move.signedAmount;
    }

    final fundsById = <String, SavingsFundProjection>{};
    final claimsByAccount = <String, Money>{};
    var totalAllocatedAll = Money.zero;
    var totalEligibleAll = Money.zero;
    var totalIneligibleAll = Money.zero;

    for (final fund in snapshot.savingsFunds) {
      final rawMap = byFundAndAccount[fund.id] ?? const <String, Money>{};
      final nonZeroByAccount = <String, Money>{};
      var fundTotal = Money.zero;
      var fundEligible = Money.zero;
      var fundIneligible = Money.zero;

      for (final entry in rawMap.entries) {
        if (entry.value.isZero) continue;
        nonZeroByAccount[entry.key] = entry.value;
        fundTotal = fundTotal + entry.value;

        claimsByAccount[entry.key] =
            (claimsByAccount[entry.key] ?? Money.zero) + entry.value;

        final isEligible = accountEligibilityById[entry.key] ?? false;
        if (isEligible) {
          fundEligible = fundEligible + entry.value;
        } else {
          fundIneligible = fundIneligible + entry.value;
        }
      }

      fundsById[fund.id] = SavingsFundProjection(
        fundId: fund.id,
        name: fund.name,
        allocatedByAccountId: Map<String, Money>.unmodifiable(nonZeroByAccount),
        totalAllocated: fundTotal,
        eligibleAllocated: fundEligible,
        ineligibleAllocated: fundIneligible,
        activeTarget: latestTargetByFund[fund.id],
      );

      totalAllocatedAll = totalAllocatedAll + fundTotal;
      totalEligibleAll = totalEligibleAll + fundEligible;
      totalIneligibleAll = totalIneligibleAll + fundIneligible;
    }

    return FundingProjectionReport(
      context: context,
      fundsById: Map<String, SavingsFundProjection>.unmodifiable(fundsById),
      totalAllocated: totalAllocatedAll,
      totalEligibleFundClaims: totalEligibleAll,
      totalIneligibleFundClaims: totalIneligibleAll,
      activeFundClaimsByAccountId:
          Map<String, Money>.unmodifiable(claimsByAccount),
    );
  }
}
