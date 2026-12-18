import 'package:material_ui/material_ui.dart';

import '../../application/application.dart';
import '../../domain/domain.dart';
import '../state/badyet_app_state.dart';
import '../theme/badyet_paper_theme.dart';
import '../widgets/form_dialog_host.dart';
import '../widgets/money_input_field.dart';
import '../widgets/status_banners.dart';

/// You destination: "How is my money life configured?" (§3).
///
/// Sections: Your Money (accounts, eligibility, income sources), Commitments
/// (obligations, liabilities), Financial Rhythm, Personal, and Backup & Recovery.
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

  Future<void> _showRecognizeDebtDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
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
            final principalController = controllers[1];
            return AlertDialog(
              title: const Text('Recognize Opening Debt'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextFormField(
                        controller: nameController,
                        decoration:
                            const InputDecoration(labelText: 'Debt / Loan name'),
                        validator: (String? v) =>
                            (v ?? '').trim().isEmpty ? 'Enter a name.' : null,
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        controller: principalController,
                        labelText: 'Opening principal (PHP)',
                        helperText: 'Records debt principal without creating cash.',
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
                          final amt =
                              MoneyInputField.tryParse(principalController.text);
                          if (amt == null) return;
                          setModalState(() => submitting = true);
                          await state.submitCommand(
                            RecognizeOpeningDebtCommand(
                              commandId: commandId,
                              name: nameController.text.trim(),
                              openingPrincipal: amt,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                            ),
                            successMessage: 'Opening debt recorded.',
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

  Future<void> _showCreateObligationDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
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
            final amountController = controllers[1];
            return AlertDialog(
              title: const Text('Add Bill / Obligation'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Obligation name',
                          helperText: 'Example: Rent, Meralco, Padala',
                        ),
                        validator: (String? v) =>
                            (v ?? '').trim().isEmpty ? 'Enter a name.' : null,
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        controller: amountController,
                        labelText: 'Due amount (PHP)',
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
                          final amt =
                              MoneyInputField.tryParse(amountController.text);
                          if (amt == null) return;
                          setModalState(() => submitting = true);
                          await state.submitCommand(
                            CreateObligationCommand(
                              commandId: commandId,
                              name: nameController.text.trim(),
                              amount: amt,
                              schedule: RecurrenceSchedule(
                                frequency: RecurrenceFrequency.monthly,
                                anchorDate: state.evaluationDate,
                                nominalDay1: state.evaluationDate.day,
                              ),
                              timezone: state.timezone,
                              materializeCount: 2,
                            ),
                            successMessage: 'Obligation created.',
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
              title: const Text('Configure Financial Rhythm'),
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
                          const InputDecoration(labelText: 'Payday 1 (1..31)'),
                    ),
                    if (frequency ==
                        RecurrenceFrequency.twiceMonthly) ...<Widget>[
                      const SizedBox(height: 12),
                      TextField(
                        controller: day2Controller,
                        decoration:
                            const InputDecoration(labelText: 'Payday 2 (1..31)'),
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
                                    ? 'Paydays $d1 & $d2'
                                    : 'Monthly day $d1',
                                schedule: schedule,
                                timezone: state.timezone,
                              ),
                              successMessage: 'Financial rhythm saved.',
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
                  child: const Text('Save Rhythm'),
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
                      controller: pathController,
                      decoration: const InputDecoration(
                        labelText: 'Archive file path',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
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
                  onPressed: submitting
                      ? null
                      : () async {
                          final path = pathController.text.trim();
                          final pass = passphraseController.text;
                          if (path.isEmpty || pass.isEmpty) return;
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

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      key: const Key('you_screen_list'),
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text('You', style: textTheme.headlineSmall),
        const SizedBox(height: 4),
        RevisionBadge(
          key: const Key('you_revision_badge'),
          committedRevision: bundle.committedRevision,
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Your Money', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final acc in bundle.replay.accountsById.values) ...<Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(acc.accountName, style: textTheme.bodyMedium),
                        Text(
                          '${acc.derivedBalance.formatPhp()} • ${acc.isEligible ? 'Eligible' : 'Restricted'}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: acc.isEligible,
                      onChanged: state.isReadOnlyRecovery
                          ? null
                          : (bool nextEligible) => state.submitCommand(
                                ChangeAccountEligibilityCommand(
                                  commandId: state.nextCommandId(),
                                  accountId: acc.accountId,
                                  isEligible: nextEligible,
                                  effectiveLocalDate: state.evaluationDate,
                                  timezone: state.timezone,
                                  reason: nextEligible
                                      ? 'Marked eligible in You'
                                      : 'Restricted in You',
                                ),
                                successMessage: nextEligible
                                    ? '${acc.accountName} marked eligible.'
                                    : '${acc.accountName} marked restricted.',
                              ),
                    ),
                  ],
                ),
                const Divider(),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  OutlinedButton(
                    onPressed: state.isReadOnlyRecovery
                        ? null
                        : () => _showOpenAccountDialog(context),
                    child: const Text('Add Account'),
                  ),
                  OutlinedButton(
                    onPressed: state.isReadOnlyRecovery
                        ? null
                        : () => _showCreateIncomeSourceDialog(context),
                    child: const Text('Add Income Source'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Commitments', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              KeyValueRow(
                label: 'Total outstanding debt',
                value: bundle.debt.totalOutstandingDebt.formatPhp(),
              ),
              KeyValueRow(
                label: 'Active obligations',
                value: '${bundle.snapshot.obligationTemplates.length}',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  OutlinedButton(
                    onPressed: state.isReadOnlyRecovery
                        ? null
                        : () => _showCreateObligationDialog(context),
                    child: const Text('Add Bill'),
                  ),
                  OutlinedButton(
                    onPressed: state.isReadOnlyRecovery
                        ? null
                        : () => _showRecognizeDebtDialog(context),
                    child: const Text('Add Debt'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Financial Rhythm', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                bundle.snapshot.financialRhythms.isEmpty
                    ? 'Not configured (defaulting to monthly calendar window).'
                    : '${bundle.snapshot.financialRhythms.last.name} (rev ${bundle.snapshot.financialRhythms.last.scheduleRevision})',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: state.isReadOnlyRecovery
                    ? null
                    : () => _showConfigureRhythmDialog(context),
                child: const Text('Configure Paydays'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Personal', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              KeyValueRow(
                label: 'Display name',
                value: state.displayName.isEmpty ? 'Not set' : state.displayName,
              ),
              OutlinedButton(
                onPressed: () => _showPersonalNameDialog(context),
                child: const Text('Edit Name'),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              Text('Paper Theme', style: textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                key: const Key('you_paper_theme_switcher'),
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final style in BadyetPaperStyle.values)
                    _PaperThemeSwatch(
                      style: style,
                      isSelected: state.paperStyle == style,
                      onTap: () => state.setPaperStyle(style),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Backup & Recovery', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              KeyValueRow(
                label: 'Database mode',
                value: state.isReadOnlyRecovery
                    ? 'Read-Only Recovery'
                    : 'Read-Write',
              ),
              KeyValueRow(
                label: 'Schema version',
                value: 'v${state.database.schemaVersion}',
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  OutlinedButton(
                    onPressed: () =>
                        _showBackupRestoreDialog(context, isExport: true),
                    child: const Text('Export Backup'),
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        _showBackupRestoreDialog(context, isExport: false),
                    child: const Text('Restore Backup'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaperThemeSwatch extends StatelessWidget {
  const _PaperThemeSwatch({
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: swatchTokens.paperColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected
                        ? swatchTokens.primaryInk
                        : swatchTokens.rulingColor,
                    width: isSelected ? 1.8 : 1.2,
                  ),
                ),
                alignment: Alignment.center,
                child: isSelected
                    ? Icon(
                        Icons.check,
                        size: 14,
                        color: swatchTokens.primaryInk,
                      )
                    : Container(
                        width: 12,
                        height: 1.5,
                        color: swatchTokens.primaryInk.withValues(alpha: 0.45),
                      ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  style.displayName,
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
