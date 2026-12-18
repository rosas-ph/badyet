import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Deterministic canonical JSON + SHA-256 fingerprint generator for idempotency (I-01, Q-07).
class CanonicalPayloadHasher {
  const CanonicalPayloadHasher._();

  static String fingerprint({
    required String commandType,
    required Map<String, Object?> payload,
  }) {
    final canonical = _canonicalize(<String, Object?>{
      'commandType': commandType,
      'payload': payload,
    });
    final encoded = jsonEncode(canonical);
    return sha256.convert(utf8.encode(encoded)).toString();
  }

  static Object? _canonicalize(Object? value) {
    if (value is Map) {
      final sortedKeys = value.keys.map((k) => k.toString()).toList()..sort();
      final result = <String, Object?>{};
      for (final key in sortedKeys) {
        result[key] = _canonicalize(value[key]);
      }
      return result;
    }
    if (value is List) {
      return value.map(_canonicalize).toList(growable: false);
    }
    return value;
  }
}
