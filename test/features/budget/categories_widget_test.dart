import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/app.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/launch/launch_actions.dart';
import 'package:hesba/core/reminder/reminder_scheduler.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late DriftBudgetRepository repo;
  final now = DateTime(2026, 12, 7, 10); // A Monday.
  late int coffee;
  late int food;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftBudgetRepository(db, clock: () => now);
    await repo.createCycle(
      startDate: DateTime(2026, 12, 1),
      salaryDate: DateTime(2026, 12, 21),
      openingBalance: 800000,
      emergencyBuffer: 0,
    );
    final all = await repo.loadCategories();
    coffee = all[0].id;
    food = all[2].id;
    await repo.updateCategory(coffee, usualAmount: 4500);
  });

  Future<void> launch(
    WidgetTester tester, {
    LaunchActions? launches,
    ReminderScheduler? reminders,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      HesbaApp(
        budgetRepository: repo,
        launchActions: launches,
        reminderScheduler: reminders,
        clock: () => now,
        refreshAtMidnight: false,
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tearDownApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  Finder amountField() => find.descendant(
    of: find.byKey(const Key('expenseAmount')),
    matching: find.byType(TextField),
  );

  String amountText(WidgetTester tester) =>
      tester.widget<TextField>(amountField()).controller!.text;

  bool chipSelected(WidgetTester tester, int id) =>
      tester.widget<ChoiceChip>(find.byKey(Key('category-$id'))).selected;

  testWidgets('quick add: a chip picks the category and its usual amount', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.byKey(const Key('addExpense')));
    await tester.pumpAndSettle();
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Work transport'), findsOneWidget);
    expect(chipSelected(tester, coffee), isFalse);

    await tester.tap(find.byKey(Key('category-$coffee')));
    await tester.pumpAndSettle();
    expect(amountText(tester), '45');
    // Another chip with no usual amount leaves the amount alone; tapping
    // the picked chip again clears the pick.
    await tester.tap(find.byKey(Key('category-$food')));
    await tester.pumpAndSettle();
    expect((chipSelected(tester, food), amountText(tester)), (true, '45'));
    await tester.tap(find.byKey(Key('category-$food')));
    await tester.pumpAndSettle();
    expect(chipSelected(tester, food), isFalse);
    await tester.tap(find.byKey(Key('category-$coffee')));
    await tester.tap(find.byKey(const Key('saveExpense')));
    await tester.pumpAndSettle();

    final expense = (await repo.loadActive())!.expenses.single;
    expect((expense.amount, expense.categoryId), (4500, coffee));
    expect(find.text('Coffee'), findsOneWidget); // On the expense row.

    // A typed amount isn't replaced by a chip; no chip is fine too.
    await tester.tap(find.byKey(const Key('addExpense')));
    await tester.pumpAndSettle();
    await tester.enterText(amountField(), '30');
    await tester.tap(find.byKey(Key('category-$coffee')));
    await tester.pumpAndSettle();
    expect(amountText(tester), '30');
    await tester.tap(find.byKey(Key('category-$coffee')));
    await tester.tap(find.byKey(const Key('saveExpense')));
    await tester.pumpAndSettle();
    final second = (await repo.loadActive())!.expenses.last;
    expect((second.amount, second.categoryId), (3000, null));
    await tearDownApp(tester);
  });

  testWidgets("today's expenses of one category show as one line", (
    tester,
  ) async {
    final first = await repo.addExpense(
      amount: 2000,
      at: DateTime(2026, 12, 7, 8),
      categoryId: food,
    );
    await repo.addExpense(
      amount: 4500,
      at: DateTime(2026, 12, 7, 8, 30),
      categoryId: coffee,
      note: 'Latte',
    );
    await repo.addExpense(
      amount: 700,
      at: DateTime(2026, 12, 7, 9),
      note: 'Bread',
    );
    await repo.addExpense(
      amount: 2000,
      at: DateTime(2026, 12, 7, 9, 30),
      categoryId: food,
      note: 'Lunch',
    );
    await repo.addExpense(amount: 300, at: DateTime(2026, 12, 7, 9, 40));
    // Yesterday's food isn't today's.
    await repo.addExpense(
      amount: 1000,
      at: DateTime(2026, 12, 6, 9),
      categoryId: food,
    );
    await launch(tester);

    expect(find.text('Food, 40 EGP (2)'), findsOneWidget);
    // One coffee and the uncategorized ones stay as they were.
    expect(find.text('45 EGP'), findsOneWidget);
    expect(find.text('Coffee · Latte'), findsOneWidget);
    expect(find.text('7 EGP'), findsOneWidget);
    expect(find.text('3 EGP'), findsOneWidget);
    expect(find.text('Lunch'), findsNothing);

    await tester.tap(find.text('Food, 40 EGP (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('20 EGP'), findsNWidgets(2));

    // Each is still its own record: delete one, edit the other.
    await tester.drag(
      find.byKey(ValueKey('expense-$first')),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Food, '), findsNothing);
    expect(find.text('Food · Lunch'), findsOneWidget);
    final record = await repo.loadActive();
    // Lunch and yesterday's food.
    expect(record!.expenses.where((e) => e.categoryId == food), hasLength(2));
    await tearDownApp(tester);
  });

  testWidgets('a category reminder opens quick add with it picked', (
    tester,
  ) async {
    final launches = _FakeLaunchActions(LaunchAction(categoryId: coffee));
    await launch(tester, launches: launches, locale: const Locale('ar'));
    expect(find.byKey(const Key('expenseAmount')), findsOneWidget);
    expect(find.text('قهوة'), findsOneWidget);
    expect(chipSelected(tester, coffee), isTrue);
    expect(amountText(tester), '45');
    await tester.tap(find.byKey(const Key('saveExpense')));
    await tester.pumpAndSettle();
    final expense = (await repo.loadActive())!.expenses.single;
    expect((expense.amount, expense.categoryId), (4500, coffee));

    // While running, a reminder for a category with no usual amount.
    launches.controller.add(LaunchAction(categoryId: food));
    await tester.pumpAndSettle();
    expect(chipSelected(tester, food), isTrue);
    expect(amountText(tester), '');
    await tearDownApp(tester);
  });

  testWidgets('categories and reminders are set up in settings', (
    tester,
  ) async {
    final reminders = _FakeReminders();
    await launch(tester, reminders: reminders);
    await tester.tap(find.byKey(const Key('openSettings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openCategories')));
    await tester.pumpAndSettle();
    expect(find.text('Usually 45 EGP'), findsOneWidget);

    await tester.tap(find.byKey(const Key('addCategory')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('categoryName')), 'Gym');
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('categoryUsual')),
        matching: find.byType(TextField),
      ),
      '50',
    );
    await tester.tap(find.byKey(const Key('saveCategory')));
    await tester.pumpAndSettle();
    expect(find.text('Usually 50 EGP'), findsOneWidget);
    final gym = (await repo.loadCategories()).last;
    expect((gym.name, gym.usualAmount), ('Gym', 5000));

    // Renaming a preset to its own name keeps it translated.
    await tester.tap(find.byKey(Key('categoryTile-$coffee')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveCategory')));
    await tester.pumpAndSettle();
    expect((await repo.loadCategories()).first.name, isNull);

    await tester.tap(find.byKey(const Key('addReminder')));
    await tester.pumpAndSettle();
    expect(reminders.permissionAsked, 1);
    await tester.tap(find.byKey(const Key('reminderCategory')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gym').last);
    await tester.pumpAndSettle();
    // Weekdays only: Saturday (5) and Sunday (6) off.
    await tester.tap(find.byKey(const Key('weekday-5')));
    await tester.tap(find.byKey(const Key('weekday-6')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveReminder')));
    await tester.pumpAndSettle();

    final alarm = reminders.alarms.last.single;
    expect(
      (alarm.categoryId, alarm.minuteOfDay, alarm.weekdays),
      (gym.id, 9 * 60, 0x1f),
    );
    expect(alarm.title, 'Did you log Gym today?');
    expect(find.textContaining('9:00 AM'), findsOneWidget);

    // Logging the category tells the device to skip today's reminder.
    expect(reminders.loggedCategories.last.$2, isEmpty);
    await repo.addExpense(amount: 5000, at: now, categoryId: gym.id);
    await tester.pumpAndSettle();
    final (day, ids) = reminders.loggedCategories.last;
    expect(day, DateTime.utc(2026, 12, 7));
    expect(ids, {gym.id});

    // Deleting the category removes it from quick add and its reminder.
    await tester.tap(find.byKey(Key('categoryTile-${gym.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('deleteCategory')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmDeleteCategory')));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('categoryTile-${gym.id}')), findsNothing);
    expect(reminders.alarms.last, isEmpty);
    await tearDownApp(tester);
  });
}

class _FakeReminders implements ReminderScheduler {
  int permissionAsked = 0;
  final alarms = <List<CategoryAlarm>>[];
  final loggedCategories = <(DateTime, Set<int>)>[];

  @override
  Future<void> configure({
    required bool enabled,
    required int minuteOfDay,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> setLogged(DateTime day, bool logged) async {}

  @override
  Future<void> configureCategories(List<CategoryAlarm> alarms) async =>
      this.alarms.add(alarms);

  @override
  Future<void> setLoggedCategories(DateTime day, Set<int> categoryIds) async =>
      loggedCategories.add((day, categoryIds));

  @override
  Future<bool> requestPermission() async {
    permissionAsked++;
    return true;
  }
}

class _FakeLaunchActions implements LaunchActions {
  _FakeLaunchActions(this.initial);

  LaunchAction? initial;
  final controller = StreamController<LaunchAction>.broadcast();

  @override
  Stream<LaunchAction> get actions => controller.stream;

  @override
  Future<LaunchAction?> takeInitial() async {
    final a = initial;
    initial = null;
    return a;
  }
}
