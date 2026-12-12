import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/budget/domain/budget_calculator.dart';
import 'package:hesba/features/budget/domain/budget_cycle.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/cycle_rollover.dart';

DateTime d(int day, [int hour = 12]) => DateTime.utc(2026, 12, day, hour);

/// Balance 9000, buffer 1000, 20 days: 400 a day.
BudgetCycle specCycle({
  Map<int, int> cardDues = const {},
  List<ReservedCommitment> commitments = const [],
}) => BudgetCycle(
  startDate: d(1),
  salaryDate: d(21),
  openingBalance:
      900000 +
      cardDues.values.fold<int>(0, (s, v) => s + v) +
      commitments.fold<int>(0, (s, c) => s + c.amount),
  emergencyBuffer: 100000,
  commitments: commitments,
  cardDues: cardDues,
);

BudgetReplay replay(BudgetCycle cycle, List<BudgetEvent> events, int day) =>
    BudgetCalculator.replay(cycle, events, asOf: d(day));

void main() {
  test('the spec example: purchase, correction, payment', () {
    final events = <BudgetEvent>[
      CardPurchaseEvent(id: 1, at: d(1, 10), cardId: 7, amount: 30000),
    ];
    var r = replay(specCycle(), events, 1);
    expect(r.today!.canSpend, 10000);
    expect(r.balance, 900000);
    expect(r.cardDues, {7: 30000});

    // The real cash is still 9000: no difference.
    events.add(
      BalanceCorrectionEvent(id: 2, at: d(1, 11), actualBalance: 900000),
    );
    r = replay(specCycle(), events, 1);
    expect(r.today!.pot, 0);
    expect(r.today!.canSpend, 10000);

    events.add(CardPaymentEvent(id: 3, at: d(1, 12), cardId: 7, amount: 30000));
    r = replay(specCycle(), events, 1);
    expect(r.balance, 870000);
    expect(r.cardDues, isEmpty);
    expect(r.today!.canSpend, 10000);
  });

  test('a partial payment leaves the rest reserved', () {
    final r = replay(specCycle(), [
      CardPurchaseEvent(id: 1, at: d(2), cardId: 7, amount: 50000),
      CardPaymentEvent(id: 2, at: d(3), cardId: 7, amount: 20000),
    ], 4);
    expect(r.cardDues, {7: 30000});
    expect(r.balance, 880000);
    // 800000 available - 50000 spent on Dec 2.
    expect(r.remaining, 750000);
  });

  test('debt entered at setup is reserved from day 1', () {
    final cycle = specCycle(cardDues: {7: 200000});
    expect(cycle.available, 800000);
    final r = replay(cycle, const [], 1);
    expect(r.today!.daily, 40000);
    expect(r.cardDues, {7: 200000});
  });

  test('a card installment month moves to card due on its date', () {
    final part = ReservedCommitment(
      id: 5,
      amount: 60000,
      cardId: 7,
      dueDate: DateTime.utc(2026, 12, 10),
    );
    final cycle = specCycle(commitments: [part]);
    final before = replay(cycle, const [], 9);
    expect(before.unpaidCommitments, [part]);
    expect(before.cardDues, isEmpty);
    final after = replay(cycle, const [], 10);
    expect(after.unpaidCommitments, isEmpty);
    expect(after.cardDues, {7: 60000});
    // Counted once: remaining and daily don't move.
    expect(after.remaining, before.remaining);
    expect(after.today!.daily, before.today!.daily);
  });

  test('unpaid card due carries to the next cycle, still reserved', () {
    final finished = replay(specCycle(), [
      CardPurchaseEvent(id: 1, at: d(2), cardId: 7, amount: 50000),
      CardPaymentEvent(id: 2, at: d(3), cardId: 7, amount: 20000),
    ], 21);
    final rollover = CycleRolloverPlanner.plan(finished);
    expect(rollover.carriedCardDues, {7: 30000});
    expect(rollover.moneyHeld, 880000);
    // 800000 - 50000 spent.
    expect(rollover.leftover, 750000);
    final next = rollover.nextCycle(
      salaryDate: DateTime.utc(2027, 1, 21),
      openingBalance: rollover.moneyHeld + 1000000,
      emergencyBuffer: 100000,
    );
    expect(next.cardDues, {7: 30000});
    expect(next.available, 1880000 - 30000 - 100000);
  });
}
