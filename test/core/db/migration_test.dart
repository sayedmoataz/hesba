import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';

import '../../generated_migrations/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  for (final from in [1, 2]) {
    test('upgrades from v$from to v3 with the expected schema', () async {
      final schema = await verifier.schemaAt(from);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 3);
      await db.close();
    });
  }

  test('keeps the old cycle and expenses when upgrading from v2', () async {
    final schema = await verifier.schemaAt(2);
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

    final db = AppDatabase(schema.newConnection());
    expect(await db.select(db.cycles).get(), hasLength(1));
    expect(await db.select(db.expenses).get(), hasLength(1));
    expect(await db.select(db.appSettings).get(), hasLength(1));
    // The import is not part of the migration.
    expect(await db.select(db.budgetCycles).get(), isEmpty);
    await db.close();
  });
}
