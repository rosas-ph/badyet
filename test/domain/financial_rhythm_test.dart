import 'package:badyet/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RecurrenceSchedule & Financial Rhythm (OD-03, Q-01)', () {
    test('monthly day 30 clamps to Feb 28 in non-leap year 2027 and Feb 29 in leap year 2028 with zero weekend shift', () {
      expect(RecurrenceSchedule.clampMonthlyDay(2027, 2, 30), LocalDate(2027, 2, 28));
      expect(RecurrenceSchedule.clampMonthlyDay(2028, 2, 30), LocalDate(2028, 2, 29));
      // 2027-02-28 is a Sunday — must NOT shift to Friday or Monday (OD-03).
      expect(DateTime.utc(2027, 2, 28).weekday, DateTime.sunday);

      final schedule = RecurrenceSchedule(
        frequency: RecurrenceFrequency.monthly,
        anchorDate: LocalDate(2027, 1, 30),
        nominalDay1: 30,
      );
      final dates = schedule.generateOccurrences(
        fromDate: LocalDate(2027, 1, 30),
        count: 4,
      );
      expect(dates, <LocalDate>[
        LocalDate(2027, 1, 30),
        LocalDate(2027, 2, 28),
        LocalDate(2027, 3, 30),
        LocalDate(2027, 4, 30),
      ]);

      final leapDates = schedule.generateOccurrences(
        fromDate: LocalDate(2028, 1, 30),
        count: 3,
      );
      expect(leapDates, <LocalDate>[
        LocalDate(2028, 1, 30),
        LocalDate(2028, 2, 29),
        LocalDate(2028, 3, 30),
      ]);
    });

    test('twice-monthly rejects any nominal day pair that collides in any month length (28, 29, 30, 31)', () {
      for (final pair in const <(int, int)>[
        (29, 30),
        (28, 29),
        (30, 31),
        (28, 31),
        (15, 15),
      ]) {
        expect(
          () => RecurrenceSchedule(
            frequency: RecurrenceFrequency.twiceMonthly,
            anchorDate: LocalDate(2027, 1, 15),
            nominalDay1: pair.$1,
            nominalDay2: pair.$2,
          ),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.scheduleCollision,
            ),
          ),
          reason: 'Expected scheduleCollision for pair (${pair.$1}, ${pair.$2})',
        );
      }
    });

    test('valid twice-monthly (15, 30) resolves payday-to-payday inclusive windows ending 1 day before next payday', () {
      final rhythm = RecurrenceSchedule(
        frequency: RecurrenceFrequency.twiceMonthly,
        anchorDate: LocalDate(2027, 1, 15),
        nominalDay1: 15,
        nominalDay2: 30,
      );

      // Between Feb 15 and Feb 28 (clamped from 30): [2027-02-15..2027-02-27]
      final w1 = rhythm.resolvePaydayWindow(LocalDate(2027, 2, 20));
      expect(w1.startInclusive, LocalDate(2027, 2, 15));
      expect(w1.endInclusive, LocalDate(2027, 2, 27));

      // On Feb 28 (clamped payday): [2027-02-28..2027-03-14]
      final w2 = rhythm.resolvePaydayWindow(LocalDate(2027, 2, 28));
      expect(w2.startInclusive, LocalDate(2027, 2, 28));
      expect(w2.endInclusive, LocalDate(2027, 3, 14));

      // Leap year Feb 2028: on Feb 29 -> [2028-02-29..2028-03-14]
      final wLeap = rhythm.resolvePaydayWindow(LocalDate(2028, 2, 29));
      expect(wLeap.startInclusive, LocalDate(2028, 2, 29));
      expect(wLeap.endInclusive, LocalDate(2028, 3, 14));
    });

    test('fortnightly and weekly payday-to-payday windows align cleanly', () {
      final fortnightly = RecurrenceSchedule(
        frequency: RecurrenceFrequency.fortnightly,
        anchorDate: LocalDate(2027, 1, 1),
      );
      final w = fortnightly.resolvePaydayWindow(LocalDate(2027, 1, 20));
      expect(w.startInclusive, LocalDate(2027, 1, 15));
      expect(w.endInclusive, LocalDate(2027, 1, 28));

      final weekly = RecurrenceSchedule(
        frequency: RecurrenceFrequency.weekly,
        anchorDate: LocalDate(2027, 1, 1),
      );
      final ww = weekly.resolvePaydayWindow(LocalDate(2027, 1, 10));
      expect(ww.startInclusive, LocalDate(2027, 1, 8));
      expect(ww.endInclusive, LocalDate(2027, 1, 14));
    });

    test('LocalDate.fromUtcInstantInTimezone resolves 00:01 and 23:59 Asia/Manila to same date (AT-14)', () {
      // Asia/Manila is UTC+8:
      // 2027-02-15 00:01 Asia/Manila == 2027-02-14 16:01 UTC
      // 2027-02-15 23:59 Asia/Manila == 2027-02-15 15:59 UTC
      final startOfDay = LocalDate.fromUtcInstantInTimezone(
        DateTime.utc(2027, 2, 14, 16, 1),
        'Asia/Manila',
      );
      final endOfDay = LocalDate.fromUtcInstantInTimezone(
        DateTime.utc(2027, 2, 15, 15, 59),
        'Asia/Manila',
      );
      expect(startOfDay, LocalDate(2027, 2, 15));
      expect(endOfDay, LocalDate(2027, 2, 15));
    });
  });
}
