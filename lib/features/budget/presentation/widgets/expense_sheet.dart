import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../../domain/budget_event.dart';
import '../../domain/expense_date_rule.dart';

typedef SaveExpense = Future<ExpenseDateError?> Function(
  int amount,
  DateTime day,
  String? note,
);

/// Bottom sheet to log or edit an expense: amount, optional note and a day
/// between [firstDay] and [lastDay].
Future<void> showExpenseSheet(
  BuildContext context, {
  ExpenseEvent? existing,
  required DateTime initialDay,
  required DateTime firstDay,
  required DateTime lastDay,
  required DateTime today,
  required SaveExpense onSave,
  Future<void> Function()? onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: _ExpenseForm(
        existing: existing,
        initialDay: initialDay,
        firstDay: firstDay,
        lastDay: lastDay,
        today: today,
        onSave: onSave,
        onDelete: onDelete,
      ),
    ),
  );
}

class _ExpenseForm extends StatefulWidget {
  const _ExpenseForm({
    required this.existing,
    required this.initialDay,
    required this.firstDay,
    required this.lastDay,
    required this.today,
    required this.onSave,
    required this.onDelete,
  });

  final ExpenseEvent? existing;
  final DateTime initialDay;
  final DateTime firstDay;
  final DateTime lastDay;
  final DateTime today;
  final SaveExpense onSave;
  final Future<void> Function()? onDelete;

  @override
  State<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<_ExpenseForm> {
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late DateTime _day;
  String? _amountError;
  String? _dateError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _amount = TextEditingController(
      text: e == null ? '' : Money.format(e.amount),
    );
    _note = TextEditingController(text: e?.note ?? '');
    _day = _local(e?.at ?? widget.initialDay);
  }

  static DateTime _local(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final first = _local(widget.firstDay);
    final last = _local(widget.lastDay);
    final picked = await showDatePicker(
      context: context,
      initialDate: _day.isBefore(first)
          ? first
          : (_day.isAfter(last) ? last : _day),
      firstDate: first,
      lastDate: last,
      helpText: context.l10n.expenseDate,
    );
    if (picked != null) {
      setState(() {
        _day = _local(picked);
        _dateError = null;
      });
    }
  }

  Future<void> _submit() async {
    if (_saving) return;
    final l10n = context.l10n;
    final value = Money.tryParse(_amount.text);
    if (value == null || value == 0) {
      setState(() => _amountError = l10n.expenseAmountError);
      return;
    }
    setState(() {
      _saving = true;
      _amountError = null;
    });
    final error = await widget.onSave(value, _day, _note.text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _dateError = l10n.expenseDateError;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    setState(() => _saving = true);
    await widget.onDelete!();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isToday = dateOnly(_day) == dateOnly(widget.today);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.existing == null
                ? l10n.logExpenseTitle
                : l10n.editExpenseTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          KeyedSubtree(
            key: const Key('expenseAmount'),
            child: MoneyField(
              controller: _amount,
              label: l10n.amountLabel,
              error: _amountError,
              autofocus: widget.existing == null,
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('expenseNote'),
            controller: _note,
            decoration: InputDecoration(
              labelText: l10n.noteOptional,
              border: const OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          InkWell(
            key: const Key('expenseDate'),
            onTap: _pickDay,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.expenseDate,
                border: const OutlineInputBorder(),
                errorText: _dateError,
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              child: Text(isToday ? l10n.today : context.date(_day)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (widget.onDelete != null)
                TextButton.icon(
                  key: const Key('deleteExpense'),
                  onPressed: _saving ? null : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.delete),
                ),
              const Spacer(),
              FilledButton(
                key: const Key('saveExpense'),
                onPressed: _saving ? null : _submit,
                child: Text(l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
