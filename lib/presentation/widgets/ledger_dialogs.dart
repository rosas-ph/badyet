import 'package:material_ui/material_ui.dart';

import '../../application/application.dart';
import '../state/badyet_app_state.dart';
import 'form_dialog_host.dart';
import 'money_input_field.dart';
import 'paper_components.dart';

/// Shared Record Expense dialog used by Spending (`Log Spending`) and Journal (`Expense`).
Future<void> showRecordExpenseDialog(
  BuildContext context,
  BadyetAppState state,
) async {
  final bundle = state.bundle;
  if (bundle == null || bundle.snapshot.accounts.isEmpty) return;

  final formKey = GlobalKey<FormState>();
  var selectedAccountId = bundle.snapshot.accounts.first.id;
  String? selectedCategoryId;
  final commandId = state.nextCommandId();
  var submitting = false;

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
          final amountController = controllers[0];
          final noteController = controllers[1];
          return AlertDialog(
            title: const Text('Record Expense'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    DropdownButtonFormField<String>(
                      key: const Key('expense_account_dropdown'),
                      initialValue: selectedAccountId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Account'),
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
                          setModalState(() => selectedAccountId = v);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    MoneyInputField(
                      key: const Key('expense_amount_field'),
                      controller: amountController,
                      labelText: 'Amount (PHP)',
                    ),
                    if (bundle.snapshot.spendingCategories.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        initialValue: selectedCategoryId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Category (optional)',
                        ),
                        items: <DropdownMenuItem<String?>>[
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Uncategorized'),
                          ),
                          ...bundle.snapshot.spendingCategories.map(
                            (c) => DropdownMenuItem<String?>(
                              value: c.id,
                              child: Text(
                                c.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (String? v) =>
                            setModalState(() => selectedCategoryId = v),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('expense_note_field'),
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                        hintText: 'What was this for?',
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
                key: const Key('expense_submit_button'),
                onPressed: submitting
                    ? null
                    : () async {
                        if (submitting) return;
                        if (!(formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        final amount =
                            MoneyInputField.tryParse(amountController.text);
                        if (amount == null) return;

                        setModalState(() => submitting = true);
                        await state.submitCommand(
                          RecordExpenseCommand(
                            commandId: commandId,
                            accountId: selectedAccountId,
                            amount: amount,
                            effectiveLocalDate: state.evaluationDate,
                            timezone: state.timezone,
                            categoryId: selectedCategoryId,
                            note: noteController.text.trim().isEmpty
                                ? null
                                : noteController.text.trim(),
                          ),
                          successMessage:
                              'Expense ${amount.formatPhp()} recorded.',
                        );
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                      },
                child: const Text('Save Expense'),
              ),
            ],
          );
        },
      );
    },
  );
}
