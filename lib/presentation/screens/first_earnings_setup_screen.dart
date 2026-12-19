import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../state/badyet_app_state.dart';
import '../widgets/money_input_field.dart';
import '../widgets/paper_canvas.dart';
import '../widgets/paper_components.dart';
import '../widgets/status_banners.dart';

/// Progressive first-earnings onboarding flow shown when no accounts exist (OD-01, §4).
///
/// Explicitly separates money already owned (opening checkpoint; received income = ₱0)
/// from newly received income (₱0 checkpoint + RecordIncome) without double-posting.
class FirstEarningsSetupScreen extends StatefulWidget {
  const FirstEarningsSetupScreen({
    required this.state,
    super.key,
  });

  final BadyetAppState state;

  @override
  State<FirstEarningsSetupScreen> createState() =>
      _FirstEarningsSetupScreenState();
}

class _FirstEarningsSetupScreenState extends State<FirstEarningsSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountNameController = TextEditingController(text: 'Cash Wallet');
  final _amountController = TextEditingController();

  AccountType _accountType = AccountType.cash;
  bool _isNewlyReceivedIncome = false;
  late String _intentId;
  bool _localSubmitting = false;

  @override
  void initState() {
    super.initState();
    _intentId = widget.state.nextCommandId();
  }

  @override
  void dispose() {
    _accountNameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_localSubmitting || widget.state.isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amount = MoneyInputField.tryParse(
      _amountController.text,
      allowZero: !_isNewlyReceivedIncome,
    );
    if (amount == null) return;

    setState(() => _localSubmitting = true);
    try {
      final ok = await widget.state.submitFirstEarningsSetup(
        intentId: _intentId,
        accountName: _accountNameController.text.trim(),
        accountType: _accountType,
        amount: amount,
        isNewlyReceivedIncome: _isNewlyReceivedIncome,
      );
      if (!ok && mounted) {
        _intentId = widget.state.nextCommandId();
      }
    } finally {
      if (mounted) {
        setState(() => _localSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final disabled = _localSubmitting ||
        widget.state.isSubmitting ||
        widget.state.isReadOnlyRecovery;

    return PaperCanvas(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              BadyetAdaptiveLogo(
                key: Key('onboarding_adaptive_logo'),
                size: 26,
              ),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Start Your Bádyet',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: <Widget>[
              if (widget.state.isReadOnlyRecovery) ...<Widget>[
                RecoveryBanner(reason: widget.state.recoveryReason),
                const SizedBox(height: 16),
              ],
              if (widget.state.lastErrorMessage != null) ...<Widget>[
                ErrorBanner(
                  message: widget.state.lastErrorMessage!,
                  onDismiss: widget.state.clearMessages,
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'Record your starting money without extra setup.',
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Choose whether this amount is money you already hold or newly received income. Sources, bills, debts, and savings goals are optional and can be added anytime.',
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              PaperCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextFormField(
                        key: const Key('setup_account_name'),
                        controller: _accountNameController,
                        enabled: !disabled,
                        decoration: const InputDecoration(
                          labelText: 'Where is this money kept?',
                          helperText: 'e.g., Cash Wallet, GCash, BPI',
                          helperMaxLines: 2,
                        ),
                        validator: (String? v) =>
                            (v ?? '').trim().isEmpty ? 'Enter an account name.' : null,
                      ),
                      const SizedBox(height: 14),
                      Text('Account type', style: textTheme.labelLarge),
                      const SizedBox(height: 6),
                      Wrap(
                        key: const Key('setup_account_type_selector'),
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          PaperFilterChip(
                            key: const Key('setup_account_type_cash'),
                            label: 'Cash',
                            selected: _accountType == AccountType.cash,
                            onSelected: disabled
                                ? null
                                : () => setState(() => _accountType = AccountType.cash),
                          ),
                          PaperFilterChip(
                            key: const Key('setup_account_type_bank'),
                            label: 'Bank',
                            selected: _accountType == AccountType.bank,
                            onSelected: disabled
                                ? null
                                : () => setState(() => _accountType = AccountType.bank),
                          ),
                          PaperFilterChip(
                            key: const Key('setup_account_type_ewallet'),
                            label: 'E-Wallet',
                            selected: _accountType == AccountType.eWallet,
                            onSelected: disabled
                                ? null
                                : () => setState(
                                      () => _accountType = AccountType.eWallet,
                                    ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      MoneyInputField(
                        key: const Key('setup_amount_field'),
                        controller: _amountController,
                        labelText: 'Amount (PHP)',
                        allowZero: !_isNewlyReceivedIncome,
                        enabled: !disabled,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'How should this amount be recorded?',
                        style: textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      RadioGroup<bool>(
                        groupValue: _isNewlyReceivedIncome,
                        onChanged: disabled
                            ? (_) {}
                            : (bool? v) {
                                if (v != null) {
                                  setState(() => _isNewlyReceivedIncome = v);
                                }
                              },
                        child: const Column(
                          children: <Widget>[
                            RadioListTile<bool>(
                              key: Key('setup_choice_existing'),
                              contentPadding: EdgeInsets.zero,
                              value: false,
                              title: Text('Money I already have'),
                              subtitle: Text(
                                'Records an opening balance checkpoint. Received income stays ₱0.00.',
                              ),
                            ),
                            RadioListTile<bool>(
                              key: Key('setup_choice_income'),
                              contentPadding: EdgeInsets.zero,
                              value: true,
                              title: Text('Newly received income'),
                              subtitle: Text(
                                'Opens this account at ₱0.00 and records this amount as received income.',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      PaperInkButton(
                        key: const Key('setup_submit_button'),
                        label: disabled ? 'Saving...' : 'Save and continue',
                        variant: PaperButtonVariant.solidCta,
                        expand: true,
                        onPressed: disabled ? null : _submit,
                      ),
                    ],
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
