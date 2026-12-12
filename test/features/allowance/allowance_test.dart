import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/allowance/domain/allowance.dart';
import 'package:hesba/features/allowance/domain/expense.dart';
import 'package:hesba/features/cycle/domain/commitment.dart';
import 'package:hesba/features/cycle/domain/cycle.dart';

const egp = 100; // piasters per pound

/// Default cycle: 3,000 EGP free, recorded Dec 15, salary Dec 25 = 10 days,
/// so 300 EGP a day.
Cycle cycle({
  int balance = 3000 * egp,
  int commitments = 0,
  int buffer = 0,
  DateTime? recordedOn,
  DateTime? salary,
}) => Cycle(
  startingBalancePiasters: balance,
  startDate: DateTime.utc(2026, 12, 1),
  balanceRecordedOn: recordedOn ?? DateTime(2026, 12, 15, 10),
  nextSalaryDate: salary ?? DateTime(2026, 12, 25),
  emergencyBufferPiasters: buffer,
  commitments: [
    if (commitments > 0) Commitment(title: 'Rent', amountPiasters: commitments),
    const Commitment(
      title: 'Paid already',
      amountPiasters: 99900,
      isPaid: true,
    ),
  ],
);

var _id = 0;
Expense spent(int pounds, DateTime at) =>
    Expense(id: _id++, amount: pounds * egp, spentAt: at);

DateTime dec(int day, [int hour = 12]) => DateTime(2026, 12, day, hour);

Allowance calc({
  Cycle? c,
  List<Expense> expenses = const [],
  DateTime? today,
}) => calculateAllowance(
  cycle: c ?? cycle(),
  expenses: expenses,
  today: today ?? dec(15),
);

void main() {
  group('first day', () {
    test('splits free money evenly over days left, salary day excluded', () {
      final a = calc();
      expect(a.daysLeft, 10);
      expect(a.dailyAllowance, 300 * egp);
      expect(a.savingsPot, 0);
      expect(a.remainingToday, 300 * egp);
      expect(a.status, AllowanceStatus.onTrack);
    });

    test('subtracts unpaid commitments and emergency buffer', () {
      final a = calc(
        c: cycle(commitments: 1500 * egp, buffer: 500 * egp),
      );
      expect(a.dailyAllowance, 100 * egp);
    });

    test('rounds down and puts the leftover piasters in the pot', () {
      // 10.00 EGP over 3 days = 3.33 a day + 0.01 saved
      final a = calc(c: cycle(balance: 1000, salary: DateTime(2026, 12, 18)));
      expect(a.dailyAllowance, 333);
      expect(a.savingsPot, 1);
    });

    test('spending today lowers what is left today', () {
      final a = calc(expenses: [spent(50, dec(15, 9)), spent(25, dec(15, 23))]);
      expect(a.spentToday, 75 * egp);
      expect(a.remainingToday, 225 * egp);
      expect(a.status, AllowanceStatus.onTrack);
    });
  });

  group('savings pot', () {
    test('unspent allowance goes to the pot, daily stays the same', () {
      final a = calc(
        expenses: [spent(100, dec(15)), spent(250, dec(16))],
        today: dec(17),
      );
      expect(a.dailyAllowance, 300 * egp);
      expect(a.savingsPot, 250 * egp); // 200 + 50
    });

    test('a day with no spending saves the whole allowance', () {
      final a = calc(today: dec(18));
      expect(a.savingsPot, 900 * egp);
      expect(a.dailyAllowance, 300 * egp);
    });

    test('overspending is taken from the pot first', () {
      final a = calc(
        expenses: [spent(0 + 100, dec(15)), spent(400, dec(16))],
        today: dec(17),
      );
      // +200 then -100
      expect(a.savingsPot, 100 * egp);
      expect(a.dailyAllowance, 300 * egp);
    });

    test('overspending today that the pot covers is flagged as covered', () {
      final a = calc(
        expenses: [spent(100, dec(15)), spent(350, dec(16, 20))],
        today: dec(16, 21),
      );
      expect(a.savingsPot, 200 * egp);
      expect(a.remainingToday, -50 * egp);
      expect(a.status, AllowanceStatus.coveredBySavings);
      expect(a.savingsPotNow, 150 * egp);
      expect(a.uncoveredOverspend, 0);
    });

    test('overspending today beyond the pot is flagged', () {
      final a = calc(
        expenses: [spent(250, dec(15)), spent(400, dec(16))],
        today: dec(16, 22),
      );
      expect(a.savingsPot, 50 * egp);
      expect(a.status, AllowanceStatus.overspentToday);
      expect(a.savingsPotNow, 0);
      expect(a.uncoveredOverspend, 50 * egp);
    });
  });

  group('redistribution when the pot runs out', () {
    test('the uncovered part is split over the remaining days', () {
      // Day 1 overspends by 1,200 with an empty pot.
      // Left for 9 days: 300*9 - 1200 = 1500 -> 166.66 a day + leftovers.
      final a = calc(expenses: [spent(1500, dec(15))], today: dec(16));
      expect(a.daysLeft, 9);
      expect(a.dailyAllowance, 16666);
      expect(a.savingsPot, 6); // 150000 % 9
      // No money lost or created:
      expect(a.dailyAllowance * 9 + a.savingsPot, 1500 * egp);
    });

    test('pot is emptied before the daily allowance shrinks', () {
      // +200 saved, then 600 spent: 300 over, 200 from pot, 100 uncovered.
      // Left: 300*8 - 100 = 2300 over 8 days = 287.50
      final a = calc(
        expenses: [spent(100, dec(15)), spent(600, dec(16))],
        today: dec(17),
      );
      expect(a.dailyAllowance, 28750);
      expect(a.savingsPot, 0);
    });

    test('later savings are counted against the new, smaller daily', () {
      final a = calc(
        expenses: [spent(1500, dec(15)), spent(66, dec(16))],
        today: dec(17),
      );
      // daily 166.66, spent 66 -> +100.66 on top of 0.06
      expect(a.dailyAllowance, 16666);
      expect(a.savingsPot, 6 + 10066);
    });

    test('spending everything left puts the cycle in deficit', () {
      final a = calc(expenses: [spent(3000, dec(15))], today: dec(16));
      expect(a.status, AllowanceStatus.deficit);
      expect(a.dailyAllowance, 0);
      expect(a.savingsPot, 0);
    });

    test('total money is conserved across a messy cycle', () {
      final expenses = [
        spent(10, dec(15)),
        spent(900, dec(16)),
        spent(0 + 1, dec(17)),
        spent(450, dec(19)),
        spent(299, dec(20)),
      ];
      final a = calc(expenses: expenses, today: dec(22));
      final spentSoFar = 10 + 900 + 1 + 450 + 299;
      expect(
        a.dailyAllowance * a.daysLeft + a.savingsPot,
        (3000 - spentSoFar) * egp,
      );
    });
  });

  group('deficit', () {
    test('commitments and buffer above the balance', () {
      final a = calc(
        c: cycle(
          balance: 1000 * egp,
          commitments: 900 * egp,
          buffer: 200 * egp,
        ),
      );
      expect(a.status, AllowanceStatus.deficit);
      expect(a.dailyAllowance, 0);
    });

    test('free money of exactly zero', () {
      final a = calc(
        c: cycle(balance: 500 * egp, buffer: 500 * egp),
      );
      expect(a.status, AllowanceStatus.deficit);
    });

    test('free money smaller than the days left: 0 a day, all in the pot', () {
      final a = calc(c: cycle(balance: 5));
      expect(a.dailyAllowance, 0);
      expect(a.savingsPot, 5);
      expect(a.status, AllowanceStatus.onTrack);
    });
  });

  group('dates', () {
    test('salary tomorrow leaves one day', () {
      final a = calc(c: cycle(salary: dec(16)));
      expect(a.daysLeft, 1);
      expect(a.dailyAllowance, 3000 * egp);
    });

    test('salary today or in the past ends the cycle', () {
      for (final salary in [dec(15), dec(1)]) {
        final a = calc(c: cycle(salary: salary));
        expect(a.status, AllowanceStatus.cycleEnded);
        expect(a.daysLeft, 0);
        expect(a.dailyAllowance, 0);
      }
      final later = calc(today: dec(25));
      expect(later.status, AllowanceStatus.cycleEnded);
    });

    test('ignores expenses before the balance day and future ones', () {
      final a = calc(
        expenses: [spent(999, dec(14, 23)), spent(999, dec(16, 0))],
      );
      expect(a.spentToday, 0);
      expect(a.dailyAllowance, 300 * egp);
    });

    test('an expense earlier on the balance day still counts (guess)', () {
      // Balance typed at 10:00; coffee at 08:00 the same day is counted.
      final a = calc(expenses: [spent(30, dec(15, 8))]);
      expect(a.spentToday, 30 * egp);
    });

    test('time of day does not change the result', () {
      final early = calc(today: DateTime(2026, 12, 17, 0, 0));
      final late = calc(today: DateTime(2026, 12, 17, 23, 59, 59));
      expect(early.daysLeft, late.daysLeft);
      expect(early.savingsPot, late.savingsPot);
    });

    test('month end in a leap year', () {
      final a = calc(
        c: cycle(
          recordedOn: DateTime(2028, 2, 27),
          salary: DateTime(2028, 3, 1),
        ),
        today: DateTime(2028, 2, 27),
      );
      expect(a.daysLeft, 3); // 27, 28, 29 Feb
      expect(a.dailyAllowance, 1000 * egp);
    });

    test('year end', () {
      final a = calc(
        c: cycle(recordedOn: dec(30), salary: DateTime(2027, 1, 1)),
        today: dec(31),
      );
      expect(a.daysLeft, 1);
      expect(a.savingsPot, 1500 * egp);
    });
  });
}
