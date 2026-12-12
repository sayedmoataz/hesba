import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/budget/domain/budget_calculator.dart';
import 'package:hesba/features/budget/domain/budget_cycle.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/expense_date_rule.dart';

/// Dec [day], 2026 at [hour]:00 local time.
DateTime dec(int day, [int hour = 12, int minute = 0]) =>
    DateTime(2026, 12, day, hour, minute);

/// 20-day cycle, Dec 1 to Dec 20 (salary Dec 21), 800,000 available.
BudgetCycle cycle20({
  int balance = 800000,
  int buffer = 0,
  List<ReservedCommitment> commitments = const [],
  int salaryDay = 21,
}) => BudgetCycle(
  startDate: dec(1),
  salaryDate: dec(salaryDay),
  openingBalance: balance,
  emergencyBuffer: buffer,
  commitments: commitments,
);

var _ids = 1000;
int nextId() => _ids++;

ExpenseEvent spend(int amount, DateTime at) =>
    ExpenseEvent(id: nextId(), at: at, amount: amount);

BudgetReplay replay(
  BudgetCycle cycle,
  List<BudgetEvent> events, {
  required DateTime asOf,
}) => BudgetCalculator.replay(cycle, events, asOf: asOf);

const rentId = 1;

void main() {
  group('cycle', () {
    test('available = balance - unpaid commitments - buffer', () {
      final c = cycle20(
        balance: 1000000,
        buffer: 50000,
        commitments: const [ReservedCommitment(id: rentId, amount: 150000)],
      );
      expect(c.available, 800000);
      expect(c.days, 20);
      expect(c.lastDay, DateTime.utc(2026, 12, 20));
    });

    test('rejects a salary date on or before the start date', () {
      expect(
        () => BudgetCycle(
          startDate: dec(5),
          salaryDate: dec(5),
          openingBalance: 0,
          emergencyBuffer: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('spec example', () {
    test('800000 over 20 days, spends 30000, 45000, 65000', () {
      final r = replay(cycle20(), [
        spend(30000, dec(1)),
        spend(45000, dec(2)),
        spend(65000, dec(3)),
      ], asOf: dec(4));

      expect(r.closedDays.map((d) => d.daily), [40000, 40000, 40000]);
      expect(r.closedDays.map((d) => d.pot), [10000, 5000, 0]);
      expect(r.closedDays.last.redistributed, isTrue);
      expect(r.closedDays.last.nextDaily, 38823);
      expect(r.today!.daily, 38823);
      expect(r.today!.pot, 0);
      expect(r.today!.remaining, 660000);
      expect(r.today!.daysLeft, 17);
      // 660000 - 38823 * 17 = 9 piasters stay in remaining, not in the pot.
      expect(r.today!.remaining - 38823 * 17, 9);
    });

    test('same result with commitments and buffer around it', () {
      final r = replay(
        cycle20(
          balance: 1000000,
          buffer: 50000,
          commitments: const [ReservedCommitment(id: rentId, amount: 150000)],
        ),
        [spend(30000, dec(1)), spend(45000, dec(2)), spend(65000, dec(3))],
        asOf: dec(4),
      );
      expect(r.closedDays.map((d) => d.pot), [10000, 5000, 0]);
      expect(r.today!.daily, 38823);
    });
  });

  group('day close', () {
    test('days with no events close by themselves and the pot grows', () {
      final r = replay(cycle20(), const [], asOf: dec(6));
      expect(r.closedDays, hasLength(5));
      expect(r.closedDays.map((d) => d.pot), [
        40000,
        80000,
        120000,
        160000,
        200000,
      ]);
      expect(r.today!.pot, 200000);
      expect(r.today!.canSpend, 240000);
    });

    test('overspending is covered by the pot before redistributing', () {
      final r = replay(cycle20(), [
        spend(0, dec(1)), // pot 40000
        spend(70000, dec(2)), // pot 10000, no redistribution
      ], asOf: dec(3));
      expect(r.closedDays.map((d) => d.pot), [40000, 10000]);
      expect(r.closedDays.any((d) => d.redistributed), isFalse);
      expect(r.today!.daily, 40000);
    });

    test('rounding leftover at the start stays out of daily and pot', () {
      final c = BudgetCycle(
        startDate: dec(1),
        salaryDate: dec(4),
        openingBalance: 100000,
        emergencyBuffer: 0,
      );
      final r = replay(c, const [], asOf: dec(10));
      expect(r.isFinished, isTrue);
      expect(r.closedDays.map((d) => d.daily), [33333, 33333, 33333]);
      expect(r.closedDays.last.pot, 99999);
      expect(r.remaining, 100000);
    });

    test('a backdated expense rewrites the days after it', () {
      final events = <BudgetEvent>[spend(30000, dec(1))];
      final before = replay(cycle20(), events, asOf: dec(3));
      expect(before.today!.pot, 50000);

      events.add(spend(60000, dec(2, 9))); // logged on Dec 3, dated Dec 2
      final after = replay(cycle20(), events, asOf: dec(3));
      expect(after.closedDays.map((d) => d.pot), [10000, 0]);
      expect(after.closedDays.last.redistributed, isTrue);
      expect(after.today!.daily, 710000 ~/ 18);
    });

    test('events dated before the start count on the first day', () {
      final r = replay(cycle20(), [
        spend(10000, DateTime(2026, 11, 30)),
      ], asOf: dec(1));
      expect(r.today!.spent, 10000);
    });

    test('before the start date, nothing is applied yet', () {
      final r = replay(cycle20(), [
        spend(10000, dec(1)),
      ], asOf: DateTime(2026, 11, 28));
      expect(r.today!.date, DateTime.utc(2026, 12, 1));
      expect(r.today!.spent, 0);
      expect(r.balance, 800000);
    });

    test('events after today are ignored', () {
      final r = replay(cycle20(), [spend(10000, dec(5))], asOf: dec(2));
      expect(r.today!.remaining, 800000);
    });
  });

  group('today', () {
    test('can spend = daily + pot - spent', () {
      final r = replay(cycle20(), [
        spend(30000, dec(1)),
        spend(15000, dec(2)),
      ], asOf: dec(2));
      expect(r.today!.pot, 10000);
      expect(r.today!.canSpend, 35000);
      expect(r.today!.overspent, isFalse);
    });

    test('can spend never goes below 0; preview shows the new daily', () {
      final r = replay(cycle20(), [spend(55000, dec(1))], asOf: dec(1));
      final today = r.today!;
      expect(today.canSpend, 0);
      expect(today.overspent, isTrue);
      expect(today.daily, 40000); // unchanged until the day closes

      final preview = today.closePreview;
      expect(preview.redistributed, isTrue);
      expect(preview.pot, 0);
      expect(preview.dailyFromTomorrow, 745000 ~/ 19);

      // The preview matches what replay gives once the day closes.
      final tomorrow = replay(cycle20(), [spend(55000, dec(1))], asOf: dec(2));
      expect(tomorrow.today!.daily, preview.dailyFromTomorrow);
    });

    test('"what if I spend X" preview', () {
      final today = replay(cycle20(), const [], asOf: dec(1)).today!;
      final within = today.previewSpending(40000);
      expect(within.redistributed, isFalse);
      expect(within.pot, 0);
      expect(within.dailyFromTomorrow, 40000);

      final over = today.previewSpending(116000);
      expect(over.redistributed, isTrue);
      expect(over.dailyFromTomorrow, (800000 - 116000) ~/ 19);
    });

    test('no daily from tomorrow on the last day', () {
      final today = replay(cycle20(), const [], asOf: dec(20)).today!;
      expect(today.daysLeft, 1);
      expect(today.previewSpending(1000000).dailyFromTomorrow, isNull);
    });

    test('negative remaining shows daily 0 and the buffer warning', () {
      final r = replay(cycle20(buffer: 100000, balance: 900000), [
        spend(850000, dec(1)),
      ], asOf: dec(1));
      final today = r.today!;
      expect(today.remaining, -50000);
      expect(today.usingBuffer, isTrue);
      expect(today.daily, 0);
      expect(today.canSpend, 0);

      final next = replay(cycle20(buffer: 100000, balance: 900000), [
        spend(850000, dec(1)),
      ], asOf: dec(2));
      expect(next.today!.daily, 0);
      expect(next.today!.usingBuffer, isTrue);
    });
  });

  group('commitments', () {
    final rent = const ReservedCommitment(id: rentId, amount: 100000);
    BudgetCycle withRent() => cycle20(balance: 900000, commitments: [rent]);

    test('reserved from the start', () {
      final r = replay(withRent(), const [], asOf: dec(1));
      expect(r.today!.daily, 40000);
      expect(r.unpaidCommitments, [rent]);
    });

    test('paying less puts the difference in the pot', () {
      final r = replay(withRent(), [
        CommitmentPaidEvent(
          id: nextId(),
          at: dec(1),
          commitmentId: rentId,
          paidAmount: 80000,
        ),
      ], asOf: dec(1));
      expect(r.today!.pot, 20000);
      expect(r.today!.canSpend, 60000);
      expect(r.unpaidCommitments, isEmpty);
      expect(r.balance, 820000);
    });

    test('paying more takes it from the pot; redistributes at day close', () {
      final events = [
        CommitmentPaidEvent(
          id: nextId(),
          at: dec(1),
          commitmentId: rentId,
          paidAmount: 150000,
        ),
      ];
      final during = replay(withRent(), events, asOf: dec(1)).today!;
      expect(during.pot, -50000);
      expect(during.daily, 40000); // not redistributed yet
      expect(during.canSpend, 0);
      expect(during.closePreview.dailyFromTomorrow, 750000 ~/ 19);

      final after = replay(withRent(), events, asOf: dec(2));
      expect(after.closedDays.single.redistributed, isTrue);
      expect(after.today!.daily, 750000 ~/ 19);
      expect(after.today!.pot, 0);
    });

    test(
      'removing an unpaid commitment puts its money in the pot that day',
      () {
        final events = [
          CommitmentRemovedEvent(
            id: nextId(),
            at: dec(3),
            commitmentId: rentId,
          ),
        ];
        final r = replay(withRent(), events, asOf: dec(3));
        expect(r.today!.pot, 80000 + 100000);
        expect(r.unpaidCommitments, isEmpty);
        // Earlier days are not rewritten.
        expect(r.closedDays.map((d) => d.daily), [40000, 40000]);
        expect(r.closedDays.map((d) => d.pot), [40000, 80000]);
      },
    );

    test('removing a paid commitment does nothing', () {
      final r = replay(withRent(), [
        CommitmentPaidEvent(
          id: nextId(),
          at: dec(1),
          commitmentId: rentId,
          paidAmount: 100000,
        ),
        CommitmentRemovedEvent(id: nextId(), at: dec(2), commitmentId: rentId),
      ], asOf: dec(2));
      expect(r.today!.pot, 40000);
      expect(r.balance, 800000);
    });

    test('adding a commitment mid-cycle reserves it out of the pot', () {
      final r = replay(cycle20(), [
        CommitmentAddedEvent(
          id: nextId(),
          at: dec(3, 9),
          commitment: const ReservedCommitment(id: 7, amount: 50000),
        ),
      ], asOf: dec(4));
      // Pot was 80000 at the start of Dec 3; 30000 after reserving 50000,
      // then +40000 at the close of Dec 3.
      expect(r.closedDays.map((d) => d.pot), [40000, 80000, 70000]);
      expect(r.closedDays.map((d) => d.daily), [40000, 40000, 40000]);
      expect(r.unpaidCommitments.single.id, 7);
      expect(r.today!.remaining, 750000);
    });

    test('a commitment added beyond the pot redistributes at day close', () {
      final r = replay(cycle20(), [
        CommitmentAddedEvent(
          id: nextId(),
          at: dec(1),
          commitment: const ReservedCommitment(id: 7, amount: 95000),
        ),
      ], asOf: dec(2));
      // pot -95000 + 40000 < 0: re-split 705000 over 19 days.
      expect(r.closedDays.single.redistributed, isTrue);
      expect(r.today!.daily, 705000 ~/ 19);
    });

    test('paying the same commitment twice counts once', () {
      CommitmentPaidEvent pay(int day) => CommitmentPaidEvent(
        id: nextId(),
        at: dec(day),
        commitmentId: rentId,
        paidAmount: 100000,
      );
      final r = replay(withRent(), [pay(1), pay(2)], asOf: dec(2));
      expect(r.balance, 800000);
    });
  });

  group('extra income', () {
    test('add to pot', () {
      final r = replay(cycle20(), [
        ExtraIncomeEvent(
          id: nextId(),
          at: dec(3),
          amount: 25000,
          mode: IncomeMode.addToPot,
        ),
      ], asOf: dec(3));
      expect(r.today!.pot, 80000 + 25000);
      expect(r.today!.daily, 40000);
    });

    test(
      'spread over days left including today; leftover stays in remaining',
      () {
        final r = replay(cycle20(), [
          ExtraIncomeEvent(
            id: nextId(),
            at: dec(3),
            amount: 180005,
            mode: IncomeMode.spreadOverDays,
          ),
        ], asOf: dec(3));
        // 18 days left including Dec 3: 180005 ~/ 18 = 10000, 5 left over.
        expect(r.today!.daysLeft, 18);
        expect(r.today!.daily, 50000);
        expect(r.today!.pot, 80000);
        expect(r.today!.remaining, 980005);
        expect(r.today!.remaining - r.today!.pot - 50000 * 18, 5);
      },
    );
  });

  group('balance correction', () {
    test('two corrections in a row compare against the previous one', () {
      final r = replay(cycle20(), [
        spend(10000, dec(1)), // pot 30000, balance 790000
        BalanceCorrectionEvent(
          id: nextId(),
          at: dec(2, 9),
          actualBalance: 780000,
        ), // -10000
        BalanceCorrectionEvent(
          id: nextId(),
          at: dec(2, 10),
          actualBalance: 785000,
        ), // +5000 against 780000, not -5000 against 790000
      ], asOf: dec(2));
      expect(r.today!.pot, 25000);
      expect(r.balance, 785000);
      expect(r.today!.remaining, 785000);
    });

    test('same-day order follows the timestamp', () {
      final expenseFirst = replay(cycle20(), [
        ExpenseEvent(id: 2, at: dec(1, 9), amount: 10000),
        BalanceCorrectionEvent(id: 1, at: dec(1, 10), actualBalance: 790000),
      ], asOf: dec(1));
      expect(expenseFirst.today!.pot, 0);

      final correctionFirst = replay(cycle20(), [
        ExpenseEvent(id: 2, at: dec(1, 10), amount: 10000),
        BalanceCorrectionEvent(id: 1, at: dec(1, 9), actualBalance: 790000),
      ], asOf: dec(1));
      expect(correctionFirst.today!.pot, -10000);
      expect(correctionFirst.balance, 780000);
    });

    test('a negative pot from a correction redistributes at day close', () {
      final r = replay(cycle20(), [
        BalanceCorrectionEvent(id: nextId(), at: dec(1), actualBalance: 700000),
      ], asOf: dec(2));
      // pot = -100000 + 40000 = -60000 at close: re-split 700000 over 19.
      expect(r.closedDays.single.redistributed, isTrue);
      expect(r.today!.daily, 700000 ~/ 19);
      expect(r.today!.pot, 0);
    });
  });

  group('salary date change', () {
    test('keeps the pot and re-splits (remaining at start of today - pot)', () {
      final r = replay(cycle20(), [
        spend(20000, dec(1)), // pot 20000
        spend(5000, dec(2, 9)),
        SalaryDateChangedEvent(
          id: nextId(),
          at: dec(2, 10),
          newSalaryDate: dec(26),
        ),
      ], asOf: dec(2));
      // Remaining at start of Dec 2 = 780000; minus pot = 760000 over the
      // 24 days Dec 2..Dec 25.
      expect(r.salaryDate, DateTime.utc(2026, 12, 26));
      expect(r.today!.daysLeft, 24);
      expect(r.today!.pot, 20000);
      expect(r.today!.daily, 760000 ~/ 24);
      expect(r.today!.spent, 5000);
      expect(r.closedDays.single.daily, 40000); // past days untouched
    });

    test('with a negative pot, re-splits remaining and empties the pot', () {
      final r = replay(
        cycle20(
          balance: 900000,
          commitments: const [ReservedCommitment(id: rentId, amount: 100000)],
        ),
        [
          spend(40000, dec(1)), // pot 0
          CommitmentPaidEvent(
            id: nextId(),
            at: dec(2, 9),
            commitmentId: rentId,
            paidAmount: 130000,
          ), // pot -30000
          SalaryDateChangedEvent(
            id: nextId(),
            at: dec(2, 10),
            newSalaryDate: dec(26),
          ),
        ],
        asOf: dec(2),
      );
      expect(r.today!.pot, 0);
      expect(r.today!.daily, 730000 ~/ 24);
    });

    test('salary not received yet: extends the cycle from the old date', () {
      final events = <BudgetEvent>[
        spend(800000 - 40000, dec(1)), // leaves 40000; pot negative
        SalaryDateChangedEvent(
          id: nextId(),
          at: dec(23),
          newSalaryDate: dec(25),
        ),
      ];
      // On Dec 22, before saying anything, the cycle looks finished.
      expect(
        replay(cycle20(), events.take(1).toList(), asOf: dec(22)).isFinished,
        isTrue,
      );

      final r = replay(cycle20(), events, asOf: dec(23));
      expect(r.isFinished, isFalse);
      expect(r.salaryDate, DateTime.utc(2026, 12, 25));
      // Dec 21 and 22 are days of the old cycle now; Dec 23 is today.
      expect(r.closedDays.last.date, DateTime.utc(2026, 12, 22));
      expect(r.today!.daysLeft, 2);
      expect(
        r.today!.remaining,
        40000 - r.closedDays.skip(20).fold<int>(0, (s, d) => s + d.spent),
      );
    });

    test('expenses on the extra days count against the old cycle', () {
      final r = replay(cycle20(), [
        spend(5000, dec(21, 10)),
        SalaryDateChangedEvent(
          id: nextId(),
          at: dec(22),
          newSalaryDate: dec(24),
        ),
      ], asOf: dec(22));
      // Pot after Dec 20 is 19 * 40000 + 40000 = 800000 (nothing spent).
      // On Dec 21 the plan is re-split keeping the pot: 0 / 3 days = 0.
      expect(r.closedDays.last.date, DateTime.utc(2026, 12, 21));
      expect(r.closedDays.last.spent, 5000);
      expect(r.today!.pot, 800000 - 5000);
      expect(r.today!.remaining, 795000);
    });

    test('moving the salary earlier shortens the cycle', () {
      final r = replay(cycle20(), [
        SalaryDateChangedEvent(id: nextId(), at: dec(3), newSalaryDate: dec(6)),
      ], asOf: dec(10));
      expect(r.isFinished, isTrue);
      expect(r.closedDays, hasLength(5));
      expect(r.salaryDate, DateTime.utc(2026, 12, 6));
    });
  });

  group('expense date', () {
    ExpenseDateError? check(DateTime at, {DateTime? salary}) =>
        checkExpenseDate(
          cycle: cycle20(),
          salaryDate: salary ?? dec(21),
          at: at,
          now: dec(10, 8),
        );

    test('inside the cycle and not in the future', () {
      expect(check(dec(1, 0)), isNull);
      expect(check(dec(10, 23)), isNull); // later today is fine
      expect(check(dec(11)), ExpenseDateError.inFuture);
      expect(check(DateTime(2026, 11, 30)), ExpenseDateError.beforeCycle);
    });

    test('uses the current salary date', () {
      expect(check(dec(8), salary: dec(8)), ExpenseDateError.afterCycle);
      expect(check(dec(7), salary: dec(8)), isNull);
    });
  });
}
