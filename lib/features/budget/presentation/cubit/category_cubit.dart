import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/budget_repository.dart';
import '../../domain/category.dart';

class CategoryState extends Equatable {
  const CategoryState({
    this.categories = const [],
    this.reminders = const [],
    this.loaded = false,
  });

  /// Every category, archived ones too (past expenses keep their label).
  final List<ExpenseCategory> categories;
  final List<CategoryReminder> reminders;
  final bool loaded;

  /// The ones offered when logging an expense.
  List<ExpenseCategory> get offered => [
    for (final c in categories)
      if (!c.archived) c,
  ];

  ExpenseCategory? byId(int? id) =>
      id == null ? null : categories.where((c) => c.id == id).firstOrNull;

  @override
  List<Object?> get props => [categories, reminders, loaded];
}

/// Expense categories and their reminders. Each change is saved, then the
/// whole list is read back.
class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit(this._repository) : super(const CategoryState());

  final BudgetRepository _repository;

  Future<void> load() async {
    try {
      final categories = await _repository.loadCategories();
      final reminders = await _repository.loadCategoryReminders();
      if (isClosed) return;
      emit(
        CategoryState(
          categories: categories,
          reminders: reminders,
          loaded: true,
        ),
      );
    } catch (_) {
      // Keep what was shown.
    }
  }

  /// Runs [change] and reloads; returns the storage error, if any.
  Future<BudgetStorageError?> _change(Future<Object?> Function() change) async {
    try {
      await change();
      return null;
    } on BudgetStorageException catch (e) {
      return e.error;
    } finally {
      await load();
    }
  }

  Future<BudgetStorageError?> add({required String name, int? usualAmount}) =>
      _change(
        () => _repository.addCategory(name: name, usualAmount: usualAmount),
      );

  /// A null [name] keeps a preset's translated name.
  Future<BudgetStorageError?> update(
    int id, {
    String? name,
    int? usualAmount,
  }) => _change(
    () => _repository.updateCategory(id, name: name, usualAmount: usualAmount),
  );

  Future<BudgetStorageError?> delete(int id) =>
      _change(() => _repository.deleteCategory(id));

  Future<BudgetStorageError?> addReminder({
    required int categoryId,
    required int minuteOfDay,
    required int weekdays,
  }) => _change(
    () => _repository.addCategoryReminder(
      categoryId: categoryId,
      minuteOfDay: minuteOfDay,
      weekdays: weekdays,
    ),
  );

  Future<BudgetStorageError?> updateReminder(
    int id, {
    required int categoryId,
    required int minuteOfDay,
    required int weekdays,
  }) => _change(
    () => _repository.updateCategoryReminder(
      id,
      categoryId: categoryId,
      minuteOfDay: minuteOfDay,
      weekdays: weekdays,
    ),
  );

  Future<BudgetStorageError?> deleteReminder(int id) =>
      _change(() => _repository.deleteCategoryReminder(id));
}
