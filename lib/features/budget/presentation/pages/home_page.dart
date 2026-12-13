import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../domain/budget_calculator.dart';
import '../../domain/budget_event.dart';
import '../cubit/budget_cubit.dart';
import '../widgets/category_name.dart';
import '../widgets/expense_actions.dart';
import '../../domain/budget_repository.dart';
import '../../domain/recurring.dart';
import 'activity_page.dart';
import 'afford_page.dart';
import 'cards_page.dart';
import 'import_page.dart';
import 'recurring_page.dart';
import 'what_if_page.dart';

enum _CycleAction {
  activity,
  recurring,
  whatIf,
  afford,
  cards,
  import,
  income,
  correction,
  salaryDate,
  fixSetup,
}

/// Today's remaining money, pot and days left, with today's expenses.
/// "What if I spend X?"; "Log it" opens quick add with that amount.
Future<void> _openWhatIf(BuildContext context) async {
  final amount = await Navigator.of(context)
      .push(WhatIfPage.route(context.read<BudgetCubit>()));
  if (amount != null && context.mounted) {
    await openQuickAdd(context, amount: amount);
  }
}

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
    final unpaidIds = {for (final c in state.replay!.unpaidCommitments) c.id};
    final unpaidBills = [
      for (final c in state.record!.commitments)
        if (unpaidIds.contains(c.id)) c,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          PopupMenuButton<_CycleAction>(
            key: const Key('cycleMenu'),
            tooltip: l10n.cycleMenu,
            icon: const Icon(Icons.more_vert),
            onSelected: (action) => switch (action) {
              _CycleAction.activity => Navigator.of(
                context,
              ).push(ActivityPage.route(context.read<BudgetCubit>())),
              _CycleAction.recurring => Navigator.of(
                context,
              ).push(RecurringPage.route(context.read<BudgetCubit>())),
              _CycleAction.whatIf => _openWhatIf(context),
              _CycleAction.afford => Navigator.of(
                context,
              ).push(AffordPage.route(context.read<BudgetCubit>())),
              _CycleAction.cards => Navigator.of(
                context,
              ).push(CardsPage.route(context.read<BudgetCubit>())),
              _CycleAction.import => Navigator.of(
                context,
              ).push(ImportPage.route(context.read<BudgetCubit>())),
              _CycleAction.income => openIncomeSheet(context),
              _CycleAction.correction => openCorrectionDialog(context),
              _CycleAction.salaryDate => pickSalaryDate(context),
              _CycleAction.fixSetup => openFixSetupDialog(context),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                key: const Key('menuActivity'),
                value: _CycleAction.activity,
                child: Text(l10n.activity),
              ),
              PopupMenuItem(
                key: const Key('menuRecurring'),
                value: _CycleAction.recurring,
                child: Text(l10n.manageRecurring),
              ),
              PopupMenuItem(
                key: const Key('menuWhatIf'),
                value: _CycleAction.whatIf,
                child: Text(l10n.menuWhatIf),
              ),
              PopupMenuItem(
                key: const Key('menuAfford'),
                value: _CycleAction.afford,
                child: Text(l10n.menuAfford),
              ),
              PopupMenuItem(
                key: const Key('menuCards'),
                value: _CycleAction.cards,
                child: Text(l10n.cards),
              ),
              PopupMenuItem(
                key: const Key('menuImport'),
                value: _CycleAction.import,
                child: Text(l10n.importJson),
              ),
              PopupMenuItem(
                key: const Key('menuIncome'),
                value: _CycleAction.income,
                child: Text(l10n.extraIncome),
              ),
              PopupMenuItem(
                key: const Key('menuCorrection'),
                value: _CycleAction.correction,
                child: Text(l10n.correctBalance),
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
          for (final group in _byCategory(todayExpenses))
            if (group.length == 1)
              ExpenseTile(expense: group.single)
            else
              _CategoryGroupTile(expenses: group),
          const Divider(height: 32),
          _BillsSection(bills: unpaidBills, cards: state.recurring.cards),
          if (state.recurring.cards.any(
            (c) => (state.replay!.cardDues[c.id] ?? 0) > 0,
          )) ...[
            const Divider(height: 32),
            _CardsSection(
              cards: state.recurring.cards,
              dues: state.replay!.cardDues,
              today: today.date,
            ),
          ],
          if (state.expectedPayouts.isNotEmpty) ...[
            const Divider(height: 32),
            _ExpectedSection(payouts: state.expectedPayouts),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addExpense'),
        onPressed: () => openQuickAdd(context),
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

/// Unpaid bills with Pay and Remove, and a button to add one.
class _BillsSection extends StatelessWidget {
  const _BillsSection({required this.bills, required this.cards});

  final List<StoredCommitment> bills;
  final List<CreditCard> cards;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.bills, style: theme.textTheme.titleMedium),
            ),
            TextButton.icon(
              key: const Key('addBill'),
              onPressed: () => openAddBillDialog(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.addBill),
            ),
          ],
        ),
        if (bills.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l10n.noUnpaidBills),
          ),
        for (final bill in bills)
          ListTile(
            key: Key('bill-${bill.id}'),
            contentPadding: EdgeInsets.zero,
            title: Text(bill.title),
            subtitle: Text(
              [
                context.money(bill.amount),
                if (bill.dueDate != null)
                  l10n.dueOn(context.date(bill.dueDate!)),
                if (bill.sequence != null && bill.sequenceTotal != null)
                  l10n.sequenceOf(
                    context.number(bill.sequence!),
                    context.number(bill.sequenceTotal!),
                  ),
                if (bill.cardId != null)
                  l10n.onCard(
                    cards.where((c) => c.id == bill.cardId).firstOrNull?.name ??
                        '',
                  ),
              ].join(' · '),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // A card installment month is paid through the card and
                // can't be removed: the bank charges it anyway.
                if (bill.cardId == null)
                  IconButton(
                    key: Key('removeBill-${bill.id}'),
                    tooltip: l10n.remove,
                    onPressed: () => removeBill(context, bill),
                    icon: const Icon(Icons.close),
                  ),
                if (bill.cardId == null)
                  FilledButton.tonal(
                    key: Key('payBill-${bill.id}'),
                    onPressed: () => openPaySheet(context, bill),
                    child: Text(l10n.pay),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Cards that are owed money, with Pay.
class _CardsSection extends StatelessWidget {
  const _CardsSection({
    required this.cards,
    required this.dues,
    required this.today,
  });

  final List<CreditCard> cards;
  final Map<int, int> dues;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.cards, style: Theme.of(context).textTheme.titleMedium),
        for (final card in cards)
          if ((dues[card.id] ?? 0) > 0)
            ListTile(
              key: Key('homeCard-${card.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text(card.name),
              subtitle: Text(
                '${l10n.cardOwed(context.money(dues[card.id]!))} · '
                '${l10n.payByDate(context.date(CreditCard.nextDay(card.dueDay, today)))}',
              ),
              trailing: FilledButton.tonal(
                key: Key('homePayCard-${card.id}'),
                onPressed: () => openCardPaySheet(context, card),
                child: Text(l10n.payCard),
              ),
            ),
      ],
    );
  }
}

/// Gam3eya payouts due in this cycle or earlier and not received yet.
/// They don't count in daily until received.
class _ExpectedSection extends StatelessWidget {
  const _ExpectedSection({required this.payouts});

  final List<ExpectedPayout> payouts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.expectedMoney, style: theme.textTheme.titleMedium),
        Text(l10n.expectedHelp, style: theme.textTheme.bodySmall),
        for (final p in payouts)
          ListTile(
            key: Key('payout-${p.key}'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.payoutName(p.name)),
            subtitle: Text(
              '${context.money(p.amount)} · ${context.date(p.date)}',
            ),
            trailing: FilledButton.tonal(
              key: Key('receivePayout-${p.key}'),
              onPressed: () => openPayoutSheet(context, p),
              child: Text(l10n.received),
            ),
          ),
      ],
    );
  }
}

/// One expense: tap to edit, swipe to delete.
/// Today's expenses, those of one category together where it first shows;
/// uncategorized ones each on their own.
List<List<ExpenseEvent>> _byCategory(List<ExpenseEvent> expenses) {
  final groups = <List<ExpenseEvent>>[];
  final byId = <int, List<ExpenseEvent>>{};
  for (final e in expenses) {
    final id = e.categoryId;
    if (id == null) {
      groups.add([e]);
    } else if (byId[id] case final group?) {
      group.add(e);
    } else {
      groups.add(byId[id] = [e]);
    }
  }
  return groups;
}

/// "Work transport, 40 EGP (2)": opens to the expenses themselves.
class _CategoryGroupTile extends StatelessWidget {
  const _CategoryGroupTile({required this.expenses});

  final List<ExpenseEvent> expenses;

  @override
  Widget build(BuildContext context) {
    final id = expenses.first.categoryId!;
    final total = expenses.fold(0, (sum, e) => sum + e.amount);
    return ExpansionTile(
      key: PageStorageKey('categoryGroup-$id'),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsetsDirectional.only(start: 16),
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text(
        context.l10n.categoryGroup(
          categoryLabel(context, id) ?? '',
          context.money(total),
          context.number(expenses.length),
        ),
      ),
      children: [
        for (final e in expenses) ExpenseTile(expense: e, showCategory: false),
      ],
    );
  }
}

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    this.showCategory = true,
  });

  final ExpenseEvent expense;

  /// Off inside a category's group, which already names it.
  final bool showCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = expense;
    final details = [
      if (showCategory) ?categoryLabel(context, e.categoryId),
      ?e.note,
    ];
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
        subtitle: details.isEmpty ? null : Text(details.join(' · ')),
        trailing: Text(TimeOfDay.fromDateTime(e.at).format(context)),
      ),
    );
  }
}
