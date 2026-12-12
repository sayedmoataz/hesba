import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/budget_repository.dart';
import 'package:hesba/features/budget/domain/cycle_rollover.dart';
import 'package:hesba/features/budget/domain/expense_date_rule.dart';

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
}
