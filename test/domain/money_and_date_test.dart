import 'package:badyet/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money (AT-02, AN-02, I-13)', () {
    test('exact PHP centavo arithmetic: 1.00 + 0.10 + 0.20 + 0.30 == 1.60', () {
      final total = Money.parsePhp('₱1.00') +
          Money.parsePhp('0.10') +
          Money.parsePhp('PHP 0.20') +
          Money.parsePhp('0.3');

      expect(total.centavos, 160);
      expect(total.currency, 'PHP');
      expect(total.formatPhp(), '₱1.60');
    });

    test('parses valid grouped, signed, and symbol-prefixed PHP inputs', () {
      expect(Money.parsePhp('5000').centavos, 500000);
      expect(Money.parsePhp('₱5,000').centavos, 500000);
      expect(Money.parsePhp('₱5,000.00').centavos, 500000);
      expect(Money.parsePhp('-₱150.25').centavos, -15025);
      expect(Money.parsePhp('−₱150.25').centavos, -15025);
      expect(Money.parsePhp('₱-150.25').centavos, -15025);
      expect(Money.parsePhp('+1,234.5').centavos, 123450);
      expect(Money.parsePhp('100.00 PHP').centavos, 10000);
      expect(Money.parsePhp('0').centavos, 0);
      expect(Money.parsePhp('-0.00').centavos, 0);
    });

    test('rejects 3+ decimal places with invalidAmountPrecision', () {
      for (final invalid in <String>['1.005', '0.001', '₱5,000.123', '-0.9999']) {
        expect(
          () => Money.parsePhp(invalid),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.invalidAmountPrecision,
            ),
          ),
          reason: 'Expected invalidAmountPrecision for "$invalid"',
        );
      }
    });

    test('rejects unsupported currencies with unsupportedCurrency', () {
      expect(
        () => Money.fromCentavos(100, currency: 'USD'),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.unsupportedCurrency,
          ),
        ),
      );
      for (final invalid in <String>['\$100', '€50.00', 'USD 100', '100 EUR']) {
        expect(
          () => Money.parsePhp(invalid),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.unsupportedCurrency,
            ),
          ),
          reason: 'Expected unsupportedCurrency for "$invalid"',
        );
      }
    });

    test('rejects malformed strings with invalidAmountFormat', () {
      for (final invalid in <String>[
        '',
        '   ',
        '.',
        '10.',
        '.50',
        '1,2',
        '1,,000',
        '1.2.3',
        '1e5',
        'NaN',
        'Infinity',
        'abc',
      ]) {
        expect(
          () => Money.parsePhp(invalid),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.invalidAmountFormat,
            ),
          ),
          reason: 'Expected invalidAmountFormat for "$invalid"',
        );
      }
    });

    test('detects int64 overflow in parse, +, -, and negate', () {
      // maxInt64 = 9223372036854775807 centavos => 92233720368547758.07 PHP
      final maxMoney = Money.parsePhp('92233720368547758.07');
      final minMoney = Money.parsePhp('-92233720368547758.08');
      expect(maxMoney.centavos, Money.maxCentavos);
      expect(minMoney.centavos, Money.minCentavos);

      expect(
        () => Money.parsePhp('92233720368547758.08'),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.amountOverflow,
          ),
        ),
      );
      expect(
        () => Money.parsePhp('-92233720368547758.09'),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.amountOverflow,
          ),
        ),
      );

      final oneCentavo = Money.fromCentavos(1);
      expect(
        () => maxMoney + oneCentavo,
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.amountOverflow,
          ),
        ),
      );
      expect(
        () => minMoney - oneCentavo,
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.amountOverflow,
          ),
        ),
      );
      expect(
        () => Money.zero - minMoney,
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.amountOverflow,
          ),
        ),
      );
      expect(
        () => -minMoney,
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.amountOverflow,
          ),
        ),
      );
      // Edge check: -1 - minInt64 == maxInt64 (valid, no overflow).
      expect((Money.fromCentavos(-1) - minMoney).centavos, Money.maxCentavos);
      expect(minMoney.formatPhp(), '-₱92,233,720,368,547,758.08');
    });
  });

  group('LocalDate, LocalDateWindow, and IanaTimezone (I-14)', () {
    test('validates calendar dates including leap years', () {
      expect(LocalDate.parse('2028-02-29').toIsoString(), '2028-02-29');
      expect(
        () => LocalDate.parse('2027-02-29'),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.invalidDate,
          ),
        ),
      );
      expect(
        () => LocalDate.parse('2026-13-01'),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.invalidDate,
          ),
        ),
      );
    });

    test('inclusive window checks and invalid range rejection', () {
      final dec = LocalDateWindow(
        startInclusive: LocalDate(2026, 12, 1),
        endInclusive: LocalDate(2026, 12, 31),
      );
      expect(dec.contains(LocalDate(2026, 12, 1)), isTrue);
      expect(dec.contains(LocalDate(2026, 12, 31)), isTrue);
      expect(dec.contains(LocalDate(2027, 1, 1)), isFalse);

      expect(
        () => LocalDateWindow(
          startInclusive: LocalDate(2027, 1, 1),
          endInclusive: LocalDate(2026, 12, 31),
        ),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.invalidDateRange,
          ),
        ),
      );
    });

    test('validates IANA timezones explicitly', () {
      expect(IanaTimezone.validate('Asia/Manila'), 'Asia/Manila');
      expect(IanaTimezone.validate('UTC'), 'UTC');
      expect(
        () => IanaTimezone.validate('Mars/Olympus'),
        throwsA(
          isA<DomainException>().having(
            (e) => e.code,
            'code',
            DomainErrorCode.invalidTimezone,
          ),
        ),
      );
    });
  });
}
