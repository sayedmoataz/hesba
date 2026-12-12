import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/category.dart';
import '../cubit/category_cubit.dart';

/// A category's name: its own, or a preset's in the app's language.
String categoryName(AppLocalizations l10n, ExpenseCategory c) =>
    c.name ??
    switch (c.preset) {
      'coffee' => l10n.categoryCoffee,
      'transport' => l10n.categoryTransport,
      'food' => l10n.categoryFood,
      'home' => l10n.categoryHome,
      _ => c.preset ?? '',
    };

/// The name of category [id] for an expense, deleted ones too; null for
/// none. Rebuilds the caller when categories change.
String? categoryLabel(BuildContext context, int? id) {
  final c = context.watch<CategoryCubit>().state.byId(id);
  return c == null ? null : categoryName(context.l10n, c);
}
