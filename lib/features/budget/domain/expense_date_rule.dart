import '../../../core/date_only.dart';
import 'budget_cycle.dart';

enum ExpenseDateError {
  /// Before the active cycle's first day.
  beforeCycle,

  /// On or after the (current) salary date.
  afterCycle,

  /// Later than today.
  inFuture,
}

/// An expense must be dated inside the active cycle and not in the future.
/// [salaryDate] is the current one, after any salary date change.
ExpenseDateError? checkExpenseDate({
  required BudgetCycle cycle,
  required DateTime salaryDate,
  required DateTime at,
  required DateTime now,
}) {
  final day = dateOnly(at);
  if (day.isAfter(dateOnly(now))) return ExpenseDateError.inFuture;
  if (day.isBefore(cycle.startDate)) return ExpenseDateError.beforeCycle;
  if (!day.isBefore(dateOnly(salaryDate))) return ExpenseDateError.afterCycle;
  return null;
}
