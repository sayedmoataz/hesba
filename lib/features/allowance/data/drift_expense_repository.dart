import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../domain/expense.dart';
import '../domain/expense_repository.dart';

class DriftExpenseRepository implements ExpenseRepository {
  DriftExpenseRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Expense>> watchSince(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final query = _db.select(_db.expenses)
      ..where((t) => t.spentAt.isBiggerOrEqualValue(start))
      ..orderBy([
        (t) => OrderingTerm.desc(t.spentAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<Expense> add({
    required int amount,
    required DateTime spentAt,
    String? note,
  }) async {
    final row = await _db
        .into(_db.expenses)
        .insertReturning(
          ExpensesCompanion.insert(
            amountPiasters: amount,
            spentAt: spentAt,
            note: Value(note),
          ),
        );
    return _toDomain(row);
  }

  @override
  Future<void> delete(int id) =>
      (_db.delete(_db.expenses)..where((t) => t.id.equals(id))).go();

  Expense _toDomain(ExpenseRow r) => Expense(
    id: r.id,
    amount: r.amountPiasters,
    spentAt: r.spentAt,
    note: r.note,
  );
}
