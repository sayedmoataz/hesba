import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hesba/core/db/app_database.dart';
import 'package:hesba/features/allowance/data/drift_expense_repository.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DriftExpenseRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftExpenseRepository(db);
  });
  tearDown(() => db.close());

  test('stores, watches from a day, and deletes expenses', () async {
    await repo.add(amount: 1000, spentAt: DateTime(2026, 12, 14, 23));
    final fuul = await repo.add(
      amount: 4550,
      spentAt: DateTime(2026, 12, 15, 9),
      note: 'Fuul',
    );
    await repo.add(amount: 200, spentAt: DateTime(2026, 12, 15, 18));

    final day = DateTime.utc(2026, 12, 15); // cycles store UTC date-only
    var list = await repo.watchSince(day).first;
    expect(list.map((e) => e.amount), [200, 4550]);
    expect(list.last.note, 'Fuul');

    await repo.delete(fuul.id);
    list = await repo.watchSince(day).first;
    expect(list.map((e) => e.amount), [200]);
  });

  test('the database refuses zero or negative amounts', () async {
    await expectLater(
      db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              amountPiasters: 0,
              spentAt: DateTime(2026, 12, 15),
            ),
          ),
      throwsA(anything),
    );
  });
}
