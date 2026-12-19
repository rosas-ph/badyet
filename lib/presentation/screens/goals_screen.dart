import 'package:material_ui/material_ui.dart';

import '../../application/application.dart';
import '../../engines/engines.dart';
import '../state/badyet_app_state.dart';
import '../widgets/form_dialog_host.dart';
import '../widgets/money_input_field.dart';
import '../widgets/status_banners.dart';

/// Goals destination: "What am I saving for and where is it?" (§3).
///
/// Renders derived fund allocations, targets, and per-account placements from
/// [FundingProjectionEngine] at the active revision. Clearly distinguishes
/// funding movements (zero cash effect) from actual cash transfers (OD-05).
class GoalsScreen extends StatelessWidget {
  const GoalsScreen({
    required this.state,
    super.key,
  });

  final BadyetAppState state;

  Future<void> _showActionableNotice(
    BuildContext context, {
    required Key dialogKey,
    required String title,
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          key: dialogKey,
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDialogError(BuildContext context, String message) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        key: const Key('dialog_error_message'),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  Future<void> _showCreateFundDialog(BuildContext context) async {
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
            final nameController = controllers[0];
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
              title: const Text('Create Savings Fund'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TextFormField(
                        key: const Key('fund_name_field'),
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Fund purpose',
                          helperText: 'Example: Emergency Fund, Tuition, Travel',
                        ),
                        validator: (String? v) => (v ?? '').trim().isEmpty
                            ? 'Enter a fund purpose.'
                            : null,
                      ),
                      if (dialogError != null)
                        _buildDialogError(ctx, dialogError!),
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
                  key: const Key('fund_save_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final name = nameController.text.trim();
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final result = await state.submitCommand(
                            CreateFundCommand(
                              commandId: commandId,
                              name: name,
                            ),
                            successMessage: 'Savings fund "$name" created.',
                          );
                          if (!dialogContext.mounted) return;
                          if (result != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Unable to create savings fund.';
                            });
                          }
                        },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showSetTargetDialog(
    BuildContext context,
    SavingsFundProjection fund,
  ) async {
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
            final amountController = controllers[0];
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
              title: Text('Set Target — ${fund.name}'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      MoneyInputField(
                        key: const Key('set_target_amount_field'),
                        controller: amountController,
                        labelText: 'Target amount (PHP)',
                      ),
                      if (dialogError != null)
                        _buildDialogError(ctx, dialogError!),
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
                  key: const Key('set_target_submit_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amount =
                              MoneyInputField.tryParse(amountController.text);
                          if (amount == null) return;
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final result = await state.submitCommand(
                            SetTargetCommand(
                              commandId: commandId,
                              fundId: fund.fundId,
                              targetAmount: amount,
                            ),
                            successMessage: 'Target updated.',
                          );
                          if (!dialogContext.mounted) return;
                          if (result != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Unable to update target.';
                            });
                          }
                        },
                  child: const Text('Save Target'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showAllocateOrReleaseDialog(
    BuildContext context, {
    required SavingsFundProjection fund,
    required bool isAllocate,
  }) async {
    final bundle = state.bundle;
    if (bundle == null || bundle.snapshot.accounts.isEmpty) {
      await _showActionableNotice(
        context,
        dialogKey: const Key('goals_no_eligible_accounts_dialog'),
        title: 'No Accounts Available',
        message: 'Add an eligible account in You > Your Money first.',
      );
      return;
    }

    final accounts = isAllocate
        ? bundle.snapshot.accounts.where((a) => a.isEligible).toList()
        : bundle.snapshot.accounts
            .where((a) => fund.allocatedOnAccount(a.id).isPositive)
            .toList();
    if (accounts.isEmpty) {
      await _showActionableNotice(
        context,
        dialogKey: Key(
          isAllocate
              ? 'goals_no_eligible_accounts_dialog'
              : 'goals_no_allocated_accounts_dialog',
        ),
        title: isAllocate ? 'No Eligible Accounts' : 'Nothing to Release',
        message: isAllocate
            ? 'No eligible account is available to back savings right now. '
                'Enable eligibility on an account in You > Your Money first.'
            : 'This fund currently has no allocated balance on any account.',
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    var accountId = accounts.first.id;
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
            final amountController = controllers[0];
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
              title: Text(
                isAllocate
                    ? 'Allocate Funding — ${fund.name}'
                    : 'Release Funding — ${fund.name}',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      DropdownButtonFormField<String>(
                        initialValue: accountId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Account'),
                        items: accounts
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a.id,
                                child: Text(
                                  a.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) {
                            onInputChanged();
                            setModalState(() => accountId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        key: Key(
                          isAllocate
                              ? 'allocate_amount_field'
                              : 'release_amount_field',
                        ),
                        controller: amountController,
                        labelText: 'Amount (PHP)',
                        helperText:
                            'Zero cash effect — updates protection claim only.',
                      ),
                      if (dialogError != null)
                        _buildDialogError(ctx, dialogError!),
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
                  key: Key(
                    isAllocate
                        ? 'allocate_submit_button'
                        : 'release_submit_button',
                  ),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amount =
                              MoneyInputField.tryParse(amountController.text);
                          if (amount == null) return;
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final CommandResult? result;
                          if (isAllocate) {
                            result = await state.submitCommand(
                              AllocateFundingCommand(
                                commandId: commandId,
                                fundId: fund.fundId,
                                accountId: accountId,
                                amount: amount,
                                effectiveLocalDate: state.evaluationDate,
                                timezone: state.timezone,
                              ),
                              successMessage:
                                  'Allocated ${amount.formatPhp()} to ${fund.name}.',
                            );
                          } else {
                            result = await state.submitCommand(
                              ReleaseFundingCommand(
                                commandId: commandId,
                                fundId: fund.fundId,
                                accountId: accountId,
                                amount: amount,
                                effectiveLocalDate: state.evaluationDate,
                                timezone: state.timezone,
                              ),
                              successMessage:
                                  'Released ${amount.formatPhp()} from ${fund.name}.',
                            );
                          }
                          if (!dialogContext.mounted) return;
                          if (result != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Funding update could not be completed.';
                            });
                          }
                        },
                  child: Text(isAllocate ? 'Allocate' : 'Release'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showMoveBetweenFundsDialog(BuildContext context) async {
    final bundle = state.bundle;
    if (bundle == null ||
        bundle.snapshot.savingsFunds.length < 2 ||
        bundle.snapshot.accounts.isEmpty) {
      return;
    }

    final formKey = GlobalKey<FormState>();
    var fromFundId = bundle.snapshot.savingsFunds[0].id;
    var toFundId = bundle.snapshot.savingsFunds[1].id;
    var accountId = bundle.snapshot.accounts.first.id;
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
            final amountController = controllers[0];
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
              title: const Text('Move Purpose Between Funds'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      DropdownButtonFormField<String>(
                        initialValue: fromFundId,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'From fund'),
                        items: bundle.snapshot.savingsFunds
                            .map(
                              (f) => DropdownMenuItem<String>(
                                value: f.id,
                                child: Text(
                                  f.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) {
                            onInputChanged();
                            setModalState(() => fromFundId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: toFundId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'To fund'),
                        items: bundle.snapshot.savingsFunds
                            .map(
                              (f) => DropdownMenuItem<String>(
                                value: f.id,
                                child: Text(
                                  f.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) {
                            onInputChanged();
                            setModalState(() => toFundId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: accountId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Account placement',
                        ),
                        items: bundle.snapshot.accounts
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a.id,
                                child: Text(
                                  a.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) {
                            onInputChanged();
                            setModalState(() => accountId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        key: const Key('move_fund_amount_field'),
                        controller: amountController,
                        labelText: 'Amount (PHP)',
                        helperText:
                            'Reassigns purpose on same account; zero cash effect.',
                      ),
                      if (dialogError != null)
                        _buildDialogError(ctx, dialogError!),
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
                  key: const Key('move_fund_submit_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amount =
                              MoneyInputField.tryParse(amountController.text);
                          if (amount == null) return;
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final result = await state.submitCommand(
                            MoveFundingBetweenFundsCommand(
                              commandId: commandId,
                              fromFundId: fromFundId,
                              toFundId: toFundId,
                              accountId: accountId,
                              amount: amount,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                            ),
                            successMessage:
                                'Moved ${amount.formatPhp()} between funds.',
                          );
                          if (!dialogContext.mounted) return;
                          if (result != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Unable to move funding between funds.';
                            });
                          }
                        },
                  child: const Text('Move Purpose'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showReassignAccountDialog(BuildContext context) async {
    final bundle = state.bundle;
    if (bundle == null ||
        bundle.snapshot.savingsFunds.isEmpty ||
        bundle.snapshot.accounts.length < 2) {
      return;
    }

    final eligibleDestinations =
        bundle.snapshot.accounts.where((a) => a.isEligible).toList();
    if (eligibleDestinations.isEmpty) {
      await _showActionableNotice(
        context,
        dialogKey: const Key('goals_no_eligible_accounts_dialog'),
        title: 'No Eligible Destination Account',
        message: 'Reassigning funding requires at least one eligible '
            'destination account. Enable eligibility in You > Your Money first.',
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    var fundId = bundle.snapshot.savingsFunds.first.id;
    var fromAccId = bundle.snapshot.accounts.first.id;
    var toAccId = eligibleDestinations
        .firstWhere(
          (a) => a.id != fromAccId,
          orElse: () => eligibleDestinations.first,
        )
        .id;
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
            final amountController = controllers[0];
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
              title: const Text('Reassign Funding Placement'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      DropdownButtonFormField<String>(
                        initialValue: fundId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Fund'),
                        items: bundle.snapshot.savingsFunds
                            .map(
                              (f) => DropdownMenuItem<String>(
                                value: f.id,
                                child: Text(
                                  f.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) {
                            onInputChanged();
                            setModalState(() => fundId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: fromAccId,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'From account'),
                        items: bundle.snapshot.accounts
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a.id,
                                child: Text(
                                  a.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) {
                            onInputChanged();
                            setModalState(() => fromAccId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: toAccId,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'To account'),
                        items: eligibleDestinations
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a.id,
                                child: Text(
                                  a.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) {
                            onInputChanged();
                            setModalState(() => toAccId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        key: const Key('reassign_amount_field'),
                        controller: amountController,
                        labelText: 'Amount (PHP)',
                        helperText:
                            'Moves claim placement only; does not transfer cash.',
                      ),
                      if (dialogError != null)
                        _buildDialogError(ctx, dialogError!),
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
                  key: const Key('reassign_submit_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amount =
                              MoneyInputField.tryParse(amountController.text);
                          if (amount == null) return;
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final result = await state.submitCommand(
                            ReassignFundingAccountCommand(
                              commandId: commandId,
                              fundId: fundId,
                              fromAccountId: fromAccId,
                              toAccountId: toAccId,
                              amount: amount,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                            ),
                            successMessage:
                                'Reassigned ${amount.formatPhp()} claim placement.',
                          );
                          if (!dialogContext.mounted) return;
                          if (result != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Unable to reassign funding placement.';
                            });
                          }
                        },
                  child: const Text('Reassign'),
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
    final accountsById = <String, String>{
      for (final a in bundle.snapshot.accounts) a.id: a.name,
    };

    return ListView(
      key: const Key('goals_screen_list'),
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text('Goals', style: textTheme.headlineSmall),
        CommittedRevisionTag(
          key: const Key('goals_revision_tag'),
          committedRevision: bundle.committedRevision,
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Protected Savings Summary',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              KeyValueRow(
                label: 'Total allocated',
                value: bundle.funding.totalAllocated.formatPhp(),
                bold: true,
              ),
              KeyValueRow(
                label: 'On eligible accounts (F)',
                value: bundle.funding.totalEligibleFundClaims.formatPhp(),
              ),
              if (!bundle.funding.totalIneligibleFundClaims.isZero)
                KeyValueRow(
                  label: 'On restricted accounts',
                  value: bundle.funding.totalIneligibleFundClaims.formatPhp(),
                  valueColor: colorScheme.tertiary,
                ),
              const SizedBox(height: 4),
              Text(
                'Funding claims organize existing cash without moving money between accounts.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            FilledButton.tonalIcon(
              key: const Key('goals_new_fund_btn'),
              onPressed: state.isReadOnlyRecovery
                  ? null
                  : () => _showCreateFundDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('New Fund'),
            ),
            if (bundle.snapshot.savingsFunds.length >= 2)
              OutlinedButton(
                key: const Key('goals_move_purpose_btn'),
                onPressed: state.isReadOnlyRecovery
                    ? null
                    : () => _showMoveBetweenFundsDialog(context),
                child: const Text('Move Purpose'),
              ),
            if (bundle.snapshot.savingsFunds.isNotEmpty &&
                bundle.snapshot.accounts.length >= 2)
              OutlinedButton(
                key: const Key('goals_reassign_account_btn'),
                onPressed: state.isReadOnlyRecovery
                    ? null
                    : () => _showReassignAccountDialog(context),
                child: const Text('Reassign Account'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (bundle.funding.fundsById.isEmpty)
          PaperCard(
            child: Text(
              'No savings funds yet. Create a fund to protect existing cash for a specific purpose.',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final fund in bundle.funding.fundsById.values) ...<Widget>[
            PaperCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  KeyValueRow(
                    label: fund.name,
                    subtitle: fund.activeTarget == null
                        ? 'No target set'
                        : 'Target ${fund.activeTarget!.targetAmount.formatPhp()}'
                            '${fund.activeTarget!.targetLocalDate == null ? '' : ' by ${fund.activeTarget!.targetLocalDate}'}',
                    value: fund.totalAllocated.formatPhp(),
                    bold: true,
                  ),
                  if (fund.allocatedByAccountId.isNotEmpty) ...<Widget>[
                    const Divider(),
                    for (final entry in fund.allocatedByAccountId.entries)
                      KeyValueRow(
                        label: accountsById[entry.key] ?? entry.key,
                        value: entry.value.formatPhp(),
                      ),
                  ],
                  if (!state.isReadOnlyRecovery) ...<Widget>[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        OutlinedButton(
                          key: Key('goals_allocate_${fund.fundId}'),
                          onPressed: () => _showAllocateOrReleaseDialog(
                            context,
                            fund: fund,
                            isAllocate: true,
                          ),
                          child: const Text('Allocate'),
                        ),
                        if (fund.totalAllocated.isPositive)
                          OutlinedButton(
                            key: Key('goals_release_${fund.fundId}'),
                            onPressed: () => _showAllocateOrReleaseDialog(
                              context,
                              fund: fund,
                              isAllocate: false,
                            ),
                            child: const Text('Release'),
                          ),
                        TextButton(
                          key: Key('goals_set_target_${fund.fundId}'),
                          onPressed: () => _showSetTargetDialog(context, fund),
                          child: const Text('Set Target'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}
