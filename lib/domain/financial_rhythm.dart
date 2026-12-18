import 'domain_failure.dart';
import 'local_date.dart';

/// Recurrence cadence supported by obligations and financial rhythm (OD-03, §6).
enum RecurrenceFrequency {
  oneTime('one_time'),
  weekly('weekly'),
  fortnightly('fortnightly'),
  monthly('monthly'),
  twiceMonthly('twice_monthly');

  const RecurrenceFrequency(this.dbValue);

  final String dbValue;

  static RecurrenceFrequency fromDbValue(String value) {
    for (final item in RecurrenceFrequency.values) {
      if (item.dbValue == value) return item;
    }
    throw DomainException(
      DomainErrorCode.invalidSchedule,
      'Unknown RecurrenceFrequency "$value".',
    );
  }
}

/// Pure, deterministic local-date recurrence and payday-window resolver (OD-03, Q-01, §6).
///
/// Rules:
/// - Missing nominal monthly dates clamp to the last day of the month
///   (e.g. Feb 2027 day 30 -> 2027-02-28; Feb 2028 day 30 -> 2028-02-29).
/// - Twice-monthly nominal days resolve independently; if they collide in ANY
///   supported month length (28, 29, 30, 31), configuration is rejected.
/// - Zero weekend or holiday shifting in v1.
class RecurrenceSchedule {
  factory RecurrenceSchedule({
    required RecurrenceFrequency frequency,
    required LocalDate anchorDate,
    int? nominalDay1,
    int? nominalDay2,
  }) {
    switch (frequency) {
      case RecurrenceFrequency.oneTime:
      case RecurrenceFrequency.weekly:
      case RecurrenceFrequency.fortnightly:
        if (nominalDay1 != null || nominalDay2 != null) {
          throw DomainException(
            DomainErrorCode.invalidSchedule,
            'nominalDay1/nominalDay2 must be null for ${frequency.dbValue} schedules.',
          );
        }
        return RecurrenceSchedule._(
          frequency: frequency,
          anchorDate: anchorDate,
          nominalDay1: null,
          nominalDay2: null,
        );
      case RecurrenceFrequency.monthly:
        final day1 = nominalDay1 ?? anchorDate.day;
        if (day1 < 1 || day1 > 31) {
          throw DomainException(
            DomainErrorCode.invalidSchedule,
            'Monthly nominalDay1 ($day1) must be within 1..31.',
          );
        }
        if (nominalDay2 != null) {
          throw const DomainException(
            DomainErrorCode.invalidSchedule,
            'Monthly schedule cannot specify nominalDay2.',
          );
        }
        return RecurrenceSchedule._(
          frequency: frequency,
          anchorDate: anchorDate,
          nominalDay1: day1,
          nominalDay2: null,
        );
      case RecurrenceFrequency.twiceMonthly:
        if (nominalDay1 == null || nominalDay2 == null) {
          throw const DomainException(
            DomainErrorCode.invalidSchedule,
            'Twice-monthly schedule requires both nominalDay1 and nominalDay2.',
          );
        }
        if (nominalDay1 < 1 ||
            nominalDay1 > 31 ||
            nominalDay2 < 1 ||
            nominalDay2 > 31) {
          throw DomainException(
            DomainErrorCode.invalidSchedule,
            'Twice-monthly nominal days ($nominalDay1, $nominalDay2) must be within 1..31.',
          );
        }
        // Validate no collision across every supported month length (28, 29, 30, 31).
        for (final monthLength in const <int>[28, 29, 30, 31]) {
          final clamped1 = nominalDay1 > monthLength ? monthLength : nominalDay1;
          final clamped2 = nominalDay2 > monthLength ? monthLength : nominalDay2;
          if (clamped1 == clamped2) {
            throw DomainException(
              DomainErrorCode.scheduleCollision,
              'Twice-monthly nominal days ($nominalDay1, $nominalDay2) collide '
              'on day $clamped1 in a $monthLength-day month.',
              details: <String, Object?>{
                'nominalDay1': nominalDay1,
                'nominalDay2': nominalDay2,
                'monthLength': monthLength,
                'collidingDay': clamped1,
              },
            );
          }
        }
        final low = nominalDay1 < nominalDay2 ? nominalDay1 : nominalDay2;
        final high = nominalDay1 < nominalDay2 ? nominalDay2 : nominalDay1;
        return RecurrenceSchedule._(
          frequency: frequency,
          anchorDate: anchorDate,
          nominalDay1: low,
          nominalDay2: high,
        );
    }
  }

  const RecurrenceSchedule._({
    required this.frequency,
    required this.anchorDate,
    required this.nominalDay1,
    required this.nominalDay2,
  });

  final RecurrenceFrequency frequency;
  final LocalDate anchorDate;
  final int? nominalDay1;
  final int? nominalDay2;

  /// Resolves a nominal day-of-month clamped to the last day of ([year], [month]).
  /// No weekend or holiday shifting (OD-03).
  static LocalDate clampMonthlyDay(int year, int month, int nominalDay) {
    final maxDay = LocalDate.daysInMonth(year, month);
    return LocalDate(year, month, nominalDay > maxDay ? maxDay : nominalDay);
  }

  /// Generates [count] resolved occurrence dates on or after [fromDate] (inclusive).
  List<LocalDate> generateOccurrences({
    required LocalDate fromDate,
    required int count,
  }) {
    if (count < 0) {
      throw DomainException(
        DomainErrorCode.invalidInput,
        'Occurrence count cannot be negative: $count.',
      );
    }
    if (count == 0) return const <LocalDate>[];

    final effectiveStart = fromDate < anchorDate ? anchorDate : fromDate;

    switch (frequency) {
      case RecurrenceFrequency.oneTime:
        if (anchorDate < fromDate) return const <LocalDate>[];
        return <LocalDate>[anchorDate];

      case RecurrenceFrequency.weekly:
        return _generateStepOccurrences(effectiveStart, count, 7);

      case RecurrenceFrequency.fortnightly:
        return _generateStepOccurrences(effectiveStart, count, 14);

      case RecurrenceFrequency.monthly:
        final results = <LocalDate>[];
        var year = effectiveStart.year;
        var month = effectiveStart.month;
        while (results.length < count) {
          final candidate = clampMonthlyDay(year, month, nominalDay1!);
          if (candidate >= effectiveStart) {
            results.add(candidate);
          }
          final next = _nextMonth(year, month);
          year = next.$1;
          month = next.$2;
        }
        return results;

      case RecurrenceFrequency.twiceMonthly:
        final results = <LocalDate>[];
        var year = effectiveStart.year;
        var month = effectiveStart.month;
        while (results.length < count) {
          final d1 = clampMonthlyDay(year, month, nominalDay1!);
          final d2 = clampMonthlyDay(year, month, nominalDay2!);
          if (d1 >= effectiveStart && results.length < count) {
            results.add(d1);
          }
          if (d2 >= effectiveStart && results.length < count) {
            results.add(d2);
          }
          final next = _nextMonth(year, month);
          year = next.$1;
          month = next.$2;
        }
        return results;
    }
  }

  /// Resolves the inclusive payday-to-payday window containing [evaluationDate] (D4, Q-01, §6).
  ///
  /// Starts on the latest resolved payday `<= evaluationDate` and ends 1 calendar
  /// day before the next resolved payday.
  LocalDateWindow resolvePaydayWindow(LocalDate evaluationDate) {
    if (frequency == RecurrenceFrequency.oneTime) {
      throw const DomainException(
        DomainErrorCode.invalidSchedule,
        'Cannot resolve a recurring payday-to-payday window for a one-time schedule.',
      );
    }

    switch (frequency) {
      case RecurrenceFrequency.oneTime:
        throw StateError('Unreachable');

      case RecurrenceFrequency.weekly:
        return _resolveStepPaydayWindow(evaluationDate, 7);

      case RecurrenceFrequency.fortnightly:
        return _resolveStepPaydayWindow(evaluationDate, 14);

      case RecurrenceFrequency.monthly:
        final thisMonthPayday = clampMonthlyDay(
          evaluationDate.year,
          evaluationDate.month,
          nominalDay1!,
        );
        final LocalDate startPayday;
        final LocalDate nextPayday;
        if (evaluationDate >= thisMonthPayday) {
          startPayday = thisMonthPayday;
          final nm = _nextMonth(evaluationDate.year, evaluationDate.month);
          nextPayday = clampMonthlyDay(nm.$1, nm.$2, nominalDay1!);
        } else {
          final pm = _prevMonth(evaluationDate.year, evaluationDate.month);
          startPayday = clampMonthlyDay(pm.$1, pm.$2, nominalDay1!);
          nextPayday = thisMonthPayday;
        }
        return LocalDateWindow(
          startInclusive: startPayday,
          endInclusive: nextPayday.subtractDays(1),
        );

      case RecurrenceFrequency.twiceMonthly:
        final d1 = clampMonthlyDay(
          evaluationDate.year,
          evaluationDate.month,
          nominalDay1!,
        );
        final d2 = clampMonthlyDay(
          evaluationDate.year,
          evaluationDate.month,
          nominalDay2!,
        );
        final LocalDate startPayday;
        final LocalDate nextPayday;
        if (evaluationDate < d1) {
          final pm = _prevMonth(evaluationDate.year, evaluationDate.month);
          startPayday = clampMonthlyDay(pm.$1, pm.$2, nominalDay2!);
          nextPayday = d1;
        } else if (evaluationDate < d2) {
          startPayday = d1;
          nextPayday = d2;
        } else {
          startPayday = d2;
          final nm = _nextMonth(evaluationDate.year, evaluationDate.month);
          nextPayday = clampMonthlyDay(nm.$1, nm.$2, nominalDay1!);
        }
        return LocalDateWindow(
          startInclusive: startPayday,
          endInclusive: nextPayday.subtractDays(1),
        );
    }
  }

  List<LocalDate> _generateStepOccurrences(
    LocalDate effectiveStart,
    int count,
    int stepDays,
  ) {
    final anchorUtc = DateTime.utc(anchorDate.year, anchorDate.month, anchorDate.day);
    final startUtc =
        DateTime.utc(effectiveStart.year, effectiveStart.month, effectiveStart.day);
    final diffDays = startUtc.difference(anchorUtc).inDays;
    final steps = diffDays <= 0 ? 0 : ((diffDays + stepDays - 1) ~/ stepDays);

    final results = <LocalDate>[];
    for (var i = 0; i < count; i++) {
      results.add(anchorDate.addDays((steps + i) * stepDays));
    }
    return results;
  }

  LocalDateWindow _resolveStepPaydayWindow(
    LocalDate evaluationDate,
    int stepDays,
  ) {
    final anchorUtc = DateTime.utc(anchorDate.year, anchorDate.month, anchorDate.day);
    final evalUtc =
        DateTime.utc(evaluationDate.year, evaluationDate.month, evaluationDate.day);
    final diffDays = evalUtc.difference(anchorUtc).inDays;

    // Floor division so dates before anchorDate also align to the exact cadence grid.
    final int cycleIndex;
    if (diffDays >= 0) {
      cycleIndex = diffDays ~/ stepDays;
    } else {
      cycleIndex = -(((-diffDays) + stepDays - 1) ~/ stepDays);
    }

    final startPayday = anchorDate.addDays(cycleIndex * stepDays);
    final nextPayday = anchorDate.addDays((cycleIndex + 1) * stepDays);
    return LocalDateWindow(
      startInclusive: startPayday,
      endInclusive: nextPayday.subtractDays(1),
    );
  }

  static (int, int) _nextMonth(int year, int month) =>
      month == 12 ? (year + 1, 1) : (year, month + 1);

  static (int, int) _prevMonth(int year, int month) =>
      month == 1 ? (year - 1, 12) : (year, month - 1);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecurrenceSchedule &&
          frequency == other.frequency &&
          anchorDate == other.anchorDate &&
          nominalDay1 == other.nominalDay1 &&
          nominalDay2 == other.nominalDay2;

  @override
  int get hashCode => Object.hash(frequency, anchorDate, nominalDay1, nominalDay2);
}
