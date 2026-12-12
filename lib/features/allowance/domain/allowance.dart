import 'package:equatable/equatable.dart';

import '../../../core/date_only.dart';
import '../../cycle/domain/cycle.dart';
import 'expense.dart';

enum AllowanceStatus {
  /// Today's spending is within today's allowance.
  onTrack,

  /// Over today's allowance, but the savings pot covers the difference.
  coveredBySavings,

  /// Over today's allowance and the pot is empty: the rest of the cycle's
  /// days will get a smaller allowance from tomorrow.
  overspentToday,

  /// The money left doesn't cover commitments and buffer: nothing is spendable.
  deficit,

  /// Today is on or after the salary date: set up a new cycle.
  cycleEnded,
}

class Allowance extends Equatable {
  const Allowance({
    required this.status,
    required this.daysLeft,
    required this.dailyAllowance,
    required this.savingsPot,
    required this.spentToday,
  });

  final AllowanceStatus status;

  /// Days from today up to, not including, the salary day. Today counts.
  final int daysLeft;

  /// Today's allowance. Fixed for the day; it only changes after a day where
  /// overspending emptied the pot.
  final int dailyAllowance;

  /// Savings collected before today (unspent allowance + rounding leftovers).
  final int savingsPot;

  final int spentToday;

  /// dailyAllowance - spentToday. Negative when over today's allowance.
  int get remainingToday => dailyAllowance - spentToday;

  /// What the pot holds once today's overspending, if any, is taken from it.
  /// Today's unspent allowance is added only when the day ends.
  int get savingsPotNow {
    final over = remainingToday < 0 ? -remainingToday : 0;
    return savingsPot > over ? savingsPot - over : 0;
  }

  /// Today's spending that the pot could not cover (0 if none).
  int get uncoveredOverspend {
    final over = remainingToday < 0 ? -remainingToday : 0;
    return over > savingsPot ? over - savingsPot : 0;
  }

  @override
  List<Object?> get props => [
    status,
    daysLeft,
    dailyAllowance,
    savingsPot,
    spentToday,
  ];

  @override
  String toString() =>
      'Allowance($status, days=$daysLeft, daily=$dailyAllowance, '
      'pot=$savingsPot, spent=$spentToday)';
}

/// Pure calculation of today's allowance. No I/O, no clock: pass [today].
///
/// On the day the balance was recorded (cycle start, or last correction):
///   daily = (balance - unpaid commitments - emergency buffer) / days left,
///   rounded down; the rounding leftover goes into the savings pot.
/// At the end of each day:
///   - unspent allowance goes into the savings pot;
///   - overspending is taken from the pot first;
///   - whatever the pot can't cover is taken from the money set aside for the
///     remaining days, and that money is split again over those days.
Allowance calculateAllowance({
  required Cycle cycle,
  required Iterable<Expense> expenses,
  required DateTime today,
}) {
  final startDay = dateOnly(cycle.balanceRecordedOn);
  final todayDay = dateOnly(today);
  final salaryDay = dateOnly(cycle.nextSalaryDate);

  // Spending per day index (0 = the day the balance was recorded).
  final spentByDay = <int, int>{};
  for (final e in expenses) {
    final i = daysBetween(startDay, e.spentAt);
    if (i < 0) continue; // already reflected in the recorded balance
    spentByDay[i] = (spentByDay[i] ?? 0) + e.amount;
  }

  final todayIndex = daysBetween(startDay, todayDay);
  final spentToday = spentByDay[todayIndex] ?? 0;
  final daysLeft = daysBetween(todayDay, salaryDay);

  final cycleDays = daysBetween(startDay, salaryDay);
  final pool = cycle.spendablePiasters;

  if (cycleDays <= 0 || daysLeft <= 0) {
    return Allowance(
      status: AllowanceStatus.cycleEnded,
      daysLeft: 0,
      dailyAllowance: 0,
      savingsPot: 0,
      spentToday: spentToday,
    );
  }

  var daily = 0;
  var pot = 0;
  var inDeficit = pool <= 0;
  if (!inDeficit) {
    daily = pool ~/ cycleDays;
    pot = pool % cycleDays;
  }

  // Close every day from the start up to yesterday.
  for (var day = 0; day < todayIndex; day++) {
    if (inDeficit) continue; // nothing left to share; stay at zero
    final spent = spentByDay[day] ?? 0;
    if (spent <= daily) {
      pot += daily - spent;
      continue;
    }
    final over = spent - daily;
    if (over <= pot) {
      pot -= over;
      continue;
    }
    final shortfall = over - pot;
    pot = 0;
    final remainingDays = cycleDays - day - 1;
    final reserve = daily * remainingDays - shortfall;
    if (reserve <= 0) {
      inDeficit = true;
      daily = 0;
    } else {
      daily = reserve ~/ remainingDays;
      pot = reserve % remainingDays;
    }
  }

  final AllowanceStatus status;
  if (inDeficit) {
    status = AllowanceStatus.deficit;
  } else if (spentToday <= daily) {
    status = AllowanceStatus.onTrack;
  } else if (spentToday - daily <= pot) {
    status = AllowanceStatus.coveredBySavings;
  } else {
    status = AllowanceStatus.overspentToday;
  }

  return Allowance(
    status: status,
    daysLeft: daysLeft,
    dailyAllowance: daily,
    savingsPot: pot,
    spentToday: spentToday,
  );
}
