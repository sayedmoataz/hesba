import 'expense.dart';

abstract interface class ExpenseRepository {
  /// Emits every expense spent on or after [day], newest first, and again
  /// whenever one is added or removed.
  Stream<List<Expense>> watchSince(DateTime day);

  Future<Expense> add({
    required int amount,
    required DateTime spentAt,
    String? note,
  });

  Future<void> delete(int id);
}
