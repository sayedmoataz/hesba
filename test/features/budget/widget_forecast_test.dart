import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/features/budget/domain/budget_cycle.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/widget_forecast.dart';

DateTime dec(int day, [int hour = 12]) => DateTime(2026, 12, day, hour);

void main() {
  // 8,000 over Dec 1-20, salary Dec 21: 400 a day.
  final cycle = BudgetCycle(
    startDate: dec(1),
    salaryDate: dec(21),
    openingBalance: 850000,
    emergencyBuffer: 50000,
  );

  test('every remaining day, assuming nothing more is spent', () {
    final days = WidgetForecast.days(cycle, [
      ExpenseEvent(id: 1, at: dec(18, 9), amount: 10000),
    ], asOf: dec(18, 22));
    expect(days.map((d) => d.date.day), [18, 19, 20]);
    // Today: 400 + pot 6,800 - 100 spent.
    expect(days[0].canSpend, 40000 + 680000 - 10000);
    expect(days[0].daysLeft, 3);
    // Tomorrow: today's unspent 300 joined the pot, plus a new daily.
    expect(days[1].canSpend, days[0].canSpend + 40000);
    expect(days[2].canSpend, days[1].canSpend + 40000);
    expect(days[2].daysLeft, 1);
  });

  test('a re-split is already in the next day', () {
    // Spending 500 today closes with the pot below zero: the rest is
    // re-split over the days left from tomorrow.
    final days = WidgetForecast.days(cycle, [
      ExpenseEvent(id: 1, at: dec(1, 9), amount: 50000),
    ], asOf: dec(1, 20));
    expect(days.first.canSpend, 0);
    expect(days[1].canSpend, 750000 ~/ 19);
    expect(days.length, 20);
  });

  test('nothing once the cycle has ended (salary day)', () {
    expect(WidgetForecast.days(cycle, const [], asOf: dec(21, 0)), isEmpty);
  });

  test('flags the emergency buffer', () {
    final days = WidgetForecast.days(cycle, [
      ExpenseEvent(id: 1, at: dec(1, 9), amount: 820000),
    ], asOf: dec(1, 20));
    expect(days.first.usingBuffer, isTrue);
    expect(days.first.canSpend, 0);
  });
}
