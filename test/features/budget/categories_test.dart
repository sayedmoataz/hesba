import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/launch/launch_actions.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/budget_repository.dart';
import 'package:hesba/features/budget/domain/category.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late DriftBudgetRepository repo;
  final now = DateTime(2026, 12, 5, 10);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftBudgetRepository(db, clock: () => now);
    await repo.createCycle(
      startDate: DateTime(2026, 12, 1),
      salaryDate: DateTime(2026, 12, 21),
      openingBalance: 800000,
      emergencyBuffer: 0,
    );
  });
  tearDown(() => db.close());

  Matcher refused(BudgetStorageError error) => throwsA(
    isA<BudgetStorageException>().having((e) => e.error, 'error', error),
  );

  test('a new database starts with the four categories', () async {
    final all = await repo.loadCategories();
    expect(all.map((c) => c.preset), ['coffee', 'transport', 'food', 'home']);
    expect(all.map((c) => c.name), everyElement(isNull));
  });

  test('categories can be added, renamed, priced and deleted', () async {
    final coffee = (await repo.loadCategories()).first;
    final gym = await repo.addCategory(name: '  Gym ', usualAmount: 5000);
    await repo.updateCategory(coffee.id, usualAmount: 4500);
    var all = await repo.loadCategories();
    expect(all.last.id, gym);
    expect((all.last.name, all.last.usualAmount), ('Gym', 5000));
    // A preset keeps its translated name until it gets one of its own.
    expect((all.first.name, all.first.usualAmount), (null, 4500));

    await repo.updateCategory(coffee.id, name: 'Latte');
    all = await repo.loadCategories();
    expect((all.first.name, all.first.usualAmount), ('Latte', null));

    await repo.deleteCategory(gym);
    all = await repo.loadCategories();
    expect(all.last.archived, isTrue);
  });

  test('bad category input is refused', () async {
    const e = BudgetStorageError.invalidCategory;
    expect(repo.addCategory(name: '  '), refused(e));
    expect(repo.addCategory(name: 'x' * 41), refused(e));
    expect(repo.addCategory(name: 'Gym', usualAmount: 0), refused(e));
    final gym = await repo.addCategory(name: 'Gym');
    // Only a preset can go without a name.
    expect(repo.updateCategory(gym), refused(e));
    await repo.deleteCategory(gym);
    expect(repo.updateCategory(gym, name: 'Gym 2'), refused(e));
    expect(repo.deleteCategory(999), refused(BudgetStorageError.notFound));
  });

  test('expenses and card purchases keep their category', () async {
    final coffee = (await repo.loadCategories()).first.id;
    final card = await repo.addCard(name: 'Visa', statementDay: 10, dueDay: 28);
    final cash = await repo.addExpense(
      amount: 4500,
      at: now,
      categoryId: coffee,
    );
    await repo.addCardPurchase(
      cardId: card,
      amount: 9000,
      at: now,
      categoryId: coffee,
    );
    await repo.addExpense(amount: 100, at: now);
    final events = (await repo.loadActive())!.events;
    expect(events.whereType<ExpenseEvent>().map((e) => e.categoryId), [
      coffee,
      null,
    ]);
    expect(events.whereType<CardPurchaseEvent>().single.categoryId, coffee);
    expect(CategoryRule.loggedOn(events, now), {coffee});
    expect(CategoryRule.loggedOn(events, DateTime(2026, 12, 4)), isEmpty);

    // A deleted category isn't offered for new expenses, but an expense
    // that had it keeps it when edited.
    await repo.deleteCategory(coffee);
    expect(
      repo.addExpense(amount: 100, at: now, categoryId: coffee),
      refused(BudgetStorageError.invalidCategory),
    );
    await repo.updateExpense(cash, amount: 5000, at: now, categoryId: coffee);
    final edited = (await repo.loadActive())!.expenses.firstWhere(
      (e) => e.id == cash,
    );
    expect((edited.amount, edited.categoryId), (5000, coffee));
  });

  test('reminders: add, change, delete, and go with their category', () async {
    final all = await repo.loadCategories();
    final coffee = all[0].id;
    final food = all[2].id;
    final morning = await repo.addCategoryReminder(
      categoryId: coffee,
      minuteOfDay: 9 * 60,
      weekdays: 0x1f, // Monday to Friday.
    );
    final lunch = await repo.addCategoryReminder(
      categoryId: food,
      minuteOfDay: 14 * 60,
      weekdays: CategoryReminder.everyDay,
    );
    await repo.updateCategoryReminder(
      lunch,
      categoryId: food,
      minuteOfDay: 13 * 60 + 30,
      weekdays: 0x60, // Weekend.
    );
    var reminders = await repo.loadCategoryReminders();
    expect(reminders.map((r) => (r.id, r.minuteOfDay, r.weekdays)), [
      (morning, 540, 0x1f),
      (lunch, 810, 0x60),
    ]);

    const e = BudgetStorageError.invalidCategory;
    expect(
      repo.addCategoryReminder(
        categoryId: coffee,
        minuteOfDay: 1440,
        weekdays: 1,
      ),
      refused(e),
    );
    expect(
      repo.addCategoryReminder(
        categoryId: coffee,
        minuteOfDay: 60,
        weekdays: 0,
      ),
      refused(e),
    );
    expect(
      repo.addCategoryReminder(categoryId: 999, minuteOfDay: 60, weekdays: 1),
      refused(e),
    );

    await repo.deleteCategory(coffee);
    reminders = await repo.loadCategoryReminders();
    expect(reminders.map((r) => r.id), [lunch]);
    expect(
      repo.addCategoryReminder(
        categoryId: coffee,
        minuteOfDay: 60,
        weekdays: 1,
      ),
      refused(e),
    );
    await repo.deleteCategoryReminder(lunch);
    expect(await repo.loadCategoryReminders(), isEmpty);
  });

  test('a reminder goes off on its weekdays only', () {
    const r = CategoryReminder(
      id: 1,
      categoryId: 1,
      minuteOfDay: 540,
      weekdays: 0x41, // Monday and Sunday.
    );
    expect(r.on(DateTime(2026, 12, 7)), isTrue); // Monday.
    expect(r.on(DateTime(2026, 12, 8)), isFalse);
    expect(r.on(DateTime(2026, 12, 13)), isTrue); // Sunday.
  });

  test('launch actions carry the category of a reminder', () {
    expect(LaunchAction.parse('quickAdd'), LaunchAction.quickAdd);
    expect(LaunchAction.parse('quickAdd:7'), const LaunchAction(categoryId: 7));
    expect(LaunchAction.parse('quickAdd:x'), isNull);
    expect(LaunchAction.parse('other'), isNull);
    expect(LaunchAction.parse(null), isNull);
  });
}
