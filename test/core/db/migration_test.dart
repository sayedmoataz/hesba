import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';

import '../../generated_migrations/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  for (final from in [1, 2, 3, 4, 5, 6]) {
    test('upgrades from v$from to v7 with the expected schema', () async {
      final schema = await verifier.schemaAt(from);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 7);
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
}
