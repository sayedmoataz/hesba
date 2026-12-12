import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';
import 'package:hesba/features/budget/domain/budget_calculator.dart';
import 'package:hesba/features/budget/domain/budget_cycle.dart';
import 'package:hesba/features/budget/domain/budget_event.dart';
import 'package:hesba/features/budget/domain/budget_repository.dart';
import 'package:hesba/features/budget/domain/cycle_rollover.dart';
import 'package:hesba/features/budget/domain/recurring.dart';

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

  Future<int> cycleWithCard() async {
    final card = await repo.addCard(name: 'Visa', statementDay: 10, dueDay: 28);
    await repo.createCycle(
      startDate: dec(1),
      salaryDate: dec(21),
      openingBalance: 1000000,
      emergencyBuffer: 0,
    );
    return card;
  }

  group('bug 1: card installment months are owed to the bank', () {
    test('a card month cannot be removed from the cycle', () async {
      final card = await cycleWithCard();
      await repo.addCardInstallment(
        cardId: card,
        name: 'TV',
        monthlyAmount: 100000,
        months: 3,
        at: now,
      );
      final month = (await repo.loadActive())!.commitments.single;
      expect(
        () => repo.removeCommitment(month.id, at: now),
        throwsA(
          isA<BudgetStorageException>().having(
            (e) => e.error,
            'error',
            BudgetStorageError.paidThroughCard,
          ),
        ),
      );
      // Still owed: it becomes card due on the statement day.
      now = dec(11);
      final r = (await repo.loadActive())!.replay(now);
      expect(r.cardDues, {card: 100000});
    });

    Future<(CycleRollover, DueCommitment)> nextMonth() async {
      final card = await cycleWithCard();
      await repo.addCardInstallment(
        cardId: card,
        name: 'TV',
        monthlyAmount: 100000,
        months: 3,
        at: now,
      );
      now = dec(21);
      final plan = CycleRolloverPlanner.plan(
        (await repo.loadActive())!.replay(now),
      );
      final due = RecurringPlanner.due(
        await repo.loadRecurring(),
        from: dec(1),
        before: DateTime(2027, 1, 21),
        openCommitmentIds: const {},
      ).single;
      expect(due.cardId, card);
      return (plan, due);
    }

    test('the next cycle cannot skip a card month', () async {
      final (plan, due) = await nextMonth();
      expect(
        () => repo.startNextCycle(
          rollover: plan,
          salaryDate: DateTime(2027, 1, 21),
          openingBalance: plan.moneyHeld,
          emergencyBuffer: 0,
          skipped: [NewCommitment.due(due)],
        ),
        throwsA(isA<BudgetStorageException>()),
      );
    });

    test('the next cycle cannot change a card month amount', () async {
      final (plan, due) = await nextMonth();
      expect(
        () => repo.startNextCycle(
          rollover: plan,
          salaryDate: DateTime(2027, 1, 21),
          openingBalance: plan.moneyHeld,
          emergencyBuffer: 0,
          newCommitments: [NewCommitment.due(due, amount: 1)],
        ),
        throwsA(isA<BudgetStorageException>()),
      );
    });

    test('the next cycle cannot leave a card month out', () async {
      final (plan, _) = await nextMonth();
      expect(
        () => repo.startNextCycle(
          rollover: plan,
          salaryDate: DateTime(2027, 1, 21),
          openingBalance: plan.moneyHeld,
          emergencyBuffer: 0,
        ),
        throwsA(isA<BudgetStorageException>()),
      );
    });
  });

  group('bug 2: card credit carries to the next cycle', () {
    DateTime d(int day) => DateTime.utc(2026, 12, day, 12);

    test('the rollover keeps a card in credit', () {
      final cycle = BudgetCycle(
        startDate: d(1),
        salaryDate: d(21),
        openingBalance: 900000,
        emergencyBuffer: 100000,
      );
      // Paid 300, then the purchase was deleted: the card owes -300.
      final r = BudgetCalculator.replay(cycle, [
        CardPaymentEvent(id: 1, at: d(3), cardId: 7, amount: 30000),
      ], asOf: d(21));
      final plan = CycleRolloverPlanner.plan(r);
      expect(plan.carriedCardDues, {7: -30000});
      // Nothing disappears: cash = buffer + leftover + card due.
      expect(plan.leftover, r.remaining);
      expect(
        plan.moneyHeld,
        r.emergencyBuffer + plan.leftover + plan.carriedCardDues[7]!,
      );
    });

    test('the next cycle stores the credit', () async {
      final card = await cycleWithCard();
      final purchase = await repo.addCardPurchase(
        cardId: card,
        amount: 30000,
        at: now,
      );
      await repo.payCard(cardId: card, amount: 30000, at: now);
      await repo.deleteEntry(purchase);
      now = dec(21);
      final end = (await repo.loadActive())!.replay(now);
      final plan = CycleRolloverPlanner.plan(end);
      await repo.startNextCycle(
        rollover: plan,
        salaryDate: DateTime(2027, 1, 21),
        openingBalance: plan.moneyHeld,
        emergencyBuffer: plan.suggestedBuffer,
      );
      final next = (await repo.loadActive())!.replay(now);
      expect(next.cardDues, {card: -30000});
      expect(next.remaining, 0);
      expect(next.emergencyBuffer, end.remaining);
    });

    test('debt typed at setup still cannot be negative', () async {
      final card = await repo.addCard(
        name: 'Visa',
        statementDay: 10,
        dueDay: 28,
      );
      expect(
        () => repo.createCycle(
          startDate: dec(1),
          salaryDate: dec(21),
          openingBalance: 1000000,
          emergencyBuffer: 0,
          cardDues: {card: -1},
        ),
        throwsA(isA<BudgetStorageException>()),
      );
    });
  });

  test('bug 3: Android never copies the data off the phone', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:fullBackupContent="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    for (final section in ['cloud-backup', 'device-transfer']) {
      expect(
        RegExp('<$section>\\s*<exclude domain="root"').hasMatch(rules),
        isTrue,
        reason: section,
      );
    }
  });
}
