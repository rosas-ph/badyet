import 'package:material_ui/material_ui.dart';

import '../../application/application.dart';
import '../../domain/domain.dart';
import '../../engines/engines.dart';
import '../state/badyet_app_state.dart';
import '../theme/badyet_paper_theme.dart';
import '../widgets/date_formatting.dart';
import '../widgets/form_dialog_host.dart';
import '../widgets/ledger_dialogs.dart';
import '../widgets/money_input_field.dart';
import '../widgets/paper_components.dart';
import '../widgets/status_banners.dart';

/// Spending destination: "Where did it go?" (§3, RC-2 IA).
///
/// Split into two inline tabs:
/// - **Tab 1: Daily Expenses** — strictly actual net ordinary expenditure from
///   [SpendingProjectionEngine] (Essential, Non-Essential, and Padala separately).
///   Unpaid bills and debt principal never mix into Tab 1 totals (I-05, I-07).
/// - **Tab 2: Commitments** — bills, reservations (set-aside), bill payments,
///   and debt liabilities/repayments.
class SpendingScreen extends StatelessWidget {
  const SpendingScreen({
    required this.state,
    this.showBottomActions = true,
    super.key,
  });

  final BadyetAppState state;
  final bool showBottomActions;

  static String _formatEditablePhp(Money money) {
    final absCentavos = money.centavos.abs();
    final pesos = absCentavos ~/ 100;
    final cents = (absCentavos % 100).toString().padLeft(2, '0');
    return '${money.isNegative ? '-' : ''}$pesos.$cents';
  }

  Widget _buildDialogError(BuildContext context, String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        key: const Key('dialog_error_message'),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }

  Future<void> _showActionableNotice(
    BuildContext context, {
    required Key dialogKey,
    required String title,
    required String message,
  }) async {
    await showPaperDialog<void>(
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

  Future<void> _showCategoriesSheet(BuildContext context) async {
    await showPaperModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return ListenableBuilder(
          listenable: state,
          builder: (BuildContext ctx, Widget? _) {
            final bundle = state.bundle;
            final categories =
                bundle?.snapshot.spendingCategories ??
                const <SpendingCategoryRecord>[];
            final essential =
                categories.where((c) => c.isEssential).toList();
            final nonEssential =
                categories.where((c) => !c.isEssential).toList();
            final textTheme = Theme.of(ctx).textTheme;
            final colorScheme = Theme.of(ctx).colorScheme;

            return SafeArea(
              child: Padding(
                key: const Key('spending_categories_sheet'),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.72,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          Text('Spending Categories', style: textTheme.titleLarge),
                          PaperInkButton(
                            key: const Key('spending_add_category_btn'),
                            label: 'Add Category',
                            icon: Icons.add,
                            variant: PaperButtonVariant.secondary,
                            onPressed: state.isReadOnlyRecovery
                                ? null
                                : () => _showCreateCategoryDialog(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (categories.isEmpty)
                        Text(
                          'No spending categories yet.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        )
                      else
                        Flexible(
                          child: ListView(
                            shrinkWrap: true,
                            children: <Widget>[
                              if (essential.isNotEmpty) ...<Widget>[
                                Text('Essential', style: textTheme.titleSmall),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: <Widget>[
                                    for (final c in essential)
                                      Chip(
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        label: Text(c.name),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (nonEssential.isNotEmpty) ...<Widget>[
                                Text(
                                  'Non-Essential',
                                  style: textTheme.titleSmall,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: <Widget>[
                                    for (final c in nonEssential)
                                      Chip(
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        label: Text(c.name),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showCreateCategoryDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    var isEssential = false;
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
              title: const Text('New Spending Category'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TextFormField(
                        key: const Key('category_name_field'),
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Category name',
                          helperText: 'Example: Groceries, Transport, Padala',
                          helperMaxLines: 2,
                        ),
                        validator: (String? v) => (v ?? '').trim().isEmpty
                            ? 'Enter a category name.'
                            : null,
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: isEssential,
                        onChanged: (bool? v) {
                          onInputChanged();
                          setModalState(() => isEssential = v ?? false);
                        },
                        title: const Text('Essential spending'),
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
                  key: const Key('category_save_button'),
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
                          final res = await state.submitCommand(
                            CreateSpendingCategoryCommand(
                              commandId: commandId,
                              name: name,
                              isEssential: isEssential,
                            ),
                            successMessage: 'Category "$name" added.',
                          );
                          if (!dialogContext.mounted) return;
                          if (res != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Unable to add category.';
                            });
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

  Future<void> _showAddBillDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    var kind = ObligationKind.bill;
    var frequency = RecurrenceFrequency.monthly;
    var commandId = state.nextCommandId();
    var submitting = false;
    var hadFailure = false;
    String? dialogError;

    await showPaperDialog<void>(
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
              key: const Key('add_bill_dialog'),
              title: const Text('Add Bill / Commitment'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      TextFormField(
                        key: const Key('bill_name_field'),
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Bill name',
                          helperText: 'Example: Rent, Meralco, Internet, Padala',
                          helperMaxLines: 2,
                        ),
                        validator: (String? v) => (v ?? '').trim().isEmpty
                            ? 'Enter a bill name.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<ObligationKind>(
                        initialValue: kind,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Type'),
                        items: const <DropdownMenuItem<ObligationKind>>[
                          DropdownMenuItem(
                            value: ObligationKind.bill,
                            child: Text('Bill'),
                          ),
                          DropdownMenuItem(
                            value: ObligationKind.rent,
                            child: Text('Rent'),
                          ),
                          DropdownMenuItem(
                            value: ObligationKind.subscription,
                            child: Text('Subscription'),
                          ),
                          DropdownMenuItem(
                            value: ObligationKind.padala,
                            child: Text('Padala'),
                          ),
                          DropdownMenuItem(
                            value: ObligationKind.debtInstallment,
                            child: Text('Debt Installment'),
                          ),
                          DropdownMenuItem(
                            value: ObligationKind.other,
                            child: Text('Other'),
                          ),
                        ],
                        onChanged: (ObligationKind? v) {
                          if (v != null) {
                            onInputChanged();
                            setModalState(() => kind = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          PaperFilterChip(
                            label: 'Monthly',
                            selected: frequency == RecurrenceFrequency.monthly,
                            onSelected: () {
                              onInputChanged();
                              setModalState(
                                () => frequency = RecurrenceFrequency.monthly,
                              );
                            },
                          ),
                          PaperFilterChip(
                            label: 'One-time',
                            selected: frequency == RecurrenceFrequency.oneTime,
                            onSelected: () {
                              onInputChanged();
                              setModalState(
                                () => frequency = RecurrenceFrequency.oneTime,
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        key: const Key('bill_amount_field'),
                        controller: amountController,
                        labelText: 'Due amount (PHP)',
                        helperText: 'Creates a commitment only; zero cash effect.',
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
                  key: const Key('bill_save_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amt =
                              MoneyInputField.tryParse(amountController.text);
                          if (amt == null) return;
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final schedule = frequency == RecurrenceFrequency.monthly
                              ? RecurrenceSchedule(
                                  frequency: RecurrenceFrequency.monthly,
                                  anchorDate: state.evaluationDate,
                                  nominalDay1: state.evaluationDate.day,
                                )
                              : RecurrenceSchedule(
                                  frequency: RecurrenceFrequency.oneTime,
                                  anchorDate: state.evaluationDate,
                                );
                          final result = await state.submitCommand(
                            CreateObligationCommand(
                              commandId: commandId,
                              name: nameController.text.trim(),
                              kind: kind,
                              amount: amt,
                              schedule: schedule,
                              timezone: state.timezone,
                              materializeCount:
                                  frequency == RecurrenceFrequency.monthly ? 2 : 1,
                            ),
                            successMessage: 'Bill commitment added.',
                          );
                          if (!dialogContext.mounted) return;
                          if (result != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Unable to create bill.';
                            });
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

  Future<void> _showAddDebtDialog(BuildContext context) async {
    final bundle = state.bundle;
    if (bundle == null) return;

    final formKey = GlobalKey<FormState>();
    var isNewBorrowing = false;
    String? disburseAccountId;
    var commandId = state.nextCommandId();
    var submitting = false;
    var hadFailure = false;
    String? dialogError;

    await showPaperDialog<void>(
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
              title: const Text('Add Debt'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          PaperFilterChip(
                            key: const Key('debt_mode_opening'),
                            label: 'Existing Debt',
                            selected: !isNewBorrowing,
                            onSelected: () {
                              onInputChanged();
                              setModalState(() {
                                isNewBorrowing = false;
                                disburseAccountId = null;
                              });
                            },
                          ),
                          PaperFilterChip(
                            key: const Key('debt_mode_borrow'),
                            label: 'New Borrowing',
                            selected: isNewBorrowing,
                            onSelected: () {
                              onInputChanged();
                              setModalState(() => isNewBorrowing = true);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('debt_name_field'),
                        controller: nameController,
                        decoration:
                            const InputDecoration(labelText: 'Debt / Loan name'),
                        validator: (String? v) => (v ?? '').trim().isEmpty
                            ? 'Enter a debt name.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        key: const Key('debt_principal_field'),
                        controller: principalController,
                        labelText: 'Principal (PHP)',
                        helperText: isNewBorrowing
                            ? 'Increases debt; never counts as income.'
                            : 'Records existing principal without creating cash.',
                      ),
                      if (isNewBorrowing &&
                          bundle.snapshot.accounts.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String?>(
                          initialValue: disburseAccountId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Disburse to account (optional)',
                          ),
                          items: <DropdownMenuItem<String?>>[
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('No cash disbursement'),
                            ),
                            ...bundle.snapshot.accounts.map(
                              (a) => DropdownMenuItem<String?>(
                                value: a.id,
                                child: Text(
                                  a.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (String? v) {
                            onInputChanged();
                            setModalState(() => disburseAccountId = v);
                          },
                        ),
                      ],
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
                  key: const Key('debt_save_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amt = MoneyInputField.tryParse(
                            principalController.text,
                          );
                          if (amt == null) return;
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final CommandResult? result;
                          if (!isNewBorrowing) {
                            result = await state.submitCommand(
                              RecognizeOpeningDebtCommand(
                                commandId: commandId,
                                name: nameController.text.trim(),
                                openingPrincipal: amt,
                                effectiveLocalDate: state.evaluationDate,
                                timezone: state.timezone,
                              ),
                              successMessage: 'Opening debt recorded.',
                            );
                          } else {
                            result = await state.submitCommand(
                              BorrowMoneyCommand(
                                commandId: commandId,
                                name: nameController.text.trim(),
                                principal: amt,
                                disburseToAccountId: disburseAccountId,
                                effectiveLocalDate: state.evaluationDate,
                                timezone: state.timezone,
                              ),
                              successMessage:
                                  'Borrowing ${amt.formatPhp()} recorded.',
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
                                  'Unable to record debt.';
                            });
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

  Future<void> _showReserveOrReleaseDialog(
    BuildContext context, {
    required ObligationOccurrenceProjection occurrence,
    required String billName,
    required bool isReserve,
  }) async {
    final bundle = state.bundle;
    if (bundle == null) return;

    final accounts = isReserve
        ? bundle.snapshot.accounts.where((a) => a.isEligible).toList()
        : bundle.snapshot.accounts
            .where((a) => occurrence.reservedOnAccount(a.id).isPositive)
            .toList();
    if (accounts.isEmpty) {
      await _showActionableNotice(
        context,
        dialogKey: const Key('commitments_no_eligible_accounts_dialog'),
        title: isReserve ? 'No Eligible Accounts' : 'Nothing Set Aside',
        message: isReserve
            ? 'Setting aside money for a bill requires an eligible account. '
                'Include an account in Safe-to-Spend under You > Your Money first.'
            : 'This bill currently has no set-aside amount on any account.',
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    var accountId = accounts.first.id;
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
                isReserve ? 'Set Aside — $billName' : 'Release — $billName',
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
                          isReserve
                              ? 'commitment_reserve_amount_field'
                              : 'commitment_release_amount_field',
                        ),
                        controller: amountController,
                        labelText: 'Amount (PHP)',
                        helperText: isReserve
                            ? 'Reserves eligible cash for this bill; zero cash effect.'
                            : 'Releases reserved cash back to unassigned.',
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
                    isReserve
                        ? 'commitment_reserve_submit_button'
                        : 'commitment_release_submit_button',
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
                          if (isReserve) {
                            result = await state.submitCommand(
                              ReserveForObligationCommand(
                                commandId: commandId,
                                occurrenceId: occurrence.occurrenceId,
                                accountId: accountId,
                                amount: amount,
                                effectiveLocalDate: state.evaluationDate,
                                timezone: state.timezone,
                              ),
                              successMessage:
                                  'Set aside ${amount.formatPhp()} for $billName.',
                            );
                          } else {
                            result = await state.submitCommand(
                              ReleaseObligationReservationCommand(
                                commandId: commandId,
                                occurrenceId: occurrence.occurrenceId,
                                accountId: accountId,
                                amount: amount,
                                effectiveLocalDate: state.evaluationDate,
                                timezone: state.timezone,
                              ),
                              successMessage:
                                  'Released ${amount.formatPhp()} from $billName.',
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
                                  'Reservation update could not be completed.';
                            });
                          }
                        },
                  child: Text(isReserve ? 'Set Aside' : 'Release'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showPayBillDialog(
    BuildContext context, {
    required ObligationOccurrenceProjection occurrence,
    required String billName,
  }) async {
    final bundle = state.bundle;
    if (bundle == null || bundle.snapshot.accounts.isEmpty) return;

    final formKey = GlobalKey<FormState>();
    var accountId = bundle.snapshot.accounts.first.id;
    var commandId = state.nextCommandId();
    var submitting = false;
    var hadFailure = false;
    String? dialogError;

    await showPaperDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 1,
          initialTexts: <String>[_formatEditablePhp(occurrence.unpaidAmount)],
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
              title: Text('Pay $billName'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${BadyetDateFormatting.formatDueDate(occurrence.dueLocalDate, referenceYear: bundle.context.evaluationDate.year)} • '
                        '${occurrence.unpaidAmount.formatPhp()} remaining',
                        style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: accountId,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Paying account'),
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
                      TextFormField(
                        key: const Key('commitment_pay_amount_field'),
                        controller: amountController,
                        keyboardType: TextInputType.text,
                        decoration: InputDecoration(
                          labelText: 'Payment amount (PHP)',
                          helperText:
                              'Partial payments allowed up to ${occurrence.unpaidAmount.formatPhp()}.',
                          prefixText: '₱ ',
                        ),
                        validator: (String? value) {
                          final baseError =
                              MoneyInputField.validateInput(value);
                          if (baseError != null) return baseError;
                          final parsed = MoneyInputField.tryParse(value ?? '');
                          if (parsed != null &&
                              parsed > occurrence.unpaidAmount) {
                            return 'Amount cannot exceed remaining unpaid '
                                '(${occurrence.unpaidAmount.formatPhp()}).';
                          }
                          return null;
                        },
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
                  key: const Key('commitment_pay_submit_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amt =
                              MoneyInputField.tryParse(amountController.text);
                          if (amt == null || amt > occurrence.unpaidAmount) {
                            return;
                          }
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final result = await state.submitCommand(
                            PayObligationCommand(
                              commandId: commandId,
                              occurrenceId: occurrence.occurrenceId,
                              accountId: accountId,
                              paidAmount: amt,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                            ),
                            successMessage:
                                'Paid ${amt.formatPhp()} toward $billName.',
                          );
                          if (!dialogContext.mounted) return;
                          if (result != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Payment could not be completed.';
                            });
                          }
                        },
                  child: const Text('Pay'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showSelectAndPayBillDialog(BuildContext context) async {
    final bundle = state.bundle;
    if (bundle == null || bundle.snapshot.accounts.isEmpty) {
      await _showActionableNotice(
        context,
        dialogKey: const Key('commitments_no_accounts_dialog'),
        title: 'No Accounts Available',
        message: 'Add an account in You > Your Money before paying a bill.',
      );
      return;
    }

    final unpaidOccs = bundle.obligations.occurrencesById.values
        .where((o) => o.unpaidAmount.isPositive)
        .toList()
      ..sort((a, b) => a.dueLocalDate.compareTo(b.dueLocalDate));

    if (unpaidOccs.isEmpty) {
      await _showActionableNotice(
        context,
        dialogKey: const Key('commitments_no_unpaid_bills_dialog'),
        title: 'No Unpaid Bills',
        message: 'You have no unpaid bills right now. Tap Add Bill to add one.',
      );
      return;
    }

    final templatesById = <String, ObligationTemplateRecord>{
      for (final t in bundle.snapshot.obligationTemplates) t.id: t,
    };
    final refYear = bundle.context.evaluationDate.year;
    final formKey = GlobalKey<FormState>();
    var occId = unpaidOccs.first.occurrenceId;
    var accountId = bundle.snapshot.accounts.first.id;
    var commandId = state.nextCommandId();
    var submitting = false;
    var hadFailure = false;
    String? dialogError;

    await showPaperDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 1,
          initialTexts: <String>[
            _formatEditablePhp(unpaidOccs.first.unpaidAmount),
          ],
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final amountController = controllers[0];
            final selectedOcc = unpaidOccs.firstWhere(
              (o) => o.occurrenceId == occId,
              orElse: () => unpaidOccs.first,
            );
            final selectedBillName =
                templatesById[selectedOcc.templateId]?.name ??
                    selectedOcc.occurrenceKey;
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
              key: const Key('commitments_select_pay_bill_dialog'),
              title: const Text('Pay Bill'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      DropdownButtonFormField<String>(
                        key: const Key('commitment_pay_obligation_dropdown'),
                        initialValue: occId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Bill'),
                        items: unpaidOccs
                            .map((o) {
                              final name = templatesById[o.templateId]?.name ??
                                  o.occurrenceKey;
                              final due = BadyetDateFormatting.formatDueDate(
                                o.dueLocalDate,
                                referenceYear: refYear,
                              );
                              return DropdownMenuItem<String>(
                                value: o.occurrenceId,
                                child: Text(
                                  '$name • $due (${o.unpaidAmount.formatPhp()})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            })
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) {
                            final nextOcc = unpaidOccs.firstWhere(
                              (o) => o.occurrenceId == v,
                              orElse: () => unpaidOccs.first,
                            );
                            onInputChanged();
                            amountController.text =
                                _formatEditablePhp(nextOcc.unpaidAmount);
                            setModalState(() => occId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: accountId,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Paying account'),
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
                      TextFormField(
                        key: const Key('commitment_pay_amount_field'),
                        controller: amountController,
                        keyboardType: TextInputType.text,
                        decoration: InputDecoration(
                          labelText: 'Payment amount (PHP)',
                          helperText:
                              'Partial payments allowed up to ${selectedOcc.unpaidAmount.formatPhp()}.',
                          prefixText: '₱ ',
                        ),
                        validator: (String? value) {
                          final baseError =
                              MoneyInputField.validateInput(value);
                          if (baseError != null) return baseError;
                          final parsed = MoneyInputField.tryParse(value ?? '');
                          if (parsed != null &&
                              parsed > selectedOcc.unpaidAmount) {
                            return 'Amount cannot exceed remaining unpaid '
                                '(${selectedOcc.unpaidAmount.formatPhp()}).';
                          }
                          return null;
                        },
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
                  key: const Key('commitment_pay_submit_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amt =
                              MoneyInputField.tryParse(amountController.text);
                          if (amt == null || amt > selectedOcc.unpaidAmount) {
                            return;
                          }
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final result = await state.submitCommand(
                            PayObligationCommand(
                              commandId: commandId,
                              occurrenceId: selectedOcc.occurrenceId,
                              accountId: accountId,
                              paidAmount: amt,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                            ),
                            successMessage:
                                'Paid ${amt.formatPhp()} toward $selectedBillName.',
                          );
                          if (!dialogContext.mounted) return;
                          if (result != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Payment could not be completed.';
                            });
                          }
                        },
                  child: const Text('Pay'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showRepayDebtDialog(
    BuildContext context, {
    required LiabilityProjection liability,
  }) async {
    final bundle = state.bundle;
    if (bundle == null || bundle.snapshot.accounts.isEmpty) return;

    final formKey = GlobalKey<FormState>();
    var accountId = bundle.snapshot.accounts.first.id;
    var commandId = state.nextCommandId();
    var submitting = false;
    var hadFailure = false;
    String? dialogError;

    await showPaperDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 3,
          initialTexts: const <String>['', '0', '0'],
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final principalController = controllers[0];
            final interestController = controllers[1];
            final feesController = controllers[2];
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
              title: Text('Repay ${liability.name}'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  onChanged: onInputChanged,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Outstanding principal: '
                        '${liability.outstandingPrincipal.formatPhp()}',
                        style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: accountId,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Paying account'),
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
                        key: const Key('repay_principal_field'),
                        controller: principalController,
                        labelText: 'Principal (PHP)',
                        allowZero: true,
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        key: const Key('repay_interest_field'),
                        controller: interestController,
                        labelText: 'Interest (PHP)',
                        allowZero: true,
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        key: const Key('repay_fees_field'),
                        controller: feesController,
                        labelText: 'Fees (PHP)',
                        allowZero: true,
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
                  key: const Key('repay_submit_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final principal = MoneyInputField.tryParse(
                            principalController.text,
                            allowZero: true,
                          );
                          final interest = MoneyInputField.tryParse(
                            interestController.text,
                            allowZero: true,
                          );
                          final fees = MoneyInputField.tryParse(
                            feesController.text,
                            allowZero: true,
                          );
                          if (principal == null ||
                              interest == null ||
                              fees == null) {
                            return;
                          }
                          final total = principal + interest + fees;
                          if (!total.isPositive) {
                            setModalState(() {
                              dialogError =
                                  'Total payment must be greater than ₱0.00.';
                            });
                            return;
                          }
                          setModalState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final result = await state.submitCommand(
                            RepayDebtCommand(
                              commandId: commandId,
                              liabilityId: liability.liabilityId,
                              accountId: accountId,
                              totalCashPaid: total,
                              principalAmount: principal,
                              interestAmount: interest,
                              feesAmount: fees,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                            ),
                            successMessage:
                                'Debt repayment ${total.formatPhp()} recorded.',
                          );
                          if (!dialogContext.mounted) return;
                          if (result != null) {
                            Navigator.of(dialogContext).pop();
                          } else {
                            setModalState(() {
                              submitting = false;
                              hadFailure = true;
                              dialogError = state.lastErrorMessage ??
                                  'Repayment could not be recorded.';
                            });
                          }
                        },
                  child: const Text('Repay'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<Widget> _buildDailyExpensesTab(
    BuildContext context,
    BadyetProjectionBundle bundle,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final categoriesById = <String, SpendingCategoryRecord>{
      for (final c in bundle.snapshot.spendingCategories) c.id: c,
    };

    final padalaEntries = <MapEntry<String, Money>>[];
    final essentialEntries = <MapEntry<String, Money>>[];
    final nonEssentialEntries = <MapEntry<String, Money>>[];

    for (final entry in bundle.spending.byCategoryId.entries) {
      final cat = categoriesById[entry.key];
      final name = cat?.name ?? entry.key;
      if (name.toLowerCase().contains('padala')) {
        padalaEntries.add(entry);
      } else if (cat?.isEssential ?? false) {
        essentialEntries.add(entry);
      } else {
        nonEssentialEntries.add(entry);
      }
    }

    return <Widget>[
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
                    'Actual Expenditure',
                    key: const Key('spending_actual_expenditure_label'),
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  BadyetDateFormatting.formatWindow(bundle.context.window),
                  key: const Key('spending_window_label'),
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Semantics(
              label:
                  'Total spending ${bundle.spending.totalExpenditure.formatPhp()}',
              child: Text(
                bundle.spending.totalExpenditure.formatPhp(),
                key: const Key('spending_total_value'),
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Unpaid bills, transfers, savings movements, and debt principal repayments are excluded.',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      PaperCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const PaperSectionHeader(title: 'Essential Spending'),
            const SizedBox(height: 10),
            if (essentialEntries.isEmpty)
              Text(
                'No essential expenses in this window.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final e in essentialEntries)
                KeyValueRow(
                  label: categoriesById[e.key]?.name ?? e.key,
                  subtitle: 'Essential',
                  value: e.value.formatPhp(),
                ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      PaperCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const PaperSectionHeader(title: 'Non-Essential & Uncategorized'),
            const SizedBox(height: 10),
            if (nonEssentialEntries.isEmpty &&
                bundle.spending.uncategorizedExpenditure.isZero)
              Text(
                'No non-essential expenses in this window.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else ...<Widget>[
              for (final e in nonEssentialEntries)
                KeyValueRow(
                  label: categoriesById[e.key]?.name ?? e.key,
                  subtitle: 'Non-essential',
                  value: e.value.formatPhp(),
                ),
              if (!bundle.spending.uncategorizedExpenditure.isZero)
                KeyValueRow(
                  label: 'Uncategorized',
                  value: bundle.spending.uncategorizedExpenditure.formatPhp(),
                ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 28),
      PaperCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const PaperSectionHeader(title: 'Padala (Tracked Separately)'),
            const SizedBox(height: 10),
            if (padalaEntries.isEmpty)
              Text(
                'No Padala expenses in this window.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final e in padalaEntries)
                KeyValueRow(
                  label: categoriesById[e.key]?.name ?? e.key,
                  subtitle: 'Padala',
                  value: e.value.formatPhp(),
                ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildCommitmentsTab(
    BuildContext context,
    BadyetProjectionBundle bundle,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final refYear = bundle.context.evaluationDate.year;
    final templatesById = <String, ObligationTemplateRecord>{
      for (final t in bundle.snapshot.obligationTemplates) t.id: t,
    };

    final occurrences = bundle.obligations.occurrencesById.values.toList()
      ..sort((a, b) {
        final aSettled = a.unpaidAmount.isZero ? 1 : 0;
        final bSettled = b.unpaidAmount.isZero ? 1 : 0;
        if (aSettled != bSettled) return aSettled.compareTo(bSettled);
        return a.dueLocalDate.compareTo(b.dueLocalDate);
      });
    final liabilities = bundle.debt.liabilitiesById.values.toList();

    return <Widget>[
      PaperCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const PaperSectionHeader(title: 'Commitments Overview'),
            const SizedBox(height: 10),
            KeyValueRow(
              label: 'Unpaid bills in window',
              value: bundle.obligations.totalUnpaidInWindow.formatPhp(),
              bold: true,
            ),
            KeyValueRow(
              label: 'Set aside for bills',
              value: bundle.obligations.totalReserved.formatPhp(),
            ),
            KeyValueRow(
              label: 'Total outstanding debt',
              value: bundle.debt.totalOutstandingDebt.formatPhp(),
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      const PaperSectionHeader(title: 'Bills & Obligations'),
      const SizedBox(height: 10),
      if (occurrences.isEmpty)
        PaperCard(
          child: Text(
            'No bills or obligations recorded yet.',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        )
      else
        for (final occ in occurrences) ...<Widget>[
          Builder(
            builder: (BuildContext ctx) {
              final billName =
                  templatesById[occ.templateId]?.name ?? occ.occurrenceKey;
              final statusLabel = switch (occ.status) {
                ObligationStatus.unpaid => 'Unpaid',
                ObligationStatus.partial => 'Partial',
                ObligationStatus.settled => 'Settled',
              };
              final dueLabel = BadyetDateFormatting.formatDueDate(
                occ.dueLocalDate,
                referenceYear: refYear,
              );
              return PaperCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    KeyValueRow(
                      label: billName,
                      subtitle:
                          '$dueLabel • $statusLabel • '
                          'Paid ${occ.paidAmount.formatPhp()} of ${occ.dueAmount.formatPhp()}',
                      value: occ.unpaidAmount.formatPhp(),
                      bold: occ.unpaidAmount.isPositive,
                    ),
                    if (occ.totalReserved.isPositive)
                      KeyValueRow(
                        label: 'Set aside',
                        value: occ.totalReserved.formatPhp(),
                        leadingMarker: '·',
                        indent: 12,
                      ),
                    if (occ.unpaidAmount.isPositive &&
                        !state.isReadOnlyRecovery) ...<Widget>[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          PaperInkButton(
                            key: Key('commitment_reserve_${occ.occurrenceId}'),
                            label: 'Set Aside',
                            variant: PaperButtonVariant.secondary,
                            onPressed: () => _showReserveOrReleaseDialog(
                              ctx,
                              occurrence: occ,
                              billName: billName,
                              isReserve: true,
                            ),
                          ),
                          if (occ.totalReserved.isPositive)
                            PaperInkButton(
                              key: Key(
                                'commitment_release_${occ.occurrenceId}',
                              ),
                              label: 'Release',
                              variant: PaperButtonVariant.tertiary,
                              onPressed: () => _showReserveOrReleaseDialog(
                                ctx,
                                occurrence: occ,
                                billName: billName,
                                isReserve: false,
                              ),
                            ),
                          PaperInkButton(
                            key: Key('commitment_pay_${occ.occurrenceId}'),
                            label: 'Pay',
                            variant: PaperButtonVariant.primary,
                            onPressed: bundle.snapshot.accounts.isEmpty
                                ? null
                                : () => _showPayBillDialog(
                                      ctx,
                                      occurrence: occ,
                                      billName: billName,
                                    ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      const SizedBox(height: 28),
      const PaperSectionHeader(title: 'Debts & Loans'),
      const SizedBox(height: 10),
      if (liabilities.isEmpty)
        PaperCard(
          child: Text(
            'No debts recorded yet.',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        )
      else
        for (final loan in liabilities) ...<Widget>[
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                KeyValueRow(
                  label: loan.name,
                  subtitle: loan.lenderName,
                  value: loan.outstandingPrincipal.formatPhp(),
                  bold: loan.outstandingPrincipal.isPositive,
                ),
                if (loan.outstandingPrincipal.isPositive &&
                    !state.isReadOnlyRecovery &&
                    bundle.snapshot.accounts.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  PaperInkButton(
                    key: Key('commitment_repay_${loan.liabilityId}'),
                    label: 'Repay Debt',
                    variant: PaperButtonVariant.secondary,
                    onPressed: () => _showRepayDebtDialog(
                      context,
                      liability: loan,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final bundle = state.bundle;
    if (bundle == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final textTheme = Theme.of(context).textTheme;
    final tokens = BadyetPaperTokens.of(context);
    final activeTab = state.spendingTabIndex;

    return Stack(
      children: <Widget>[
        ListView(
          key: const Key('spending_screen_list'),
          padding: const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            PaperBottomActionOverlay.listBottomClearance,
          ),
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Text('Spending', style: textTheme.headlineSmall),
                ),
                PaperHeaderIconButton(
                  key: const Key('spending_categories_btn'),
                  icon: Icons.more_vert,
                  color: tokens.actionButtonColor,
                  tooltip: 'Categories',
                  onPressed: () => _showCategoriesSheet(context),
                ),
              ],
            ),
            CommittedRevisionTag(
              key: const Key('spending_revision_tag'),
              committedRevision: bundle.committedRevision,
            ),
            const SizedBox(height: 6),
            _MinimalUnderlineTabBar(
              key: const Key('spending_tab_switcher'),
              activeIndex: activeTab,
              accentColor: tokens.actionButtonColor,
              onSelectTab: state.setSpendingTabIndex,
            ),
            const SizedBox(height: 16),
            if (activeTab == 0)
              ..._buildDailyExpensesTab(context, bundle)
            else
              ..._buildCommitmentsTab(context, bundle),
          ],
        ),
        PaperBottomActionOverlay(
          key: const Key('spending_bottom_actions_overlay'),
          visible: showBottomActions,
          child: activeTab == 0
              ? PaperInkButton(
                  key: const Key('spending_log_spending_btn'),
                  label: 'Log Spending',
                  variant: PaperButtonVariant.primary,
                  onPressed: state.isReadOnlyRecovery ||
                          bundle.snapshot.accounts.isEmpty
                      ? null
                      : () => showRecordExpenseDialog(context, state),
                )
              : Wrap(
                  key: const Key('commitments_bottom_actions'),
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    PaperInkButton(
                      key: const Key('commitments_pay_bill_btn'),
                      label: 'Pay Bill',
                      variant: PaperButtonVariant.primary,
                      onPressed: state.isReadOnlyRecovery
                          ? null
                          : () => _showSelectAndPayBillDialog(context),
                    ),
                    PaperInkButton(
                      key: const Key('commitments_add_bill_btn'),
                      label: 'Add Bill',
                      variant: PaperButtonVariant.primary,
                      onPressed: state.isReadOnlyRecovery
                          ? null
                          : () => _showAddBillDialog(context),
                    ),
                    PaperInkButton(
                      key: const Key('commitments_add_debt_btn'),
                      label: 'Add Debt',
                      variant: PaperButtonVariant.primary,
                      onPressed: state.isReadOnlyRecovery
                          ? null
                          : () => _showAddDebtDialog(context),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Minimal Spending tab bar showing only a smooth bottom accent underline on
/// the active tab (no button boxes or background fills).
class _MinimalUnderlineTabBar extends StatelessWidget {
  const _MinimalUnderlineTabBar({
    required this.activeIndex,
    required this.accentColor,
    required this.onSelectTab,
    super.key,
  });

  final int activeIndex;
  final Color accentColor;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    Widget buildTab({
      required Key tabKey,
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          child: InkWell(
            key: tabKey,
            onTap: onTap,
            splashColor: tokens.highlightWash,
            highlightColor: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 38),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Center(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    softWrap: true,
                    style: textTheme.labelLarge?.copyWith(
                      color: selected ? tokens.primaryInk : tokens.mutedInk,
                      fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: <Widget>[
        Row(
          children: <Widget>[
            buildTab(
              tabKey: const Key('spending_tab_daily_expenses'),
              label: 'Daily Expenses',
              selected: activeIndex == 0,
              onTap: () => onSelectTab(0),
            ),
            buildTab(
              tabKey: const Key('spending_tab_commitments'),
              label: 'Commitments',
              selected: activeIndex == 1,
              onTap: () => onSelectTab(1),
            ),
          ],
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: activeIndex == 0
                  ? Alignment.bottomLeft
                  : Alignment.bottomRight,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                child: Container(
                  key: const Key('spending_tab_underline'),
                  height: 2,
                  color: accentColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
