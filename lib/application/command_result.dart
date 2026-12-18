import 'dart:convert';

/// Immutable outcome returned by a committed or idempotently replayed command (I-01).
class CommandResult {
  const CommandResult({
    required this.commandId,
    required this.commandType,
    required this.committedRevision,
    required this.wasIdempotentReplay,
    required this.data,
  });

  factory CommandResult.fromReceiptJson({
    required String commandId,
    required String commandType,
    required int committedRevision,
    required String resultJson,
    required bool wasIdempotentReplay,
  }) {
    final decoded = jsonDecode(resultJson);
    final map = decoded is Map<String, Object?>
        ? Map<String, Object?>.unmodifiable(decoded)
        : Map<String, Object?>.unmodifiable(
            (decoded as Map).map(
              (Object? k, Object? v) => MapEntry<String, Object?>(k.toString(), v),
            ),
          );
    return CommandResult(
      commandId: commandId,
      commandType: commandType,
      committedRevision: committedRevision,
      wasIdempotentReplay: wasIdempotentReplay,
      data: map,
    );
  }

  final String commandId;
  final String commandType;
  final int committedRevision;
  final bool wasIdempotentReplay;
  final Map<String, Object?> data;

  String encodeDataJson() => jsonEncode(data);
}
