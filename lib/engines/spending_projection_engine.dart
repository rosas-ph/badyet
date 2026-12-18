import '../domain/domain.dart';
import 'projection_context.dart';

/// Actual net ordinary expenditure projection for an explicit window and revision (I-05, I-14).
class SpendingProjectionReport {
  const SpendingProjectionReport({
    required this.context,
    required this.totalExpenditure,
    required this.byCategoryId,
    required this.uncategorizedExpenditure,
    required this.includedEvents,
  });

  final ProjectionContext context;
  final Money totalExpenditure;
  final Map<String, Money> byCategoryId;
  final Money uncategorizedExpenditure;
  final List<LedgerEventRecord> includedEvents;
}

/// Pure engine computing actual net ordinary expenditure within [ProjectionContext.window].
///
/// Counts ONLY [LedgerEventType.expense] events and reversals of expense events.
/// Strictly excludes transfers, reconciliation adjustments, income receipts, and
/// opening checkpoints (I-05, AT-04, AT-11).
class SpendingProjectionEngine {
  const SpendingProjectionEngine();

  SpendingProjectionReport project(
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

    var totalSpending = Money.zero;
    var uncategorized = Money.zero;
    final byCategory = <String, Money>{};
    final included = <LedgerEventRecord>[];

    for (final event in snapshot.events) {
      if (!context.window.contains(event.effectiveLocalDate)) {
        continue;
      }

      String? effectiveCategoryId;
      var countsAsSpending = false;

      if (event.eventType == LedgerEventType.expense) {
        countsAsSpending = true;
        effectiveCategoryId = event.categoryId;
      } else if (event.eventType == LedgerEventType.correctionReversal &&
          event.reversesEventId != null) {
        final reversed = eventsById[event.reversesEventId!];
        if (reversed != null && reversed.eventType == LedgerEventType.expense) {
          countsAsSpending = true;
          effectiveCategoryId = reversed.categoryId;
        }
      }

      if (!countsAsSpending) continue;

      final effects = effectsByEventId[event.id] ?? const <CashEffectRecord>[];
      var eventSpending = Money.zero;
      for (final effect in effects) {
        // Expense cash effects are negative outflows; negate to obtain positive expenditure.
        // Reversal cash effects are positive inflows; negate to reduce expenditure.
        eventSpending = eventSpending + (-effect.signedAmount);
      }

      included.add(event);
      totalSpending = totalSpending + eventSpending;

      if (effectiveCategoryId == null) {
        uncategorized = uncategorized + eventSpending;
      } else {
        byCategory[effectiveCategoryId] =
            (byCategory[effectiveCategoryId] ?? Money.zero) + eventSpending;
      }
    }

    return SpendingProjectionReport(
      context: context,
      totalExpenditure: totalSpending,
      byCategoryId: Map<String, Money>.unmodifiable(byCategory),
      uncategorizedExpenditure: uncategorized,
      includedEvents: List<LedgerEventRecord>.unmodifiable(included),
    );
  }
}
