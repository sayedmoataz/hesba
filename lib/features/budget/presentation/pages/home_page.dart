import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../domain/budget_calculator.dart';
import '../../domain/budget_event.dart';
import '../cubit/budget_cubit.dart';
import '../widgets/expense_actions.dart';
import 'all_expenses_page.dart';

enum _CycleAction { allExpenses, salaryDate, fixSetup }

/// Today's remaining money, pot and days left, with today's expenses.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<BudgetCubit>().state;
    final today = state.today!;
    final todayExpenses = [
      for (final e in state.record!.expenses)
        if (e.day == today.date) e,
    ].reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          PopupMenuButton<_CycleAction>(
            key: const Key('cycleMenu'),
            tooltip: l10n.cycleMenu,
            icon: const Icon(Icons.more_vert),
            onSelected: (action) => switch (action) {
              _CycleAction.allExpenses => Navigator.of(
                context,
              ).push(AllExpensesPage.route(context.read<BudgetCubit>())),
              _CycleAction.salaryDate => pickSalaryDate(context),
              _CycleAction.fixSetup => openFixSetupDialog(context),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                key: const Key('menuAllExpenses'),
                value: _CycleAction.allExpenses,
                child: Text(l10n.allExpenses),
              ),
              PopupMenuItem(
                key: const Key('menuSalaryDate'),
                value: _CycleAction.salaryDate,
                child: Text(l10n.changeSalaryDate),
              ),
              PopupMenuItem(
                key: const Key('menuFixSetup'),
                value: _CycleAction.fixSetup,
                child: Text(l10n.fixCycleSetup),
              ),
            ],
          ),
          const SettingsButton(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          _TodayCard(today: today),
          const SizedBox(height: 12),
          Row(
            children: [
              _Stat(
                key: const Key('daily'),
                label: l10n.dailyLabel,
                value: context.money(today.daily),
              ),
              _Stat(
                key: const Key('pot'),
                label: l10n.potLabel,
                value: context.money(today.pot),
              ),
              _Stat(
                key: const Key('daysLeft'),
                label: l10n.daysLeftLabel,
                value: context.number(today.daysLeft),
              ),
            ],
          ),
          const Divider(height: 32),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.spentToday,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                context.money(today.spent),
                key: const Key('spentToday'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          if (todayExpenses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(l10n.nothingLoggedToday),
            ),
          for (final e in todayExpenses) ExpenseTile(expense: e),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addExpense'),
        onPressed: () => openExpenseSheet(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.addExpenseButton),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.today});

  final TodayBudget today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final preview = today.closePreview;
    final Color? color;
    if (today.usingBuffer || today.overspent) {
      color = theme.colorScheme.error;
    } else if (today.canSpend < today.daily) {
      color = StatusColors.of(context).warning;
    } else {
      color = null;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.canSpendToday, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(
              context.money(today.canSpend),
              key: const Key('canSpend'),
              style: theme.textTheme.displaySmall?.copyWith(color: color),
            ),
            if (today.usingBuffer)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.bufferWarning,
                  key: const Key('bufferWarning'),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              )
            else if (today.overspent)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  preview.dailyFromTomorrow == null
                      ? l10n.overspentLastDay
                      : l10n.overspentNote(
                          context.money(preview.dailyFromTomorrow!),
                        ),
                  key: const Key('overspentNote'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

/// One expense: tap to edit, swipe to delete.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense});

  final ExpenseEvent expense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = expense;
    return Dismissible(
      key: ValueKey('expense-${e.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 16),
        color: theme.colorScheme.errorContainer,
        child: const Icon(Icons.delete_outline),
      ),
      onDismissed: (_) => context.read<BudgetCubit>().deleteExpense(e.id),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        onTap: () => openExpenseSheet(context, existing: e),
        title: Text(context.money(e.amount)),
        subtitle: e.note == null ? null : Text(e.note!),
        trailing: Text(TimeOfDay.fromDateTime(e.at).format(context)),
      ),
    );
  }
}
