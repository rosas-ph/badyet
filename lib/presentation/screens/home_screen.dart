import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../state/badyet_app_state.dart';
import '../widgets/status_banners.dart';

/// Home destination: "What can I safely use?" (§3).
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
          '${bundle.context.window.startInclusive} to ${bundle.context.window.endInclusive}',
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
                label: const Text('Payday Window'),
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
                label: 'Eligible liquid money (L)',
                value: sts.eligibleLiquidity.formatPhp(),
                valueColor:
                    sts.eligibleLiquidity.isNegative ? colorScheme.error : null,
              ),
              KeyValueRow(
                label: 'Protected savings (F)',
                value: sts.eligibleFundClaims.formatPhp(),
              ),
              KeyValueRow(
                label: 'Reserved for bills (R)',
                value: sts.eligibleObligationReservations.formatPhp(),
              ),
              KeyValueRow(
                label: 'Uncovered due obligations (U)',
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
                  'Protection Diagnostics',
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final diag in sts.underbackedDiagnostics) ...<Widget>[
                  Text(
                    'UNDERBACKED: ${_accountName(bundle.snapshot, diag.accountId)} '
                    'has a ${diag.deficit.formatPhp()} backing shortfall '
                    '(balance ${diag.signedBalance.formatPhp()}, claims ${diag.totalActiveClaims.formatPhp()}). '
                    'Release or reassign funding in Goals.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                for (final diag
                    in sts.ineligiblePlacementDiagnostics) ...<Widget>[
                  Text(
                    'INELIGIBLE_PLACEMENT: ${_accountName(bundle.snapshot, diag.accountId)} '
                    'is restricted while holding ${diag.totalActiveClaims.formatPhp()} in claims. '
                    'Release, reassign, or re-enable eligibility.',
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
                      ? '${acc.accountType.dbValue} • Eligible'
                      : '${acc.accountType.dbValue} • Restricted',
                  value: acc.derivedBalance.formatPhp(),
                  valueColor:
                      acc.derivedBalance.isNegative ? colorScheme.error : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Due Obligations in Window', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (bundle.obligations.dueInWindowOccurrences.isEmpty)
                Text(
                  'No obligations due in this window.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              else
                for (final occ in bundle.obligations.dueInWindowOccurrences)
                  KeyValueRow(
                    label: _templateName(bundle.snapshot, occ.templateId),
                    subtitle:
                        'Due ${occ.dueLocalDate} • ${occ.status.name} • Reserved ${occ.totalReserved.formatPhp()}',
                    value: occ.unpaidAmount.formatPhp(),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Income (Actual vs Expected)', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              KeyValueRow(
                key: const Key('home_received_income_row'),
                label: 'Actual received income',
                value: bundle.income.totalReceivedIncome.formatPhp(),
                bold: true,
              ),
              if (bundle.snapshot.incomeSources.isNotEmpty) ...<Widget>[
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Expected sources (contextual only — never posted automatically)',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                for (final src in bundle.snapshot.incomeSources)
                  KeyValueRow(
                    label: src.name,
                    subtitle: src.expectedFrequency ?? 'irregular',
                    value: src.expectedAmount?.formatPhp() ?? 'Variable',
                  ),
              ],
            ],
          ),
        ),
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
