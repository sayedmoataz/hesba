import 'budget_calculator.dart';
import 'budget_cycle.dart';
import 'budget_event.dart';

/// "What if I spend X?": today's numbers before and after an expense that
/// isn't saved. Pure: the cycle is replayed with the expense added, so a
/// backdated day, a card purchase or a balance correction on that day all
/// come out exactly as saving it would.
class SpendPreview {
  const SpendPreview({required this.before, required this.after});

  /// Today now.
  final TodayBudget before;

  /// Today with the expense saved.
  final TodayBudget after;

  /// What could still be spent today without changing the plan.
  int get canSpendLeft => after.canSpend;

  /// How much the expense goes past today's daily + pot; 0 when it fits.
  int get overBy {
    final left = after.plannedDaily + after.pot - after.spent;
    return left < 0 ? -left : 0;
  }

  /// Closing today with nothing more spent.
  DayClosePreview get close => after.closePreview;

  /// The pot once today closes.
  int get potAfterToday => close.pot;

  /// Daily from tomorrow, before and after; null on the cycle's last day.
  int? get dailyFromTomorrowBefore => before.closePreview.dailyFromTomorrow;
  int? get dailyFromTomorrowAfter => close.dailyFromTomorrow;

  bool get changesDaily => dailyFromTomorrowAfter != dailyFromTomorrowBefore;

  /// The expense would eat into the emergency buffer.
  bool get usesBuffer => after.usingBuffer || close.usingBuffer;
}

abstract final class SpendPreviewer {
  /// Id given to the expense being previewed: after every stored event at
  /// the same time, like a newly saved one.
  static const _previewId = 1 << 52;

  /// Today's numbers if [amount] were spent at [at], in cash or on
  /// [cardId]. [replacingId] previews an edit: that expense is left out.
  /// Null once the cycle has ended.
  static SpendPreview? preview(
    BudgetCycle cycle,
    List<BudgetEvent> events, {
    required DateTime asOf,
    required int amount,
    required DateTime at,
    int? cardId,
    int? replacingId,
  }) {
    final before = BudgetCalculator.replay(cycle, events, asOf: asOf).today;
    if (before == null) return null;
    final added = cardId == null
        ? ExpenseEvent(id: _previewId, at: at, amount: amount)
        : CardPurchaseEvent(
            id: _previewId,
            at: at,
            cardId: cardId,
            amount: amount,
          );
    final after = BudgetCalculator.replay(cycle, [
      for (final e in events)
        if (e.id != replacingId) e,
      added,
    ], asOf: asOf).today;
    if (after == null) return null;
    return SpendPreview(before: before, after: after);
  }
}
