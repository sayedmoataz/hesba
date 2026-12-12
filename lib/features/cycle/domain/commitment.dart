import 'package:equatable/equatable.dart';

/// A bill or obligation that must be paid before the next salary
/// (rent, installment, subscription...).
class Commitment extends Equatable {
  const Commitment({
    this.id,
    required this.title,
    required this.amountPiasters,
    this.isPaid = false,
  });

  final int? id;
  final String title;
  final int amountPiasters;
  final bool isPaid;

  Commitment copyWith({String? title, int? amountPiasters, bool? isPaid}) =>
      Commitment(
        id: id,
        title: title ?? this.title,
        amountPiasters: amountPiasters ?? this.amountPiasters,
        isPaid: isPaid ?? this.isPaid,
      );

  @override
  List<Object?> get props => [id, title, amountPiasters, isPaid];
}
