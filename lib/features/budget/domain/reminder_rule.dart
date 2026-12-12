import '../../../core/date_only.dart';
import 'budget_event.dart';

/// The end-of-day reminder only fires on a day with nothing logged: no
/// expense and no card purchase dated that day. Bill payments, income and
/// corrections don't count.
abstract final class ReminderRule {
  static bool loggedOn(Iterable<BudgetEvent> events, DateTime day) {
    final d = dateOnly(day);
    return events.any(
      (e) =>
          (e is ExpenseEvent || e is CardPurchaseEvent) && dateOnly(e.at) == d,
    );
  }

  /// When the next reminder can show: today at [minuteOfDay] if that is
  /// still ahead and nothing was logged today, otherwise tomorrow. Local
  /// time.
  static DateTime next({
    required DateTime now,
    required int minuteOfDay,
    required bool loggedToday,
  }) {
    final today = DateTime(
      now.year,
      now.month,
      now.day,
      minuteOfDay ~/ 60,
      minuteOfDay % 60,
    );
    if (!loggedToday && today.isAfter(now)) return today;
    return DateTime(
      now.year,
      now.month,
      now.day + 1,
      minuteOfDay ~/ 60,
      minuteOfDay % 60,
    );
  }
}
