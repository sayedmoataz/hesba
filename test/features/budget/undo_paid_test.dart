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

  Future<void> cycle() => repo.createCycle(
    startDate: dec(1),
    salaryDate: dec(21),
    openingBalance: 1000000,
    emergencyBuffer: 50000,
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

  /// Everything the money and the schedule show.
  Future<String> state() async {
    final r = (await repo.loadActive())!.replay(now);
    final t = r.today!;
    final rows = [
      for (final o in await schedule())
        for (final row in o.rows)
          '${row.slot.toIso8601String()} ${row.date.toIso8601String()} '
              '${row.amount} ${row.status.name} ${row.paidOutside}',
    ];
    final due = RecurringPlanner.due(
      await repo.loadRecurring(),
      from: dec(1),
      before: DateTime(2028),
      openCommitmentIds: {for (final c in r.unpaidCommitments) c.id},
    ).map((d) => '${d.dueDate.toIso8601String()} ${d.amount}');
    return [
      'balance ${r.balance}',
      'remaining ${r.remaining}',
      'buffer ${r.emergencyBuffer}',
      'reserved ${r.reservedCommitments}',
      'daily ${t.daily} pot ${t.pot} spent ${t.spent} can ${t.canSpend}',
      'unpaid ${[for (final c in r.unpaidCommitments) '${c.amount}@${c.dueDate}']}',
      ...rows,
      ...due,
    ].join('\n');
  }

  Future<ScheduleRow> rowAt(DateTime slot) async => (await schedule())
      .single
      .rows
      .firstWhere((r) => !r.isPayout && r.slot == slot);

  for (final outside in [false, true]) {
    final how = outside ? 'paid outside' : 'paid from money';
    test('undo $how on a row in this cycle restores everything', () async {
      await cycle();
      final id = await car();
      final before = await state();
      await repo.markRowPaid(id, utc(2026, 12, 1), outside: outside, at: now);
      expect((await rowAt(utc(2026, 12, 1))).status, ScheduleStatus.paid);
      expect(await state(), isNot(before));
      await repo.undoRowPaid(id, utc(2026, 12, 1));
      expect(await state(), before);
      expect((await rowAt(utc(2026, 12, 1))).changeable, isTrue);
    });

    test('undo $how on an early row takes it out of the cycle', () async {
      await cycle();
      final id = await car();
      final before = await state();
      await repo.markRowPaid(id, utc(2027, 3, 1), outside: outside, at: now);
      expect((await rowAt(utc(2027, 3, 1))).status, ScheduleStatus.paid);
      await repo.undoRowPaid(id, utc(2027, 3, 1));
      expect(await state(), before);
      expect((await rowAt(utc(2027, 3, 1))).status, ScheduleStatus.upcoming);
    });
  }

  test('undo a received payout restores the money and the row', () async {
    await cycle();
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
    final before = await state();
    for (final mode in IncomeMode.values) {
      await repo.receivePayout(
        templateId: id,
        amount: 1000000,
        mode: mode,
        at: now,
      );
      final row = (await schedule()).single.rows.firstWhere((r) => r.isPayout);
      expect(row.status, ScheduleStatus.paid);
      expect(row.canUndo, isTrue);
      expect(await state(), isNot(before));
      await repo.undoPayout(id);
      expect(await state(), before);
      final back = (await schedule()).single.rows.firstWhere((r) => r.isPayout);
      expect(back.payout, isNotNull);
    }
  });

  test('a payout received before Hesba has nothing to undo', () async {
    await cycle();
    await repo.addTemplate(
      TemplateInput(
        name: 'Circle',
        type: RecurringType.gam3eya,
        amount: 100000,
        dueDay: 5,
        firstDueMonth: DateTime.utc(2026, 7),
        months: 10,
        payoutMonth: DateTime.utc(2026, 9),
        payoutAmount: 1000000,
        payoutAlreadyReceived: true,
      ),
      at: dec(1, 9),
    );
    final row = (await schedule()).single.rows.firstWhere((r) => r.isPayout);
    expect(row.status, ScheduleStatus.paid);
    expect(row.canUndo, isFalse);
  });

  test('a linked imported payout can be undone', () async {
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
      at: dec(1, 9),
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
    final before = await state();
    await repo.receivePayout(
      payoutId: payoutId,
      amount: 950000,
      mode: IncomeMode.addToBuffer,
      at: now,
    );
    await repo.undoPayout(id);
    expect(await state(), before);
  });

  test('nothing to undo is refused', () async {
    await cycle();
    final id = await car();
    await expectLater(
      repo.undoRowPaid(id, utc(2027, 1, 1)),
      throwsA(
        isA<BudgetStorageException>().having(
          (e) => e.error,
          'error',
          BudgetStorageError.notFound,
        ),
      ),
    );
    await expectLater(
      repo.undoPayout(id),
      throwsA(isA<BudgetStorageException>()),
    );
  });

  test('a payment in a closed cycle cannot be undone', () async {
    await cycle();
    final id = await car();
    await repo.markRowPaid(id, utc(2026, 12, 1), outside: false, at: now);
    now = dec(22);
    final finished = (await repo.loadActive())!.replay(now);
    await repo.startNextCycle(
      rollover: CycleRolloverPlanner.plan(finished),
      salaryDate: DateTime(2027, 1, 21),
      openingBalance: 1000000,
      emergencyBuffer: 0,
    );
    await expectLater(
      repo.undoRowPaid(id, utc(2026, 12, 1)),
      throwsA(
        isA<BudgetStorageException>().having(
          (e) => e.error,
          'error',
          BudgetStorageError.readOnlyCycle,
        ),
      ),
    );
  });
}
