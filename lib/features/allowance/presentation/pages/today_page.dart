import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../cycle/domain/cycle.dart';
import '../../../cycle/presentation/cubit/cycle_setup_cubit.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../domain/allowance.dart';
import '../../domain/expense.dart';
import '../../domain/expense_repository.dart';
import '../cubit/allowance_cubit.dart';
import '../widgets/add_expense_sheet.dart';

/// Home once a cycle exists: what's left today, the savings pot, today's
/// expenses, and a button to log one.
class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.cycle});

  final Cycle cycle;

  @override
  Widget build(BuildContext context) {
    final setup = context.read<CycleSetupCubit>();
    return BlocProvider(
      // A saved edit gives a new Cycle, which starts a fresh cubit.
      key: ValueKey(cycle),
      create: (_) => AllowanceCubit(
        cycle: cycle,
        expenses: context.read<ExpenseRepository>(),
        clock: setup.now,
      )..start(),
      child: _TodayView(cycle: cycle),
    );
  }
}

class _TodayView extends StatefulWidget {
  const _TodayView({required this.cycle});

  final Cycle cycle;

  @override
  State<_TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends State<_TodayView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Picks up a new day when the app comes back after midnight.
    if (state == AppLifecycleState.resumed) {
      context.read<AllowanceCubit>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hesba'),
        actions: [
          IconButton(
            key: const Key('editCycle'),
            tooltip: 'Edit cycle',
            onPressed: context.read<CycleSetupCubit>().edit,
            icon: const Icon(Icons.edit),
          ),
          const SettingsButton(),
        ],
      ),
      body: BlocBuilder<AllowanceCubit, AllowanceState>(
        builder: (context, state) {
          if (state.failed) {
            return const Center(child: Text('Could not read your expenses.'));
          }
          final allowance = state.allowance;
          if (allowance == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _TodayBody(
            cycle: widget.cycle,
            allowance: allowance,
            expenses: state.todaysExpenses,
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addExpense'),
        onPressed: () {
          final cubit = context.read<AllowanceCubit>();
          showAddExpenseSheet(
            context,
            onSave: (amount, note) => cubit.addExpense(amount, note: note),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Expense'),
      ),
    );
  }
}

class _TodayBody extends StatelessWidget {
  const _TodayBody({
    required this.cycle,
    required this.allowance,
    required this.expenses,
  });

  final Cycle cycle;
  final Allowance allowance;
  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = allowance;
    final headline = switch (a.status) {
      AllowanceStatus.cycleEnded => 'Salary day. Set up your new cycle.',
      AllowanceStatus.deficit => 'Nothing left to spend',
      _ when a.remainingToday < 0 =>
        'Over by ${Money.formatWithCurrency(-a.remainingToday)}',
      _ => Money.formatWithCurrency(a.remainingToday),
    };
    final color = switch (a.status) {
      AllowanceStatus.onTrack => null,
      AllowanceStatus.coveredBySavings => StatusColors.of(context).warning,
      _ => theme.colorScheme.error,
    };
    final daysAfterToday = a.daysLeft - 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Left to spend today', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Text(
                  headline,
                  key: const Key('remainingToday'),
                  style: theme.textTheme.headlineMedium?.copyWith(color: color),
                ),
                const SizedBox(height: 4),
                if (a.status != AllowanceStatus.cycleEnded)
                  Text(
                    'Daily allowance ${Money.formatWithCurrency(a.dailyAllowance)}'
                    ' · ${a.daysLeft} ${a.daysLeft == 1 ? 'day' : 'days'} '
                    'until salary',
                  ),
                if (a.status == AllowanceStatus.coveredBySavings)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text('The extra comes out of your savings pot.'),
                  ),
                if (a.status == AllowanceStatus.overspentToday)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      daysAfterToday > 0
                          ? '${Money.formatWithCurrency(a.uncoveredOverspend)} '
                                'is more than your savings. It will come out of '
                                'the next ${daysAfterToday == 1 ? 'day' : '$daysAfterToday days'}.'
                          : '${Money.formatWithCurrency(a.uncoveredOverspend)} '
                                'is more than your savings.',
                      key: const Key('uncoveredNote'),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.savings_outlined),
          title: const Text('Savings pot'),
          subtitle: const Text('Unspent allowance from earlier days'),
          trailing: Text(
            Money.formatWithCurrency(a.savingsPotNow),
            key: const Key('savingsPot'),
            style: theme.textTheme.titleMedium,
          ),
        ),
        const Divider(height: 24),
        Row(
          children: [
            Expanded(
              child: Text('Spent today', style: theme.textTheme.titleMedium),
            ),
            Text(
              Money.formatWithCurrency(a.spentToday),
              key: const Key('spentToday'),
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
        if (expenses.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Nothing logged today.'),
          ),
        for (final e in expenses)
          Dismissible(
            key: ValueKey(e.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              color: theme.colorScheme.errorContainer,
              child: const Icon(Icons.delete_outline),
            ),
            onDismissed: (_) =>
                context.read<AllowanceCubit>().deleteExpense(e.id),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(Money.formatWithCurrency(e.amount)),
              subtitle: e.note == null ? null : Text(e.note!),
              trailing: Text(TimeOfDay.fromDateTime(e.spentAt).format(context)),
            ),
          ),
        const Divider(height: 32),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Cycle details'),
          children: [
            _line('Balance', cycle.startingBalancePiasters),
            _line('Unpaid bills', -cycle.unpaidCommitmentsPiasters),
            _line('Emergency buffer', -cycle.emergencyBufferPiasters),
            const Divider(),
            _line(
              'Free to spend this cycle',
              cycle.spendablePiasters,
              bold: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _line(String label, int piasters, {bool bold = false}) {
    final style = bold ? const TextStyle(fontWeight: FontWeight.bold) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(Money.formatWithCurrency(piasters), style: style),
        ],
      ),
    );
  }
}
