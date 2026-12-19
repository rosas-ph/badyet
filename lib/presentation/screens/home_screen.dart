import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../state/badyet_app_state.dart';
import '../theme/badyet_paper_theme.dart';
import '../widgets/date_formatting.dart';
import '../widgets/paper_components.dart';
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
    final tokens = BadyetPaperTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final hasActiveRhythm =
        bundle.snapshot.financialRhythms.any((r) => r.isActive);
    final showIncomeSection = bundle.snapshot.incomeSources.isNotEmpty ||
        !bundle.income.totalReceivedIncome.isZero;
    final refYear = bundle.context.evaluationDate.year;

    return ListView(
      key: const Key('home_screen_list'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: <Widget>[
        Text(
          'Bádyet',
          style: textTheme.headlineSmall,
        ),
        CommittedRevisionTag(
          key: const Key('home_revision_tag'),
          committedRevision: bundle.committedRevision,
        ),
        const SizedBox(height: 10),
        Wrap(
          key: const Key('home_window_switcher'),
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            PaperFilterChip(
              key: const Key('home_window_this_month'),
              label: 'This Month',
              selected: state.windowMode == PlanningWindowMode.currentMonth,
              onSelected: () =>
                  state.setWindowMode(PlanningWindowMode.currentMonth),
            ),
            if (hasActiveRhythm)
              PaperFilterChip(
                key: const Key('home_window_payday_cycle'),
                label: 'Payday Cycle',
                selected: state.windowMode == PlanningWindowMode.paydayToPayday,
                onSelected: () =>
                    state.setWindowMode(PlanningWindowMode.paydayToPayday),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          BadyetDateFormatting.formatWindow(bundle.context.window),
          key: const Key('home_window_label'),
          style: textTheme.labelMedium?.copyWith(
            color: tokens.mutedInk,
          ),
        ),
        const SizedBox(height: 16),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Safe to Spend',
                style: textTheme.labelLarge?.copyWith(
                  color: tokens.mutedInk,
                ),
              ),
              const SizedBox(height: 4),
              Semantics(
                label: 'Safe to Spend ${sts.safeToSpend.formatPhp()}',
                child: Text(
                  sts.safeToSpend.formatPhp(),
                  key: const Key('home_sts_value'),
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: sts.safeToSpend.isNegative
                        ? colorScheme.error
                        : tokens.primaryInk,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              KeyValueRow(
                key: const Key('home_liquidity_row'),
                label: 'Available cash',
                value: sts.eligibleLiquidity.formatPhp(),
                leadingMarker: '·',
                indent: 12,
                valueColor:
                    sts.eligibleLiquidity.isNegative ? colorScheme.error : null,
              ),
              KeyValueRow(
                label: 'Saved for goals',
                value: sts.eligibleFundClaims.formatPhp(),
                leadingMarker: '·',
                indent: 12,
              ),
              KeyValueRow(
                label: 'Set aside for bills',
                value: sts.eligibleObligationReservations.formatPhp(),
                leadingMarker: '·',
                indent: 12,
              ),
              KeyValueRow(
                label: 'Still needed for bills',
                value: sts.uncoveredDueObligations.formatPhp(),
                leadingMarker: '·',
                indent: 12,
              ),
            ],
          ),
        ),
        if (sts.underbackedDiagnostics.isNotEmpty ||
            sts.ineligiblePlacementDiagnostics.isNotEmpty) ...<Widget>[
          const SizedBox(height: 28),
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PaperSectionHeader(
                  title: 'Needs Attention',
                  titleColor: colorScheme.error,
                  tickColor: colorScheme.error,
                ),
                const SizedBox(height: 10),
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
                  const SizedBox(height: 8),
                ],
                for (final diag
                    in sts.ineligiblePlacementDiagnostics) ...<Widget>[
                  Text(
                    '${_accountName(bundle.snapshot, diag.accountId)} is excluded from Safe-to-Spend '
                    'while holding ${diag.totalActiveClaims.formatPhp()} in savings or bill set-asides. '
                    'Release, move, or include it again.',
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.expectedColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    PaperInkButton(
                      label: 'Review Goals',
                      variant: PaperButtonVariant.secondary,
                      onPressed: () => onNavigateTab(3),
                    ),
                    PaperInkButton(
                      label: 'Review Accounts',
                      variant: PaperButtonVariant.secondary,
                      onPressed: () => onNavigateTab(4),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 28),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const PaperSectionHeader(title: 'Accounts'),
              const SizedBox(height: 10),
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
        const SizedBox(height: 28),
        InkWell(
          key: const Key('home_due_this_cycle_tap'),
          onTap: state.navigateToSpendingCommitments,
          borderRadius: BorderRadius.circular(10),
          splashColor: tokens.highlightWash,
          highlightColor: Colors.transparent,
          child: PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PaperSectionHeader(
                  title: 'Due this cycle',
                  trailing: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: tokens.mutedInk,
                  ),
                ),
                const SizedBox(height: 10),
                if (bundle.obligations.dueInWindowOccurrences.isEmpty)
                  Text(
                    'No bills due this cycle. Tap to manage bills and debts.',
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.mutedInk,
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
          const SizedBox(height: 28),
          PaperCard(
            key: const Key('home_income_card'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const PaperSectionHeader(title: 'Income'),
                const SizedBox(height: 10),
                KeyValueRow(
                  key: const Key('home_received_income_row'),
                  label: 'Received this cycle',
                  value: bundle.income.totalReceivedIncome.formatPhp(),
                  bold: true,
                ),
                if (bundle.snapshot.incomeSources.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  Text(
                    'Expected sources (for reference only)',
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final src in bundle.snapshot.incomeSources)
                    KeyValueRow(
                      label: src.name,
                      subtitle: src.expectedFrequency ?? 'Occasional',
                      value: src.expectedAmount?.formatPhp() ?? 'Variable',
                      leadingMarker: '◦',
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
