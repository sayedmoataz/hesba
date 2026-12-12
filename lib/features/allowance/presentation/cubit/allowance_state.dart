part of 'allowance_cubit.dart';

class AllowanceState extends Equatable {
  const AllowanceState({
    this.allowance,
    this.todaysExpenses = const [],
    this.failed = false,
  });

  /// Null while the expenses are loading.
  final Allowance? allowance;

  /// Newest first.
  final List<Expense> todaysExpenses;

  final bool failed;

  AllowanceState copyWith({bool? failed}) => AllowanceState(
    allowance: allowance,
    todaysExpenses: todaysExpenses,
    failed: failed ?? this.failed,
  );

  @override
  List<Object?> get props => [allowance, todaysExpenses, failed];
}
