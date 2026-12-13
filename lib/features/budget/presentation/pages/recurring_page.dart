import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../../domain/budget_repository.dart';
import '../../domain/obligation_schedule.dart';
import '../../domain/recurring.dart';
import '../cubit/budget_cubit.dart';
import '../widgets/expense_actions.dart';
import '../widgets/storage_error_text.dart';
import 'afford_page.dart';
import 'template_form_page.dart';

/// Installments, bills, subscriptions and gam3eyas: one card per
/// obligation (same name), with its schedule.
class RecurringPage extends StatelessWidget {
  const RecurringPage({super.key});

  static Route<void> route(BudgetCubit cubit) => MaterialPageRoute(
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const RecurringPage()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.watch<BudgetCubit>();
    final obligations = cubit.obligations();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.manageRecurring),
        actions: [
          IconButton(
            key: const Key('openAfford'),
            tooltip: l10n.affordTitle,
            icon: const Icon(Icons.calculate_outlined),
            onPressed: () =>
                Navigator.of(context).push(AffordPage.route(cubit)),
          ),
        ],
      ),
      body: obligations.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.recurringEmpty, textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              children: [
                for (final o in obligations) _ObligationCard(obligation: o),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addTemplate'),
        onPressed: () =>
            Navigator.of(context).push(TemplateFormPage.route(cubit)),
        icon: const Icon(Icons.add),
        label: Text(l10n.addRecurring),
      ),
    );
  }
}

class _ObligationCard extends StatelessWidget {
  const _ObligationCard({required this.obligation});

  final Obligation obligation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final o = obligation;
    final snapshot = context.read<BudgetCubit>().state.recurring;
    final next = o.nextDue;
    final lines = <String>[
      for (final t in o.templates)
        [
          recurringTypeLabel(l10n, t.type),
          context.money(t.amount),
          l10n.dueOnDay(context.number(t.dueDay)),
          if (t.ended)
            l10n.recurringEnded
          else if (snapshot.isFinished(t))
            l10n.recurringDone
          else if (t.isCounted)
            l10n.paidOfTotal(
              context.number(snapshot.paidCount(t)),
              context.number(t.months!),
            ),
          if (t.cardId != null) l10n.onCardTag,
        ].join(' · '),
      if (o.total != null)
        l10n.obligationTotals(
          context.money(o.total!),
          context.money(o.paid),
          context.money(o.remaining!),
        )
      else
        l10n.obligationPaidSoFar(context.money(o.paid)),
      if (next != null)
        l10n.obligationNext(context.date(next.date), context.money(next.amount))
      else if (o.templates.every((t) => t.ended || snapshot.isFinished(t)))
        l10n.recurringDone,
    ];
    final first = o.templates.first;
    return Card(
      key: Key('obligation-${first.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        key: Key('template-${first.id}'),
        shape: const Border(),
        leading: Icon(switch (first.type) {
          RecurringType.installment => Icons.credit_score_outlined,
          RecurringType.bill => Icons.receipt_outlined,
          RecurringType.subscription => Icons.autorenew,
          RecurringType.gam3eya => Icons.groups_outlined,
        }),
        title: Text(o.name),
        subtitle: Text(lines.join('\n')),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [
          if (o.paidBefore > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.paidBeforeHesba(
                  context.number(o.paidBefore),
                  context.money(o.paidBeforeAmount),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          _ScheduleTable(rows: o.rows),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final t in o.templates)
                TextButton.icon(
                  key: Key('editTemplate-${t.id}'),
                  onPressed: () => Navigator.of(context).push(
                    TemplateFormPage.route(
                      context.read<BudgetCubit>(),
                      existing: t,
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(
                    o.templates.length == 1
                        ? l10n.edit
                        : l10n.editTemplateNamed(
                            '${t.name} (${recurringTypeLabel(l10n, t.type)})',
                          ),
                  ),
                ),
              for (final t in o.templates)
                if (t.type == RecurringType.gam3eya)
                  TextButton.icon(
                    key: Key('linkPayout-${t.id}'),
                    onPressed: () => _linkPayout(context, t),
                    icon: const Icon(Icons.link),
                    label: Text(l10n.linkPayout),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScheduleTable extends StatelessWidget {
  const _ScheduleTable({required this.rows});

  final List<ScheduleRow> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final header = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(flex: 4, child: Text(l10n.scheduleDate, style: header)),
              Expanded(flex: 3, child: Text(l10n.amountLabel, style: header)),
              Expanded(
                flex: 3,
                child: Text(l10n.scheduleStatus, style: header),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        for (final row in rows) _ScheduleRowTile(row: row),
      ],
    );
  }
}

class _ScheduleRowTile extends StatelessWidget {
  const _ScheduleRowTile({required this.row});

  final ScheduleRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final r = row;
    final (status, color) = switch (r.status) {
      ScheduleStatus.paid => (
        r.isPayout ? l10n.received : l10n.statusPaid,
        theme.colorScheme.primary,
      ),
      ScheduleStatus.due => (
        r.isPayout ? l10n.statusExpected : l10n.statusDue,
        theme.colorScheme.tertiary,
      ),
      ScheduleStatus.missed => (
        r.isPayout ? l10n.statusExpected : l10n.statusMissed,
        theme.colorScheme.error,
      ),
      ScheduleStatus.upcoming => (
        l10n.statusUpcoming,
        theme.colorScheme.onSurfaceVariant,
      ),
    };
    final notes = [
      if (r.isPayout) l10n.payoutRow,
      if (r.sequence != null && r.template.months != null)
        l10n.sequenceOf(
          context.number(r.sequence!),
          context.number(r.template.months!),
        ),
      if (r.paidOutside) l10n.paidOutsideTag,
      if (r.onCard) l10n.onCardTag,
    ];
    final actionable = r.changeable || r.payout != null || r.canUndo;
    return InkWell(
      key: Key(
        'row-${r.template.id}-${r.isPayout ? 'payout' : dateKey(r.slot)}',
      ),
      onTap: actionable ? () => _openRowActions(context, r) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.date(r.date)),
                  if (notes.isNotEmpty)
                    Text(notes.join(' · '), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Text('${r.isPayout ? '+' : ''}${context.money(r.amount)}'),
            ),
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      status,
                      style: theme.textTheme.bodyMedium?.copyWith(color: color),
                    ),
                  ),
                  if (actionable)
                    Icon(Icons.more_horiz, size: 16, color: color),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// yyyy-mm-dd, for widget keys.
String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

void _showError(BuildContext context) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(context.l10n.saveError)));

Future<void> _openRowActions(BuildContext context, ScheduleRow row) async {
  final l10n = context.l10n;
  final cubit = context.read<BudgetCubit>();
  if (cubit.state.status != BudgetStatus.active) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.rowActionsLocked)));
    return;
  }
  if (row.canUndo) {
    await _undoRow(context, row);
    return;
  }
  final payout = row.payout;
  if (payout != null) {
    await openPayoutSheet(context, payout);
    return;
  }
  final action = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(row.template.name),
            subtitle: Text(
              '${context.date(row.date)} · ${context.money(row.amount)}',
            ),
          ),
          ListTile(
            key: const Key('rowChange'),
            leading: const Icon(Icons.edit_calendar_outlined),
            title: Text(l10n.rowChange),
            onTap: () => Navigator.of(sheet).pop('change'),
          ),
          ListTile(
            key: const Key('rowPayFromBalance'),
            leading: const Icon(Icons.payments_outlined),
            title: Text(l10n.rowPayFromBalance),
            subtitle: Text(l10n.rowPayFromBalanceHelp),
            onTap: () => Navigator.of(sheet).pop('pay'),
          ),
          ListTile(
            key: const Key('rowPaidOutside'),
            leading: const Icon(Icons.task_alt),
            title: Text(l10n.rowPaidOutside),
            onTap: () => Navigator.of(sheet).pop('outside'),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted || action == null) return;
  switch (action) {
    case 'change':
      await showDialog<void>(
        context: context,
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: _ChangeRowDialog(row: row),
        ),
      );
    case 'pay':
      await showDialog<void>(
        context: context,
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: _PayRowDialog(row: row),
        ),
      );
    case 'outside':
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(l10n.rowPaidOutsideTitle),
          content: Text(l10n.rowPaidOutsideBody(context.money(row.amount))),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('confirmPaidOutside'),
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(l10n.rowPaidOutsideConfirm),
            ),
          ],
        ),
      );
      if (ok != true) return;
      final error = await cubit.markRowPaid(row, outside: true);
      if (error != null && context.mounted) _showError(context);
  }
}

Future<void> _undoRow(BuildContext context, ScheduleRow row) async {
  final l10n = context.l10n;
  final cubit = context.read<BudgetCubit>();
  final action = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(row.template.name),
            subtitle: Text(
              '${context.date(row.date)} · ${context.money(row.amount)}',
            ),
          ),
          ListTile(
            key: const Key('rowUndo'),
            leading: const Icon(Icons.undo),
            title: Text(row.isPayout ? l10n.rowUndoPayout : l10n.rowUndo),
            onTap: () => Navigator.of(sheet).pop(true),
          ),
        ],
      ),
    ),
  );
  if (action != true || !context.mounted) return;
  final amount = context.money(row.amount);
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(row.isPayout ? l10n.rowUndoPayoutTitle : l10n.rowUndoTitle),
      content: Text(
        row.isPayout
            ? l10n.rowUndoPayoutBody(row.template.name, amount)
            : l10n.rowUndoBody(row.template.name, amount),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('confirmUndo'),
          onPressed: () => Navigator.of(dialog).pop(true),
          child: Text(l10n.rowUndoConfirm),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final error = await cubit.undoRow(row);
  if (!context.mounted) return;
  final text = switch (error) {
    null => l10n.rowUndone,
    BudgetStorageError.readOnlyCycle => l10n.undoClosedCycle,
    _ => storageErrorText(l10n, error),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

class _ChangeRowDialog extends StatefulWidget {
  const _ChangeRowDialog({required this.row});

  final ScheduleRow row;

  @override
  State<_ChangeRowDialog> createState() => _ChangeRowDialogState();
}

class _ChangeRowDialogState extends State<_ChangeRowDialog> {
  late final _amount = TextEditingController(
    text: Money.format(widget.row.amount),
  );
  late DateTime _date = widget.row.date;
  bool _invalid = false;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = context.read<BudgetCubit>().state.todayDate;
    final current = _date.isBefore(today) ? today : _date;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(current.year, current.month, current.day),
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 5, today.month, today.day),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  Future<void> _save() async {
    final amount = Money.tryParse(_amount.text);
    final today = context.read<BudgetCubit>().state.todayDate;
    if (amount == null || amount <= 0 || _date.isBefore(today)) {
      setState(() => _invalid = true);
      return;
    }
    setState(() => _saving = true);
    final error = await context.read<BudgetCubit>().editScheduleRow(
      widget.row,
      amount: amount,
      dueDate: _date,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _saving = false);
      _showError(context);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.rowEditTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyedSubtree(
            key: const Key('rowAmount'),
            child: MoneyField(
              controller: _amount,
              label: l10n.amountLabel,
              error: _invalid ? l10n.invalidAmount : null,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            key: const Key('rowDate'),
            onTap: _pickDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.rowDateLabel,
                border: const OutlineInputBorder(),
              ),
              child: Text(context.date(_date)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('saveRow'),
          onPressed: _saving ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _PayRowDialog extends StatefulWidget {
  const _PayRowDialog({required this.row});

  final ScheduleRow row;

  @override
  State<_PayRowDialog> createState() => _PayRowDialogState();
}

class _PayRowDialogState extends State<_PayRowDialog> {
  late final _amount = TextEditingController(
    text: Money.format(widget.row.amount),
  );
  bool _invalid = false;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = Money.tryParse(_amount.text);
    if (amount == null || amount <= 0) {
      setState(() => _invalid = true);
      return;
    }
    setState(() => _saving = true);
    final error = await context.read<BudgetCubit>().markRowPaid(
      widget.row,
      outside: false,
      amount: amount,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _saving = false);
      _showError(context);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.rowPayFromBalance),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.rowPayFromBalanceHelp),
          const SizedBox(height: 12),
          KeyedSubtree(
            key: const Key('rowPayAmount'),
            child: MoneyField(
              controller: _amount,
              label: l10n.amountLabel,
              error: _invalid ? l10n.invalidAmount : null,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('saveRowPay'),
          onPressed: _saving ? null : _save,
          child: Text(l10n.pay),
        ),
      ],
    );
  }
}

Future<void> _linkPayout(BuildContext context, RecurringTemplate t) async {
  final l10n = context.l10n;
  final cubit = context.read<BudgetCubit>();
  final snapshot = cubit.state.recurring;
  final payouts = [
    for (final p in snapshot.standalonePayouts)
      if (!p.handledBefore &&
          !snapshot.receivedStandalone.contains(p.id) &&
          (p.templateId == null || p.templateId == t.id))
        p,
  ];
  final current = snapshot.linkedPayout(t.id)?.id;
  final picked = await showDialog<int>(
    context: context,
    builder: (dialog) => SimpleDialog(
      title: Text(l10n.linkPayoutTitle),
      children: [
        if (payouts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text(l10n.linkPayoutEmpty),
          ),
        for (final p in payouts)
          SimpleDialogOption(
            key: Key('pickPayout-${p.id}'),
            onPressed: () => Navigator.of(dialog).pop(p.id),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                p.id == current
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              title: Text(p.name),
              subtitle: Text(
                '${context.date(p.date)} · ${context.money(p.amount)}',
              ),
            ),
          ),
        if (current != null)
          SimpleDialogOption(
            key: const Key('unlinkPayout'),
            onPressed: () => Navigator.of(dialog).pop(-1),
            child: Text(l10n.linkPayoutNone),
          ),
      ],
    ),
  );
  if (picked == null) return;
  final error = picked == -1
      ? await cubit.linkPayout(current!, null)
      : await cubit.linkPayout(picked, t.id);
  if (error != null && context.mounted) _showError(context);
}
