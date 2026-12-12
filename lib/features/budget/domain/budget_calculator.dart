import '../../../core/date_only.dart';
import 'budget_cycle.dart';
import 'budget_event.dart';

/// One closed day of the cycle.
class ClosedDay {
  const ClosedDay({
    required this.date,
    required this.daily,
    required this.spent,
    required this.pot,
    required this.nextDaily,
    required this.remaining,
    required this.redistributed,
  });

  final DateTime date;

  /// The daily allowance that applied on [date].
  final int daily;

  /// Expenses logged on [date].
  final int spent;

  /// Pot after closing the day.
  final int pot;

  /// Daily allowance from the next day on.
  final int nextDaily;

  /// Unspent available money after the day.
  final int remaining;

  /// True when the pot went negative and the money was re-split.
  final bool redistributed;

  @override
  String toString() =>
      'ClosedDay($date daily=$daily spent=$spent pot=$pot '
      'nextDaily=$nextDaily remaining=$remaining'
      '${redistributed ? ' redistributed' : ''})';
}

/// What closing today would do if today's spending reached [spent].
class DayClosePreview {
  const DayClosePreview({
    required this.spent,
    required this.pot,
    required this.dailyFromTomorrow,
    required this.redistributed,
    required this.usingBuffer,
  });

  final int spent;
  final int pot;

  /// Null when today is the cycle's last day.
  final int? dailyFromTomorrow;
  final bool redistributed;
  final bool usingBuffer;
}

/// The open day: what the home screen shows.
class TodayBudget {
  const TodayBudget({
    required this.date,
    required this.plannedDaily,
    required this.pot,
    required this.spent,
    required this.remaining,
    required this.daysLeft,
  });

  final DateTime date;

  /// The plan's daily for today, even when the buffer is in use.
  final int plannedDaily;

  /// Pot carried into today, plus same-day adjustments (commitment
  /// differences, income added to pot, corrections). Can be negative until
  /// the day closes.
  final int pot;

  /// Expenses logged today so far.
  final int spent;

  /// Unspent available money (after today's expenses so far). Negative means
  /// the emergency buffer is being used.
  final int remaining;

  /// Days left, today included.
  final int daysLeft;

  bool get usingBuffer => remaining < 0;

  /// Today's daily allowance, shown as 0 when the buffer is being used.
  int get daily => usingBuffer ? 0 : plannedDaily;

  /// What can still be spent today without changing the plan. Never below 0.
  int get canSpend {
    if (usingBuffer) return 0;
    final left = plannedDaily + pot - spent;
    return left < 0 ? 0 : left;
  }

  /// True when today's spending already changes the plan.
  bool get overspent => plannedDaily + pot - spent < 0;

  /// How the plan looks if the day closed now.
  DayClosePreview get closePreview => previewSpending(0);

  /// "What if I spend [extra] more today?"
  DayClosePreview previewSpending(int extra) {
    final totalSpent = spent + extra;
    final remainingAfter = remaining - extra;
    final close = _closeDay(
      daily: plannedDaily,
      pot: pot,
      spent: totalSpent,
      remaining: remainingAfter,
      daysLeftAfter: daysLeft - 1,
    );
    return DayClosePreview(
      spent: totalSpent,
      pot: close.pot,
      dailyFromTomorrow: daysLeft > 1 ? close.daily : null,
      redistributed: close.redistributed,
      usingBuffer: remainingAfter < 0,
    );
  }
}

/// The result of replaying a cycle up to a given day.
class BudgetReplay {
  const BudgetReplay({
    required this.cycle,
    required this.closedDays,
    required this.today,
    required this.salaryDate,
    required this.balance,
    required this.unpaidCommitments,
    required this.emergencyBuffer,
    this.cardDues = const {},
  });

  final BudgetCycle cycle;
  final List<ClosedDay> closedDays;

  /// Null once every day of the cycle has closed.
  final TodayBudget? today;

  /// Salary date after any [SalaryDateChangedEvent].
  final DateTime salaryDate;

  /// Money the user is expected to have now.
  final int balance;

  /// Reserved commitments not paid yet.
  final List<ReservedCommitment> unpaidCommitments;

  /// The cycle's buffer plus money kept in it later (gam3eya payout).
  final int emergencyBuffer;

  /// What each card is owed now (zero dues left out).
  final Map<int, int> cardDues;

  int get cardDue => cardDues.values.fold(0, (sum, d) => sum + d);

  bool get isFinished => today == null;

  int get reservedCommitments =>
      unpaidCommitments.fold(0, (sum, c) => sum + c.amount);

  /// Unspent available money now.
  int get remaining =>
      balance - reservedCommitments - cardDue - emergencyBuffer;
}

/// Replays a cycle and its events day by day. Pure: no clock, no storage.
abstract final class BudgetCalculator {
  /// Replays [cycle] with [events] up to [asOf]. Days before [asOf] are
  /// closed; [asOf] itself is the open day. If [asOf] is past the cycle's
  /// last day, every day is closed and [BudgetReplay.today] is null.
  ///
  /// Events before the start date count on the start day. Events after
  /// [asOf], or after the cycle's last day, are ignored, except a salary date
  /// change made after the salary date ("salary not received yet"): it
  /// extends the cycle from the old salary date. If [asOf] is before
  /// the start date, the start day is shown as today with no events.
  static BudgetReplay replay(
    BudgetCycle cycle,
    Iterable<BudgetEvent> events, {
    required DateTime asOf,
  }) {
    final sorted = events.toList()
      ..sort((a, b) {
        final byTime = a.at.compareTo(b.at);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });

    final unpaid = {for (final c in cycle.commitments) c.id: c};
    var buffer = cycle.emergencyBuffer;
    var balance = cycle.openingBalance;
    final cardDue = {...cycle.cardDues};
    int remaining() =>
        balance -
        unpaid.values.fold<int>(0, (s, c) => s + c.amount) -
        cardDue.values.fold<int>(0, (s, d) => s + d) -
        buffer;

    // A card installment's month becomes card due on its date. Both are
    // reserved, so nothing else changes and it never counts twice.
    void moveCardParts(DateTime day) {
      final due = [
        for (final c in unpaid.values)
          if (c.cardId != null && c.dueDate != null && !c.dueDate!.isAfter(day))
            c,
      ];
      for (final c in due) {
        unpaid.remove(c.id);
        cardDue[c.cardId!] = (cardDue[c.cardId!] ?? 0) + c.amount;
      }
    }

    Map<int, int> dues() => {
      for (final e in cardDue.entries)
        if (e.value != 0) e.key: e.value,
    };

    var salaryDate = cycle.salaryDate;
    var daily = _atLeastZero(cycle.available ~/ cycle.days);
    var pot = 0;
    final closed = <ClosedDay>[];
    final today = dateOnly(asOf);

    var index = 0;
    var day = cycle.startDate;
    final firstOpenDay = today.isBefore(day) ? day : today;

    // Salary date changes applied early, when the salary didn't arrive on
    // time (see below).
    final appliedEarly = <int>{};

    void changeSalaryDate(DateTime day, DateTime newSalaryDate, int spent) {
      // The new date can't end the cycle before tomorrow.
      final tomorrow = day.add(const Duration(days: 1));
      salaryDate = newSalaryDate.isAfter(day) ? newSalaryDate : tomorrow;
      final daysLeft = daysBetween(day, salaryDate);
      // Today's spending so far is charged against the new daily.
      final remainingAtStartOfDay = remaining() + spent;
      if (pot >= 0) {
        daily = _atLeastZero((remainingAtStartOfDay - pot) ~/ daysLeft);
      } else {
        daily = _atLeastZero(remainingAtStartOfDay ~/ daysLeft);
        pot = 0;
      }
    }

    while (true) {
      if (!day.isBefore(salaryDate)) {
        // The salary day came. If, by [asOf], the user said the salary hasn't
        // arrived yet (a later salary date change), the cycle goes on from
        // the old salary date. Otherwise it is over.
        final pending = sorted
            .skip(index)
            .whereType<SalaryDateChangedEvent>()
            .where(
              (e) =>
                  !appliedEarly.contains(e.id) &&
                  !e.day.isAfter(today) &&
                  e.newSalaryDate.isAfter(day),
            );
        final change = pending.firstOrNull;
        if (change == null) break;
        appliedEarly.add(change.id);
        changeSalaryDate(day, change.newSalaryDate, 0);
      }
      if (day.isAfter(firstOpenDay)) break;

      moveCardParts(day);
      var spent = 0;

      // Apply this day's events. Events before the start date land here too.
      while (index < sorted.length &&
          !sorted[index].day.isAfter(day) &&
          !sorted[index].day.isAfter(today)) {
        final event = sorted[index++];
        if (appliedEarly.contains(event.id)) continue;
        switch (event) {
          case ExpenseEvent(:final amount):
            spent += amount;
            balance -= amount;
          case CommitmentPaidEvent(:final commitmentId, :final paidAmount):
            final commitment = unpaid.remove(commitmentId);
            if (commitment == null) break; // unknown or already paid
            balance -= paidAmount;
            pot += commitment.amount - paidAmount;
          case CommitmentAddedEvent(:final commitment):
            if (unpaid.containsKey(commitment.id)) break;
            unpaid[commitment.id] = commitment;
            pot -= commitment.amount;
            moveCardParts(day);
          case CommitmentRemovedEvent(:final commitmentId):
            final commitment = unpaid.remove(commitmentId);
            if (commitment == null) break; // unknown, paid or removed
            pot += commitment.amount;
          case ExtraIncomeEvent(:final amount, :final mode):
            balance += amount;
            switch (mode) {
              case IncomeMode.addToPot:
                pot += amount;
              case IncomeMode.spreadOverDays:
                daily += amount ~/ daysBetween(day, salaryDate);
              case IncomeMode.addToBuffer:
                buffer += amount;
            }
          case BalanceCorrectionEvent(:final actualBalance):
            pot += actualBalance - balance;
            balance = actualBalance;
          case SalaryDateChangedEvent(:final newSalaryDate):
            changeSalaryDate(day, newSalaryDate, spent);
          case CardPurchaseEvent(:final cardId, :final amount):
            spent += amount;
            cardDue[cardId] = (cardDue[cardId] ?? 0) + amount;
          case CardPaymentEvent(:final cardId, :final amount):
            balance -= amount;
            cardDue[cardId] = (cardDue[cardId] ?? 0) - amount;
        }
      }

      if (day == firstOpenDay) {
        return BudgetReplay(
          cycle: cycle,
          closedDays: closed,
          today: TodayBudget(
            date: day,
            plannedDaily: daily,
            pot: pot,
            spent: spent,
            remaining: remaining(),
            daysLeft: daysBetween(day, salaryDate),
          ),
          salaryDate: salaryDate,
          balance: balance,
          unpaidCommitments: unpaid.values.toList(),
          emergencyBuffer: buffer,
          cardDues: dues(),
        );
      }

      final close = _closeDay(
        daily: daily,
        pot: pot,
        spent: spent,
        remaining: remaining(),
        daysLeftAfter: daysBetween(day, salaryDate) - 1,
      );
      closed.add(
        ClosedDay(
          date: day,
          daily: daily,
          spent: spent,
          pot: close.pot,
          nextDaily: close.daily,
          remaining: remaining(),
          redistributed: close.redistributed,
        ),
      );
      daily = close.daily;
      pot = close.pot;
      day = day.add(const Duration(days: 1));
    }

    return BudgetReplay(
      cycle: cycle,
      closedDays: closed,
      today: null,
      salaryDate: salaryDate,
      balance: balance,
      unpaidCommitments: unpaid.values.toList(),
      emergencyBuffer: buffer,
      cardDues: dues(),
    );
  }
}

/// pot += daily - spent. If the pot goes negative and days are left, re-split
/// the remaining money over them and empty the pot.
({int daily, int pot, bool redistributed}) _closeDay({
  required int daily,
  required int pot,
  required int spent,
  required int remaining,
  required int daysLeftAfter,
}) {
  final newPot = pot + daily - spent;
  if (newPot < 0 && daysLeftAfter > 0) {
    return (
      daily: _atLeastZero(remaining ~/ daysLeftAfter),
      pot: 0,
      redistributed: true,
    );
  }
  return (daily: daily, pot: newPot, redistributed: false);
}

int _atLeastZero(int value) => value < 0 ? 0 : value;
