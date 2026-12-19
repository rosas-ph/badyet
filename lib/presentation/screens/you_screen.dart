import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/application.dart';
import '../../domain/domain.dart';
import '../../engines/engines.dart';
import '../state/badyet_app_state.dart';
import '../theme/badyet_paper_theme.dart';
import '../widgets/form_dialog_host.dart';
import '../widgets/money_input_field.dart';
import '../widgets/status_banners.dart';
import 'how_badyet_works_screen.dart';

/// You destination: "How is my money life configured?" (§3, CR-2/CR-3/CR-5).
///
/// Ordered top-to-bottom: Identity Header, Your Money (Accounts, Income Sources,
/// Budget Cycle), Paper Theme, Backup & Recovery, and App (How Bádyet works, About).
class YouScreen extends StatelessWidget {
  const YouScreen({
    required this.state,
    super.key,
  });

  final BadyetAppState state;

  Future<void> _showOpenAccountDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    var accountType = AccountType.bank;
    final commandId = state.nextCommandId();
    var submitting = false;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 2,
          initialTexts: const <String>['', '0'],
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final nameController = controllers[0];
            final amountController = controllers[1];
            return AlertDialog(
              title: const Text('Add Account'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TextFormField(
                        controller: nameController,
                        decoration:
                            const InputDecoration(labelText: 'Account name'),
                        validator: (String? v) =>
                            (v ?? '').trim().isEmpty ? 'Enter a name.' : null,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final t in AccountType.values)
                            ChoiceChip(
                              label: Text(t.dbValue),
                              selected: accountType == t,
                              onSelected: (_) =>
                                  setModalState(() => accountType = t),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        controller: amountController,
                        labelText: 'Opening balance (PHP)',
                        allowZero: true,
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
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amt = MoneyInputField.tryParse(
                            amountController.text,
                            allowZero: true,
                          );
                          if (amt == null) return;
                          setModalState(() => submitting = true);
                          await state.submitCommand(
                            OpenAccountCommand(
                              commandId: commandId,
                              name: nameController.text.trim(),
                              accountType: accountType,
                              openingBalance: amt,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                            ),
                            successMessage: 'Account added.',
                          );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showCreateIncomeSourceDialog(BuildContext context) async {
    final commandId = state.nextCommandId();
    var submitting = false;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 2,
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final nameController = controllers[0];
            final expectedController = controllers[1];
            return AlertDialog(
              title: const Text('Add Income Source'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Source name',
                        helperText: 'Example: Salary, Freelance',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: expectedController,
                      decoration: const InputDecoration(
                        labelText: 'Expected amount (optional, non-cash)',
                        prefixText: '₱ ',
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          final name = nameController.text.trim();
                          if (name.isEmpty) return;
                          Money? expected;
                          if (expectedController.text.trim().isNotEmpty) {
                            expected = MoneyInputField.tryParse(
                              expectedController.text,
                            );
                            if (expected == null) return;
                          }
                          setModalState(() => submitting = true);
                          await state.submitCommand(
                            CreateIncomeSourceCommand(
                              commandId: commandId,
                              name: name,
                              expectedFrequency: 'monthly',
                              expectedAmount: expected,
                            ),
                            successMessage: 'Income source "$name" added.',
                          );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmAndChangeEligibility(
    BuildContext context, {
    required AccountBalanceProjection account,
    required bool nextEligible,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          key: const Key('you_eligibility_confirm_dialog'),
          title: Text(
            nextEligible
                ? 'Include ${account.accountName} in Safe-to-Spend?'
                : 'Exclude ${account.accountName} from Safe-to-Spend?',
          ),
          content: Text(
            nextEligible
                ? 'This account\'s balance (${account.derivedBalance.formatPhp()}) '
                    'will count toward Safe-to-Spend and can back savings or bill set-asides.'
                : 'This account\'s balance (${account.derivedBalance.formatPhp()}) '
                    'will be excluded from Safe-to-Spend. Existing savings or bill claims on this account '
                    'will be preserved as restricted until you explicitly move or release them.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('you_eligibility_confirm_btn'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(nextEligible ? 'Include' : 'Exclude'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    await state.submitCommand(
      ChangeAccountEligibilityCommand(
        commandId: state.nextCommandId(),
        accountId: account.accountId,
        isEligible: nextEligible,
        effectiveLocalDate: state.evaluationDate,
        timezone: state.timezone,
        reason: nextEligible
            ? 'Included in Safe-to-Spend via You'
            : 'Excluded from Safe-to-Spend via You',
      ),
      successMessage: nextEligible
          ? '${account.accountName} included in Safe-to-Spend.'
          : '${account.accountName} excluded from Safe-to-Spend.',
    );
  }

  Future<void> _showBalanceCheckDialog(
    BuildContext context, {
    required AccountBalanceProjection account,
  }) async {
    final formKey = GlobalKey<FormState>();
    var commandId = state.nextCommandId();
    var submitting = false;
    var hadFailure = false;
    String? dialogError;

    await showDialog<void>(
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
              title: Text('Balance Check — ${account.accountName}'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Recorded balance: ${account.derivedBalance.formatPhp()}',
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
                                  fontWeight: FontWeight.w600,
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
                              accountId: account.accountId,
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

  Future<void> _showConfigureRhythmDialog(BuildContext context) async {
    var frequency = RecurrenceFrequency.twiceMonthly;
    final commandId = state.nextCommandId();
    var submitting = false;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 2,
          initialTexts: const <String>['15', '30'],
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final day1Controller = controllers[0];
            final day2Controller = controllers[1];
            return AlertDialog(
              title: const Text('Budget Cycle'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        ChoiceChip(
                          label: const Text('Twice-Monthly'),
                          selected: frequency == RecurrenceFrequency.twiceMonthly,
                          onSelected: (_) => setModalState(
                            () => frequency = RecurrenceFrequency.twiceMonthly,
                          ),
                        ),
                        ChoiceChip(
                          label: const Text('Monthly'),
                          selected: frequency == RecurrenceFrequency.monthly,
                          onSelected: (_) => setModalState(
                            () => frequency = RecurrenceFrequency.monthly,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: day1Controller,
                      decoration:
                          const InputDecoration(labelText: 'Cycle day 1 (1..31)'),
                    ),
                    if (frequency ==
                        RecurrenceFrequency.twiceMonthly) ...<Widget>[
                      const SizedBox(height: 12),
                      TextField(
                        controller: day2Controller,
                        decoration:
                            const InputDecoration(labelText: 'Cycle day 2 (1..31)'),
                      ),
                    ],
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          final d1 = int.tryParse(day1Controller.text.trim());
                          final d2 = frequency == RecurrenceFrequency.twiceMonthly
                              ? int.tryParse(day2Controller.text.trim())
                              : null;
                          if (d1 == null) return;
                          try {
                            final schedule = RecurrenceSchedule(
                              frequency: frequency,
                              anchorDate: state.evaluationDate,
                              nominalDay1: d1,
                              nominalDay2: d2,
                            );
                            setModalState(() => submitting = true);
                            await state.submitCommand(
                              ConfigureFinancialRhythmCommand(
                                commandId: commandId,
                                rhythmId: 'primary-rhythm',
                                name: frequency == RecurrenceFrequency.twiceMonthly
                                    ? 'Cycle days $d1 & $d2'
                                    : 'Monthly day $d1',
                                schedule: schedule,
                                timezone: state.timezone,
                              ),
                              successMessage: 'Budget cycle saved.',
                            );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                            }
                          } on DomainException catch (e) {
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    BadyetAppState.formatDomainError(e),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                  child: const Text('Save Cycle'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showPersonalNameDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 1,
          initialTexts: <String>[state.displayName],
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter _,
          ) {
            final nameController = controllers[0];
            return AlertDialog(
              title: const Text('Your Display Name'),
              content: TextField(
                controller: nameController,
                decoration:
                    const InputDecoration(labelText: 'Name (stored locally)'),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    state.setDisplayName(nameController.text);
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static String _formatBudgetCycle(FinancialRhythmRecord rhythm) {
    final s = rhythm.schedule;
    switch (s.frequency) {
      case RecurrenceFrequency.twiceMonthly:
        return 'Twice a month on days ${s.nominalDay1} and ${s.nominalDay2}';
      case RecurrenceFrequency.monthly:
        return 'Every month on day ${s.nominalDay1}';
      case RecurrenceFrequency.fortnightly:
        return 'Every two weeks';
      case RecurrenceFrequency.weekly:
        return 'Every week';
      case RecurrenceFrequency.oneTime:
        return rhythm.name;
    }
  }

  Future<void> _openHowBadyetWorks(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const HowBadyetWorksScreen(),
      ),
    );
  }

  Future<void> _showAboutBadyetDialog(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final tokens = BadyetPaperTokens.of(dialogContext);
        final textTheme = Theme.of(dialogContext).textTheme;
        return AlertDialog(
          key: const Key('about_badyet_dialog'),
          backgroundColor: tokens.paperColor,
          title: Text(
            'Bádyet',
            style: textTheme.titleLarge?.copyWith(color: tokens.primaryInk),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'A calm, private money journal.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.primaryInk,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '100% offline & private. Your ledger stays on this device—no '
                  'accounts, no bank logins, and no tracking.',
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedInk,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Version 1.0.1',
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedInk,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  key: const Key('about_badyet_url_btn'),
                  borderRadius: BorderRadius.circular(4),
                  onTap: () async {
                    await Clipboard.setData(
                      const ClipboardData(text: 'https://rosas.ph/badyet'),
                    );
                    messenger.hideCurrentSnackBar();
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Copied rosas.ph/badyet'),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'rosas.ph/badyet',
                      style: textTheme.bodyMedium?.copyWith(
                        color: tokens.primaryInk,
                        decoration: TextDecoration.underline,
                        decorationColor: tokens.mutedInk,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showBackupRestoreDialog(
    BuildContext context, {
    required bool isExport,
  }) async {
    final defaultPath = state.liveDbPath == null
        ? ''
        : '${state.liveDbPath!}.backup.enc.json';
    var submitting = false;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 2,
          initialTexts: <String>[defaultPath, ''],
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final pathController = controllers[0];
            final passphraseController = controllers[1];
            return AlertDialog(
              title: Text(
                isExport ? 'Export Encrypted Backup' : 'Restore Encrypted Backup',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      key: const Key('backup_path_field'),
                      controller: pathController,
                      decoration: const InputDecoration(
                        labelText: 'Backup file path',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('backup_passphrase_field'),
                      controller: passphraseController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Passphrase',
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  key: Key(
                    isExport
                        ? 'backup_export_submit_btn'
                        : 'backup_restore_submit_btn',
                  ),
                  onPressed: submitting
                      ? null
                      : () async {
                          final path = pathController.text.trim();
                          final pass = passphraseController.text;
                          if (path.isEmpty || pass.isEmpty) return;

                          if (!isExport) {
                            final confirmed = await showDialog<bool>(
                              context: dialogContext,
                              builder: (BuildContext confirmCtx) {
                                return AlertDialog(
                                  key: const Key('you_restore_confirm_dialog'),
                                  title: const Text('Replace local records?'),
                                  content: const Text(
                                    'Restoring this backup will replace your current '
                                    'local records once the archive passes decryption '
                                    'and integrity checks. If validation fails, your '
                                    'current records remain untouched.',
                                  ),
                                  actions: <Widget>[
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(confirmCtx).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      key: const Key('you_restore_confirm_btn'),
                                      onPressed: () =>
                                          Navigator.of(confirmCtx).pop(true),
                                      child: const Text('Restore Now'),
                                    ),
                                  ],
                                );
                              },
                            );
                            if (confirmed != true || !dialogContext.mounted) {
                              return;
                            }
                          }

                          setModalState(() => submitting = true);
                          if (isExport) {
                            await state.exportEncryptedBackup(
                              outputPath: path,
                              passphrase: pass,
                            );
                          } else {
                            await state.restoreEncryptedBackup(
                              archivePath: path,
                              passphrase: pass,
                            );
                          }
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  child: Text(isExport ? 'Export' : 'Restore'),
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

    final tokens = BadyetPaperTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final displayNameText =
        state.displayName.isEmpty ? 'Your Name' : state.displayName;

    return ListView(
      key: const Key('you_screen_list'),
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        CommittedRevisionTag(
          key: const Key('you_revision_tag'),
          committedRevision: bundle.committedRevision,
        ),
        // 1. Identity Header (CR-2)
        PaperCard(
          key: const Key('you_identity_header'),
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      displayNameText,
                      key: const Key('you_display_name'),
                      style: textTheme.headlineSmall?.copyWith(
                        color: tokens.primaryInk,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('you_edit_name_btn'),
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: tokens.mutedInk,
                    ),
                    tooltip: 'Edit display name',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _showPersonalNameDialog(context),
                  ),
                ],
              ),
              if (state.journalingSinceLabel != null)
                Text(
                  'Journaling since ${state.journalingSinceLabel}',
                  key: const Key('you_journaling_since'),
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedInk,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // 2. Your Money (Accounts, Income Sources, Budget Cycle) (CR-2, CR-3)
        PaperCard(
          key: const Key('you_your_money_section'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Your Money', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              for (final acc in bundle.replay.accountsById.values) ...<Widget>[
                KeyValueRow(
                  label: acc.accountName,
                  value: acc.derivedBalance.formatPhp(),
                  bold: true,
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            'Include in Safe-to-Spend',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Switch(
                          key: Key('you_eligibility_switch_${acc.accountId}'),
                          value: acc.isEligible,
                          onChanged: state.isReadOnlyRecovery
                              ? null
                              : (bool nextEligible) =>
                                  _confirmAndChangeEligibility(
                                    context,
                                    account: acc,
                                    nextEligible: nextEligible,
                                  ),
                        ),
                      ],
                    ),
                    TextButton(
                      key: Key('you_balance_check_${acc.accountId}'),
                      onPressed: state.isReadOnlyRecovery
                          ? null
                          : () => _showBalanceCheckDialog(
                                context,
                                account: acc,
                              ),
                      child: const Text('Balance check'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              const SizedBox(height: 4),
              OutlinedButton(
                onPressed: state.isReadOnlyRecovery
                    ? null
                    : () => _showOpenAccountDialog(context),
                child: const Text('Add Account'),
              ),
              const SizedBox(height: 16),
              Divider(color: tokens.rulingColor),
              const SizedBox(height: 16),
              Text('Income Sources', style: textTheme.titleSmall),
              const SizedBox(height: 6),
              if (bundle.snapshot.incomeSources.isEmpty)
                Text(
                  'No income sources saved yet.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              else
                for (final src in bundle.snapshot.incomeSources)
                  KeyValueRow(
                    label: src.name,
                    subtitle: src.expectedFrequency == null ||
                            src.expectedFrequency!.isEmpty
                        ? 'Expected (non-cash)'
                        : '${src.expectedFrequency} • Expected (non-cash)',
                    value: src.expectedAmount == null
                        ? 'Variable'
                        : src.expectedAmount!.formatPhp(),
                  ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: state.isReadOnlyRecovery
                    ? null
                    : () => _showCreateIncomeSourceDialog(context),
                child: const Text('Add Income Source'),
              ),
              const SizedBox(height: 16),
              Divider(color: tokens.rulingColor),
              const SizedBox(height: 16),
              Column(
                key: const Key('you_budget_cycle_section'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Budget Cycle', style: textTheme.titleSmall),
                  const SizedBox(height: 6),
                  Text(
                    bundle.snapshot.financialRhythms.isEmpty
                        ? 'Monthly (1st to end of month)'
                        : _formatBudgetCycle(
                            bundle.snapshot.financialRhythms.last,
                          ),
                    key: const Key('you_budget_cycle_summary'),
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    key: const Key('you_set_cycle_btn'),
                    onPressed: state.isReadOnlyRecovery
                        ? null
                        : () => _showConfigureRhythmDialog(context),
                    child: const Text('Set Cycle'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // 3. Paper Theme (standalone borderless group) (CR-2)
        PaperCard(
          key: const Key('you_paper_theme_section'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Paper Theme', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              Column(
                key: const Key('you_paper_theme_switcher'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final style in const <BadyetPaperStyle>[
                    BadyetPaperStyle.illustrationWhite,
                    BadyetPaperStyle.illustrationDark,
                    BadyetPaperStyle.yellowPad,
                    BadyetPaperStyle.graphPaper,
                  ]) ...<Widget>[
                    _PaperThemeRow(
                      style: style,
                      isSelected: state.paperStyle == style,
                      onTap: () => state.setPaperStyle(style),
                    ),
                    const SizedBox(height: 8),
                  ],
                  _StickyNotesThemeGroup(
                    activeStyle: state.paperStyle,
                    onSelectStyle: state.setPaperStyle,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // 4. Backup & Recovery (standalone borderless group) (CR-2)
        PaperCard(
          key: const Key('you_backup_section'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Backup & Recovery', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (state.isReadOnlyRecovery) ...<Widget>[
                const KeyValueRow(
                  label: 'Database mode',
                  value: 'Read-Only Recovery',
                ),
                KeyValueRow(
                  label: 'Schema version',
                  value: 'v${state.database.schemaVersion}',
                ),
                const SizedBox(height: 4),
              ] else ...<Widget>[
                Text(
                  'Your records stay on this device. Export an encrypted backup anytime.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  OutlinedButton(
                    key: const Key('you_export_backup_btn'),
                    onPressed: () =>
                        _showBackupRestoreDialog(context, isExport: true),
                    child: const Text('Export Backup'),
                  ),
                  OutlinedButton(
                    key: const Key('you_restore_backup_btn'),
                    onPressed: () =>
                        _showBackupRestoreDialog(context, isExport: false),
                    child: const Text('Restore Backup'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // 5. App (bottom borderless group) (CR-2, CR-4, CR-5)
        PaperCard(
          key: const Key('you_app_section'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('App', style: textTheme.titleMedium),
              const SizedBox(height: 4),
              ListTile(
                key: const Key('you_how_it_works_btn'),
                contentPadding: EdgeInsets.zero,
                title: const Text('How Bádyet works'),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _openHowBadyetWorks(context),
              ),
              Divider(color: tokens.rulingColor),
              ListTile(
                key: const Key('you_about_badyet_btn'),
                contentPadding: EdgeInsets.zero,
                title: const Text('About Bádyet'),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _showAboutBadyetDialog(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaperSwatchDot extends StatelessWidget {
  const _PaperSwatchDot({
    required this.tokens,
    required this.isSelected,
  });

  final BadyetPaperTokens tokens;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: tokens.paperColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isSelected ? tokens.primaryInk : tokens.rulingColor,
          width: isSelected ? 1.8 : 1.2,
        ),
      ),
      alignment: Alignment.center,
      child: isSelected
          ? Icon(
              Icons.check,
              size: 14,
              color: tokens.primaryInk,
            )
          : Container(
              width: 12,
              height: 1.5,
              color: tokens.primaryInk.withValues(alpha: 0.45),
            ),
    );
  }
}

class _PaperThemeRow extends StatelessWidget {
  const _PaperThemeRow({
    required this.style,
    required this.isSelected,
    required this.onTap,
  });

  final BadyetPaperStyle style;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeTokens = BadyetPaperTokens.of(context);
    final swatchTokens = BadyetPaperTokens.fromStyle(style);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${style.displayName} paper theme',
      child: InkWell(
        key: Key('paper_swatch_${style.storageKey}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? activeTokens.highlightWash : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? activeTokens.primaryInk
                  : activeTokens.rulingColor,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              _PaperSwatchDot(
                tokens: swatchTokens,
                isSelected: isSelected,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  style.displayName,
                  softWrap: true,
                  style: textTheme.bodyMedium?.copyWith(
                    color: isSelected
                        ? activeTokens.primaryInk
                        : activeTokens.secondaryInk,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (isSelected) ...<Widget>[
                const SizedBox(width: 8),
                Icon(
                  Icons.check,
                  size: 18,
                  color: activeTokens.primaryInk,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StickyNotesThemeGroup extends StatelessWidget {
  const _StickyNotesThemeGroup({
    required this.activeStyle,
    required this.onSelectStyle,
  });

  final BadyetPaperStyle activeStyle;
  final ValueChanged<BadyetPaperStyle> onSelectStyle;

  static const List<({BadyetPaperStyle style, String label})> _modes =
      <({BadyetPaperStyle style, String label})>[
    (style: BadyetPaperStyle.stickyPink, label: 'Pink'),
    (style: BadyetPaperStyle.stickyLavender, label: 'Lavender'),
    (style: BadyetPaperStyle.stickyMint, label: 'Mint'),
  ];

  bool get _isAnyStickyActive =>
      activeStyle == BadyetPaperStyle.stickyPink ||
      activeStyle == BadyetPaperStyle.stickyLavender ||
      activeStyle == BadyetPaperStyle.stickyMint;

  @override
  Widget build(BuildContext context) {
    final activeTokens = BadyetPaperTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final previewTokens = BadyetPaperTokens.fromStyle(
      _isAnyStickyActive ? activeStyle : BadyetPaperStyle.stickyPink,
    );

    return Container(
      key: const Key('paper_group_sticky_notes'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color:
            _isAnyStickyActive ? activeTokens.highlightWash : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _isAnyStickyActive
              ? activeTokens.primaryInk
              : activeTokens.rulingColor,
          width: _isAnyStickyActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _PaperSwatchDot(
                tokens: previewTokens,
                isSelected: _isAnyStickyActive,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Sticky Notes',
                  softWrap: true,
                  style: textTheme.bodyMedium?.copyWith(
                    color: _isAnyStickyActive
                        ? activeTokens.primaryInk
                        : activeTokens.secondaryInk,
                    fontWeight:
                        _isAnyStickyActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (_isAnyStickyActive) ...<Widget>[
                const SizedBox(width: 8),
                Icon(
                  Icons.check,
                  size: 18,
                  color: activeTokens.primaryInk,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final mode in _modes)
                _StickyModeChip(
                  style: mode.style,
                  label: mode.label,
                  isSelected: activeStyle == mode.style,
                  onTap: () => onSelectStyle(mode.style),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StickyModeChip extends StatelessWidget {
  const _StickyModeChip({
    required this.style,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final BadyetPaperStyle style;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeTokens = BadyetPaperTokens.of(context);
    final swatchTokens = BadyetPaperTokens.fromStyle(style);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Sticky Notes $label paper theme',
      child: InkWell(
        key: Key('paper_swatch_${style.storageKey}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? activeTokens.paperColor.withValues(alpha: 0.75)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? activeTokens.primaryInk
                  : activeTokens.rulingColor,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _PaperSwatchDot(
                tokens: swatchTokens,
                isSelected: isSelected,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  softWrap: true,
                  style: textTheme.bodySmall?.copyWith(
                    color: isSelected
                        ? activeTokens.primaryInk
                        : activeTokens.secondaryInk,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
