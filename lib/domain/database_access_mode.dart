/// Operational access mode for the ledger database (AN-05).
enum DatabaseAccessMode {
  /// Normal read/write operation.
  readWrite,

  /// Safe read-only inspection mode entered after migration or integrity failure.
  /// All mutating commands MUST be rejected with [DomainErrorCode.readOnlyRecovery].
  readOnlyRecovery,
}
