import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/core/db/drift_backup_service.dart';
import 'package:hesba/features/budget/data/drift_budget_repository.dart';

/// Backups must outlive schema changes: test/fixtures/backup_vN.json were
/// exported by the vN app (fake data only) and must restore on every later
/// schema. Never regenerate them.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('a backup from schema v6 restores on the current schema', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final text = File('test/fixtures/backup_v6.json').readAsStringSync();
    await DriftBackupService(db).restore(text);

    final repo = DriftBudgetRepository(db, clock: () => DateTime(2026, 12, 12));
    final r = (await repo.loadActive())!.replay(DateTime(2026, 12, 12, 12));
    expect(r.balance, 1880000);
    expect(r.today!.canSpend, 431345);
    expect(r.cardDues, {1: 170000});
    expect(r.reservedCommitments, 400000);
    expect(r.emergencyBuffer, 100000);
    final recurring = await repo.loadRecurring();
    expect(recurring.templates.map((t) => t.name), [
      'Circle',
      'Phone',
      'Fake phone',
      'Fake gym',
      'Fake internet',
      'Fake laptop',
    ]);
    expect(recurring.standalonePayouts, isNotEmpty);
    expect((await repo.loadSalaryHints()).minimumDaily, 20000);
    final locale = await (db.select(
      db.appSettings,
    )..where((t) => t.key.equals('locale'))).getSingle();
    expect(locale.value, 'ar');
  });

  test('a backup from schema v7 restores on the current schema', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final text = File('test/fixtures/backup_v7.json').readAsStringSync();
    await DriftBackupService(db).restore(text);

    final repo = DriftBudgetRepository(db, clock: () => DateTime(2026, 12, 12));
    final cycles = await repo.loadAll();
    expect(cycles, hasLength(2));
    final r = cycles.first.replay(DateTime(2026, 12, 12, 12));
    expect(r.balance, 4173000);
    expect(r.today!.canSpend, 1154661);
    // The second card was carried over in credit (v7).
    expect(r.cardDues, {1: 250000, 2: -20000});
    expect(r.reservedCommitments, 670000);
    expect(r.emergencyBuffer, 1230000);
    // Every template row got its slot: its due date's month.
    final rows = await (db.select(
      db.budgetCommitments,
    )..where((t) => t.templateId.isNotNull())).get();
    expect(rows, isNotEmpty);
    for (final row in rows) {
      final due = row.dueDate!.toUtc();
      expect(row.slot!.toUtc(), DateTime.utc(due.year, due.month));
    }
    final car = (await repo.loadRecurring()).templates.firstWhere(
      (t) => t.name == 'Car',
    );
    expect(car.alreadyPaid, 3);
  });

  test('a backup from schema v8 restores on the current schema', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final text = File('test/fixtures/backup_v8.json').readAsStringSync();
    await DriftBackupService(db).restore(text);

    final repo = DriftBudgetRepository(db, clock: () => DateTime(2026, 12, 12));
    final r = (await repo.loadAll()).first.replay(DateTime(2026, 12, 12, 12));
    expect(r.balance, 4173000);
    expect(r.today!.canSpend, 1154661);
    expect(r.cardDues, {1: 250000, 2: -20000});
    expect(r.reservedCommitments, 670000);
    expect(r.emergencyBuffer, 1230000);
    // 7A data: a moved and re-priced row, a row paid outside, a link.
    final s = await repo.loadRecurring();
    final o = s.overrides.single;
    expect(
      (o.templateId, o.slot, o.amount, o.dueDate),
      (7, DateTime.utc(2027, 1), 120000, DateTime.utc(2027, 2, 20)),
    );
    expect(
      s.occurrences.where((x) => x.templateId == 5 && x.paidOutside),
      hasLength(1),
    );
    expect(s.linkedPayout(1)?.id, 1);
    // v9 seeds the categories when upgrading.
    final categories = await repo.loadCategories();
    expect(categories.map((c) => c.preset), [
      'coffee',
      'transport',
      'food',
      'home',
    ]);
  });

  test('every schema since v6 is recorded for restoring', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final live = await db
        .customSelect(
          "SELECT sql FROM sqlite_master WHERE sql IS NOT NULL "
          "AND name NOT LIKE 'sqlite_%' ORDER BY rowid",
        )
        .get();
    // A schema change must add the new version's statements to
    // backupSchemas, so backups made on it can be restored later.
    expect(DriftBackupService.schemas[db.schemaVersion], [
      for (final row in live) row.read<String>('sql'),
    ]);
    for (var v = 6; v <= db.schemaVersion; v++) {
      expect(DriftBackupService.schemas[v], isNotNull, reason: 'v$v');
    }
  });
}
