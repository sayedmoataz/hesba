import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';

import '../../generated_migrations/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  for (final from in [1, 2, 3, 4, 5, 6, 7, 8]) {
    test('upgrades from v$from to v9 with the expected schema', () async {
      final schema = await verifier.schemaAt(from);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 9);
      await db.close();
    });
  }

  test('v4 to v5 keeps cycles, commitments and events', () async {
    final schema = await verifier.schemaAt(4);
    final old = schema.rawDatabase;
    old.execute(
      'INSERT INTO budget_cycles (id, start_date, salary_date, '
      'opening_balance, emergency_buffer) '
      'VALUES (1, 1765497600, 1766361600, 800000, 0)',
    );
    old.execute(
      "INSERT INTO budget_commitments (id, cycle_id, title, amount) "
      "VALUES (1, 1, 'Rent', 300000)",
    );
    old.execute(
      "INSERT INTO budget_events (cycle_id, kind, at, amount) "
      "VALUES (1, 'expense', 1765500000, 2500)",
    );

    final db = AppDatabase(schema.newConnection());
    final commitment = await db.select(db.budgetCommitments).getSingle();
    expect(commitment.title, 'Rent');
    expect(commitment.templateId, isNull);
    expect(commitment.skipped, isFalse);
    expect((await db.select(db.budgetEvents).getSingle()).amount, 2500);
    expect(await db.select(db.recurringTemplates).get(), isEmpty);
    await db.close();
  });

  test(
    'v3 to v4 drops the old tables and keeps settings and budget data',
    () async {
      final schema = await verifier.schemaAt(3);
      final old = schema.rawDatabase;
      old.execute(
        'INSERT INTO cycles (id, starting_balance_piasters, start_date, '
        'balance_recorded_on, next_salary_date, emergency_buffer_piasters) '
        'VALUES (1, 500000, 1765497600, 1765497600, 1766361600, 50000)',
      );
      old.execute(
        'INSERT INTO expenses (amount_piasters, spent_at) VALUES (1000, 1765500000)',
      );
      old.execute(
        "INSERT INTO app_settings (key, value) VALUES ('theme_mode', 'dark')",
      );
      old.execute(
        'INSERT INTO budget_cycles (id, start_date, salary_date, '
        'opening_balance, emergency_buffer) '
        'VALUES (1, 1765497600, 1766361600, 800000, 0)',
      );
      old.execute(
        "INSERT INTO budget_events (cycle_id, kind, at, amount) "
        "VALUES (1, 'expense', 1765500000, 2500)",
      );

      final db = AppDatabase(schema.newConnection());
      expect(await db.select(db.appSettings).get(), hasLength(1));
      expect(await db.select(db.budgetCycles).get(), hasLength(1));
      expect((await db.select(db.budgetEvents).getSingle()).amount, 2500);
      final tables = await db
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .map((r) => r.read<String>('name'))
          .get();
      expect(tables, isNot(contains('cycles')));
      expect(tables, isNot(contains('commitments')));
      expect(tables, isNot(contains('expenses')));
      await db.close();
    },
  );

  test('v7 to v8 gives every template row its slot', () async {
    final schema = await verifier.schemaAt(7);
    final old = schema.rawDatabase;
    // Dec 1 2026 to Dec 21 2026; a Car installment row due Dec 15, a rent
    // bill with no template, a card in credit and an imported payout.
    old.execute(
      'INSERT INTO budget_cycles (id, start_date, salary_date, '
      'opening_balance, emergency_buffer) '
      'VALUES (1, 1796083200, 1797811200, 1000000, 0)',
    );
    old.execute(
      "INSERT INTO credit_cards (id, name, statement_day, due_day) "
      "VALUES (1, 'Visa', 10, 28)",
    );
    old.execute(
      'INSERT INTO cycle_card_dues (cycle_id, card_id, amount) '
      'VALUES (1, 1, -20000)',
    );
    old.execute(
      "INSERT INTO recurring_templates (id, name, type, amount, due_day, "
      "first_due_month, tracked_from, months) "
      "VALUES (1, 'Car', 'installment', 200000, 15, 1796083200, "
      "1796083200, 12)",
    );
    old.execute(
      "INSERT INTO budget_commitments (id, cycle_id, title, amount, "
      "template_id, due_date, sequence, sequence_total) "
      "VALUES (1, 1, 'Car', 200000, 1, 1797292800, 1, 12)",
    );
    old.execute(
      "INSERT INTO budget_commitments (id, cycle_id, title, amount) "
      "VALUES (2, 1, 'Rent', 300000)",
    );
    old.execute(
      "INSERT INTO standalone_payouts (id, name, amount, date) "
      "VALUES (1, 'Payout', 1000000, 1804204800)",
    );

    final db = AppDatabase(schema.newConnection());
    final rows = await (db.select(
      db.budgetCommitments,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    expect(rows[0].slot!.toUtc(), DateTime.utc(2026, 12));
    expect(rows[0].moved, isFalse);
    expect(rows[1].slot, isNull);
    expect((await db.select(db.cycleCardDues).getSingle()).amount, -20000);
    expect(
      (await db.select(db.standalonePayouts).getSingle()).templateId,
      isNull,
    );
    expect(await db.select(db.scheduleOverrides).get(), isEmpty);
    await db.close();
  });

  test('v8 to v9 seeds the categories and keeps expenses', () async {
    final schema = await verifier.schemaAt(8);
    final old = schema.rawDatabase;
    old.execute(
      'INSERT INTO budget_cycles (id, start_date, salary_date, '
      'opening_balance, emergency_buffer) '
      'VALUES (1, 1796083200, 1797811200, 1000000, 0)',
    );
    old.execute(
      "INSERT INTO budget_events (id, cycle_id, kind, at, amount, note) "
      "VALUES (1, 1, 'expense', 1796090000, 2500, 'Latte')",
    );

    final db = AppDatabase(schema.newConnection());
    final categories = await (db.select(
      db.expenseCategories,
    )..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
    expect(categories.map((c) => c.preset), [
      'coffee',
      'transport',
      'food',
      'home',
    ]);
    expect(categories.map((c) => c.name), everyElement(isNull));
    expect(categories.map((c) => c.usualAmount), everyElement(isNull));
    final event = await db.select(db.budgetEvents).getSingle();
    expect((event.amount, event.note, event.categoryId), (2500, 'Latte', null));
    expect(await db.select(db.categoryReminders).get(), isEmpty);
    await db.close();
  });
}
