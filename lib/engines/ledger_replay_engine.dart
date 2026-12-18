import '../domain/domain.dart';
import 'projection_context.dart';

/// Derived balance breakdown for a single account (I-02).
class AccountBalanceProjection {
  const AccountBalanceProjection({
    required this.accountId,
    required this.accountName,
    required this.accountType,
    required this.isEligible,
    required this.openingCheckpoint,
    required this.netCashEffects,
    required this.derivedBalance,
  });

  final String accountId;
  final String accountName;
  final AccountType accountType;
  final bool isEligible;
  final Money openingCheckpoint;
  final Money netCashEffects;
  final Money derivedBalance;
}

/// Complete account-balance replay report tagged with one committed revision (I-02, I-12).
class LedgerReplayReport {
  const LedgerReplayReport({
    required this.context,
    required this.accountsById,
    required this.totalDerivedBalance,
    required this.eligibleDerivedBalance,
  });

  final ProjectionContext context;
  final Map<String, AccountBalanceProjection> accountsById;
  final Money totalDerivedBalance;
  final Money eligibleDerivedBalance;

  Money balanceOf(String accountId) {
    final projection = accountsById[accountId];
    if (projection == null) {
      throw DomainException(
        DomainErrorCode.accountNotFound,
        'Account "$accountId" not found in replay report.',
      );
    }
    return projection.derivedBalance;
  }
}

/// Pure, stateless engine deriving all account balances from opening checkpoints
/// and immutable signed cash effects (I-02, AN-01).
class LedgerReplayEngine {
  const LedgerReplayEngine();

  LedgerReplayReport project(
    LedgerSnapshot snapshot,
    ProjectionContext context,
  ) {
    context.assertMatchesSnapshot(snapshot);

    final checkpointsByAccount = <String, Money>{};
    for (final checkpoint in snapshot.openingCheckpoints) {
      checkpointsByAccount[checkpoint.accountId] = checkpoint.amount;
    }

    final netEffectsByAccount = <String, Money>{};
    for (final effect in snapshot.cashEffects) {
      final current = netEffectsByAccount[effect.accountId] ?? Money.zero;
      netEffectsByAccount[effect.accountId] = current + effect.signedAmount;
    }

    final accountsById = <String, AccountBalanceProjection>{};
    var totalBalance = Money.zero;
    var eligibleBalance = Money.zero;

    for (final account in snapshot.accounts) {
      final opening = checkpointsByAccount[account.id] ?? Money.zero;
      final netEffects = netEffectsByAccount[account.id] ?? Money.zero;
      final derived = opening + netEffects;

      accountsById[account.id] = AccountBalanceProjection(
        accountId: account.id,
        accountName: account.name,
        accountType: account.accountType,
        isEligible: account.isEligible,
        openingCheckpoint: opening,
        netCashEffects: netEffects,
        derivedBalance: derived,
      );

      totalBalance = totalBalance + derived;
      if (account.isEligible) {
        eligibleBalance = eligibleBalance + derived;
      }
    }

    return LedgerReplayReport(
      context: context,
      accountsById: Map<String, AccountBalanceProjection>.unmodifiable(
        accountsById,
      ),
      totalDerivedBalance: totalBalance,
      eligibleDerivedBalance: eligibleBalance,
    );
  }
}
