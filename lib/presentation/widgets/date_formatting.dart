import '../../domain/domain.dart';

/// Pure human-readable local-date formatting helpers for Bádyet presentation (RC-3).
class BadyetDateFormatting {
  BadyetDateFormatting._();

  static const List<String> _shortMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _shortWeekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  /// Formats an inclusive [LocalDateWindow] concisely:
  /// - Same month: `Dec 1 – 31`
  /// - Across months (same year): `Nov 15 – Dec 14`
  /// - Across years: `Dec 15, 2026 – Jan 14, 2027`
  static String formatWindow(LocalDateWindow window) {
    final start = window.startInclusive;
    final end = window.endInclusive;
    final startMonth = _shortMonths[start.month - 1];
    final endMonth = _shortMonths[end.month - 1];

    if (start.year == end.year) {
      if (start.month == end.month) {
        return '$startMonth ${start.day} – ${end.day}';
      }
      return '$startMonth ${start.day} – $endMonth ${end.day}';
    }
    return '$startMonth ${start.day}, ${start.year} – '
        '$endMonth ${end.day}, ${end.year}';
  }

  /// Formats a single [LocalDate] as `Dec 19` (or `Dec 19, 2026` if year differs).
  static String formatShortDate(LocalDate date, {int? referenceYear}) {
    final month = _shortMonths[date.month - 1];
    if (referenceYear != null && date.year != referenceYear) {
      return '$month ${date.day}, ${date.year}';
    }
    return '$month ${date.day}';
  }

  /// Formats an obligation due date as `Due Dec 19`.
  static String formatDueDate(LocalDate date, {int? referenceYear}) {
    return 'Due ${formatShortDate(date, referenceYear: referenceYear)}';
  }

  /// Formats a Journal day-group header relative to [evaluationDate]:
  /// `Today`, `Yesterday`, `Thu, Dec 17`, or `Thu, Dec 17, 2026` (other year).
  static String formatJournalDayHeader(
    LocalDate date,
    LocalDate evaluationDate,
  ) {
    if (date == evaluationDate) {
      return 'Today';
    }
    if (date == evaluationDate.subtractDays(1)) {
      return 'Yesterday';
    }
    final weekday =
        _shortWeekdays[DateTime.utc(date.year, date.month, date.day).weekday - 1];
    final month = _shortMonths[date.month - 1];
    if (date.year != evaluationDate.year) {
      return '$weekday, $month ${date.day}, ${date.year}';
    }
    return '$weekday, $month ${date.day}';
  }
}
