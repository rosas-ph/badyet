import 'package:timezone/timezone.dart' as tz;

import 'domain_failure.dart';
import 'timezone_validator.dart';

/// Immutable calendar date (`YYYY-MM-DD`) decoupled from wall-clock timestamps (I-14).
class LocalDate implements Comparable<LocalDate> {
  factory LocalDate(int year, int month, int day) {
    if (year < 1 || year > 9999) {
      throw DomainException(
        DomainErrorCode.invalidDate,
        'Year $year is out of valid range 0001..9999.',
      );
    }
    if (month < 1 || month > 12) {
      throw DomainException(
        DomainErrorCode.invalidDate,
        'Month $month is out of valid range 1..12.',
      );
    }
    final maxDay = daysInMonth(year, month);
    if (day < 1 || day > maxDay) {
      throw DomainException(
        DomainErrorCode.invalidDate,
        'Day $day is invalid for $year-${month.toString().padLeft(2, '0')}.',
      );
    }
    return LocalDate._(year, month, day);
  }

  const LocalDate._(this.year, this.month, this.day);

  /// Parses an exact `YYYY-MM-DD` string.
  factory LocalDate.parse(String isoDate) {
    final match = RegExp(r'^([0-9]{4})-([0-9]{2})-([0-9]{2})$').firstMatch(isoDate);
    if (match == null) {
      throw DomainException(
        DomainErrorCode.invalidDate,
        'Invalid ISO LocalDate "$isoDate". Expected YYYY-MM-DD.',
      );
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    return LocalDate(year, month, day);
  }

  final int year;
  final int month;
  final int day;

  static bool isLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);

  static int daysInMonth(int year, int month) {
    switch (month) {
      case 1:
      case 3:
      case 5:
      case 7:
      case 8:
      case 10:
      case 12:
        return 31;
      case 4:
      case 6:
      case 9:
      case 11:
        return 30;
      case 2:
        return isLeapYear(year) ? 29 : 28;
      default:
        throw DomainException(
          DomainErrorCode.invalidDate,
          'Month $month is out of valid range 1..12.',
        );
    }
  }

  String toIsoString() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  /// Adds [days] calendar days without DST or wall-clock drift.
  LocalDate addDays(int days) {
    final dt = DateTime.utc(year, month, day + days);
    return LocalDate(dt.year, dt.month, dt.day);
  }

  /// Subtracts [days] calendar days without DST or wall-clock drift.
  LocalDate subtractDays(int days) => addDays(-days);

  /// Resolves a UTC [DateTime] instant into a [LocalDate] in an explicit IANA [timezone] (AT-14).
  static LocalDate fromUtcInstantInTimezone(
    DateTime instantUtc,
    String timezone,
  ) {
    final validTz = IanaTimezone.validate(timezone);
    final utc = instantUtc.toUtc();
    if (validTz == 'UTC') {
      return LocalDate(utc.year, utc.month, utc.day);
    }
    final location = tz.getLocation(validTz);
    final local = tz.TZDateTime.from(utc, location);
    return LocalDate(local.year, local.month, local.day);
  }

  @override
  int compareTo(LocalDate other) {
    final y = year.compareTo(other.year);
    if (y != 0) return y;
    final m = month.compareTo(other.month);
    if (m != 0) return m;
    return day.compareTo(other.day);
  }

  bool operator <(LocalDate other) => compareTo(other) < 0;
  bool operator <=(LocalDate other) => compareTo(other) <= 0;
  bool operator >(LocalDate other) => compareTo(other) > 0;
  bool operator >=(LocalDate other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalDate &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoString();
}

/// Inclusive local-date reporting window (D4, I-14).
class LocalDateWindow {
  LocalDateWindow({
    required this.startInclusive,
    required this.endInclusive,
  }) {
    if (startInclusive > endInclusive) {
      throw DomainException(
        DomainErrorCode.invalidDateRange,
        'Window start $startInclusive cannot be after end $endInclusive.',
      );
    }
  }

  final LocalDate startInclusive;
  final LocalDate endInclusive;

  bool contains(LocalDate date) =>
      date >= startInclusive && date <= endInclusive;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalDateWindow &&
          startInclusive == other.startInclusive &&
          endInclusive == other.endInclusive;

  @override
  int get hashCode => Object.hash(startInclusive, endInclusive);

  @override
  String toString() => '[$startInclusive..$endInclusive]';
}
