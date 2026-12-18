import '../domain/domain.dart';

/// Explicit evaluation parameters required by every pure projection engine (I-12, I-14, Q-08).
class ProjectionContext {
  ProjectionContext({
    required this.evaluationDate,
    required String timezone,
    required this.window,
    required this.committedRevision,
  }) : timezone = IanaTimezone.validate(timezone) {
    if (committedRevision < 0) {
      throw DomainException(
        DomainErrorCode.invalidInput,
        'committedRevision cannot be negative: $committedRevision.',
      );
    }
  }

  final LocalDate evaluationDate;
  final String timezone;
  final LocalDateWindow window;
  final int committedRevision;

  void assertMatchesSnapshot(LedgerSnapshot snapshot) {
    if (snapshot.committedRevision != committedRevision) {
      throw DomainException(
        DomainErrorCode.revisionMismatch,
        'ProjectionContext revision ($committedRevision) does not match '
        'snapshot revision (${snapshot.committedRevision}).',
      );
    }
  }
}
