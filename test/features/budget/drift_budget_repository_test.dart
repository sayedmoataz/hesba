import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/budget_repository.dart';
import 'package:hesba/features/budget/domain/cycle_rollover.dart';
import 'package:hesba/features/budget/domain/expense_date_rule.dart';
import 'package:hesba/features/budget/domain/json_import.dart';
import 'package:hesba/features/budget/domain/recurring.dart';

import '../../fixtures/fake_import.dart';

DateTime dec(int day, [int hour = 12]) => DateTime(2026, 12, day, hour);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DriftBudgetRepository repo;
  var now = dec(4);

  setUp(() {
    now = dec(4);
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftBudgetRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  /// 20 days from Dec 1, 800000 available.
  Future<int> createSpecCycle({List<NewCommitment> commitments = const []}) =>
      repo.createCycle(
        startDate: dec(1),
        salaryDate: dec(21),
        openingBalance:
            800000 + commitments.fold<int>(0, (s, c) => s + c.amount) + 50000,
        emergencyBuffer: 50000,
        commitments: commitments,
      );

  group('cycles', () {
    test('no active cycle on first launch', () async {
      expect(await repo.loadActive(), isNull);
      expect(
        () => repo.addExpense(amount: 1, at: dec(1)),
        throwsA(isA<BudgetStorageException>()),
      );
    });

    test('stores a cycle and its commitments', () async {
      final id = await createSpecCycle(
        commitments: const [NewCommitment(title: ' Rent ', amount: 100000)],
      );
      final active = (await repo.loadActive())!;
      expect(active.id, id);
      expect(active.cycle.startDate, DateTime.utc(2026, 12, 1));
      expect(active.cycle.salaryDate, DateTime.utc(2026, 12, 21));
      expect(active.cycle.available, 800000);
      expect(active.commitments.single.title, 'Rent');
      expect(active.commitments.single.fromStart, isTrue);
    });

    test('replays the spec example from stored events', () async {
      await createSpecCycle();
      await repo.addExpense(amount: 30000, at: dec(1));
      await repo.addExpense(amount: 45000, at: dec(2));
      await repo.addExpense(amount: 65000, at: dec(3));
      final r = (await repo.loadActive())!.replay(now);
      expect(r.closedDays.map((d) => d.pot), [10000, 5000, 0]);
      expect(r.today!.daily, 38823);
    });

    test('fixing the setup replays from day 1', () async {
      await createSpecCycle();
      await repo.fixCycleSetup(openingBalance: 1050000);
      final r = (await repo.loadActive())!.replay(now);
      expect(r.closedDays.first.daily, 50000);
    });

    test('watchActive emits after every change', () async {
      await createSpecCycle();
      final seen = <int>[];
      final sub = repo.watchActive().listen((c) => seen.add(c!.events.length));
      await pumpEventQueue();
      await repo.addExpense(amount: 1000, at: dec(2));
      await pumpEventQueue();
      await repo.addIncome(amount: 5000, mode: IncomeMode.addToPot, at: dec(3));
      await pumpEventQueue();
      await sub.cancel();
      expect(seen, [0, 1, 2]);
    });
  });

  group('expenses', () {
    test('add, edit and delete', () async {
      await createSpecCycle();
      final id = await repo.addExpense(amount: 1000, at: dec(2), note: ' ');
      var expense = (await repo.loadActive())!.expenses.single;
      expect(expense.id, id);
      expect(expense.note, isNull);

      await repo.updateExpense(id, amount: 2500, at: dec(3), note: 'Fuul');
      expense = (await repo.loadActive())!.expenses.single;
      expect(expense.amount, 2500);
      expect(expense.day, DateTime.utc(2026, 12, 3));
      expect(expense.note, 'Fuul');

      await repo.deleteExpense(id);
      expect((await repo.loadActive())!.expenses, isEmpty);
    });

    test(
      'date must be inside the active cycle and not in the future',
      () async {
        await createSpecCycle();
        Future<void> add(DateTime at) => repo.addExpense(amount: 1, at: at);
        Matcher fails(ExpenseDateError e) => throwsA(
          isA<ExpenseDateException>().having((x) => x.error, 'error', e),
        );

        await expectLater(add(dec(5)), fails(ExpenseDateError.inFuture));
        await expectLater(
          add(DateTime(2026, 11, 30)),
          fails(ExpenseDateError.beforeCycle),
        );
        await add(dec(1)); // backdated is fine

        final id = await repo.addExpense(amount: 1, at: dec(4));
        await expectLater(
          repo.updateExpense(id, amount: 1, at: dec(6)),
          fails(ExpenseDateError.inFuture),
        );
      },
    );

    test('date checks use the current salary date', () async {
      await createSpecCycle();
      now = dec(25);
      await repo.changeSalaryDate(newSalaryDate: dec(28), at: dec(20));
      await repo.addExpense(amount: 1, at: dec(25));
      now = dec(30);
      await expectLater(
        repo.addExpense(amount: 1, at: dec(28)),
        throwsA(isA<ExpenseDateException>()),
      );
    });

    test('older cycles are read-only', () async {
      await createSpecCycle();
      final oldExpense = await repo.addExpense(amount: 1000, at: dec(2));
      now = dec(22);
      final finished = (await repo.loadActive())!.replay(now);
      await repo.startNextCycle(
        rollover: CycleRolloverPlanner.plan(finished),
        salaryDate: DateTime(2027, 1, 21),
        openingBalance: 2000000,
        emergencyBuffer: 0,
      );
      await expectLater(
        repo.deleteExpense(oldExpense),
        throwsA(
          isA<BudgetStorageException>().having(
            (e) => e.error,
            'error',
            BudgetStorageError.readOnlyCycle,
          ),
        ),
      );
    });

    test('negative amounts are refused', () async {
      await createSpecCycle();
      await expectLater(
        repo.addExpense(amount: -1, at: dec(2)),
        throwsA(isA<BudgetStorageException>()),
      );
    });
  });

  group('commitments', () {
    test('pay, then paying or removing again is refused', () async {
      await createSpecCycle(
        commitments: const [NewCommitment(title: 'Rent', amount: 100000)],
      );
      final rent = (await repo.loadActive())!.commitments.single.id;
      await repo.payCommitment(rent, paidAmount: 80000, at: dec(2));
      final r = (await repo.loadActive())!.replay(dec(2));
      expect(r.today!.pot, 40000 + 20000);

      await expectLater(
        repo.removeCommitment(rent, at: dec(3)),
        throwsA(
          isA<BudgetStorageException>().having(
            (e) => e.error,
            'error',
            BudgetStorageError.commitmentClosed,
          ),
        ),
      );
    });

    test('add mid-cycle, then remove; the row is kept', () async {
      await createSpecCycle();
      final id = await repo.addCommitment(
        title: 'Gym',
        amount: 30000,
        at: dec(3),
      );
      var active = (await repo.loadActive())!;
      expect(active.commitments.single.fromStart, isFalse);
      expect(active.cycle.commitments, isEmpty); // not reserved from day 1
      expect(active.replay(dec(3)).today!.pot, 80000 - 30000);

      await repo.removeCommitment(id, at: dec(4));
      active = (await repo.loadActive())!;
      expect(active.commitments, hasLength(1));
      final r = active.replay(dec(4));
      expect(r.closedDays.map((d) => d.pot), [40000, 80000, 90000]);
      expect(r.today!.pot, 90000 + 30000);
      expect(r.unpaidCommitments, isEmpty);
    });
  });

  group('payments, income and deleting entries', () {
    test('a bill added mid-cycle cannot be paid before it was added', () async {
      await createSpecCycle();
      now = dec(4, 15);
      final gym = await repo.addCommitment(
        title: 'Gym',
        amount: 30000,
        at: dec(3, 14),
      );
      await expectLater(
        repo.payCommitment(gym, paidAmount: 30000, at: dec(2)),
        throwsA(
          isA<ExpenseDateException>().having(
            (e) => e.error,
            'error',
            ExpenseDateError.beforeBillAdded,
          ),
        ),
      );
      // Same day but earlier time: moved just after the bill was added.
      await repo.payCommitment(gym, paidAmount: 30000, at: dec(3, 9));
      final active = (await repo.loadActive())!;
      final paid = active.events.whereType<CommitmentPaidEvent>().single;
      expect(paid.at.isAfter(dec(3, 14)), isTrue);
      expect(active.replay(now).unpaidCommitments, isEmpty);
    });

    test(
      'payments and income must be above zero and dated in the cycle',
      () async {
        await createSpecCycle(
          commitments: const [NewCommitment(title: 'Rent', amount: 100000)],
        );
        final rent = (await repo.loadActive())!.commitments.single.id;
        await expectLater(
          repo.payCommitment(rent, paidAmount: 0, at: dec(2)),
          throwsA(isA<BudgetStorageException>()),
        );
        await expectLater(
          repo.addIncome(amount: 0, mode: IncomeMode.addToPot, at: dec(2)),
          throwsA(isA<BudgetStorageException>()),
        );
        await expectLater(
          repo.addIncome(amount: 1, mode: IncomeMode.addToPot, at: dec(9)),
          throwsA(isA<ExpenseDateException>()),
        );
      },
    );

    test('deleting a payment makes the bill unpaid again', () async {
      await createSpecCycle(
        commitments: const [NewCommitment(title: 'Rent', amount: 100000)],
      );
      final rent = (await repo.loadActive())!.commitments.single.id;
      final payment = await repo.payCommitment(
        rent,
        paidAmount: 90000,
        at: dec(2),
      );
      final income = await repo.addIncome(
        amount: 5000,
        mode: IncomeMode.addToPot,
        at: dec(2),
      );
      final correction = await repo.correctBalance(
        actualBalance: 1,
        at: dec(3),
      );
      await repo.deleteEntry(payment);
      await repo.deleteEntry(income);
      await repo.deleteEntry(correction);
      final active = (await repo.loadActive())!;
      expect(active.events, isEmpty);
      expect(active.replay(now).unpaidCommitments.single.id, rent);
      // It can be paid again.
      await repo.payCommitment(rent, paidAmount: 100000, at: dec(3));
    });

    test(
      'bill additions, removals and salary changes cannot be deleted',
      () async {
        await createSpecCycle();
        final gym = await repo.addCommitment(
          title: 'Gym',
          amount: 1,
          at: dec(2),
        );
        final added = (await repo.loadActive())!.events.single.id;
        await expectLater(
          repo.deleteEntry(added),
          throwsA(
            isA<BudgetStorageException>().having(
              (e) => e.error,
              'error',
              BudgetStorageError.notDeletable,
            ),
          ),
        );
        final removed = await repo.removeCommitment(gym, at: dec(3));
        await expectLater(
          repo.deleteEntry(removed),
          throwsA(isA<BudgetStorageException>()),
        );
      },
    );
  });

  group('other events', () {
    test('income, two corrections and a salary date change', () async {
      await createSpecCycle();
      await repo.addExpense(amount: 10000, at: dec(1));
      await repo.correctBalance(actualBalance: 830000, at: dec(2, 9));
      await repo.correctBalance(actualBalance: 835000, at: dec(2, 10));
      await repo.addIncome(
        amount: 19000,
        mode: IncomeMode.spreadOverDays,
        at: dec(2, 11),
      );
      await repo.changeSalaryDate(newSalaryDate: dec(26), at: dec(2, 12));
      final active = (await repo.loadActive())!;
      expect(active.events.map((e) => e.runtimeType), [
        ExpenseEvent,
        BalanceCorrectionEvent,
        BalanceCorrectionEvent,
        ExtraIncomeEvent,
        SalaryDateChangedEvent,
      ]);
      final r = active.replay(dec(2));
      // Expected 840000 after the expense; corrected to 830000 (-10000) and
      // then 835000 (+5000): pot 30000 - 5000 = 25000.
      expect(r.today!.pot, 25000);
      expect(r.balance, 835000 + 19000);
      expect(r.salaryDate, DateTime.utc(2026, 12, 26));
      expect(r.today!.daily, (804000 - 25000) ~/ 24);
    });
  });

  group('cycle boundaries', () {
    test('a new cycle may not overlap the active one', () async {
      await createSpecCycle();
      await expectLater(
        repo.createCycle(
          startDate: dec(20),
          salaryDate: DateTime(2027, 1, 20),
          openingBalance: 1,
          emergencyBuffer: 0,
        ),
        throwsA(
          isA<BudgetStorageException>().having(
            (e) => e.error,
            'error',
            BudgetStorageError.overlapsPreviousCycle,
          ),
        ),
      );
    });

    test('rollover needs the salary date to have come', () async {
      await createSpecCycle();
      now = dec(25);
      final plan = CycleRolloverPlanner.plan(
        (await repo.loadActive())!.replay(now),
      );
      now = dec(10);
      await expectLater(
        repo.startNextCycle(
          rollover: plan,
          salaryDate: DateTime(2027, 1, 21),
          openingBalance: 1,
          emergencyBuffer: 0,
        ),
        throwsA(
          isA<BudgetStorageException>().having(
            (e) => e.error,
            'error',
            BudgetStorageError.cycleNotFinished,
          ),
        ),
      );
    });

    test('salary not received yet extends the active cycle', () async {
      await createSpecCycle();
      now = dec(22);
      expect((await repo.loadActive())!.replay(now).isFinished, isTrue);
      await repo.changeSalaryDate(newSalaryDate: dec(24), at: now);
      final r = (await repo.loadActive())!.replay(now);
      expect(r.isFinished, isFalse);
      expect(r.today!.daysLeft, 2);
      // A missed expense on Dec 21 is now inside the cycle.
      await repo.addExpense(amount: 100, at: dec(21));
    });
  });

  group('rollover', () {
    test('starts the next cycle with carried commitments', () async {
      await createSpecCycle(
        commitments: const [
          NewCommitment(title: 'Rent', amount: 100000),
          NewCommitment(title: 'Club', amount: 20000),
          NewCommitment(title: 'Paid', amount: 5000),
        ],
      );
      final first = (await repo.loadActive())!;
      final ids = {for (final c in first.commitments) c.title: c.id};
      await repo.payCommitment(ids['Paid']!, paidAmount: 5000, at: dec(1));
      await repo.addExpense(amount: 700000, at: dec(2));

      now = dec(21);
      final finished = (await repo.loadActive())!.replay(now);
      final plan = CycleRolloverPlanner.plan(
        finished,
        deletedCommitmentIds: {ids['Club']!},
      );
      // Leftover: 800000 - 700000 + Club's 20000 = 120000.
      expect(plan.leftover, 120000);
      expect(plan.suggestedBuffer, 170000);

      final nextId = await repo.startNextCycle(
        rollover: plan,
        salaryDate: DateTime(2027, 1, 21),
        openingBalance: plan.moneyHeld + 1000000,
        emergencyBuffer: plan.suggestedBuffer,
        newCommitments: const [NewCommitment(title: 'Gift', amount: 10000)],
      );
      final next = (await repo.loadActive())!;
      expect(next.id, nextId);
      expect(next.cycle.startDate, DateTime.utc(2026, 12, 21));
      expect(next.commitments.map((c) => c.title), ['Rent', 'Gift']);
      expect(next.commitments.first.carriedFromId, ids['Rent']);
      expect(next.cycle.available, 1000000 - 10000);

      final all = await repo.loadAll();
      expect(all.map((c) => c.id), [nextId, first.id]);
    });
  });

  group('recurring', () {
    TemplateInput installment({
      String name = 'Phone',
      int amount = 50000,
      DateTime? firstDue,
      int months = 3,
      int alreadyPaid = 0,
    }) => TemplateInput(
      name: name,
      type: RecurringType.installment,
      amount: amount,
      dueDay: (firstDue ?? dec(10)).day,
      firstDueMonth: firstDue ?? dec(10),
      months: months,
      alreadyPaid: alreadyPaid,
    );

    test('added mid-cycle: due dates from today to the salary date', () async {
      await createSpecCycle();
      now = dec(4);
      final before = (await repo.loadActive())!.replay(now).today!;
      // Dec 2 is before today: not added. Dec 20 is inside the cycle.
      await repo.addTemplate(
        TemplateInput(
          name: 'Gym',
          type: RecurringType.subscription,
          amount: 30000,
          dueDay: 2,
          firstDueMonth: DateTime.utc(2026, 12),
        ),
        at: now,
      );
      await repo.addTemplate(
        installment(firstDue: dec(20), alreadyPaid: 1),
        at: now,
      );
      final active = (await repo.loadActive())!;
      final bill = active.commitments.single;
      expect(bill.title, 'Phone');
      expect(bill.dueDate, DateTime.utc(2026, 12, 20));
      expect((bill.sequence, bill.sequenceTotal), (2, 3));
      // Reserved out of the pot today.
      final today = active.replay(now).today!;
      expect(today.pot, before.pot - 50000);
      expect(today.plannedDaily, before.plannedDaily);

      final snapshot = await repo.loadRecurring();
      expect(snapshot.templates, hasLength(2));
      expect(
        snapshot.templates.firstWhere((t) => t.name == 'Gym').trackedFrom,
        DateTime.utc(2026, 12, 4),
      );
    });

    test('invalid templates are refused', () async {
      expect(
        () => repo.addTemplate(installment(months: 2, alreadyPaid: 3), at: now),
        throwsA(isA<BudgetStorageException>()),
      );
      expect(
        () => repo.addTemplate(installment(amount: 0), at: now),
        throwsA(isA<BudgetStorageException>()),
      );
    });

    test(
      'skipped due dates are kept, never reserved, not offered again',
      () async {
        await repo.addTemplate(installment(firstDue: dec(10)), at: now);
        final snapshot = await repo.loadRecurring();
        final due = RecurringPlanner.due(
          snapshot,
          from: dec(1),
          before: DateTime(2027, 1, 21),
          openCommitmentIds: const {},
        );
        expect(due.map((d) => d.dueDate), [
          DateTime.utc(2026, 12, 10),
          DateTime.utc(2027, 1, 10),
        ]);
        await repo.createCycle(
          startDate: dec(1),
          salaryDate: DateTime(2027, 1, 21),
          openingBalance: 1000000,
          emergencyBuffer: 0,
          commitments: [NewCommitment.due(due[1], amount: 55000)],
          skipped: [NewCommitment.due(due[0])],
        );
        final active = (await repo.loadActive())!;
        expect(active.cycle.reservedCommitments, 55000);
        expect(active.commitments.where((c) => c.skipped), hasLength(1));

        final after = await repo.loadRecurring();
        expect(
          RecurringPlanner.due(
            after,
            from: dec(1),
            before: DateTime(2027, 3, 21),
            openCommitmentIds: {active.commitments.last.id},
          ).map((d) => (d.dueDate, d.sequence)),
          [(DateTime.utc(2027, 2, 10), 2), (DateTime.utc(2027, 3, 10), 3)],
        );
      },
    );

    test('carried commitments keep their template and due date', () async {
      await repo.addTemplate(installment(firstDue: dec(10)), at: now);
      final due = RecurringPlanner.due(
        await repo.loadRecurring(),
        from: dec(1),
        before: dec(21),
        openCommitmentIds: const {},
      );
      await repo.createCycle(
        startDate: dec(1),
        salaryDate: dec(21),
        openingBalance: 1000000,
        emergencyBuffer: 0,
        commitments: [NewCommitment.due(due.single)],
      );
      now = dec(21);
      final plan = CycleRolloverPlanner.plan(
        (await repo.loadActive())!.replay(now),
      );
      await repo.startNextCycle(
        rollover: plan,
        salaryDate: DateTime(2027, 1, 21),
        openingBalance: plan.moneyHeld,
        emergencyBuffer: 0,
      );
      final carried = (await repo.loadActive())!.commitments.single;
      expect(carried.dueDate, DateTime.utc(2026, 12, 10));
      expect(carried.templateId, isNotNull);
      expect(carried.sequence, 1);
      // Missed in December; January still comes as number 2.
      final next = RecurringPlanner.due(
        await repo.loadRecurring(),
        from: dec(1),
        before: DateTime(2027, 1, 21),
        openCommitmentIds: {carried.id},
      );
      expect(next.single.dueDate, DateTime.utc(2027, 1, 10));
      expect(next.single.sequence, 2);
    });

    test('editing changes future cycles only; ending stops prefill', () async {
      await createSpecCycle();
      final id = await repo.addTemplate(
        installment(firstDue: dec(10)),
        at: now,
      );
      await repo.updateTemplate(id, installment(amount: 70000));
      final active = (await repo.loadActive())!;
      expect(active.commitments.single.amount, 50000);
      var snapshot = await repo.loadRecurring();
      expect(snapshot.template(id)!.amount, 70000);
      expect(snapshot.template(id)!.trackedFrom, DateTime.utc(2026, 12, 10));
      expect(
        () => repo.updateTemplate(
          id,
          TemplateInput(
            name: 'x',
            type: RecurringType.bill,
            amount: 1,
            dueDay: 1,
            firstDueMonth: DateTime.utc(2026, 12),
          ),
        ),
        throwsA(isA<BudgetStorageException>()),
      );
      await repo.endTemplate(id);
      snapshot = await repo.loadRecurring();
      expect(
        RecurringPlanner.due(
          snapshot,
          from: dec(1),
          before: DateTime(2027, 6, 1),
          openCommitmentIds: const {},
        ),
        isEmpty,
      );
      // The bill already in this cycle stays.
      expect(
        (await repo.loadActive())!.replay(now).unpaidCommitments,
        hasLength(1),
      );
    });

    test('gam3eya payout: received once, undo reopens it', () async {
      await createSpecCycle();
      final id = await repo.addTemplate(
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
      final before = (await repo.loadActive())!.replay(now);
      var snapshot = await repo.loadRecurring();
      expect(
        RecurringPlanner.expectedPayouts(
          snapshot,
          before: before.salaryDate,
        ).single.date,
        DateTime.utc(2026, 12, 3),
      );
      final eventId = await repo.receivePayout(
        templateId: id,
        amount: 1000000,
        mode: IncomeMode.addToBuffer,
        at: dec(4),
      );
      final after = (await repo.loadActive())!.replay(now);
      expect(after.today!.canSpend, before.today!.canSpend);
      expect(after.emergencyBuffer, before.emergencyBuffer + 1000000);
      expect(
        () => repo.receivePayout(
          templateId: id,
          amount: 1,
          mode: IncomeMode.addToPot,
          at: dec(4),
        ),
        throwsA(isA<BudgetStorageException>()),
      );
      snapshot = await repo.loadRecurring();
      expect(
        RecurringPlanner.expectedPayouts(snapshot, before: before.salaryDate),
        isEmpty,
      );
      await repo.deleteEntry(eventId);
      snapshot = await repo.loadRecurring();
      expect(
        RecurringPlanner.expectedPayouts(snapshot, before: before.salaryDate),
        hasLength(1),
      );
    });
  });

  group('import from JSON', () {
    final file = JsonImportParser.parse(fakeImportJson);

    test('imports into the running cycle', () async {
      await createSpecCycle();
      final before = (await repo.loadActive())!.replay(now).today!;
      final result = await repo.importFile(
        file,
        uncheckedIds: {'t:t3', 'p:p2'},
        at: now,
      );
      expect(result.imported, 5);
      expect(result.alreadyThere, 0);

      final hints = await repo.loadSalaryHints();
      expect(hints.salaryDay, 21);
      expect(hints.expectedSalary, 1500050);

      final active = (await repo.loadActive())!;
      final unpaid = {
        for (final c in active.replay(now).unpaidCommitments) c.id,
      };
      final bills = [
        for (final c in active.commitments)
          if (unpaid.contains(c.id)) (c.title, c.dueDate, c.sequence),
      ];
      expect(bills, [
        // Overdue and checked: unpaid now.
        ('Fake phone', DateTime.utc(2026, 12, 2), 1),
        ('Fake gym', DateTime.utc(2026, 12, 10), null),
      ]);
      // Overdue and unchecked: the month is handled, nothing reserved.
      final skipped = active.commitments.where((c) => c.skipped).single;
      expect(skipped.title, 'Fake internet');
      expect(active.replay(now).today!.pot, before.pot - 70000);

      final snapshot = await repo.loadRecurring();
      expect(snapshot.templates, hasLength(4));
      expect(snapshot.importedPayoutIds, {'p1'});
      final expected = RecurringPlanner.expectedPayouts(
        snapshot,
        before: dec(21),
      );
      expect(expected.single.name, 'Fake circle');
      expect(expected.single.amount, 500000);
      // Never counted before Received.
      expect(active.replay(now).today!.canSpend, before.canSpend - 70000);

      // The next cycle: later months stay, November isn't offered again.
      final next = RecurringPlanner.due(
        snapshot,
        from: dec(1),
        before: DateTime(2027, 1, 21),
        openCommitmentIds: unpaid,
      );
      expect(next.map((d) => (d.title, d.dueDate, d.sequence)), [
        ('Fake internet', DateTime.utc(2026, 12, 28), null),
        ('Fake phone', DateTime.utc(2027, 1, 2), 2),
        ('Fake gym', DateTime.utc(2027, 1, 10), null),
        ('Fake laptop', DateTime.utc(2027, 1, 15), 1),
      ]);
    });

    test('importing the same file twice adds nothing', () async {
      await createSpecCycle();
      await repo.importFile(file, uncheckedIds: const {}, at: now);
      final first = (await repo.loadActive())!;
      final again = await repo.importFile(
        file,
        uncheckedIds: const {},
        at: now,
      );
      expect(again.imported, 0);
      expect(again.alreadyThere, 6);
      final second = (await repo.loadActive())!;
      expect(second.commitments, hasLength(first.commitments.length));
      expect(second.events, hasLength(first.events.length));
      final snapshot = await repo.loadRecurring();
      expect(snapshot.templates, hasLength(4));
      expect(snapshot.standalonePayouts, hasLength(2));
    });

    test('an unchecked overdue installment counts as paid', () async {
      await createSpecCycle();
      await repo.importFile(file, uncheckedIds: {'t:t1'}, at: now);
      final snapshot = await repo.loadRecurring();
      final phone = snapshot.templates.firstWhere(
        (t) => t.name == 'Fake phone',
      );
      expect(phone.alreadyPaid, 1);
      expect(snapshot.paidCount(phone), 1);
      final next = RecurringPlanner.due(
        snapshot,
        from: dec(1),
        before: DateTime(2027, 3, 21),
        openCommitmentIds: const {},
      ).where((d) => d.title == 'Fake phone');
      expect(next.map((d) => d.sequence), [2, 3]);
    });

    test('an unchecked past payout is never expected', () async {
      await createSpecCycle();
      await repo.importFile(file, uncheckedIds: {'p:p1'}, at: now);
      final snapshot = await repo.loadRecurring();
      expect(snapshot.importedPayoutIds, {'p1', 'p2'});
      expect(
        RecurringPlanner.expectedPayouts(
          snapshot,
          before: DateTime(2027, 6, 1),
        ).map((p) => p.name),
        ['Fake bonus'],
      );
    });

    test('a standalone payout is received once; undo reopens it', () async {
      await createSpecCycle();
      await repo.importFile(file, uncheckedIds: const {}, at: now);
      var snapshot = await repo.loadRecurring();
      final circle = RecurringPlanner.expectedPayouts(
        snapshot,
        before: dec(21),
      ).single;
      final before = (await repo.loadActive())!.replay(now).today!;
      final eventId = await repo.receivePayout(
        payoutId: circle.payoutId,
        amount: circle.amount,
        mode: IncomeMode.addToPot,
        at: now,
      );
      final after = (await repo.loadActive())!.replay(now).today!;
      expect(after.pot, before.pot + 500000);
      expect(
        () => repo.receivePayout(
          payoutId: circle.payoutId,
          amount: 1,
          mode: IncomeMode.addToPot,
          at: now,
        ),
        throwsA(isA<BudgetStorageException>()),
      );
      snapshot = await repo.loadRecurring();
      expect(
        RecurringPlanner.expectedPayouts(snapshot, before: dec(21)),
        isEmpty,
      );
      await repo.deleteEntry(eventId);
      snapshot = await repo.loadRecurring();
      expect(
        RecurringPlanner.expectedPayouts(snapshot, before: dec(21)),
        hasLength(1),
      );
    });

    test('needs a running cycle', () async {
      expect(
        () => repo.importFile(file, uncheckedIds: const {}, at: now),
        throwsA(isA<BudgetStorageException>()),
      );
    });
  });

  group('credit cards', () {
    test('purchase, overpay refused, partial payment, undo', () async {
      await createSpecCycle();
      final card = await repo.addCard(
        name: 'Visa',
        statementDay: 25,
        dueDay: 15,
      );
      final before = (await repo.loadActive())!.replay(now).today!;
      final purchase = await repo.addCardPurchase(
        cardId: card,
        amount: 30000,
        at: now,
        note: 'Shoes',
      );
      var r = (await repo.loadActive())!.replay(now);
      expect(r.cardDues, {card: 30000});
      expect(r.balance, 850000 + 0); // cash doesn't move
      expect(r.today!.canSpend, before.canSpend - 30000);

      expect(
        () => repo.payCard(cardId: card, amount: 30001, at: now),
        throwsA(
          isA<BudgetStorageException>().having(
            (e) => e.error,
            'error',
            BudgetStorageError.overpaysCard,
          ),
        ),
      );
      await repo.payCard(cardId: card, amount: 10000, at: now);
      r = (await repo.loadActive())!.replay(now);
      expect(r.cardDues, {card: 20000});
      expect(r.balance, 840000);
      expect(r.today!.canSpend, before.canSpend - 30000);

      await repo.deleteEntry(purchase);
      r = (await repo.loadActive())!.replay(now);
      expect(r.cardDues, {card: -10000});
    });

    test('debt at setup is stored and carried to the next cycle', () async {
      final card = await repo.addCard(
        name: 'Visa',
        statementDay: 25,
        dueDay: 15,
      );
      await repo.createCycle(
        startDate: dec(1),
        salaryDate: dec(21),
        openingBalance: 1000000,
        emergencyBuffer: 0,
        cardDues: {card: 200000},
      );
      var active = (await repo.loadActive())!;
      expect(active.cycle.cardDues, {card: 200000});
      expect(active.cycle.available, 800000);

      now = dec(21);
      final plan = CycleRolloverPlanner.plan(active.replay(now));
      expect(plan.carriedCardDues, {card: 200000});
      await repo.startNextCycle(
        rollover: plan,
        salaryDate: DateTime(2027, 1, 21),
        openingBalance: plan.moneyHeld,
        emergencyBuffer: 0,
      );
      active = (await repo.loadActive())!;
      expect(active.cycle.cardDues, {card: 200000});
    });

    test(
      'an installment purchase moves to card due on statement day',
      () async {
        await createSpecCycle();
        final card = await repo.addCard(
          name: 'Visa',
          statementDay: 10,
          dueDay: 28,
        );
        final before = (await repo.loadActive())!.replay(now).today!;
        await repo.addCardInstallment(
          cardId: card,
          name: 'TV',
          monthlyAmount: 100000,
          months: 6,
          at: now,
        );
        final active = (await repo.loadActive())!;
        final part = active.commitments.single;
        expect(part.cardId, card);
        expect(part.dueDate, DateTime.utc(2026, 12, 10));
        expect((part.sequence, part.sequenceTotal), (1, 6));
        final today = active.replay(now).today!;
        // Not spent today; the first month is reserved like any bill.
        expect(today.spent, 0);
        expect(today.pot, before.pot - 100000);

        now = dec(10);
        final r = active.replay(now);
        expect(r.unpaidCommitments, isEmpty);
        expect(r.cardDues, {card: 100000});
        final snapshot = await repo.loadRecurring();
        final next = RecurringPlanner.due(
          snapshot,
          from: dec(1),
          before: DateTime(2027, 1, 21),
          openCommitmentIds: const {},
        ).single;
        expect(next.cardId, card);
        expect(next.dueDate, DateTime.utc(2027, 1, 10));
        expect(next.sequence, 2);
      },
    );
  });
}
