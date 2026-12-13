import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/app.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/db/drift_backup_service.dart';
import 'package:hesba/core/home_widget/home_widget_bridge.dart';
import 'package:hesba/core/launch/launch_actions.dart';
import 'package:hesba/core/reminder/reminder_scheduler.dart';
import 'package:hesba/core/settings/settings_store.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/domain/budget_repository.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/recurring.dart';
import 'package:hesba/features/settings/presentation/cubit/locale_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'fixtures/fake_import.dart';

DateTime dec(int day, [int hour = 10]) => DateTime(2026, 12, day, hour);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late DriftBudgetRepository repo;
  late DateTime now;

  setUp(() {
    now = dec(1);
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftBudgetRepository(db, clock: () => now);
  });

  Future<void> launch(WidgetTester tester, {Locale? locale}) async {
    await tester.pumpWidget(
      HesbaApp(
        budgetRepository: repo,
        clock: () => now,
        refreshAtMidnight: false,
        locale: locale ?? const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tearDownApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  /// Dec 1 to Dec 20 (salary Dec 21), 8,000 EGP free: 400 EGP a day.
  Future<void> seedCycle({List<NewCommitment> commitments = const []}) =>
      repo.createCycle(
        startDate: dec(1),
        salaryDate: dec(21),
        openingBalance:
            800000 + commitments.fold<int>(0, (s, c) => s + c.amount),
        emergencyBuffer: 0,
        commitments: commitments,
      );

  Future<void> pickDay(WidgetTester tester, Key field, int day) async {
    await tester.tap(find.byKey(field));
    await tester.pumpAndSettle();
    await tester.tap(find.text('$day').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  String canSpend(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('canSpend'))).data!;

  Future<void> enterExpense(WidgetTester tester, String amount) async {
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('expenseAmount')),
        matching: find.byType(TextField),
      ),
      amount,
    );
    await tester.tap(find.byKey(const Key('saveExpense')));
    await tester.pumpAndSettle();
  }

  testWidgets('first launch: setup validates, then shows home', (tester) async {
    await launch(tester);
    expect(find.text('Set up your cycle'), findsOneWidget);
    expect(find.text('Money you had on Dec 1, 2026'), findsOneWidget);

    await tester.tap(find.byKey(const Key('saveCycle')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid amount'), findsOneWidget);
    expect(find.text('Pick the day your next salary arrives'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('balanceField')),
        matching: find.byType(TextField),
      ),
      '8000',
    );
    await pickDay(tester, const Key('salaryDateField'), 21);
    await tester.ensureVisible(find.byKey(const Key('saveCycle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveCycle')));
    await tester.pumpAndSettle();

    expect(canSpend(tester), '400 EGP');
    expect(find.text('20'), findsOneWidget); // days left
    await tearDownApp(tester);
  });

  testWidgets('add, edit and delete an expense', (tester) async {
    await seedCycle();
    await launch(tester);
    expect(canSpend(tester), '400 EGP');

    await tester.tap(find.byKey(const Key('addExpense')));
    await tester.pumpAndSettle();
    await enterExpense(tester, '300');
    expect(canSpend(tester), '100 EGP');
    expect(find.byKey(const Key('overspentNote')), findsNothing);

    // Edit to go over today's amount: the new daily is previewed.
    await tester.tap(find.text('300 EGP').last);
    await tester.pumpAndSettle();
    expect(find.text('Edit expense'), findsOneWidget);
    await enterExpense(tester, '450');
    expect(canSpend(tester), '0 EGP');
    // (800,000 - 45,000) / 19 days = 39,736 piasters.
    expect(
      find.text(
        "You went over today's amount. From tomorrow your daily will be "
        '397.36 EGP.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('450 EGP').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('deleteExpense')));
    await tester.pumpAndSettle();
    expect(canSpend(tester), '400 EGP');
    expect(find.text('Nothing logged today.'), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('a backdated expense updates the pot', (tester) async {
    await seedCycle();
    now = dec(3);
    await launch(tester);
    // Two untouched days: pot 800 EGP, can spend 1,200 EGP.
    expect(canSpend(tester), '1,200 EGP');

    await tester.tap(find.byKey(const Key('addExpense')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quickAddDay')));
    await tester.pumpAndSettle();
    await pickDay(tester, const Key('entryDate'), 1);
    await enterExpense(tester, '100');
    expect(canSpend(tester), '1,100 EGP');
    expect(find.text('Nothing logged today.'), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('warns when the emergency buffer is in use', (tester) async {
    await repo.createCycle(
      startDate: dec(1),
      salaryDate: dec(21),
      openingBalance: 900000,
      emergencyBuffer: 100000,
    );
    await repo.addExpense(amount: 850000, at: dec(1));
    await launch(tester);
    expect(canSpend(tester), '0 EGP');
    expect(find.byKey(const Key('bufferWarning')), findsOneWidget);
    expect(find.text('0 EGP'), findsWidgets); // daily shown as 0
    await tearDownApp(tester);
  });

  testWidgets('activity is grouped by day', (tester) async {
    await seedCycle();
    await repo.addExpense(amount: 1500, at: dec(1, 9), note: 'Fuul');
    now = dec(2);
    await repo.addExpense(amount: 2500, at: dec(2, 9));
    await launch(tester);

    await tester.tap(find.byKey(const Key('cycleMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menuActivity')));
    await tester.pumpAndSettle();
    expect(find.text('Dec 2, 2026'), findsOneWidget);
    expect(find.text('Dec 1, 2026'), findsOneWidget);
    expect(find.text('Fuul'), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('fixing the balance replays the cycle', (tester) async {
    await seedCycle();
    await launch(tester);
    await tester.tap(find.byKey(const Key('cycleMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menuFixSetup')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('fixBalance')),
        matching: find.byType(TextField),
      ),
      '10000',
    );
    await tester.tap(find.byKey(const Key('saveFix')));
    await tester.pumpAndSettle();
    expect(canSpend(tester), '500 EGP');
    await tearDownApp(tester);
  });

  group('salary day', () {
    testWidgets('shows the leftover and carries unpaid bills', (tester) async {
      await seedCycle(
        commitments: const [NewCommitment(title: 'Rent', amount: 100000)],
      );
      await repo.addExpense(amount: 700000, at: dec(1));
      now = dec(21);
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await launch(tester);

      expect(find.text('Start a new cycle'), findsOneWidget);
      expect(find.text('Left from the last cycle: 1,000 EGP'), findsOneWidget);
      expect(find.text('Money you had on Dec 21, 2026'), findsOneWidget);
      expect(find.text('Rent'), findsOneWidget);
      expect(find.text('From last cycle'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('bufferField')),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        '1,000',
      );

      // Removing the carried bill adds its money to the suggested buffer.
      await tester.tap(find.byKey(const Key('removeCommitment0')));
      await tester.pumpAndSettle();
      expect(find.text('Rent'), findsNothing);
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('bufferField')),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        '2,000',
      );

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('balanceField')),
          matching: find.byType(TextField),
        ),
        '12000',
      );
      await pickDay(tester, const Key('salaryDateField'), 31);
      await tester.tap(find.byKey(const Key('saveCycle')));
      await tester.pumpAndSettle();

      // Dec 21 to Dec 30: 10 days; 12,000 - 2,000 buffer = 10,000 EGP.
      expect(canSpend(tester), '1,000 EGP');
      final active = (await repo.loadActive())!;
      expect(active.cycle.startDate, DateTime.utc(2026, 12, 21));
      expect(active.commitments, isEmpty);
      await tearDownApp(tester);
    });

    testWidgets('salary not received yet keeps the cycle going', (
      tester,
    ) async {
      await seedCycle();
      now = dec(21);
      await launch(tester);
      expect(find.text('Start a new cycle'), findsOneWidget);

      await tester.tap(find.byKey(const Key('salaryNotReceived')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('23').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Back on home: 8,000 EGP pot is kept, nothing left to re-split.
      expect(find.byKey(const Key('canSpend')), findsOneWidget);
      expect(canSpend(tester), '8,000 EGP');
      expect(
        (await repo.loadActive())!.replay(now).salaryDate,
        DateTime.utc(2026, 12, 23),
      );
      await tearDownApp(tester);
    });

    testWidgets('a missed expense can be added to the old cycle', (
      tester,
    ) async {
      await seedCycle();
      now = dec(22);
      await launch(tester);
      expect(find.text('Left from the last cycle: 8,000 EGP'), findsOneWidget);

      await tester.tap(find.byKey(const Key('addMissedExpense')));
      await tester.pumpAndSettle();
      expect(find.text('Dec 20, 2026'), findsOneWidget); // last cycle day
      await enterExpense(tester, '250');
      expect(find.text('Left from the last cycle: 7,750 EGP'), findsOneWidget);
      await tearDownApp(tester);
    });
  });

  group('bills, income and corrections', () {
    void tall(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> openMenu(WidgetTester tester, String item) async {
      await tester.tap(find.byKey(const Key('cycleMenu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(item)));
      await tester.pumpAndSettle();
    }

    Future<void> typeInto(WidgetTester tester, String key, String text) =>
        tester.enterText(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(TextField),
          ),
          text,
        );

    testWidgets('paying less than reserved adds the difference to the pot', (
      tester,
    ) async {
      tall(tester);
      await seedCycle(
        commitments: const [NewCommitment(title: 'Rent', amount: 100000)],
      );
      await launch(tester);
      final rent = (await repo.loadActive())!.commitments.single.id;
      expect(find.text('Rent'), findsOneWidget);

      await tester.tap(find.byKey(Key('payBill-$rent')));
      await tester.pumpAndSettle();
      expect(find.text('Pay Rent'), findsOneWidget);
      await typeInto(tester, 'entryAmount', '800');
      await tester.tap(find.byKey(const Key('savePayment')));
      await tester.pumpAndSettle();

      expect(canSpend(tester), '600 EGP');
      expect(find.text('No unpaid bills.'), findsOneWidget);

      // Deleting the payment from Activity makes the bill unpaid again.
      await openMenu(tester, 'menuActivity');
      expect(find.text('Paid Rent'), findsOneWidget);
      await tester.drag(find.text('Paid Rent'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Rent'), findsOneWidget);
      expect(canSpend(tester), '400 EGP');
      await tearDownApp(tester);
    });

    testWidgets('adding and removing a bill mid-cycle moves the pot', (
      tester,
    ) async {
      tall(tester);
      await seedCycle(
        commitments: const [NewCommitment(title: 'Rent', amount: 100000)],
      );
      await launch(tester);

      await tester.tap(find.byKey(const Key('addBill')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('billTitle')), 'Gym');
      await typeInto(tester, 'billAmount', '300');
      await tester.tap(find.byKey(const Key('saveBill')));
      await tester.pumpAndSettle();
      expect(find.text('Gym'), findsOneWidget);
      expect(canSpend(tester), '100 EGP');

      final rent = (await repo.loadActive())!.commitments
          .firstWhere((c) => c.title == 'Rent')
          .id;
      await tester.tap(find.byKey(Key('removeBill-$rent')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirmRemoveBill')));
      await tester.pumpAndSettle();
      expect(find.text('Rent'), findsNothing);
      expect(canSpend(tester), '1,100 EGP');
      await tearDownApp(tester);
    });

    testWidgets('extra income spread over the days left', (tester) async {
      tall(tester);
      await seedCycle();
      await launch(tester);
      await openMenu(tester, 'menuIncome');
      await typeInto(tester, 'entryAmount', '190');
      await tester.tap(find.text('Spread over the days left'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('saveIncome')));
      await tester.pumpAndSettle();
      // 19,000 / 20 days = 950 more a day.
      expect(canSpend(tester), '409.50 EGP');
      await tearDownApp(tester);
    });

    testWidgets('a correction moves the pot; later entries ask before/after', (
      tester,
    ) async {
      tall(tester);
      await seedCycle();
      await launch(tester);
      await openMenu(tester, 'menuCorrection');
      expect(
        find.textContaining('Hesba expects you have 8,000 EGP.'),
        findsOneWidget,
      );
      await typeInto(tester, 'correctionAmount', '7900');
      await tester.tap(find.byKey(const Key('saveCorrection')));
      await tester.pumpAndSettle();
      expect(canSpend(tester), '300 EGP');

      await tester.tap(find.byKey(const Key('addExpense')));
      await tester.pumpAndSettle();
      expect(
        find.text('This day has a balance correction. When did this happen?'),
        findsOneWidget,
      );
      await typeInto(tester, 'expenseAmount', '100');
      await tester.tap(find.byKey(const Key('saveExpense')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('slotMissing')), findsOneWidget);

      await tester.tap(find.byKey(const Key('correctionSlot1')));
      await tester.tap(find.byKey(const Key('saveExpense')));
      await tester.pumpAndSettle();
      expect(canSpend(tester), '200 EGP');

      // Saved just after the correction.
      final expense = (await repo.loadActive())!.expenses.single;
      expect(expense.at.isAfter(now), isTrue);
      await tearDownApp(tester);
    });
  });

  group('recurring', () {
    void tall(WidgetTester tester) {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> typeInto(WidgetTester tester, String key, String text) =>
        tester.enterText(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(TextField),
          ),
          text,
        );

    testWidgets('an installment added mid-cycle shows as a bill', (
      tester,
    ) async {
      tall(tester);
      await seedCycle();
      now = dec(4);
      await launch(tester);
      expect(canSpend(tester), '1,600 EGP'); // 3 closed days in the pot

      await tester.tap(find.byKey(const Key('cycleMenu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menuRecurring')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('addTemplate')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('templateName')), 'Phone');
      await typeInto(tester, 'templateAmount', '500');
      await pickDay(tester, const Key('templateFirstDue'), 10);
      await tester.enterText(find.byKey(const Key('templateMonths')), '3');
      await tester.enterText(find.byKey(const Key('templateAlreadyPaid')), '1');
      await tester.tap(find.byKey(const Key('saveTemplate')));
      await tester.pumpAndSettle();

      expect(find.text('Phone'), findsOneWidget);
      expect(find.textContaining('Paid 1 of 3'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('500 EGP · Due Dec 10, 2026 · 2 of 3'), findsOneWidget);
      // Reserved out of the pot today.
      expect(canSpend(tester), '1,100 EGP');
      await tearDownApp(tester);
    });

    testWidgets('setup is prefilled; a removed due date is skipped', (
      tester,
    ) async {
      tall(tester);
      await repo.addTemplate(
        TemplateInput(
          name: 'Internet',
          type: RecurringType.bill,
          amount: 30000,
          dueDay: 15,
          firstDueMonth: DateTime.utc(2026, 12),
        ),
        at: now,
      );
      await repo.addTemplate(
        TemplateInput(
          name: 'Car',
          type: RecurringType.installment,
          amount: 200000,
          dueDay: 5,
          firstDueMonth: DateTime.utc(2026, 12),
          months: 12,
          alreadyPaid: 4,
        ),
        at: now,
      );
      await launch(tester);
      expect(find.text('Internet'), findsNothing);

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('balanceField')),
          matching: find.byType(TextField),
        ),
        '10000',
      );
      await pickDay(tester, const Key('salaryDateField'), 21);
      expect(find.text('Car'), findsOneWidget);
      expect(find.text('Due Dec 5, 2026 · 5 of 12'), findsOneWidget);
      expect(find.text('Internet'), findsOneWidget);

      // Internet is removed from this cycle only.
      await tester.tap(find.byKey(const Key('removeCommitment1')));
      await tester.pumpAndSettle();
      expect(find.text('Internet'), findsNothing);
      await tester.tap(find.byKey(const Key('saveCycle')));
      await tester.pumpAndSettle();

      expect(find.text('Car'), findsOneWidget);
      final active = (await repo.loadActive())!;
      expect(active.cycle.reservedCommitments, 200000);
      expect(
        active.commitments.where((c) => c.skipped).single.title,
        'Internet',
      );
      expect((await repo.loadRecurring()).templates, hasLength(2));
      await tearDownApp(tester);
    });

    testWidgets('skipping a due date in setup moves the payment later', (
      tester,
    ) async {
      tall(tester);
      await repo.addTemplate(
        TemplateInput(
          name: 'Car',
          type: RecurringType.installment,
          amount: 200000,
          dueDay: 5,
          firstDueMonth: DateTime.utc(2026, 12),
          months: 2,
        ),
        at: now,
      );
      await launch(tester);
      // Salary on Feb 21: Dec, Jan and Feb 5 are inside, two payments left.
      await tester.tap(find.byKey(const Key('salaryDateField')));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '2/21/2027');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Due Dec 5, 2026 · 1 of 2'), findsOneWidget);
      expect(find.text('Due Jan 5, 2027 · 2 of 2'), findsOneWidget);
      expect(find.textContaining('Feb 5, 2027'), findsNothing);

      await tester.tap(find.byKey(const Key('removeCommitment0')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Dec 5, 2026'), findsNothing);
      expect(find.text('Due Jan 5, 2027 · 1 of 2'), findsOneWidget);
      expect(find.text('Due Feb 5, 2027 · 2 of 2'), findsOneWidget);
      await tearDownApp(tester);
    });

    Future<void> openSchedule(WidgetTester tester, String name) async {
      await tester.tap(find.byKey(const Key('cycleMenu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menuRecurring')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }

    String rowStatus(WidgetTester tester, String key) => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(Text),
          ),
        )
        .last
        .data!;

    testWidgets('obligation schedule: change, pay and mark paid outside', (
      tester,
    ) async {
      tall(tester);
      await seedCycle();
      now = dec(4);
      final id = await repo.addTemplate(
        TemplateInput(
          name: 'Car',
          type: RecurringType.installment,
          amount: 200000,
          dueDay: 15,
          firstDueMonth: DateTime.utc(2026, 12),
          months: 4,
          alreadyPaid: 1,
        ),
        at: dec(1, 9),
      );
      await launch(tester);
      await openSchedule(tester, 'Car');

      expect(
        find.textContaining(
          'Total 8,000 EGP · Paid 2,000 EGP · Left 6,000 EGP',
        ),
        findsOneWidget,
      );
      expect(find.text('1 paid before Hesba · 2,000 EGP'), findsOneWidget);
      expect(rowStatus(tester, 'row-$id-2026-12-01'), 'Due');
      expect(rowStatus(tester, 'row-$id-2027-01-01'), 'Upcoming');
      expect(find.text('2 of 4'), findsOneWidget);

      // A new amount for January.
      await tester.tap(find.byKey(Key('row-$id-2027-01-01')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rowChange')));
      await tester.pumpAndSettle();
      await typeInto(tester, 'rowAmount', '1500');
      await tester.tap(find.byKey(const Key('saveRow')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(Key('row-$id-2027-01-01')),
          matching: find.text('1,500 EGP'),
        ),
        findsOneWidget,
      );

      // Paid outside this balance: asks first, then no cash moves.
      final cash = (await repo.loadActive())!.replay(now).balance;
      await tester.tap(find.byKey(Key('row-$id-2026-12-01')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rowPaidOutside')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining("This won't reduce your cash"),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('confirmPaidOutside')));
      await tester.pumpAndSettle();
      expect(rowStatus(tester, 'row-$id-2026-12-01'), 'Paid');
      expect(find.text('2 of 4 · Paid outside this balance'), findsOneWidget);
      expect((await repo.loadActive())!.replay(now).balance, cash);

      // February paid early from current money.
      await tester.tap(find.byKey(Key('row-$id-2027-02-01')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rowPayFromBalance')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('saveRowPay')));
      await tester.pumpAndSettle();
      expect(rowStatus(tester, 'row-$id-2027-02-01'), 'Paid');
      expect((await repo.loadActive())!.replay(now).balance, cash - 200000);
      expect(
        find.textContaining(
          'Total 7,500 EGP · Paid 6,000 EGP · Left 1,500 EGP',
        ),
        findsOneWidget,
      );

      // Both can be undone, after a confirmation, with the cash restored.
      Future<void> undo(String key) async {
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('rowPayFromBalance')), findsNothing);
        await tester.tap(find.byKey(const Key('rowUndo')));
        await tester.pumpAndSettle();
        expect(find.textContaining('goes back to unpaid'), findsOneWidget);
        await tester.tap(find.byKey(const Key('confirmUndo')));
        await tester.pumpAndSettle();
      }

      await undo('row-$id-2027-02-01');
      expect(rowStatus(tester, 'row-$id-2027-02-01'), 'Upcoming');
      expect((await repo.loadActive())!.replay(now).balance, cash);
      await undo('row-$id-2026-12-01');
      expect(rowStatus(tester, 'row-$id-2026-12-01'), 'Due');
      expect(find.text('2 of 4'), findsOneWidget);
      expect((await repo.loadActive())!.replay(now).balance, cash);
      await tearDownApp(tester);
    });

    testWidgets('a received payout can be undone', (tester) async {
      tall(tester);
      await seedCycle();
      now = dec(4);
      final id = await repo.addTemplate(
        TemplateInput(
          name: 'Circle',
          type: RecurringType.gam3eya,
          amount: 100000,
          dueDay: 5,
          firstDueMonth: DateTime.utc(2026, 7),
          months: 10,
          payoutMonth: DateTime.utc(2026, 12),
          payoutAmount: 1000000,
        ),
        at: dec(1, 9),
      );
      final cash = (await repo.loadActive())!.replay(now).balance;
      await repo.receivePayout(
        templateId: id,
        amount: 1000000,
        mode: IncomeMode.addToBuffer,
        at: now,
      );
      await launch(tester);
      await openSchedule(tester, 'Circle');
      expect(rowStatus(tester, 'row-$id-payout'), 'Received');
      await tester.tap(find.byKey(Key('row-$id-payout')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('rowUndo')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirmUndo')));
      await tester.pumpAndSettle();
      expect(rowStatus(tester, 'row-$id-payout'), isNot('Received'));
      expect((await repo.loadActive())!.replay(now).balance, cash);
      expect(find.text('Undone'), findsOneWidget);
      await tearDownApp(tester);
    });

    testWidgets('an imported payout can be linked to a gam3eya', (
      tester,
    ) async {
      tall(tester);
      await seedCycle();
      now = dec(4);
      final id = await repo.addTemplate(
        TemplateInput(
          name: 'Circle',
          type: RecurringType.gam3eya,
          amount: 100000,
          dueDay: 5,
          firstDueMonth: DateTime.utc(2027, 1),
          months: 10,
        ),
        at: now,
      );
      final payout = await db
          .into(db.standalonePayouts)
          .insert(
            StandalonePayoutsCompanion.insert(
              name: 'Imported',
              amount: 950000,
              date: DateTime.utc(2026, 12, 10),
            ),
          );
      await launch(tester, locale: const Locale('ar'));
      await tester.tap(find.byKey(const Key('cycleMenu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menuRecurring')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Circle'));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('row-$id-payout')), findsNothing);
      await tester.tap(find.byKey(Key('linkPayout-$id')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('pickPayout-$payout')));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('row-$id-payout')), findsOneWidget);
      expect(rowStatus(tester, 'row-$id-payout'), 'مستني');
      expect(tester.takeException(), isNull);
      await tearDownApp(tester);
    });

    testWidgets('gam3eya payout received into the buffer', (tester) async {
      tall(tester);
      await seedCycle();
      now = dec(5);
      await repo.addTemplate(
        TemplateInput(
          name: 'Family',
          type: RecurringType.gam3eya,
          amount: 100000,
          dueDay: 3,
          firstDueMonth: DateTime.utc(2027, 1),
          months: 10,
          payoutMonth: DateTime.utc(2026, 12),
          payoutAmount: 1000000,
        ),
        at: now,
      );
      await launch(tester);
      final before = canSpend(tester);
      expect(find.text('Family payout'), findsOneWidget);
      expect(find.text('10,000 EGP · Dec 3, 2026'), findsOneWidget);

      await tester.tap(find.byKey(const Key('receivePayout-t1')));
      await tester.pumpAndSettle();
      expect(
        find.text('Kept in the emergency buffer. Daily doesn\'t change.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('savePayout')));
      await tester.pumpAndSettle();

      expect(find.text('Family payout'), findsNothing);
      expect(canSpend(tester), before);
      final replay = (await repo.loadActive())!.replay(now);
      expect(replay.emergencyBuffer, 1000000);
      await tearDownApp(tester);
    });
  });

  testWidgets('credit card: add, buy with it, pay it', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await seedCycle();
    await launch(tester);
    expect(canSpend(tester), '400 EGP');

    await tester.tap(find.byKey(const Key('cycleMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menuCards')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('addCard')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('cardName')), 'Visa');
    await tester.enterText(find.byKey(const Key('cardStatementDay')), '25');
    await tester.enterText(find.byKey(const Key('cardDueDay')), '15');
    await tester.tap(find.byKey(const Key('saveCard')));
    await tester.pumpAndSettle();
    expect(find.text('Visa'), findsOneWidget);
    expect(find.text('Nothing due'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // A 300 purchase on the card: counts against today, cash stays.
    await tester.tap(find.byKey(const Key('addExpense')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('payCard-1')));
    await tester.pumpAndSettle();
    await enterExpense(tester, '300');
    expect(canSpend(tester), '100 EGP');
    expect(find.text('Due 300 EGP · Pay by Dec 15, 2026'), findsOneWidget);
    expect((await repo.loadActive())!.replay(now).balance, 800000);

    // Paying the card isn't an expense.
    await tester.tap(find.byKey(const Key('homePayCard-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveCardPayment')));
    await tester.pumpAndSettle();
    expect(canSpend(tester), '100 EGP');
    expect(find.byKey(const Key('homeCard-1')), findsNothing);
    final r = (await repo.loadActive())!.replay(now);
    expect(r.balance, 770000);
    expect(r.cardDues, isEmpty);
    await tearDownApp(tester);
  });

  testWidgets('a card installment month cannot be removed', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final card = await repo.addCard(name: 'Visa', statementDay: 10, dueDay: 28);
    await seedCycle();
    now = dec(4);
    await repo.addCardInstallment(
      cardId: card,
      name: 'TV',
      monthlyAmount: 100000,
      months: 3,
      at: now,
    );
    final month = (await repo.loadActive())!.commitments.single;
    await launch(tester);
    expect(find.byKey(Key('bill-${month.id}')), findsOneWidget);
    expect(find.byKey(Key('removeBill-${month.id}')), findsNothing);
    expect(find.byKey(Key('payBill-${month.id}')), findsNothing);
    await tearDownApp(tester);

    // The next cycle's month is listed, but it can't be removed.
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftBudgetRepository(db, clock: () => now);
    // Statement on the 25th: the first month falls in the next cycle.
    final card2 = await repo.addCard(
      name: 'Visa',
      statementDay: 25,
      dueDay: 28,
    );
    await seedCycle();
    await repo.addCardInstallment(
      cardId: card2,
      name: 'TV',
      monthlyAmount: 100000,
      months: 3,
      at: now,
    );
    now = dec(21);
    await launch(tester);
    await pickDay(tester, const Key('salaryDateField'), 31);
    expect(find.text('TV'), findsOneWidget);
    expect(find.byKey(const Key('removeCommitment0')), findsNothing);
    await tearDownApp(tester);
  });

  testWidgets('import from JSON: paste, preview, uncheck, confirm', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? <String, Object?>{'text': fakeImportJson}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await seedCycle();
    now = dec(4);
    await launch(tester);
    final before = canSpend(tester);

    await tester.tap(find.byKey(const Key('cycleMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menuImport')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('importPaste')));
    await tester.pumpAndSettle();

    expect(find.text('Salary on day 21, about 15,000.50 EGP'), findsOneWidget);
    expect(find.text('Fake phone'), findsOneWidget);
    expect(
      find.textContaining('Overdue: goes into this cycle as unpaid'),
      findsNWidgets(3),
    );
    expect(find.text('Import (6)'), findsOneWidget);

    // Internet was already paid: its month is handled. Bonus is skipped.
    await tester.tap(find.byKey(const Key('importItem-t:t3')));
    await tester.tap(find.byKey(const Key('importItem-p:p2')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Overdue: this month counts as already handled'),
      findsOneWidget,
    );
    expect(find.text('Import (5)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmImport')));
    await tester.pumpAndSettle();

    expect(find.text('Imported 5.'), findsOneWidget);
    expect(find.text('Fake phone'), findsOneWidget);
    expect(find.text('Fake internet'), findsNothing);
    expect(find.text('Fake circle payout'), findsOneWidget);
    expect(canSpend(tester), isNot(before));

    // A second time: everything is already there.
    await tester.tap(find.byKey(const Key('cycleMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menuImport')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('importText')), fakeImportJson);
    await tester.tap(find.byKey(const Key('importPreview')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Already imported'), findsNWidgets(5));
    expect(find.text('Import (1)'), findsOneWidget); // the bonus
    await tearDownApp(tester);
  });

  testWidgets('Arabic is the default and lays out right to left', (
    tester,
  ) async {
    await seedCycle();
    await tester.pumpWidget(
      HesbaApp(
        budgetRepository: repo,
        clock: () => now,
        refreshAtMidnight: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('تقدر تصرف النهارده'), findsOneWidget);
    expect(canSpend(tester), '٤٠٠ ج.م');
    expect(
      Directionality.of(tester.element(find.byKey(const Key('canSpend')))),
      TextDirection.rtl,
    );
    await tearDownApp(tester);
  });

  testWidgets('backup copies everything and restores it', (tester) async {
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return call.method == 'Clipboard.getData'
            ? <String, Object?>{'text': clipboard}
            : null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await seedCycle();
    // Restoring applies the backup's saved language too.
    await DriftSettingsStore(db).write('locale', 'en');
    await tester.pumpWidget(
      HesbaApp(
        budgetRepository: repo,
        backupService: DriftBackupService(db),
        settingsStore: DriftSettingsStore(db),
        clock: () => now,
        refreshAtMidnight: false,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    final before = canSpend(tester);

    await tester.tap(find.byKey(const Key('openSettings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('backupExport')));
    await tester.tap(find.byKey(const Key('backupExport')));
    await tester.pumpAndSettle();
    expect(clipboard, contains('hesba-backup'));
    expect(
      find.text('Backup copied. Paste it somewhere safe.'),
      findsOneWidget,
    );

    // Spend after the backup, then restore: the expense is gone again.
    await repo.addExpense(amount: 10000, at: now);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('backupRestore')));
    await tester.tap(find.byKey(const Key('backupRestore')));
    await tester.pumpAndSettle();
    // It says what happens and when the backup was made.
    final body = tester
        .widget<Text>(find.byKey(const Key('backupRestoreBody')))
        .data!;
    expect(body, startsWith('This backup is from '));
    expect(body, contains('replaces all the data'));
    await tester.tap(find.byKey(const Key('backupRestoreConfirm')));
    await tester.pumpAndSettle();
    expect(find.text('Backup restored.'), findsOneWidget);
    // The clipboard doesn't keep the whole history afterwards.
    expect(clipboard, '');

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(canSpend(tester), before);

    // Text that isn't a backup changes nothing.
    clipboard = 'not a backup';
    await tester.tap(find.byKey(const Key('openSettings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('backupRestore')));
    await tester.tap(find.byKey(const Key('backupRestore')));
    await tester.pumpAndSettle();
    // Refused before asking.
    expect(find.byKey(const Key('backupRestoreConfirm')), findsNothing);
    expect(find.text("That text isn't a Hesba backup."), findsOneWidget);
    await tearDownApp(tester);
  });

  testWidgets('can I afford it previews every cycle, then adds it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await seedCycle();
    await repo.saveSalaryHints(expectedSalary: 900000);
    now = dec(4);
    await launch(tester);

    await tester.tap(find.byKey(const Key('cycleMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menuAfford')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('affordSalary')),
        matching: find.text('9,000'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('affordAdd')), findsNothing);

    Future<void> enter(String key, String text) async {
      await tester.enterText(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(TextField),
        ),
        text,
      );
      await tester.pumpAndSettle();
    }

    await tester.enterText(find.byKey(const Key('affordMonths')), '3');
    await enter('affordAmount', '1000');
    await enter('affordMinimum', '250');

    // First payment Jan 4: nothing changes in this cycle (17 days left).
    String text(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;
    expect(text('affordBefore-current'), '470.58 EGP');
    expect(text('affordAfter-current'), '470.58 EGP');
    // Dec 21 to Jan 20: 9,000 salary only, 31 days.
    expect(text('affordBefore-2026-12'), '290.32 EGP');
    expect(text('affordAfter-2026-12'), '258.06 EGP');
    expect(find.byKey(const Key('affordCycle-2027-1')), findsOneWidget);
    // Feb 21 to Mar 20: 28 days.
    expect(text('affordAfter-2027-2'), '285.71 EGP');
    expect(find.byKey(const Key('affordCycle-2027-3')), findsNothing);
    expect(find.byKey(const Key('affordVerdict-ok')), findsOneWidget);

    await enter('affordMinimum', '260');
    expect(find.byKey(const Key('affordVerdict-belowMinimum')), findsOneWidget);

    await tester.tap(find.byKey(const Key('affordAdd')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name to add it'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('affordName')), 'Laptop');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('affordAdd')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('affordAdd')), findsNothing);
    final laptop = (await repo.loadRecurring()).templates.single;
    expect(laptop.name, 'Laptop');
    expect(laptop.amount, 100000);
    expect(laptop.months, 3);
    expect(laptop.dueDay, 4);
    expect(laptop.firstDueMonth, DateTime.utc(2027, 1));
    final hints = await repo.loadSalaryHints();
    expect(hints.expectedSalary, 900000);
    expect(hints.minimumDaily, 26000);
    await tearDownApp(tester);
  });

  group('quick add', () {
    Future<void> openQuickAdd(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('addExpense')));
      await tester.pumpAndSettle();
    }

    testWidgets('amount is focused and takes Arabic digits and decimal', (
      tester,
    ) async {
      await seedCycle();
      await launch(tester, locale: const Locale('ar'));
      await openQuickAdd(tester);
      final field = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('expenseAmount')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.autofocus, isTrue);
      // Two taps: type, save.
      await enterExpense(tester, '١٬٢٥٠٫٥٠');
      expect((await repo.loadActive())!.expenses.single.amount, 125050);
      expect(find.byKey(const Key('quickAddSnack')), findsOneWidget);
      await tearDownApp(tester);
    });

    testWidgets('remembers the last payment method', (tester) async {
      final card = await repo.addCard(
        name: 'Visa',
        statementDay: 25,
        dueDay: 15,
      );
      await seedCycle();
      await launch(tester);
      bool selected(String key) =>
          tester.widget<ChoiceChip>(find.byKey(Key(key))).selected;

      await openQuickAdd(tester);
      expect(selected('payCash'), isTrue);
      await tester.tap(find.byKey(Key('payCard-$card')));
      await tester.pumpAndSettle();
      await enterExpense(tester, '50');
      expect((await repo.loadActive())!.replay(now).cardDues, {card: 5000});

      await openQuickAdd(tester);
      expect(selected('payCard-$card'), isTrue);
      await tester.tap(find.byKey(const Key('payCash')));
      await tester.pumpAndSettle();
      await enterExpense(tester, '20');

      await openQuickAdd(tester);
      expect(selected('payCash'), isTrue);
      await tearDownApp(tester);
    });

    testWidgets('shows the new amount and undoes', (tester) async {
      await seedCycle();
      await launch(tester);
      await openQuickAdd(tester);
      await tester.tap(find.byKey(const Key('quickAddNote')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('expenseNote')), 'Koshary');
      await enterExpense(tester, '75');
      expect(canSpend(tester), '325 EGP');
      expect(
        find.text('Logged 75 EGP. Can spend today: 325 EGP'),
        findsOneWidget,
      );
      expect((await repo.loadActive())!.expenses.single.note, 'Koshary');

      await tester.tap(find.byKey(const Key('quickAddUndo')));
      await tester.pumpAndSettle();
      expect(canSpend(tester), '400 EGP');
      expect((await repo.loadActive())!.expenses, isEmpty);
      await tearDownApp(tester);
    });
  });

  testWidgets('the app shortcut opens quick add', (tester) async {
    final launches = _FakeLaunchActions(LaunchAction.quickAdd);
    await seedCycle();
    await tester.pumpWidget(
      HesbaApp(
        budgetRepository: repo,
        launchActions: launches,
        clock: () => now,
        refreshAtMidnight: false,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    // Started from the shortcut: the sheet is already open.
    expect(find.byKey(const Key('expenseAmount')), findsOneWidget);
    await enterExpense(tester, '30');
    expect(canSpend(tester), '370 EGP');

    // While running, from another page.
    await tester.tap(find.byKey(const Key('openSettings')));
    await tester.pumpAndSettle();
    launches.controller.add(LaunchAction.quickAdd);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('expenseAmount')), findsOneWidget);
    await tearDownApp(tester);
  });

  group('what if', () {
    String text(WidgetTester tester, String key) =>
        tester.widget<Text>(find.byKey(Key(key))).data!;

    Future<void> typeAmount(WidgetTester tester, String key, String v) async {
      await tester.enterText(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(TextField),
        ),
        v,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('quick add previews today, the pot and the daily', (
      tester,
    ) async {
      await seedCycle();
      await launch(tester);
      await tester.tap(find.byKey(const Key('addExpense')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('spendPreview')), findsNothing);

      await typeAmount(tester, 'expenseAmount', '300');
      expect(text(tester, 'previewLeftToday'), '100 EGP');
      expect(text(tester, 'previewPot'), '100 EGP');
      expect(find.byKey(const Key('previewDaily')), findsNothing);

      await typeAmount(tester, 'expenseAmount', '500');
      expect(text(tester, 'previewOverBy'), '100 EGP');
      expect(text(tester, 'previewPot'), '0 EGP');
      expect(text(tester, 'previewDaily'), '400 EGP → 394.73 EGP');
      expect(find.byKey(const Key('previewBuffer')), findsNothing);

      await typeAmount(tester, 'expenseAmount', '9000');
      expect(find.byKey(const Key('previewBuffer')), findsOneWidget);
      // Nothing saved.
      expect((await repo.loadActive())!.expenses, isEmpty);
      await tearDownApp(tester);
    });

    testWidgets('editing previews the change', (tester) async {
      await seedCycle();
      await repo.addExpense(amount: 30000, at: dec(1, 9));
      await launch(tester);
      expect(canSpend(tester), '100 EGP');
      await tester.tap(find.text('300 EGP').last);
      await tester.pumpAndSettle();
      expect(text(tester, 'previewLeftToday'), '100 EGP');
      await typeAmount(tester, 'expenseAmount', '100');
      expect(text(tester, 'previewLeftToday'), '300 EGP');
      await tearDownApp(tester);
    });

    testWidgets('what if page saves nothing until Log it', (tester) async {
      await seedCycle();
      await launch(tester);
      await tester.tap(find.byKey(const Key('cycleMenu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menuWhatIf')));
      await tester.pumpAndSettle();
      await typeAmount(tester, 'whatIfAmount', '150');
      expect(text(tester, 'previewLeftToday'), '250 EGP');
      expect((await repo.loadActive())!.expenses, isEmpty);

      await tester.tap(find.byKey(const Key('whatIfLogIt')));
      await tester.pumpAndSettle();
      // Quick add opens with the amount filled in.
      expect(
        find.descendant(
          of: find.byKey(const Key('expenseAmount')),
          matching: find.text('150'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('saveExpense')));
      await tester.pumpAndSettle();
      expect(canSpend(tester), '250 EGP');
      await tearDownApp(tester);
    });
  });

  group('reminder', () {
    Future<void> launchWith(
      WidgetTester tester,
      _FakeReminders reminders,
    ) async {
      await tester.pumpWidget(
        HesbaApp(
          budgetRepository: repo,
          reminderScheduler: reminders,
          settingsStore: DriftSettingsStore(db),
          clock: () => now,
          refreshAtMidnight: false,
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('turning it on asks permission and schedules 9 PM', (
      tester,
    ) async {
      final reminders = _FakeReminders(allow: true);
      await seedCycle();
      await launchWith(tester, reminders);
      expect(reminders.configs.last.enabled, isFalse);

      await tester.tap(find.byKey(const Key('openSettings')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('reminderTimeValue'))).data,
        '9:00 PM',
      );
      await tester.tap(find.byKey(const Key('reminderSwitch')));
      await tester.pumpAndSettle();
      expect(reminders.permissionAsked, 1);
      final config = reminders.configs.last;
      expect(config.enabled, isTrue);
      expect(config.minuteOfDay, 21 * 60);
      expect(config.title, 'Nothing logged today');
      expect(await DriftSettingsStore(db).read('reminder_enabled'), '1');
      await tearDownApp(tester);
    });

    testWidgets('stays off when notifications are refused', (tester) async {
      final reminders = _FakeReminders(allow: false);
      await seedCycle();
      await launchWith(tester, reminders);
      await tester.tap(find.byKey(const Key('openSettings')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reminderSwitch')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('reminderSwitch')))
            .value,
        isFalse,
      );
      expect(find.textContaining('Notifications are blocked'), findsOneWidget);
      expect(reminders.configs.every((c) => !c.enabled), isTrue);
      await tearDownApp(tester);
    });

    testWidgets('logging, and deleting the only expense, update today', (
      tester,
    ) async {
      final reminders = _FakeReminders(allow: true);
      await seedCycle();
      await launchWith(tester, reminders);
      expect(reminders.logged.last, (DateTime.utc(2026, 12, 1), false));

      await tester.tap(find.byKey(const Key('addExpense')));
      await tester.pumpAndSettle();
      await enterExpense(tester, '40');
      await tester.pumpAndSettle();
      expect(reminders.logged.last, (DateTime.utc(2026, 12, 1), true));

      await tester.tap(find.byKey(const Key('quickAddUndo')));
      await tester.pumpAndSettle();
      expect(reminders.logged.last, (DateTime.utc(2026, 12, 1), false));
      await tearDownApp(tester);
    });
  });

  testWidgets('home widget gets every remaining day, localized', (
    tester,
  ) async {
    final bridge = _FakeHomeWidget();
    await seedCycle();
    await tester.pumpWidget(
      HesbaApp(
        budgetRepository: repo,
        homeWidget: bridge,
        clock: () => now,
        refreshAtMidnight: false,
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    var snap = bridge.last;
    expect(snap['label'], 'You can spend today');
    expect(snap['salaryDate'], '2026-12-21');
    expect(snap['endText'], 'Salary day: tap to start the new cycle');
    var days = snap['days'] as List;
    expect(days.length, 20);
    expect(days.first, {
      'date': '2026-12-01',
      'amount': '400 EGP',
      'detail': '20 days left',
      'warn': false,
    });

    await tester.tap(find.byKey(const Key('addExpense')));
    await tester.pumpAndSettle();
    await enterExpense(tester, '100');
    days = bridge.last['days'] as List;
    expect((days[0] as Map)['amount'], '300 EGP');
    // Tomorrow: a new 400 plus today's unspent 300.
    expect((days[1] as Map)['amount'], '700 EGP');

    tester
        .element(find.byKey(const Key('canSpend')))
        .read<LocaleCubit>()
        .setLocale(const Locale('ar'));
    await tester.pumpAndSettle();
    snap = bridge.last;
    expect(((snap['days'] as List)[0] as Map)['amount'], '٣٠٠ ج.م');
    await tearDownApp(tester);
  });
}

class _FakeHomeWidget implements HomeWidgetBridge {
  final sent = <String>[];

  Map<String, dynamic> get last =>
      jsonDecode(sent.last) as Map<String, dynamic>;

  @override
  Future<void> update(String snapshot) async => sent.add(snapshot);
}

class _FakeReminders implements ReminderScheduler {
  _FakeReminders({required this.allow});

  final bool allow;
  int permissionAsked = 0;
  final configs =
      <({bool enabled, int minuteOfDay, String title, String body})>[];
  final logged = <(DateTime, bool)>[];

  @override
  Future<void> configure({
    required bool enabled,
    required int minuteOfDay,
    required String title,
    required String body,
  }) async => configs.add((
    enabled: enabled,
    minuteOfDay: minuteOfDay,
    title: title,
    body: body,
  ));

  @override
  Future<void> setLogged(DateTime day, bool logged) async =>
      this.logged.add((day, logged));

  final alarms = <List<CategoryAlarm>>[];
  final loggedCategories = <(DateTime, Set<int>)>[];

  @override
  Future<void> configureCategories(List<CategoryAlarm> alarms) async =>
      this.alarms.add(alarms);

  @override
  Future<void> setLoggedCategories(DateTime day, Set<int> categoryIds) async =>
      loggedCategories.add((day, categoryIds));

  @override
  Future<bool> requestPermission() async {
    permissionAsked++;
    return allow;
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
