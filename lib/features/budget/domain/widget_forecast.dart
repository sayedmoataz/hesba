import '../../../core/date_only.dart';
import 'budget_calculator.dart';
import 'budget_cycle.dart';
import 'budget_event.dart';

/// What the home screen widget shows on one day if nothing more is spent
/// before then.
class ForecastDay {
  const ForecastDay({
    required this.date,
    required this.canSpend,
    required this.daysLeft,
    required this.usingBuffer,
  });

  final DateTime date;
  final int canSpend;

  /// Days left that day, the day itself included.
  final int daysLeft;
  final bool usingBuffer;
}

/// The widget can't run the app, so the app works out every remaining day
/// of the cycle in advance. Each day is exactly what the app would show
/// that morning with no further spending: the cycle is replayed as of
/// that day, closing the days before it (pot, re-split and card months
/// included).
abstract final class WidgetForecast {
  static List<ForecastDay> days(
    BudgetCycle cycle,
    List<BudgetEvent> events, {
    required DateTime asOf,
  }) {
    final result = <ForecastDay>[];
    var day = dateOnly(asOf);
    final now = asOf;
    while (true) {
      // Today keeps the clock time so today's events count as they are.
      final at = day == dateOnly(now)
          ? now
          : DateTime(day.year, day.month, day.day, 12);
      final today = BudgetCalculator.replay(cycle, events, asOf: at).today;
      if (today == null || dateOnly(today.date) != day) break;
      result.add(
        ForecastDay(
          date: day,
          canSpend: today.canSpend,
          daysLeft: today.daysLeft,
          usingBuffer: today.usingBuffer,
        ),
      );
      day = DateTime.utc(day.year, day.month, day.day + 1);
    }
    return result;
  }
}
