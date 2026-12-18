import '../domain/domain.dart';
import 'projection_context.dart';

/// Actual received income projection for an explicit inclusive window and revision (I-04, I-14).
class IncomeProjectionReport {
  const IncomeProjectionReport({
    required this.context,
    required this.totalReceivedIncome,
    required this.bySourceId,
    required this.unassignedSourceIncome,
    required this.includedEvents,
  });

  final ProjectionContext context;
  final Money totalReceivedIncome;
  final Map<String, Money> bySourceId;
  final Money unassignedSourceIncome;
  final List<LedgerEventRecord> includedEvents;
}

/// Pure engine computing actual received income within [ProjectionContext.window].
///
/// Counts ONLY actual [LedgerEventType.income] receipts and reversals of income events.
/// Strictly excludes opening checkpoints, expected income schedules, transfers,
/// expenses, and reconciliation adjustments (D3, OD-01, I-04).
class IncomeProjectionEngine {
  const IncomeProjectionEngine();

  IncomeProjectionReport project(
    LedgerSnapshot snapshot,
    ProjectionContext context,
  ) {
    context.assertMatchesSnapshot(snapshot);

    final eventsById = <String, LedgerEventRecord>{
      for (final event in snapshot.events) event.id: event,
    };

    final effectsByEventId = <String, List<CashEffectRecord>>{};
    for (final effect in snapshot.cashEffects) {
      effectsByEventId
          .putIfAbsent(effect.eventId, () => <CashEffectRecord>[])
          .add(effect);
    }

    var totalIncome = Money.zero;
    var unassigned = Money.zero;
    final bySource = <String, Money>{};
    final included = <LedgerEventRecord>[];

    for (final event in snapshot.events) {
      if (!context.window.contains(event.effectiveLocalDate)) {
        continue;
      }

      String? effectiveSourceId;
      var countsAsIncome = false;

      if (event.eventType == LedgerEventType.income) {
        countsAsIncome = true;
        effectiveSourceId = event.incomeSourceId;
      } else if (event.eventType == LedgerEventType.correctionReversal &&
          event.reversesEventId != null) {
        final reversed = eventsById[event.reversesEventId!];
        if (reversed != null && reversed.eventType == LedgerEventType.income) {
          countsAsIncome = true;
          effectiveSourceId = reversed.incomeSourceId;
        }
      }

      if (!countsAsIncome) continue;

      final effects = effectsByEventId[event.id] ?? const <CashEffectRecord>[];
      var eventSum = Money.zero;
      for (final effect in effects) {
        eventSum = eventSum + effect.signedAmount;
      }

      included.add(event);
      totalIncome = totalIncome + eventSum;

      if (effectiveSourceId == null) {
        unassigned = unassigned + eventSum;
      } else {
        bySource[effectiveSourceId] =
            (bySource[effectiveSourceId] ?? Money.zero) + eventSum;
      }
    }

    return IncomeProjectionReport(
      context: context,
      totalReceivedIncome: totalIncome,
      bySourceId: Map<String, Money>.unmodifiable(bySource),
      unassignedSourceIncome: unassigned,
      includedEvents: List<LedgerEventRecord>.unmodifiable(included),
    );
  }
}
