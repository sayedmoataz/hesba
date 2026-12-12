import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/budget/domain/budget_cycle.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/spend_preview.dart';

DateTime dec(int day, [int hour = 12]) => DateTime(2026, 12, day, hour);

void main() {
  // The spec cycle: 8,000 available over 20 days, 400 a day.
  final cycle = BudgetCycle(
    startDate: dec(1),
    salaryDate: dec(21),
    openingBalance: 850000,
    emergencyBuffer: 50000,
  );

  SpendPreview preview(
    int amount, {
    List<BudgetEvent> events = const [],
    DateTime? asOf,
    DateTime? at,
    int? cardId,
    int? replacingId,
  }) => SpendPreviewer.preview(
    cycle,
    events,
    asOf: asOf ?? dec(1),
    amount: amount,
    at: at ?? asOf ?? dec(1),
    cardId: cardId,
    replacingId: replacingId,
  )!;

  test('an expense that fits today', () {
    final p = preview(30000);
    expect(p.before.canSpend, 40000);
    expect(p.canSpendLeft, 10000);
    expect(p.overBy, 0);
    expect(p.potAfterToday, 10000);
    expect(p.dailyFromTomorrowAfter, 40000);
    expect(p.changesDaily, isFalse);
    expect(p.usesBuffer, isFalse);
  });

  test('the spec example: day 3 overspends and the daily is re-split', () {
    final p = preview(
      65000,
      events: [
        ExpenseEvent(id: 1, at: dec(1), amount: 30000),
        ExpenseEvent(id: 2, at: dec(2), amount: 45000),
      ],
      asOf: dec(3),
    );
    expect(p.before.canSpend, 45000); // daily 400 + pot 50
    expect(p.overBy, 20000);
    expect(p.canSpendLeft, 0);
    expect(p.potAfterToday, 0);
    expect(p.dailyFromTomorrowBefore, 40000);
    expect(p.dailyFromTomorrowAfter, 38823);
    expect(p.changesDaily, isTrue);
  });

  test('a backdated expense shows its effect on today', () {
    final p = preview(10000, asOf: dec(3), at: dec(1));
    expect(p.before.canSpend, 120000);
    expect(p.canSpendLeft, 110000);
  });

  test('a card purchase counts against today like cash', () {
    final p = preview(30000, cardId: 1);
    expect(p.canSpendLeft, 10000);
  });

  test('an edit replaces the stored expense', () {
    final p = preview(
      10000,
      events: [ExpenseEvent(id: 1, at: dec(1, 9), amount: 30000)],
      replacingId: 1,
    );
    expect(p.before.canSpend, 10000);
    expect(p.canSpendLeft, 30000);
  });

  test('flags the emergency buffer', () {
    expect(preview(810000).usesBuffer, isTrue);
    expect(preview(800000).usesBuffer, isFalse);
  });

  test('nothing to preview once the cycle ended', () {
    expect(
      SpendPreviewer.preview(
        cycle,
        const [],
        asOf: dec(25),
        amount: 1,
        at: dec(20),
      ),
      isNull,
    );
  });
}
