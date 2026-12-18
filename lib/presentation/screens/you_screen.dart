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
        CommittedRevisionTag(
          key: const Key('you_revision_tag'),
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
