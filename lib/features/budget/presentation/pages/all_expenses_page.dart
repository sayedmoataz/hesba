import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/budget_event.dart';
import '../cubit/budget_cubit.dart';
import 'home_page.dart';

/// Every expense of the active cycle, newest day first.
class AllExpensesPage extends StatelessWidget {
  const AllExpensesPage({super.key});

  static Route<void> route(BudgetCubit cubit) => MaterialPageRoute(
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const AllExpensesPage()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final record = context.watch<BudgetCubit>().state.record;
    final byDay = <DateTime, List<ExpenseEvent>>{};
    for (final e in (record?.expenses ?? const <ExpenseEvent>[]).reversed) {
      byDay.putIfAbsent(e.day, () => []).add(e);
    }
    final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.allExpenses)),
      body: days.isEmpty
          ? Center(child: Text(l10n.noExpensesYet))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final day in days) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.date(day),
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        Text(
                          context.money(
                            byDay[day]!.fold(0, (s, e) => s + e.amount),
                          ),
                          style: theme.textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
                  for (final e in byDay[day]!) ExpenseTile(expense: e),
                  const Divider(),
                ],
              ],
            ),
    );
  }
}
