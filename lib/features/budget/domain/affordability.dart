import '../../../core/date_only.dart';
import 'budget_calculator.dart';
import 'recurring.dart';

/// "Can I afford a new installment?": what it would do to the daily of the
/// running cycle and of every future cycle it touches. Pure: no clock, no
/// storage. Nothing is saved.
class AffordabilityInput {
  AffordabilityInput({
    required this.monthlyAmount,
    required this.months,
    required DateTime firstDue,
    required this.expectedSalary,
    required this.minimumDaily,
    required this.salaryDay,
    int? dueDay,
  }) : firstDue = dateOnly(firstDue),
       dueDay = dueDay ?? firstDue.day;

  /// Piasters a month.
  final int monthlyAmount;
  final int months;
  final DateTime firstDue;

  /// Day of the month for the later payments, clamped to each month. The
  /// first due date's day unless set (a card's statement day).
  final int dueDay;

  /// Piasters a future cycle starts with: salary only, no leftover and no
  /// emergency buffer.
  final int expectedSalary;

  /// Piasters a day the user is comfortable with.
  final int minimumDaily;

  /// Day of the month salary arrives, clamped to each month (29 becomes 28
  /// in February 2027).
  final int salaryDay;

  /// The new installment's due dates, earliest first.
  List<DateTime> get dueDates => RecurringTemplate(
    id: -1,
    name: '',
    type: RecurringType.installment,
    amount: monthlyAmount,
    dueDay: dueDay,
    firstDueMonth: firstDue,
    trackedFrom: firstDue,
    months: months,
  ).dueDates(from: firstDue, before: DateTime.utc(9999)).take(months).toList();
}

enum AffordabilityLevel { ok, belowMinimum, negative }

/// One cycle: the money it has, what's already planned, and the daily
/// before and after the new installment.
class CycleAffordability {
  const CycleAffordability({
    required this.start,
    required this.salaryDate,
    required this.isCurrent,
    required this.days,
    required this.money,
    required this.commitments,
    required this.payouts,
    required this.newPayments,
    required this.minimumDaily,
  });

  /// Today for the running cycle, else the salary date that starts it.
  final DateTime start;

  /// The salary date that ends it (belongs to the next cycle).
  final DateTime salaryDate;
  final bool isCurrent;

  /// Days from [start] up to the day before [salaryDate].
  final int days;

  /// Running cycle: money still unspent and unreserved (what's left after
  /// bills, card dues and the buffer). Future cycle: the expected salary.
  final int money;

  /// Templates' due dates in the cycle (bills at their estimate, card
  /// installment parts). Zero for the running cycle: already reserved.
  final int commitments;

  /// Gam3eya and imported payouts expected in the cycle and not received.
  final int payouts;

  /// The new installment's payments in the cycle.
  final int newPayments;

  final int minimumDaily;

  bool get touched => newPayments > 0;
  bool get hasPayouts => payouts > 0;

  int get _free => money + payouts - commitments;

  int get dailyBefore => _daily(_free);
  int get dailyAfter => _daily(_free - newPayments);

  /// The daily after if the payouts never come.
  int get dailyAfterWithoutPayouts => _daily(_free - payouts - newPayments);

  AffordabilityLevel get levelBefore => _level(_free);
  AffordabilityLevel get levelAfter => _level(_free - newPayments);
  AffordabilityLevel get levelAfterWithoutPayouts =>
      _level(_free - payouts - newPayments);

  /// The worst of the after levels, with and without payouts.
  AffordabilityLevel get worst {
    final a = levelAfter;
    final b = levelAfterWithoutPayouts;
    return a.index >= b.index ? a : b;
  }

  int _daily(int free) => days <= 0 ? free : free ~/ days;

  AffordabilityLevel _level(int free) {
    if (free < 0) return AffordabilityLevel.negative;
    if (_daily(free) < minimumDaily) return AffordabilityLevel.belowMinimum;
    return AffordabilityLevel.ok;
  }
}

class AffordabilityResult {
  const AffordabilityResult(this.cycles);

  /// The running cycle first, then each future cycle up to the one with
  /// the last payment.
  final List<CycleAffordability> cycles;

  AffordabilityLevel get worst => cycles.fold(
    AffordabilityLevel.ok,
    (w, c) => c.worst.index > w.index ? c.worst : w,
  );
}

abstract final class AffordabilityCalculator {
  /// The salary date of the month after [salaryDate]'s, on [salaryDay]
  /// clamped to that month's length.
  static DateTime nextSalaryDate(DateTime salaryDate, int salaryDay) {
    final month = DateTime.utc(salaryDate.year, salaryDate.month + 1);
    final last = DateTime.utc(month.year, month.month + 1, 0).day;
    return DateTime.utc(
      month.year,
      month.month,
      salaryDay > last ? last : salaryDay,
    );
  }

  /// [replay] must be a running cycle. [openCommitmentIds] are the running
  /// cycle's unpaid commitments, so installments already in it count
  /// towards their number of payments.
  static AffordabilityResult check(
    AffordabilityInput input, {
    required BudgetReplay replay,
    required RecurringSnapshot recurring,
    required Set<int> openCommitmentIds,
  }) {
    final today = replay.today;
    if (today == null) throw StateError('The cycle has ended');
    final newDates = input.dueDates;
    if (newDates.isEmpty || newDates.first.isBefore(today.date)) {
      throw ArgumentError.value(input.firstDue, 'firstDue');
    }

    // Salary dates that end each cycle, up to the one after the last payment.
    final ends = <DateTime>[replay.salaryDate];
    while (!ends.last.isAfter(newDates.last)) {
      ends.add(nextSalaryDate(ends.last, input.salaryDay));
    }
    final horizon = ends.last;

    final existing = RecurringPlanner.due(
      recurring,
      from: replay.salaryDate,
      before: horizon,
      openCommitmentIds: openCommitmentIds,
    );
    final payouts = RecurringPlanner.expectedPayouts(
      recurring,
      before: horizon,
    );

    int sumIn(Iterable<(DateTime, int)> items, DateTime from, DateTime to) =>
        items
            .where((i) => !i.$1.isBefore(from) && i.$1.isBefore(to))
            .fold(0, (s, i) => s + i.$2);

    final newItems = [for (final d in newDates) (d, input.monthlyAmount)];
    final dueItems = [for (final d in existing) (d.dueDate, d.amount)];
    final payoutItems = [for (final p in payouts) (p.date, p.amount)];

    final cycles = <CycleAffordability>[
      CycleAffordability(
        start: today.date,
        salaryDate: replay.salaryDate,
        isCurrent: true,
        days: today.daysLeft,
        money: today.remaining,
        commitments: 0,
        // Overdue payouts are still expected in the running cycle.
        payouts: sumIn(payoutItems, DateTime.utc(0), replay.salaryDate),
        newPayments: sumIn(newItems, today.date, replay.salaryDate),
        minimumDaily: input.minimumDaily,
      ),
      for (var i = 0; i + 1 < ends.length; i++)
        CycleAffordability(
          start: ends[i],
          salaryDate: ends[i + 1],
          isCurrent: false,
          days: daysBetween(ends[i], ends[i + 1]),
          money: input.expectedSalary,
          commitments: sumIn(dueItems, ends[i], ends[i + 1]),
          payouts: sumIn(payoutItems, ends[i], ends[i + 1]),
          newPayments: sumIn(newItems, ends[i], ends[i + 1]),
          minimumDaily: input.minimumDaily,
        ),
    ];
    return AffordabilityResult(cycles);
  }
}
