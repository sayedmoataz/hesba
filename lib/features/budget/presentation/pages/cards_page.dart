import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../../domain/recurring.dart';
import '../cubit/budget_cubit.dart';
import '../widgets/expense_actions.dart';

/// Credit cards: what each is owed, pay it, add an installment purchase.
class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  static Route<void> route(BudgetCubit cubit) => MaterialPageRoute(
    builder: (_) => BlocProvider.value(value: cubit, child: const CardsPage()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<BudgetCubit>().state;
    final cards = state.recurring.cards;
    final running = state.status == BudgetStatus.active;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cards)),
      body: cards.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.cardsEmpty, textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final card in cards)
                  _CardTile(
                    card: card,
                    owed: state.replay?.cardDues[card.id] ?? 0,
                    today: state.todayDate,
                    running: running,
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addCard'),
        onPressed: () => showCardDialog(context),
        icon: const Icon(Icons.add_card),
        label: Text(l10n.addCard),
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({
    required this.card,
    required this.owed,
    required this.today,
    required this.running,
  });

  final CreditCard card;
  final int owed;
  final DateTime today;
  final bool running;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      key: Key('card-${card.id}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(card.name, style: theme.textTheme.titleMedium),
                ),
                IconButton(
                  key: Key('editCard-${card.id}'),
                  tooltip: l10n.editCard,
                  onPressed: () => showCardDialog(context, existing: card),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            Text(
              l10n.cardDays(
                context.number(card.statementDay),
                context.number(card.dueDay),
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              owed > 0
                  ? '${l10n.cardOwed(context.money(owed))} · '
                        '${l10n.payByDate(context.date(CreditCard.nextDay(card.dueDay, today)))}'
                  : l10n.cardOwedNothing,
              key: Key('cardOwed-${card.id}'),
            ),
            if (running)
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  OutlinedButton(
                    key: Key('cardInstallment-${card.id}'),
                    onPressed: () => showCardInstallmentDialog(context, card),
                    child: Text(l10n.installmentPurchase),
                  ),
                  FilledButton.tonal(
                    key: Key('payCard-${card.id}'),
                    onPressed: owed > 0
                        ? () => openCardPaySheet(context, card)
                        : null,
                    child: Text(l10n.payCard),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

Widget _dayField(TextEditingController c, String label, String key) =>
    TextField(
      key: Key(key),
      controller: c,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]'))],
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );

/// Adds a card, or edits [existing].
Future<void> showCardDialog(BuildContext context, {CreditCard? existing}) =>
    showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<BudgetCubit>(),
        child: _CardDialog(existing: existing),
      ),
    );

class _CardDialog extends StatefulWidget {
  const _CardDialog({this.existing});

  final CreditCard? existing;

  @override
  State<_CardDialog> createState() => _CardDialogState();
}

class _CardDialogState extends State<_CardDialog> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _statement = TextEditingController(
    text: widget.existing?.statementDay.toString(),
  );
  late final _due = TextEditingController(
    text: widget.existing?.dueDay.toString(),
  );
  bool _invalid = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _statement.dispose();
    _due.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final statement = Money.tryParseWhole(_statement.text);
    final due = Money.tryParseWhole(_due.text);
    bool day(int? d) => d != null && d >= 1 && d <= 31;
    if (_name.text.trim().isEmpty || !day(statement) || !day(due)) {
      setState(() => _invalid = true);
      return;
    }
    setState(() => _saving = true);
    final cubit = context.read<BudgetCubit>();
    final existing = widget.existing;
    final error = existing == null
        ? await cubit.addCard(
            name: _name.text,
            statementDay: statement!,
            dueDay: due!,
          )
        : await cubit.updateCard(
            existing.id,
            name: _name.text,
            statementDay: statement!,
            dueDay: due!,
          );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _invalid = true;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.existing == null ? l10n.addCard : l10n.editCard),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('cardName'),
              controller: _name,
              decoration: InputDecoration(
                labelText: l10n.cardName,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            _dayField(_statement, l10n.statementDay, 'cardStatementDay'),
            const SizedBox(height: 12),
            _dayField(_due, l10n.cardDueDay, 'cardDueDay'),
            if (_invalid)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.cardInvalid,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('saveCard'),
          onPressed: _saving ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// A purchase split into monthly installments on [card].
Future<void> showCardInstallmentDialog(BuildContext context, CreditCard card) =>
    showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<BudgetCubit>(),
        child: _InstallmentDialog(card: card),
      ),
    );

class _InstallmentDialog extends StatefulWidget {
  const _InstallmentDialog({required this.card});

  final CreditCard card;

  @override
  State<_InstallmentDialog> createState() => _InstallmentDialogState();
}

class _InstallmentDialogState extends State<_InstallmentDialog> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _months = TextEditingController();
  bool _invalid = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _months.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final amount = Money.tryParse(_amount.text);
    final months = Money.tryParseWhole(_months.text);
    if (_name.text.trim().isEmpty ||
        amount == null ||
        amount == 0 ||
        months == null ||
        months == 0) {
      setState(() => _invalid = true);
      return;
    }
    setState(() => _saving = true);
    final error = await context.read<BudgetCubit>().addCardInstallment(
      cardId: widget.card.id,
      name: _name.text,
      monthlyAmount: amount,
      months: months,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _invalid = true;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text('${l10n.installmentPurchase} · ${widget.card.name}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.installmentPurchaseHelp),
            const SizedBox(height: 12),
            TextField(
              key: const Key('installmentName'),
              controller: _name,
              decoration: InputDecoration(
                labelText: l10n.whatYouBought,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            KeyedSubtree(
              key: const Key('installmentAmount'),
              child: MoneyField(controller: _amount, label: l10n.monthlyAmount),
            ),
            const SizedBox(height: 12),
            _dayField(_months, l10n.monthsCount, 'installmentMonths'),
            if (_invalid)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.templateInvalid,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('saveInstallment'),
          onPressed: _saving ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
