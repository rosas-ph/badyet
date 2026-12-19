import 'package:material_ui/material_ui.dart';

import '../../application/application.dart';
import '../../domain/domain.dart';
import '../state/badyet_app_state.dart';
import '../theme/badyet_paper_theme.dart';
import '../widgets/date_formatting.dart';
import '../widgets/form_dialog_host.dart';
import '../widgets/money_input_field.dart';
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
    this.showBottomActions = true,
    super.key,
  });

  final BadyetAppState state;
  final ValueChanged<int> onNavigateTab;
  final bool showBottomActions;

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

  Future<void> _showBalanceCheckDialog(BuildContext context) async {
    final bundle = state.bundle;
    if (bundle == null || bundle.replay.accountsById.isEmpty) return;

    final accounts = bundle.replay.accountsById.values.toList();
    final formKey = GlobalKey<FormState>();
    var selectedAccountId = accounts.first.accountId;
    var commandId = state.nextCommandId();
    var submitting = false;
    var hadFailure = false;
    String? dialogError;

    await showPaperDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 1,
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final observedController = controllers[0];
            final selectedAccount = accounts.firstWhere(
              (a) => a.accountId == selectedAccountId,
              orElse: () => accounts.first,
            );
            void onInputChanged() {
              if (hadFailure) {
                commandId = state.nextCommandId();
                hadFailure = false;
              }
              if (dialogError != null) {
                setModalState(() => dialogError = null);
              }
            }

            return AlertDialog(
              key: const Key('home_balance_check_dialog'),
              title: const Text('Balance Check'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      DropdownButtonFormField<String>(
                        key: const Key('reconcile_account_dropdown'),
                        initialValue: selectedAccount.accountId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Account'),
                        items: accounts
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a.accountId,
                                child: Text(
                                  a.accountName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) {
                            onInputChanged();
                            setModalState(() => selectedAccountId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Recorded balance: ${selectedAccount.derivedBalance.formatPhp()}',
                        key: const Key('reconcile_recorded_balance'),
                        style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        key: const Key('reconcile_observed_field'),
                        controller: observedController,
                        labelText: 'Actual observed balance (PHP)',
                        helperText:
                            'Posts an explicit adjustment without counting as income or spending.',
                        allowZero: true,
                        allowNegative: true,
                      ),
                      if (dialogError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            dialogError!,
                            key: const Key('dialog_error_message'),
                            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(ctx).colorScheme.error,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  key: const Key('reconcile_submit_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final observed = MoneyInputField.tryParse(
                            observedController.text,
                            allowZero: true,
                            allowNegative: true,
                          );
                          if (observed == null) return;
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final result = await state.submitCommand(
                            ReconcileBalanceCommand(
                              commandId: commandId,
                              accountId: selectedAccount.accountId,
                              observedBalance: observed,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                            ),
                            successMessage: 'Balance check recorded.',
                          );
                          if (!dialogContext.mounted) return;
                          if (result != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Balance check could not be recorded.';
                            });
                          }
                        },
                  child: const Text('Save Check'),
                ),
              ],
            );
          },
        );
      },
    );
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
    final showIncomeSection = bundle.snapshot.incomeSources.isNotEmpty ||
        !bundle.income.totalReceivedIncome.isZero;
    final refYear = bundle.context.evaluationDate.year;

    return Stack(
      children: <Widget>[
        ListView(
          key: const Key('home_screen_list'),
          padding: const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            PaperBottomActionOverlay.listBottomClearance,
          ),
          children: <Widget>[
            Text(
              'Bádyet',
              style: textTheme.headlineSmall,
            ),
            CommittedRevisionTag(
              key: const Key('home_revision_tag'),
              committedRevision: bundle.committedRevision,
            ),
            const SizedBox(height: 12),
            PaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Safe to Spend',
                          key: const Key('home_sts_label'),
                          style: textTheme.labelLarge?.copyWith(
                            color: tokens.mutedInk,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        BadyetDateFormatting.formatWindow(
                          bundle.context.window,
                        ),
                        key: const Key('home_window_label'),
                        style: textTheme.labelMedium?.copyWith(
                          color: tokens.mutedInk,
                        ),
                      ),
                    ],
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
                    valueColor: sts.eligibleLiquidity.isNegative
                        ? colorScheme.error
                        : null,
                  ),
                  KeyValueRow(
                    key: const Key('home_goals_row'),
                    label: 'Saved for goals',
                    value: sts.eligibleFundClaims.formatPhp(),
                  ),
                  KeyValueRow(
                    key: const Key('home_reserved_row'),
                    label: 'Set aside for bills',
                    value: sts.eligibleObligationReservations.formatPhp(),
                  ),
                  KeyValueRow(
                    key: const Key('home_uncovered_row'),
                    label: 'Still needed for bills',
                    value: sts.uncoveredDueObligations.formatPhp(),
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
                      valueColor: acc.derivedBalance.isNegative
                          ? colorScheme.error
                          : null,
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
                      for (final occ
                          in bundle.obligations.dueInWindowOccurrences)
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
        ),
        PaperBottomActionOverlay(
          key: const Key('home_bottom_actions_overlay'),
          visible: showBottomActions,
          child: PaperInkButton(
            key: const Key('home_balance_check_btn'),
            label: 'Balance check',
            variant: PaperButtonVariant.primary,
            onPressed: state.isReadOnlyRecovery ||
                    bundle.replay.accountsById.isEmpty
                ? null
                : () => _showBalanceCheckDialog(context),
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
