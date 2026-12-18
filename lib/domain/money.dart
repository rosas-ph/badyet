import 'domain_failure.dart';

/// Approved v1 currency (D5, I-13).
const String kPhpCurrency = 'PHP';

/// Immutable exact PHP monetary value represented in signed int64 centavos (I-13).
///
/// Uses checked integer arithmetic only; never uses `double` or `num` floats.
class Money implements Comparable<Money> {
  const Money._(this.centavos) : currency = kPhpCurrency;

  /// Creates a [Money] value from exact signed int64 centavos.
  factory Money.fromCentavos(int centavos, {String currency = kPhpCurrency}) {
    if (currency != kPhpCurrency) {
      throw DomainException(
        DomainErrorCode.unsupportedCurrency,
        'Unsupported currency "$currency". Only $kPhpCurrency is supported in v1.',
        details: <String, Object?>{'currency': currency},
      );
    }
    return Money._(centavos);
  }

  /// Strictly parses a PHP decimal string into exact signed int64 centavos.
  ///
  /// Accepted examples: `"5000"`, `"5,000.00"`, `"₱5,000"`, `"PHP 0.10"`,
  /// `"-₱150.25"`, `"0.3"`, `"+100.50"`.
  /// Rejects 3+ decimal places, int64 overflow, malformed inputs, and non-PHP currencies.
  factory Money.parsePhp(String input, {String? currency}) {
    if (currency != null && currency != kPhpCurrency) {
      throw DomainException(
        DomainErrorCode.unsupportedCurrency,
        'Unsupported currency "$currency". Only $kPhpCurrency is supported in v1.',
        details: <String, Object?>{'currency': currency},
      );
    }

    var raw = input.trim();
    if (raw.isEmpty) {
      throw const DomainException(
        DomainErrorCode.invalidAmountFormat,
        'Amount string cannot be empty.',
      );
    }

    // Normalize Unicode minus sign to ASCII hyphen-minus.
    raw = raw.replaceAll('\u2212', '-');

    // Detect leading sign before optional currency symbol/code.
    var isNegative = false;
    var signSeen = false;
    if (raw.startsWith('-')) {
      isNegative = true;
      signSeen = true;
      raw = raw.substring(1).trimLeft();
    } else if (raw.startsWith('+')) {
      signSeen = true;
      raw = raw.substring(1).trimLeft();
    }

    // Detect currency symbols or ISO prefixes/suffixes.
    if (raw.startsWith('₱')) {
      raw = raw.substring(1).trimLeft();
    } else if (RegExp(r'^PHP(?:\s|$|[0-9+\-])').hasMatch(raw)) {
      raw = raw.substring(3).trimLeft();
    } else if (RegExp(r'^php(?:\s|$|[0-9+\-])').hasMatch(raw)) {
      raw = raw.substring(3).trimLeft();
    }

    // Reject trailing currency codes other than PHP, or strip trailing PHP.
    if (RegExp(r'(?:\s+PHP)$', caseSensitive: false).hasMatch(raw)) {
      raw = raw.replaceFirst(RegExp(r'\s+PHP$', caseSensitive: false), '').trimRight();
    }

    // Check for unsupported currency symbols or alphabetic currency codes.
    if (RegExp(r'[\$€£¥₹₩฿₫]').hasMatch(raw)) {
      throw DomainException(
        DomainErrorCode.unsupportedCurrency,
        'Unsupported currency symbol in "$input". Only PHP (₱) is supported.',
      );
    }
    if (RegExp(r'[A-Za-z]').hasMatch(raw)) {
      // Distinguish unsupported currency codes paired with numbers (e.g., USD 100,
      // 100 EUR) from non-currency malformed tokens (like NaN, Infinity, 1e5, abc).
      final hasDigits = RegExp(r'[0-9]').hasMatch(raw);
      final alphaTokens = RegExp(r'[A-Za-z]+')
          .allMatches(raw)
          .map((m) => m.group(0)!)
          .toList();
      final looksLikeCurrency = hasDigits &&
          alphaTokens.any(
            (t) =>
                t.length == 3 &&
                t == t.toUpperCase() &&
                t != kPhpCurrency,
          );
      if (looksLikeCurrency) {
        throw DomainException(
          DomainErrorCode.unsupportedCurrency,
          'Unsupported currency in "$input". Only $kPhpCurrency is supported.',
        );
      }
      throw DomainException(
        DomainErrorCode.invalidAmountFormat,
        'Malformed amount string "$input".',
      );
    }

    // Allow sign immediately after currency symbol if no leading sign was seen.
    if (!signSeen) {
      if (raw.startsWith('-')) {
        isNegative = true;
        raw = raw.substring(1).trimLeft();
      } else if (raw.startsWith('+')) {
        raw = raw.substring(1).trimLeft();
      }
    }

    if (raw.isEmpty) {
      throw DomainException(
        DomainErrorCode.invalidAmountFormat,
        'Malformed amount string "$input".',
      );
    }

    // Split integer and fractional parts.
    final dotCount = '.'.allMatches(raw).length;
    if (dotCount > 1) {
      throw DomainException(
        DomainErrorCode.invalidAmountFormat,
        'Multiple decimal separators in "$input".',
      );
    }

    final parts = raw.split('.');
    final intPartRaw = parts[0];
    final fracPartRaw = parts.length == 2 ? parts[1] : null;

    if (intPartRaw.isEmpty) {
      throw DomainException(
        DomainErrorCode.invalidAmountFormat,
        'Missing integer digits in "$input".',
      );
    }

    // Validate integer part: either plain digits or valid thousands-grouped digits.
    final validPlainDigits = RegExp(r'^[0-9]+$').hasMatch(intPartRaw);
    final validGroupedDigits =
        RegExp(r'^[0-9]{1,3}(?:,[0-9]{3})+$').hasMatch(intPartRaw);
    if (!validPlainDigits && !validGroupedDigits) {
      throw DomainException(
        DomainErrorCode.invalidAmountFormat,
        'Malformed integer portion in "$input".',
      );
    }

    final intDigits = intPartRaw.replaceAll(',', '');
    var fracCentavos = BigInt.zero;

    if (fracPartRaw != null) {
      if (fracPartRaw.isEmpty || !RegExp(r'^[0-9]+$').hasMatch(fracPartRaw)) {
        throw DomainException(
          DomainErrorCode.invalidAmountFormat,
          'Malformed fractional portion in "$input".',
        );
      }
      if (fracPartRaw.length > 2) {
        throw DomainException(
          DomainErrorCode.invalidAmountPrecision,
          'Amount "$input" has ${fracPartRaw.length} decimal places; maximum is 2.',
          details: <String, Object?>{'decimalPlaces': fracPartRaw.length},
        );
      }
      if (fracPartRaw.length == 1) {
        fracCentavos = BigInt.parse(fracPartRaw) * BigInt.from(10);
      } else {
        fracCentavos = BigInt.parse(fracPartRaw);
      }
    }

    final wholeCentavos = BigInt.parse(intDigits) * BigInt.from(100);
    var total = wholeCentavos + fracCentavos;
    if (isNegative) {
      total = -total;
    }

    if (total < _minInt64Big || total > _maxInt64Big) {
      throw DomainException(
        DomainErrorCode.amountOverflow,
        'Amount "$input" exceeds signed int64 centavo bounds.',
      );
    }

    return Money._(total.toInt());
  }

  static const int maxCentavos = 0x7FFFFFFFFFFFFFFF;
  static const int minCentavos = -0x8000000000000000;
  static final BigInt _maxInt64Big = BigInt.from(maxCentavos);
  static final BigInt _minInt64Big = BigInt.from(minCentavos);

  static const Money zero = Money._(0);

  /// Signed exact amount in PHP centavos (100 centavos = ₱1.00).
  final int centavos;

  /// ISO 4217 currency code (always `'PHP'` in v1).
  final String currency;

  bool get isZero => centavos == 0;
  bool get isPositive => centavos > 0;
  bool get isNegative => centavos < 0;

  /// Checked signed int64 addition.
  Money operator +(Money other) {
    _assertSameCurrency(other);
    final a = centavos;
    final b = other.centavos;
    if ((b > 0 && a > maxCentavos - b) || (b < 0 && a < minCentavos - b)) {
      throw DomainException(
        DomainErrorCode.amountOverflow,
        'Integer overflow adding $a + $b centavos.',
      );
    }
    return Money._(a + b);
  }

  /// Checked signed int64 subtraction.
  Money operator -(Money other) {
    _assertSameCurrency(other);
    final a = centavos;
    final b = other.centavos;
    if ((b > 0 && a < minCentavos + b) || (b < 0 && a > maxCentavos + b)) {
      throw DomainException(
        DomainErrorCode.amountOverflow,
        'Integer overflow subtracting $a - $b centavos.',
      );
    }
    return Money._(a - b);
  }

  /// Checked unary negation.
  Money operator -() {
    if (centavos == minCentavos) {
      throw const DomainException(
        DomainErrorCode.amountOverflow,
        'Integer overflow negating minInt64 centavos.',
      );
    }
    return Money._(-centavos);
  }

  Money negate() => -this;

  void _assertSameCurrency(Money other) {
    if (currency != other.currency) {
      throw DomainException(
        DomainErrorCode.unsupportedCurrency,
        'Currency mismatch: $currency vs ${other.currency}.',
      );
    }
  }

  /// Formats exact PHP string (e.g. `₱1,920.00` or `-₱150.00`) without floats.
  String formatPhp({bool includeSymbol = true}) {
    final negative = centavos < 0;
    final absBig = BigInt.from(centavos).abs();
    final whole = absBig ~/ BigInt.from(100);
    final frac = (absBig % BigInt.from(100)).toInt().toString().padLeft(2, '0');
    final wholeGrouped = _groupThousands(whole.toString());
    final symbol = includeSymbol ? '₱' : '';
    final sign = negative ? '-' : '';
    return '$sign$symbol$wholeGrouped.$frac';
  }

  static String _groupThousands(String digits) {
    final buffer = StringBuffer();
    final length = digits.length;
    for (var i = 0; i < length; i++) {
      if (i > 0 && (length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  int compareTo(Money other) {
    _assertSameCurrency(other);
    return centavos.compareTo(other.centavos);
  }

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Money &&
          centavos == other.centavos &&
          currency == other.currency;

  @override
  int get hashCode => Object.hash(centavos, currency);

  @override
  String toString() => formatPhp();
}
