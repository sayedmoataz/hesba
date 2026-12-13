import '../../../core/date_only.dart';
import 'budget_event.dart';

/// What an expense was for. The seeded ones have a [preset] and show in the
/// app's language until renamed ([name] set). An [archived] category is no
/// longer offered, but past expenses keep its label.
class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    this.preset,
    this.name,
    this.usualAmount,
    this.archived = false,
  }) : assert(preset != null || name != null);

  final int id;

  /// coffee, transport, food or home.
  final String? preset;
  final String? name;

  /// Prefilled in quick add when picked.
  final int? usualAmount;
  final bool archived;
}

/// A reminder to log [categoryId] at [minuteOfDay] (local time) on
/// [weekdays]: bit 0 is Monday, bit 6 Sunday.
class CategoryReminder {
  const CategoryReminder({
    required this.id,
    required this.categoryId,
    required this.minuteOfDay,
    required this.weekdays,
  });

  final int id;
  final int categoryId;
  final int minuteOfDay;
  final int weekdays;

  static const everyDay = 127;

  /// Whether it goes off on [day]'s weekday.
  bool on(DateTime day) => weekdays & (1 << (day.weekday - 1)) != 0;
}

abstract final class CategoryRule {
  /// Categories with an expense or card purchase dated [day]. A category
  /// reminder is skipped on a day its category was logged.
  static Set<int> loggedOn(Iterable<BudgetEvent> events, DateTime day) {
    final d = dateOnly(day);
    return {
      for (final e in events)
        if (dateOnly(e.at) == d)
          ?switch (e) {
            ExpenseEvent(:final categoryId) => categoryId,
            CardPurchaseEvent(:final categoryId) => categoryId,
            _ => null,
          },
    };
  }
}
