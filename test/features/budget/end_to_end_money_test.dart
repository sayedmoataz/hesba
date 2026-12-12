import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/db/drift_backup_service.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/domain/budget_calculator.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/budget_repository.dart';
import 'package:hesba/features/budget/domain/cycle_rollover.dart';
import 'package:hesba/features/budget/domain/recurring.dart';

/// Two full cycles through the repository, as the app stores them, with an
/// independent ledger of where every piaster should be. After every step the
/// replay must agree with the ledger, and the daily plan must account for
/// all the money that is free to spend: nothing appears, nothing disappears.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('two cycles: no money appears or disappears', () async {
    var now = DateTime(2026, 12, 1, 9);
    var db = AppDatabase(NativeDatabase.memory());
    var repo = DriftBudgetRepository(db, clock: () => now);
    addTearDown(() => db.close());

    // ------------------------------------------------------------ ledger
    // Cash in hand, what the cards are owed (statement dues plus installment
    // months still reserved for a card) and the bills still waiting.
    var cash = 0;
    var cardOwed = 0;
    var buffer = 0;
    final openBills = <String, int>{};
    var step = '';

    Future<BudgetReplay> check(String name) async {
      step = name;
      final record = (await repo.loadActive())!;
      final r = record.replay(now);
      final reason = 'after "$step"';

      // 1. Cash matches what actually came in and went out.
      expect(r.balance, cash, reason: '$reason: cash');

      // 2. Card money is owed somewhere, either as due or as a reserved
      //    installment month, never both and never neither.
      final reservedCardParts = r.unpaidCommitments
          .where((c) => c.cardId != null)
          .fold(0, (s, c) => s + c.amount);
      expect(r.cardDue + reservedCardParts, cardOwed, reason: '$reason: card');

      // 3. Every open bill is still reserved, at its amount.
      final reservedBills = r.unpaidCommitments
          .where((c) => c.cardId == null)
          .fold(0, (s, c) => s + c.amount);
      expect(
        reservedBills,
        openBills.values.fold(0, (s, a) => s + a),
        reason: '$reason: bills',
      );
      expect(r.emergencyBuffer, buffer, reason: '$reason: buffer');

      // 4. All money is in exactly one place.
      expect(
        r.balance,
        r.reservedCommitments + r.cardDue + r.emergencyBuffer + r.remaining,
        reason: '$reason: split',
      );

      // 5. The plan accounts for the free money: what is left of today's
      //    and the coming days' allowance, plus the pot, plus a few
      //    rounding piasters. Never more than exists, never much less.
      final today = r.today;
      if (today != null) {
        expect(today.usingBuffer, isFalse, reason: '$reason: buffer use');
        final freeAtStartOfDay = today.remaining + today.spent;
        final planned = today.plannedDaily * today.daysLeft + today.pot;
        final rounding = freeAtStartOfDay - planned;
        expect(rounding, greaterThanOrEqualTo(0), reason: '$reason: plan');
        expect(
          rounding,
          lessThan(2 * record.cycle.days),
          reason: '$reason: rounding',
        );
      }

      return r;
    }

    Future<void> at(int year, int month, int day, [int hour = 12]) async {
      now = DateTime(year, month, day, hour);
    }

    // ============================================================ cycle 1
    // Dec 1 to Dec 25 (salary Dec 26): 25 days.
    final visa = await repo.addCard(name: 'Visa', statementDay: 10, dueDay: 28);
    const opening1 = 3000000;
    const rent = 300000;
    const oldVisaDebt = 200000;
    await repo.createCycle(
      startDate: now,
      salaryDate: DateTime(2026, 12, 26),
      openingBalance: opening1,
      emergencyBuffer: 200000,
      commitments: const [NewCommitment(title: 'Rent', amount: rent)],
      cardDues: {visa: oldVisaDebt},
    );
    cash = opening1;
    cardOwed = oldVisaDebt;
    buffer = 200000;
    openBills['Rent'] = rent;
    await check('setup');

    // Templates added on day 1 put their December months in this cycle.
    final gam3eya = await repo.addTemplate(
      TemplateInput(
        name: 'Gam3eya',
        type: RecurringType.gam3eya,
        amount: 100000,
        dueDay: 5,
        firstDueMonth: DateTime.utc(2026, 12),
        months: 10,
        payoutMonth: DateTime.utc(2027, 1),
        payoutAmount: 1000000,
      ),
      at: now,
    );
    openBills['Gam3eya'] = 100000;
    await check('add gam3eya');
    await repo.addTemplate(
      TemplateInput(
        name: 'Phone',
        type: RecurringType.installment,
        amount: 50000,
        dueDay: 15,
        firstDueMonth: DateTime.utc(2026, 12),
        months: 6,
      ),
      at: now,
    );
    openBills['Phone'] = 50000;
    await check('add phone installment');

    await repo.addExpense(amount: 15000, at: now);
    cash -= 15000;
    await check('cash expense');

    await at(2026, 12, 2);
    await repo.addCardPurchase(cardId: visa, amount: 40000, at: now);
    cardOwed += 40000;
    await check('card purchase');

    await at(2026, 12, 3);
    await repo.addCardInstallment(
      cardId: visa,
      name: 'TV',
      monthlyAmount: 100000,
      months: 3,
      at: now,
    );
    cardOwed += 100000; // first month, reserved until Dec 10
    await check('card installment');

    await at(2026, 12, 5);
    var active = (await repo.loadActive())!;
    int billId(String title) =>
        active.commitments.firstWhere((c) => c.title == title && !c.skipped).id;
    await repo.payCommitment(billId('Gam3eya'), paidAmount: 100000, at: now);
    cash -= 100000;
    openBills.remove('Gam3eya');
    await check('pay gam3eya');

    await at(2026, 12, 6);
    // A forgotten 37 EGP: the real balance is lower.
    await repo.correctBalance(actualBalance: cash - 3700, at: now);
    cash -= 3700;
    await check('balance correction down');

    await at(2026, 12, 7);
    await repo.addIncome(
      amount: 50000,
      mode: IncomeMode.spreadOverDays,
      at: now,
    );
    cash += 50000;
    await check('income spread');

    await at(2026, 12, 10);
    await check('TV month becomes card due');
    await repo.payCard(cardId: visa, amount: 240000, at: now);
    cash -= 240000;
    cardOwed -= 240000;
    await check('pay old debt and purchase');

    await at(2026, 12, 15);
    active = (await repo.loadActive())!;
    // Paid a bit less than reserved: the difference goes to the pot.
    await repo.payCommitment(billId('Phone'), paidAmount: 45000, at: now);
    cash -= 45000;
    openBills.remove('Phone');
    await check('pay phone, less than reserved');

    await at(2026, 12, 18);
    // A big day: the pot runs dry and the rest is re-split.
    final big = (await repo.loadActive())!.replay(now).today!.canSpend + 100000;
    await repo.addExpense(amount: big, at: now);
    cash -= big;
    await check('overspend');
    await at(2026, 12, 19);
    final split = await check('day after overspend');
    expect(split.closedDays.last.redistributed, isTrue);

    await at(2026, 12, 20);
    // A backdated expense on a closed day replays everything after it.
    await repo.addExpense(amount: 2500, at: DateTime(2026, 12, 16, 20));
    cash -= 2500;
    await check('backdated expense');

    // Rent and the TV month stay unpaid: both carry over.
    await at(2026, 12, 26, 8);
    final end1 = await check('cycle 1 ended');
    expect(end1.isFinished, isTrue);

    // ============================================================ cycle 2
    final plan = CycleRolloverPlanner.plan(end1);
    expect(plan.moneyHeld, cash);
    expect(plan.leftover, greaterThanOrEqualTo(0));
    expect(
      plan.carriedCommitments.fold(0, (s, c) => s + c.amount) +
          plan.carriedCardDues.values.fold(0, (s, d) => s + d),
      rent + 100000,
    );
    final snapshot = await repo.loadRecurring();
    final due = RecurringPlanner.due(
      snapshot,
      from: plan.startDate,
      before: DateTime(2027, 1, 26),
      openCommitmentIds: {for (final c in plan.carriedCommitments) c.id},
    );
    expect(due.map((d) => d.title), ['Gam3eya', 'TV', 'Phone']);
    const salary = 2500000;
    await repo.startNextCycle(
      rollover: plan,
      salaryDate: DateTime(2027, 1, 26),
      openingBalance: plan.moneyHeld + salary,
      emergencyBuffer: plan.suggestedBuffer,
      newCommitments: [for (final d in due) NewCommitment.due(d)],
    );
    // The leftover joins the buffer; nothing else moves.
    cash += salary;
    buffer += plan.leftover;
    openBills['Gam3eya'] = 100000;
    openBills['Phone'] = 50000;
    cardOwed += 100000; // second TV month, reserved until Jan 10
    final start2 = await check('cycle 2 start');
    expect(start2.cycle.days, 31);

    // The old cycle is read-only and still replays the same.
    final old = (await repo.loadAll()).last.replay(now);
    expect(old.balance, end1.balance);
    expect(old.remaining, end1.remaining);

    await at(2026, 12, 27);
    await repo.addCardPurchase(cardId: visa, amount: 25000, at: now);
    cardOwed += 25000;
    await check('card purchase cycle 2');

    await at(2027, 1, 5);
    active = (await repo.loadActive())!;
    await repo.payCommitment(billId('Gam3eya'), paidAmount: 100000, at: now);
    cash -= 100000;
    openBills.remove('Gam3eya');
    await check('pay gam3eya 2');
    final beforePayout = (await repo.loadActive())!.replay(now).today!;
    await repo.receivePayout(
      templateId: gam3eya,
      amount: 1000000,
      mode: IncomeMode.addToBuffer,
      at: now,
    );
    cash += 1000000;
    buffer += 1000000;
    final afterPayout = await check('gam3eya payout to buffer');
    // Kept in the buffer: today's spending money doesn't change.
    expect(afterPayout.today!.canSpend, beforePayout.canSpend);

    await at(2027, 1, 6);
    // Found 20 EGP more than expected.
    await repo.correctBalance(actualBalance: cash + 2000, at: now);
    cash += 2000;
    await check('balance correction up');

    // ------------------------------------------------- backup and restore
    final backup = await DriftBackupService(db).export();
    final before = _fingerprint(await repo.loadAll(), now);
    await db.close();
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftBudgetRepository(db, clock: () => now);
    await DriftBackupService(db).restore(backup);
    expect(_fingerprint(await repo.loadAll(), now), before);
    await check('restored from backup');

    await at(2027, 1, 10);
    // The second TV month became card due; pay everything the card is owed.
    final owed = (await repo.loadActive())!.replay(now).cardDue;
    expect(owed, cardOwed);
    await repo.payCard(cardId: visa, amount: owed, at: now);
    cash -= owed;
    cardOwed -= owed;
    await check('pay card in full after restore');

    await at(2027, 1, 12);
    active = (await repo.loadActive())!;
    await repo.payCommitment(billId('Rent'), paidAmount: rent, at: now);
    cash -= rent;
    openBills.remove('Rent');
    await check('pay carried rent');

    await at(2027, 1, 15);
    active = (await repo.loadActive())!;
    await repo.payCommitment(billId('Phone'), paidAmount: 50000, at: now);
    cash -= 50000;
    openBills.remove('Phone');
    await check('pay phone 2');

    await at(2027, 1, 20);
    final income = await repo.addIncome(
      amount: 30000,
      mode: IncomeMode.addToPot,
      at: now,
    );
    cash += 30000;
    await check('income to pot');
    await repo.deleteEntry(income);
    cash -= 30000;
    await check('undo income');

    await at(2027, 1, 26, 8);
    final end2 = await check('cycle 2 ended');
    final plan2 = CycleRolloverPlanner.plan(end2);
    expect(plan2.moneyHeld, cash);
    expect(
      plan2.leftover +
          plan2.carriedCommitments.fold(0, (s, c) => s + c.amount) +
          plan2.carriedCardDues.values.fold(0, (s, d) => s + d) +
          end2.emergencyBuffer,
      cash,
    );
  });
}

/// Everything a user can see of every cycle, as text.
String _fingerprint(List<CycleRecord> cycles, DateTime now) => [
  for (final c in cycles)
    [
      c.cycle.startDate,
      c.cycle.salaryDate,
      c.cycle.openingBalance,
      c.cycle.emergencyBuffer,
      c.cycle.cardDues,
      [for (final m in c.commitments) '${m.title}:${m.amount}:${m.skipped}'],
      [for (final e in c.events) '${e.runtimeType}@${e.at.toUtc()}'],
      c.replay(now).closedDays,
      c.replay(now).balance,
      c.replay(now).cardDues,
      c.replay(now).emergencyBuffer,
      c.replay(now).today?.canSpend,
    ].join('|'),
].join('\n');
