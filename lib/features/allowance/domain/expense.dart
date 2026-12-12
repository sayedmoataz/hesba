import 'package:equatable/equatable.dart';

/// One logged expense. [amount] is in piasters and always positive.
class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.amount,
    required this.spentAt,
    this.note,
  }) : assert(amount > 0, 'amount must be positive');

  final int id;
  final int amount;
  final DateTime spentAt;
  final String? note;

  @override
  List<Object?> get props => [id, amount, spentAt, note];
}
