import '../domain/domain.dart';
import 'projection_context.dart';

/// Derived settlement and reservation breakdown for a single obligation occurrence (I-08, AT-06, AT-14).
class ObligationOccurrenceProjection {
  const ObligationOccurrenceProjection({
    required this.occurrenceId,
    required this.templateId,
    required this.occurrenceKey,
    required this.scheduleRevision,
    required this.dueLocalDate,
    required this.dueAmount,
    required this.paidAmount,
    required this.unpaidAmount,
    required this.status,
    required this.reservedByAccountId,
    required this.totalReserved,
    required this.isDueToday,
    required this.isDueInWindow,
  });

  final String occurrenceId;
  final String templateId;
  final String occurrenceKey;
  final int scheduleRevision;
  final LocalDate dueLocalDate;
  final Money dueAmount;
  final Money paidAmount;
  final Money unpaidAmount;
  final ObligationStatus status;
  final Map<String, Money> reservedByAccountId;
  final Money totalReserved;
  final bool isDueToday;
  final bool isDueInWindow;

  Money reservedOnAccount(String accountId) =>
      reservedByAccountId[accountId] ?? Money.zero;
}

/// Complete obligation projection report at one committed revision (I-08, I-12, AT-06, AT-14).
class ObligationProjectionReport {
  const ObligationProjectionReport({
    required this.context,
    required this.occurrencesById,
    required this.dueTodayOccurrences,
    required this.dueInWindowOccurrences,
    required this.totalUnpaidInWindow,
    required this.totalReserved,
  });

  final ProjectionContext context;
  final Map<String, ObligationOccurrenceProjection> occurrencesById;
  final List<ObligationOccurrenceProjection> dueTodayOccurrences;
  final List<ObligationOccurrenceProjection> dueInWindowOccurrences;
  final Money totalUnpaidInWindow;
  final Money totalReserved;

  ObligationOccurrenceProjection occurrenceOf(String occurrenceId) {
    final occ = occurrencesById[occurrenceId];
    if (occ == null) {
      throw DomainException(
        DomainErrorCode.occurrenceNotFound,
        'ObligationOccurrence "$occurrenceId" not found in projection report.',
      );
    }
    return occ;
  }
}

/// Pure, stateless engine deriving obligation settlement status, unpaid amounts,
/// active per-account reservations, and due-date matching (I-08, AT-06, AT-14).
class ObligationProjectionEngine {
  const ObligationProjectionEngine();

  /// Convenience projection evaluating an exact UTC [instantUtc] in an explicit
  /// IANA [timezone] so `00:01` and `23:59` local time resolve identically (AT-14).
  ObligationProjectionReport projectAtInstant(
    LedgerSnapshot snapshot, {
    required DateTime instantUtc,
    required String timezone,
    required LocalDateWindow window,
    required int committedRevision,
  }) {
    final evaluationDate = LocalDate.fromUtcInstantInTimezone(
      instantUtc,
      timezone,
    );
    return project(
      snapshot,
      ProjectionContext(
        evaluationDate: evaluationDate,
        timezone: timezone,
        window: window,
        committedRevision: committedRevision,
      ),
    );
  }

  ObligationProjectionReport project(
    LedgerSnapshot snapshot,
    ProjectionContext context,
  ) {
    context.assertMatchesSnapshot(snapshot);

    final paidByOccurrence = <String, Money>{};
    for (final app in snapshot.paymentApplications) {
      paidByOccurrence[app.occurrenceId] =
          (paidByOccurrence[app.occurrenceId] ?? Money.zero) + app.signedAmount;
    }

    final reservedByOccAndAccount = <String, Map<String, Money>>{};
    for (final move in snapshot.reservationMovements) {
      final byAcc = reservedByOccAndAccount.putIfAbsent(
        move.occurrenceId,
        () => <String, Money>{},
      );
      byAcc[move.accountId] =
          (byAcc[move.accountId] ?? Money.zero) + move.signedAmount;
    }

    final projections = <String, ObligationOccurrenceProjection>{};
    final dueToday = <ObligationOccurrenceProjection>[];
    final dueInWindow = <ObligationOccurrenceProjection>[];
    var totalUnpaidInWindow = Money.zero;
    var totalReservedAll = Money.zero;

    for (final occ in snapshot.obligationOccurrences) {
      final paid = paidByOccurrence[occ.id] ?? Money.zero;
      final unpaid = occ.dueAmount - paid;
      final ObligationStatus status;
      if (paid.isZero) {
        status = ObligationStatus.unpaid;
      } else if (unpaid.isZero) {
        status = ObligationStatus.settled;
      } else {
        status = ObligationStatus.partial;
      }

      final rawResMap = reservedByOccAndAccount[occ.id] ?? const <String, Money>{};
      final nonZeroResMap = <String, Money>{};
      var occTotalReserved = Money.zero;
      for (final entry in rawResMap.entries) {
        if (!entry.value.isZero) {
          nonZeroResMap[entry.key] = entry.value;
          occTotalReserved = occTotalReserved + entry.value;
        }
      }

      final isDueToday = occ.dueLocalDate == context.evaluationDate;
      final isDueInWindow = context.window.contains(occ.dueLocalDate);

      final projection = ObligationOccurrenceProjection(
        occurrenceId: occ.id,
        templateId: occ.templateId,
        occurrenceKey: occ.occurrenceKey,
        scheduleRevision: occ.scheduleRevision,
        dueLocalDate: occ.dueLocalDate,
        dueAmount: occ.dueAmount,
        paidAmount: paid,
        unpaidAmount: unpaid,
        status: status,
        reservedByAccountId: Map<String, Money>.unmodifiable(nonZeroResMap),
        totalReserved: occTotalReserved,
        isDueToday: isDueToday,
        isDueInWindow: isDueInWindow,
      );

      projections[occ.id] = projection;
      totalReservedAll = totalReservedAll + occTotalReserved;
      if (isDueToday) {
        dueToday.add(projection);
      }
      if (isDueInWindow) {
        dueInWindow.add(projection);
        totalUnpaidInWindow = totalUnpaidInWindow + unpaid;
      }
    }

    return ObligationProjectionReport(
      context: context,
      occurrencesById:
          Map<String, ObligationOccurrenceProjection>.unmodifiable(projections),
      dueTodayOccurrences:
          List<ObligationOccurrenceProjection>.unmodifiable(dueToday),
      dueInWindowOccurrences:
          List<ObligationOccurrenceProjection>.unmodifiable(dueInWindow),
      totalUnpaidInWindow: totalUnpaidInWindow,
      totalReserved: totalReservedAll,
    );
  }
}
