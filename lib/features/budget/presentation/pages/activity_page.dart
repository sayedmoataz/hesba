import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/budget_event.dart';
import '../cubit/budget_cubit.dart';
import '../widgets/category_name.dart';
import '../widgets/expense_actions.dart';

/// Everything that happened in the active cycle, newest day first.
/// Expenses open for editing; expenses, payments, income and corrections
/// can be swiped away.
class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  static Route<void> route(BudgetCubit cubit) => MaterialPageRoute(
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const ActivityPage()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final record = context.watch<BudgetCubit>().state.record;
    final byDay = <DateTime, List<BudgetEvent>>{};
    for (final e in (record?.events ?? const <BudgetEvent>[]).reversed) {
      byDay.putIfAbsent(e.day, () => []).add(e);
    }
    final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
    final titles = <int, String>{
      for (final c in record?.commitments ?? const []) c.id: c.title,
    };
    final recurring = context.watch<BudgetCubit>().state.recurring;
    // Payout names keyed like ExpectedPayout.key, card names as c<id>.
    final templateNames = <String, String>{
      for (final t in recurring.templates) 't${t.id}': t.name,
      for (final p in recurring.standalonePayouts) 'p${p.id}': p.name,
      for (final c in recurring.cards) 'c${c.id}': c.name,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.activity)),
      body: days.isEmpty
          ? Center(child: Text(l10n.noActivityYet))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final day in days) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      context.date(day),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  for (final e in byDay[day]!)
                    _ActivityTile(
                      event: e,
                      titles: titles,
                      templateNames: templateNames,
                    ),
                  const Divider(),
                ],
              ],
            ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.event,
    required this.titles,
    required this.templateNames,
  });

  final BudgetEvent event;
  final Map<int, String> titles;
  final Map<String, String> templateNames;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final e = event;
    String title(int id) => titles[id] ?? '';
    final (IconData icon, String label, String? amount) = switch (e) {
      ExpenseEvent(:final amount, :final note) => (
        Icons.shopping_bag_outlined,
        note ?? l10n.addExpenseButton,
        '-${context.money(amount)}',
      ),
      // Paid outside this balance: no cash moved.
      CommitmentPaidEvent(:final commitmentId, paidAmount: 0) => (
        Icons.task_alt,
        l10n.activityPaidOutside(title(commitmentId)),
        context.money(0),
      ),
      CommitmentPaidEvent(:final commitmentId, :final paidAmount) => (
        Icons.receipt_long_outlined,
        l10n.activityPaid(title(commitmentId)),
        '-${context.money(paidAmount)}',
      ),
      ExtraIncomeEvent(
        :final amount,
        :final mode,
        :final templateId,
        :final payoutId,
        :final isPayout,
      ) =>
        (
          Icons.add_card_outlined,
          isPayout
              ? l10n.payoutName(
                  templateNames[templateId != null
                          ? 't$templateId'
                          : 'p$payoutId'] ??
                      '',
                )
              : mode == IncomeMode.addToPot
              ? l10n.activityIncomePot
              : l10n.activityIncomeSpread,
          '+${context.money(amount)}',
        ),
      BalanceCorrectionEvent(:final actualBalance) => (
        Icons.account_balance_wallet_outlined,
        l10n.activityCorrection(context.money(actualBalance)),
        null,
      ),
      CommitmentAddedEvent(:final commitment) => (
        Icons.playlist_add,
        l10n.activityBillAdded(title(commitment.id)),
        context.money(commitment.amount),
      ),
      CommitmentRemovedEvent(:final commitmentId) => (
        Icons.playlist_remove,
        l10n.activityBillRemoved(title(commitmentId)),
        null,
      ),
      CardPurchaseEvent(:final cardId, :final amount, :final note) => (
        Icons.credit_card,
        l10n.activityCardPurchase(templateNames['c$cardId'] ?? '', note ?? ''),
        '-${context.money(amount)}',
      ),
      CardPaymentEvent(:final cardId, :final amount) => (
        Icons.credit_score,
        l10n.activityCardPayment(templateNames['c$cardId'] ?? ''),
        context.money(amount),
      ),
      SalaryDateChangedEvent(:final newSalaryDate) => (
        Icons.event_outlined,
        l10n.activitySalaryDate(context.date(newSalaryDate)),
        null,
      ),
    };
    final category = categoryLabel(context, switch (e) {
      ExpenseEvent(:final categoryId) => categoryId,
      CardPurchaseEvent(:final categoryId) => categoryId,
      _ => null,
    });
    final time = TimeOfDay.fromDateTime(e.at).format(context);
    final deletable =
        e is ExpenseEvent ||
        e is CommitmentPaidEvent ||
        e is ExtraIncomeEvent ||
        e is BalanceCorrectionEvent ||
        e is CardPurchaseEvent ||
        e is CardPaymentEvent;

    final tile = ListTile(
      key: Key('activity-${e.id}'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(category == null ? time : '$time · $category'),
      trailing: amount == null ? null : Text(amount),
      onTap: e is ExpenseEvent
          ? () => openExpenseSheet(context, existing: e)
          : null,
    );
    if (!deletable) return tile;
    return Dismissible(
      key: ValueKey('activity-dismiss-${e.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 16),
        color: theme.colorScheme.errorContainer,
        child: const Icon(Icons.delete_outline),
      ),
      onDismissed: (_) => context.read<BudgetCubit>().deleteEntry(e.id),
      child: tile,
    );
  }
}
