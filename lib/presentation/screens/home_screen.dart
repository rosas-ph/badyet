import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../state/badyet_app_state.dart';
import '../widgets/date_formatting.dart';
import '../widgets/status_banners.dart';

/// Bádyet (Home) destination: "What can I safely use?" (§3, RC-3).
///
/// Consumes strictly precomputed values from [BadyetProjectionBundle] at one
/// committed revision—zero financial math in presentation.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.state,
    required this.onNavigateTab,
    super.key,
  });

  final BadyetAppState state;
  final ValueChanged<int> onNavigateTab;

  static String _accountTypeLabel(AccountType type) {
    switch (type) {
      case AccountType.cash:
        return 'Cash';
      case AccountType.bank:
        return 'Bank';
      case AccountType.eWallet:
        return 'E-Wallet';
    }
  }

  static String _statusLabel(ObligationStatus status) {
    switch (status) {
      case ObligationStatus.unpaid:
        return 'Unpaid';
      case ObligationStatus.partial:
        return 'Partial';
      case ObligationStatus.settled:
        return 'Settled';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bundle = state.bundle;
    if (bundle == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final sts = bundle.safeToSpend;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final hasActiveRhythm =
        bundle.snapshot.financialRhythms.any((r) => r.isActive);
    final showIncomeSection = bundle.snapshot.incomeSources.isNotEmpty ||
        !bundle.income.totalReceivedIncome.isZero;
    final refYear = bundle.context.evaluationDate.year;

    return ListView(
      key: const Key('home_screen_list'),
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          state.displayName.isEmpty
              ? 'Bádyet'
              : 'Hello, ${state.displayName}',
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        CommittedRevisionTag(
          key: const Key('home_revision_tag'),
          committedRevision: bundle.committedRevision,
        ),
        Text(
          BadyetDateFormatting.formatWindow(bundle.context.window),
          key: const Key('home_window_label'),
          style: textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            ChoiceChip(
              label: const Text('This Month'),
              selected: state.windowMode == PlanningWindowMode.currentMonth,
              onSelected: (_) =>
                  state.setWindowMode(PlanningWindowMode.currentMonth),
            ),
            if (hasActiveRhythm)
              ChoiceChip(
                label: const Text('Payday Cycle'),
                selected: state.windowMode == PlanningWindowMode.paydayToPayday,
                onSelected: (_) =>
                    state.setWindowMode(PlanningWindowMode.paydayToPayday),
              ),
          ],
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Safe to Spend',
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Semantics(
                label: 'Safe to Spend ${sts.safeToSpend.formatPhp()}',
                child: Text(
                  sts.safeToSpend.formatPhp(),
                  key: const Key('home_sts_value'),
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: sts.safeToSpend.isNegative
                        ? colorScheme.error
                        : colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 4),
              KeyValueRow(
                key: const Key('home_liquidity_row'),
                label: 'Available cash',
                value: sts.eligibleLiquidity.formatPhp(),
                valueColor:
                    sts.eligibleLiquidity.isNegative ? colorScheme.error : null,
              ),
              KeyValueRow(
                label: 'Saved for goals',
                value: sts.eligibleFundClaims.formatPhp(),
              ),
              KeyValueRow(
                label: 'Set aside for bills',
                value: sts.eligibleObligationReservations.formatPhp(),
              ),
              KeyValueRow(
                label: 'Still needed for bills',
                value: sts.uncoveredDueObligations.formatPhp(),
              ),
            ],
          ),
        ),
        if (sts.underbackedDiagnostics.isNotEmpty ||
            sts.ineligiblePlacementDiagnostics.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Needs Attention',
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final diag in sts.underbackedDiagnostics) ...<Widget>[
                  Text(
                    '${_accountName(bundle.snapshot, diag.accountId)} is short by '
                    '${diag.deficit.formatPhp()} to cover its saved goals and bill set-asides '
                    '(balance ${diag.signedBalance.formatPhp()}, set aside ${diag.totalActiveClaims.formatPhp()}). '
                    'Release or reassign in Goals.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                for (final diag
                    in sts.ineligiblePlacementDiagnostics) ...<Widget>[
                  Text(
                    '${_accountName(bundle.snapshot, diag.accountId)} is excluded from Safe-to-Spend '
                    'while holding ${diag.totalActiveClaims.formatPhp()} in savings or bill set-asides. '
                    'Release, move, or include it again.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.tertiary,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    OutlinedButton(
                      onPressed: () => onNavigateTab(3),
                      child: const Text('Review Goals'),
                    ),
                    OutlinedButton(
                      onPressed: () => onNavigateTab(4),
                      child: const Text('Review Accounts'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Accounts', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final acc in bundle.replay.accountsById.values)
                KeyValueRow(
                  label: acc.accountName,
                  subtitle: acc.isEligible
                      ? _accountTypeLabel(acc.accountType)
                      : '${_accountTypeLabel(acc.accountType)} • Excluded',
                  value: acc.derivedBalance.formatPhp(),
                  valueColor:
                      acc.derivedBalance.isNegative ? colorScheme.error : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          key: const Key('home_due_this_cycle_tap'),
          onTap: state.navigateToSpendingCommitments,
          borderRadius: BorderRadius.circular(10),
          child: PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Due this cycle',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (bundle.obligations.dueInWindowOccurrences.isEmpty)
                  Text(
                    'No bills due this cycle. Tap to manage bills and debts.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  for (final occ in bundle.obligations.dueInWindowOccurrences)
                    KeyValueRow(
                      label: _templateName(bundle.snapshot, occ.templateId),
                      subtitle: occ.totalReserved.isPositive
                          ? '${BadyetDateFormatting.formatDueDate(occ.dueLocalDate, referenceYear: refYear)} • '
                              '${_statusLabel(occ.status)} • '
                              'Set aside ${occ.totalReserved.formatPhp()}'
                          : '${BadyetDateFormatting.formatDueDate(occ.dueLocalDate, referenceYear: refYear)} • '
                              '${_statusLabel(occ.status)}',
                      value: occ.unpaidAmount.formatPhp(),
                    ),
              ],
            ),
          ),
        ),
        if (showIncomeSection) ...<Widget>[
          const SizedBox(height: 12),
          PaperCard(
            key: const Key('home_income_card'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Income', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                KeyValueRow(
                  key: const Key('home_received_income_row'),
                  label: 'Received this cycle',
                  value: bundle.income.totalReceivedIncome.formatPhp(),
                  bold: true,
                ),
                if (bundle.snapshot.incomeSources.isNotEmpty) ...<Widget>[
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    'Expected sources (for reference only)',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final src in bundle.snapshot.incomeSources)
                    KeyValueRow(
                      label: src.name,
                      subtitle: src.expectedFrequency ?? 'Occasional',
                      value: src.expectedAmount?.formatPhp() ?? 'Variable',
                    ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String _accountName(LedgerSnapshot snapshot, String accountId) {
    for (final a in snapshot.accounts) {
      if (a.id == accountId) return a.name;
    }
    return accountId;
  }

  static String _templateName(LedgerSnapshot snapshot, String templateId) {
    for (final t in snapshot.obligationTemplates) {
      if (t.id == templateId) return t.name;
    }
    return templateId;
  }
}
