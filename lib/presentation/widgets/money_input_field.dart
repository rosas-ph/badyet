import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';

/// Text input field strictly validated with [Money.parsePhp] (zero floating-point parsing).
class MoneyInputField extends StatelessWidget {
  const MoneyInputField({
    required this.controller,
    required this.labelText,
    super.key,
    this.helperText,
    this.allowZero = false,
    this.allowNegative = false,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String labelText;
  final String? helperText;
  final bool allowZero;
  final bool allowNegative;
  final bool enabled;

  /// Parses [raw] strictly using [Money.parsePhp], returning null if invalid.
  static Money? tryParse(
    String raw, {
    bool allowZero = false,
    bool allowNegative = false,
  }) {
    try {
      final money = Money.parsePhp(raw);
      if (!allowNegative && money.isNegative) return null;
      if (!allowZero && money.isZero) return null;
      return money;
    } on DomainException {
      return null;
    }
  }

  static String? validateInput(
    String? value, {
    bool allowZero = false,
    bool allowNegative = false,
  }) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Enter a PHP amount.';
    }
    try {
      final money = Money.parsePhp(text);
      if (!allowNegative && money.isNegative) {
        return 'Amount cannot be negative.';
      }
      if (!allowZero && money.isZero) {
        return 'Amount must be greater than ₱0.00.';
      }
      return null;
    } on DomainException catch (e) {
      switch (e.code) {
        case DomainErrorCode.invalidAmountPrecision:
          return 'Use at most 2 decimal places.';
        case DomainErrorCode.unsupportedCurrency:
          return 'Only PHP (₱) amounts are supported.';
        case DomainErrorCode.amountOverflow:
          return 'Amount exceeds supported PHP range.';
        default:
          return 'Enter a valid PHP amount (e.g. 125.50).';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.text,
      decoration: InputDecoration(
        labelText: labelText,
        helperText: helperText,
        helperMaxLines: 2,
        errorMaxLines: 2,
        prefixText: '₱ ',
      ),
      validator: (String? value) => validateInput(
        value,
        allowZero: allowZero,
        allowNegative: allowNegative,
      ),
    );
  }
}
