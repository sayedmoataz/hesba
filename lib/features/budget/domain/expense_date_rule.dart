import '../../../core/date_only.dart';
import 'budget_cycle.dart';

/// Why a date was refused for an expense, a bill payment or income.
enum ExpenseDateError {
  /// Before the active cycle's first day.
  beforeCycle,

  /// On or after the (current) salary date.
  afterCycle,

  /// Later than today.
  inFuture,

  /// A payment dated before its bill was added.
  beforeBillAdded,
}

/// An entry must be dated inside the active cycle and not in the future.
/// [salaryDate] is the current one, after any salary date change.
/// [notBefore], when given, is the earliest allowed day (a bill added
/// mid-cycle can't be paid before it was added).
ExpenseDateError? checkExpenseDate({
  required BudgetCycle cycle,
  required DateTime salaryDate,
  required DateTime at,
  required DateTime now,
  DateTime? notBefore,
}) {
  final day = dateOnly(at);
  if (day.isAfter(dateOnly(now))) return ExpenseDateError.inFuture;
  if (day.isBefore(cycle.startDate)) return ExpenseDateError.beforeCycle;
  if (!day.isBefore(dateOnly(salaryDate))) return ExpenseDateError.afterCycle;
  if (notBefore != null && day.isBefore(dateOnly(notBefore))) {
    return ExpenseDateError.beforeBillAdded;
  }
  return null;
}
