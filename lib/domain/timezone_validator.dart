import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'domain_failure.dart';

/// Explicit IANA timezone validator backed by the timezone database (D4, I-14).
class IanaTimezone {
  IanaTimezone._();

  static bool _initialized = false;

  /// Ensures the embedded IANA timezone database is loaded once.
  static void ensureInitialized() {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  /// Validates and returns a canonical IANA timezone identifier (e.g. `Asia/Manila`).
  static String validate(String timezoneId) {
    ensureInitialized();
    final trimmed = timezoneId.trim();
    if (trimmed.isEmpty) {
      throw const DomainException(
        DomainErrorCode.invalidTimezone,
        'IANA timezone cannot be empty.',
      );
    }
    if (trimmed == 'UTC') {
      return 'UTC';
    }
    try {
      tz.getLocation(trimmed);
      return trimmed;
    } on tz.LocationNotFoundException {
      throw DomainException(
        DomainErrorCode.invalidTimezone,
        'Unknown IANA timezone "$timezoneId".',
        details: <String, Object?>{'timezone': timezoneId},
      );
    }
  }
}
