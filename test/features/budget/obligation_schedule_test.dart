import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/budget_repository.dart';
import 'package:hesba/features/budget/domain/cycle_rollover.dart';
import 'package:hesba/features/budget/domain/obligation_schedule.dart';
import 'package:hesba/features/budget/domain/recurring.dart';

DateTime dec(int day, [int hour = 12]) => DateTime(2026, 12, day, hour);
DateTime utc(int y, int m, int d) => DateTime.utc(y, m, d);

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

  /// Dec 1 to Dec 20 (salary Dec 21), 10,000 EGP, nothing reserved.
  Future<void> cycle() => repo.createCycle(
    startDate: dec(1),
    salaryDate: dec(21),
    openingBalance: 1000000,
    emergencyBuffer: 0,
  );

  /// Car: 6 payments of 2,000 on the 15th from December, one paid before.
  Future<int> car() => repo.addTemplate(
    TemplateInput(
      name: 'Car',
      type: RecurringType.installment,
      amount: 200000,
      dueDay: 15,
      firstDueMonth: DateTime.utc(2026, 12),
      months: 6,
      alreadyPaid: 1,
    ),
    at: dec(1, 9),
  );

  Future<List<Obligation>> schedule() async {
    final r = (await repo.loadActive())!.replay(now);
    return ObligationSchedule.build(
      await repo.loadRecurring(),
      today: now,
      salaryDate: r.isFinished ? null : r.salaryDate,
      openCommitmentIds: {for (final c in r.unpaidCommitments) c.id},
    );
  }

  Future<List<DueCommitment>> nextCycleDue() async {
    final s = await repo.loadRecurring();
    final r = (await repo.loadActive())!.replay(now);
    return RecurringPlanner.due(
      s,
      from: s.firstCycleStart!,
      before: DateTime(2027, 2, 21),
      openCommitmentIds: {for (final c in r.unpaidCommitments) c.id},
    );
  }

  Future<int> pot() async => (await repo.loadActive())!.replay(now).today!.pot;

  test('an installment shows every payment, paid and to come', () async {
    await cycle();
    await car();
    final o = (await schedule()).single;
    expect(o.name, 'Car');
    expect(o.paidBefore, 1);
    expect(o.total, 1200000);
    expect(o.paid, 200000);
    expect(o.remaining, 1000000);
    expect(o.rows.map((r) => (r.date, r.status, r.sequence)), [
      (utc(2026, 12, 15), ScheduleStatus.due, 2),
      (utc(2027, 1, 15), ScheduleStatus.upcoming, 3),
      (utc(2027, 2, 15), ScheduleStatus.upcoming, 4),
      (utc(2027, 3, 15), ScheduleStatus.upcoming, 5),
      (utc(2027, 4, 15), ScheduleStatus.upcoming, 6),
    ]);
    expect(o.nextDue!.date, utc(2026, 12, 15));
  });

  test('a moved row stays the same row; two can share a month', () async {
    await cycle();
    final id = await car();
    await repo.editScheduleRow(
      id,
      utc(2027, 1, 1),
      amount: 200000,
      dueDate: DateTime(2027, 2, 3),
      at: now,
    );
    final o = (await schedule()).single;
    expect(o.rows, hasLength(5));
    expect(o.total, 1200000);
    final feb = o.rows.where((r) => r.date.month == 2).toList();
    expect(feb.map((r) => (r.date, r.sequence)), [
      (utc(2027, 2, 3), 3),
      (utc(2027, 2, 15), 4),
    ]);
    // The next cycles get it on its new date, numbered the same.
    final due = await nextCycleDue();
    expect(due.map((d) => (d.dueDate, d.sequence)), [
      (utc(2027, 2, 3), 3),
      (utc(2027, 2, 15), 4),
    ]);
  });

  test('moving a row out of the cycle frees its money today', () async {
    await cycle();
    final id = await car();
    final before = await pot();
    await repo.editScheduleRow(
      id,
      utc(2026, 12, 1),
      amount: 200000,
      dueDate: DateTime(2027, 1, 2),
      at: now,
    );
    expect(await pot(), before + 200000);
    final r = (await repo.loadActive())!.replay(now);
    expect(r.unpaidCommitments, isEmpty);
    final due = await nextCycleDue();
    expect(due.first.dueDate, utc(2027, 1, 2));
    expect(due.first.sequence, 2);
    expect(due.first.slot, utc(2026, 12, 1));
    expect(due, hasLength(3)); // Jan 2, Jan 15, Feb 15

    // The next cycle takes it, and it is the December row there.
    now = dec(21);
    final plan = CycleRolloverPlanner.plan(
      (await repo.loadActive())!.replay(now),
    );
    final next = RecurringPlanner.due(
      await repo.loadRecurring(),
      from: dec(1),
      before: DateTime(2027, 1, 21),
      openCommitmentIds: const {},
    );
    await repo.startNextCycle(
      rollover: plan,
      salaryDate: DateTime(2027, 1, 21),
      openingBalance: plan.moneyHeld,
      emergencyBuffer: 0,
      newCommitments: [for (final d in next) NewCommitment.due(d)],
    );
    now = DateTime(2027, 1, 5, 12);
    final o = (await schedule()).single;
    expect(o.rows.first.date, utc(2027, 1, 2));
    expect(o.rows.first.status, ScheduleStatus.missed);
    expect(o.rows, hasLength(5));
  });

  test('a new amount moves the difference today', () async {
    await cycle();
    final id = await car();
    final before = await pot();
    await repo.editScheduleRow(
      id,
      utc(2026, 12, 1),
      amount: 150000,
      dueDate: DateTime(2026, 12, 16),
      at: now,
    );
    expect(await pot(), before + 50000);
    final r = (await repo.loadActive())!.replay(now);
    expect(r.reservedCommitments, 150000);
    final row = (await schedule()).single.rows.first;
    expect(
      (row.date, row.amount, row.sequence),
      (utc(2026, 12, 16), 150000, 2),
    );
  });

  test('moving a later row into this cycle reserves it today', () async {
    await cycle();
    final id = await car();
    final before = await pot();
    await repo.editScheduleRow(
      id,
      utc(2027, 1, 1),
      amount: 200000,
      dueDate: DateTime(2026, 12, 18),
      at: now,
    );
    expect(await pot(), before - 200000);
    final r = (await repo.loadActive())!.replay(now);
    expect(r.reservedCommitments, 400000);
    expect((await nextCycleDue()).first.dueDate, utc(2027, 2, 15));
  });

  test('paying early from current money: never reserved again', () async {
    await cycle();
    final id = await car();
    final cash = (await repo.loadActive())!.replay(now).balance;
    final before = await pot();
    await repo.markRowPaid(id, utc(2027, 3, 1), outside: false, at: now);
    final r = (await repo.loadActive())!.replay(now);
    expect(r.balance, cash - 200000);
    expect(await pot(), before - 200000);
    final o = (await schedule()).single;
    expect(o.paid, 400000);
    expect(o.rows, hasLength(5));
    expect(
      o.rows.firstWhere((r) => r.slot == utc(2027, 3, 1)).status,
      ScheduleStatus.paid,
    );
    // The last payment is April now; March is never planned.
    expect((await nextCycleDue()).map((d) => d.dueDate.month), [1, 2]);
    final all = RecurringPlanner.due(
      await repo.loadRecurring(),
      from: dec(1),
      before: DateTime(2027, 12, 1),
      openCommitmentIds: {for (final c in r.unpaidCommitments) c.id},
    );
    expect(all.map((d) => d.dueDate.month), [1, 2, 4]);
  });

  test('paid outside this balance: no cash moves, money freed', () async {
    await cycle();
    final id = await car();
    final cash = (await repo.loadActive())!.replay(now).balance;
    final before = await pot();
    await repo.markRowPaid(id, utc(2026, 12, 1), outside: true, at: now);
    final r = (await repo.loadActive())!.replay(now);
    expect(r.balance, cash);
    expect(await pot(), before + 200000);
    final row = (await schedule()).single.rows.first;
    expect(row.status, ScheduleStatus.paid);
    expect(row.paidOutside, isTrue);
    expect(
      () => repo.markRowPaid(id, utc(2026, 12, 1), outside: true, at: now),
      throwsA(isA<BudgetStorageException>()),
    );
  });

  test('card installment rows are read-only', () async {
    await cycle();
    final card = await repo.addCard(name: 'Visa', statementDay: 10, dueDay: 28);
    final id = await repo.addCardInstallment(
      cardId: card,
      name: 'TV',
      monthlyAmount: 100000,
      months: 3,
      at: now,
    );
    final o = (await schedule()).single;
    expect(o.onCard, isTrue);
    expect(o.rows.every((r) => !r.changeable), isTrue);
    expect(
      () => repo.editScheduleRow(
        id,
        utc(2027, 1, 1),
        amount: 1,
        dueDate: DateTime(2027, 1, 20),
        at: now,
      ),
      throwsA(isA<BudgetStorageException>()),
    );
    expect(
      () => repo.markRowPaid(id, utc(2027, 1, 1), outside: true, at: now),
      throwsA(isA<BudgetStorageException>()),
    );
  });

  test('same name is one obligation; open-ended shows 12 months', () async {
    await cycle();
    for (final (type, day) in [
      (RecurringType.bill, 5),
      (RecurringType.subscription, 20),
    ]) {
      await repo.addTemplate(
        TemplateInput(
          name: type == RecurringType.bill ? 'Internet ' : 'internet',
          type: type,
          amount: 30000,
          dueDay: day,
          firstDueMonth: DateTime.utc(2026, 12),
        ),
        at: dec(1, 9),
      );
    }
    final o = (await schedule()).single;
    expect(o.templates, hasLength(2));
    expect(o.total, isNull);
    expect(o.remaining, isNull);
    // Dec 5 2026 to Nov 5 2027: twelve months ahead.
    expect(o.rows.where((r) => r.template.dueDay == 5), hasLength(12));
    expect(o.rows.first.status, ScheduleStatus.due);
  });

  test('a linked imported payout is the gam3eya payout', () async {
    await cycle();
    final id = await repo.addTemplate(
      TemplateInput(
        name: 'Circle',
        type: RecurringType.gam3eya,
        amount: 100000,
        dueDay: 5,
        firstDueMonth: DateTime.utc(2027, 1),
        months: 10,
        payoutMonth: DateTime.utc(2027, 6),
        payoutAmount: 1000000,
      ),
      at: now,
    );
    final payoutId = await db
        .into(db.standalonePayouts)
        .insert(
          StandalonePayoutsCompanion.insert(
            name: 'Imported payout',
            amount: 950000,
            date: DateTime.utc(2026, 12, 10),
          ),
        );
    await repo.linkPayout(payoutId, id);
    final s = await repo.loadRecurring();
    final expected = RecurringPlanner.expectedPayouts(
      s,
      before: DateTime.utc(2028),
    );
    expect(expected.single.payoutId, payoutId);
    expect(expected.single.name, 'Circle');
    final row = (await schedule()).single.rows.firstWhere((r) => r.isPayout);
    expect(
      (row.date, row.amount, row.status),
      (utc(2026, 12, 10), 950000, ScheduleStatus.due),
    );

    await repo.receivePayout(
      payoutId: payoutId,
      amount: 950000,
      mode: IncomeMode.addToBuffer,
      at: now,
    );
    final received = (await schedule()).single.rows.firstWhere(
      (r) => r.isPayout,
    );
    expect(received.status, ScheduleStatus.paid);
    expect(received.payout, isNull);

    // Unlinking gives the gam3eya its own payout back.
    await repo.linkPayout(payoutId, null);
    expect(
      RecurringPlanner.expectedPayouts(
        await repo.loadRecurring(),
        before: DateTime.utc(2028),
      ).single.templateId,
      id,
    );
  });

  test(
    'a payout linked after the gam3eya was received is not expected',
    () async {
      await cycle();
      final id = await repo.addTemplate(
        TemplateInput(
          name: 'Circle',
          type: RecurringType.gam3eya,
          amount: 100000,
          dueDay: 5,
          firstDueMonth: DateTime.utc(2026, 1),
          months: 10,
          payoutMonth: DateTime.utc(2026, 12),
          payoutAmount: 1000000,
        ),
        at: now,
      );
      await repo.receivePayout(
        templateId: id,
        amount: 1000000,
        mode: IncomeMode.addToBuffer,
        at: now,
      );
      final payoutId = await db
          .into(db.standalonePayouts)
          .insert(
            StandalonePayoutsCompanion.insert(
              name: 'Imported payout',
              amount: 1000000,
              date: DateTime.utc(2026, 12, 10),
            ),
          );
      await repo.linkPayout(payoutId, id);
      expect(
        RecurringPlanner.expectedPayouts(
          await repo.loadRecurring(),
          before: DateTime.utc(2028),
        ),
        isEmpty,
      );
    },
  );
}
