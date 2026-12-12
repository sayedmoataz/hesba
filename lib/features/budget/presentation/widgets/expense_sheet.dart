import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../../domain/budget_event.dart';
import '../../domain/expense_date_rule.dart';
import '../../domain/spend_preview.dart';
import 'category_chips.dart';
import 'day_slot_field.dart';
import 'spend_preview_panel.dart';

/// Saves an entry. [slot] is where it goes among the day's balance
/// corrections, or null when the day has none (or the time is kept).
typedef SaveExpense = Future<ExpenseDateError?> Function(
  int amount,
  DateTime day,
  String? note,
  int? slot,
  int? cardId,
  int? categoryId,
);

/// A card the expense can be paid with.
typedef CardChoice = ({int id, String name});

/// Days an entry can be dated on, and the corrections of a given day.
class EntryDays {
  const EntryDays({
    required this.initialDay,
    required this.firstDay,
    required this.lastDay,
    required this.today,
    required this.correctionsOn,
  });

  final DateTime initialDay;
  final DateTime firstDay;
  final DateTime lastDay;
  final DateTime today;
  final List<DateTime> Function(DateTime day) correctionsOn;
}

/// Shown under a date field when the repository refused the date.
String dateErrorText(AppLocalizations l10n, ExpenseDateError error) =>
    error == ExpenseDateError.beforeBillAdded
    ? l10n.billDateError
    : l10n.expenseDateError;

/// Bottom sheet to log or edit an expense: amount, optional note and a day
/// in the cycle (and, on a day with a balance correction, before or after
/// it).
Future<void> showExpenseSheet(
  BuildContext context, {
  ExpenseEvent? existing,
  required EntryDays days,
  required SaveExpense onSave,
  Future<void> Function()? onDelete,
  List<CardChoice> cards = const [],
  List<CategoryChoice> categories = const [],
  PreviewSpend? preview,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: _ExpenseForm(
          existing: existing,
          days: days,
          onSave: onSave,
          onDelete: onDelete,
          cards: cards,
          categories: categories,
          preview: preview,
        ),
      ),
    ),
  );
}

class _ExpenseForm extends StatefulWidget {
  const _ExpenseForm({
    required this.existing,
    required this.days,
    required this.onSave,
    required this.onDelete,
    this.cards = const [],
    this.categories = const [],
    this.preview,
  });

  final PreviewSpend? preview;
  final List<CategoryChoice> categories;
  final ExpenseEvent? existing;

  /// Offered for a new expense: cash or one of these cards.
  final List<CardChoice> cards;
  final EntryDays days;
  final SaveExpense onSave;
  final Future<void> Function()? onDelete;

  @override
  State<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<_ExpenseForm> {
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late DateTime _day;
  int? _slot;

  /// Null: cash.
  int? _cardId;
  late int? _categoryId = widget.existing?.categoryId;
  String? _amountError;
  String? _dateError;
  bool _slotMissing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _amount = TextEditingController(
      text: e == null ? '' : Money.format(e.amount),
    )..addListener(() => setState(() {}));
    _note = TextEditingController(text: e?.note ?? '');
    _day = DaySlotField.local(e?.at ?? widget.days.initialDay);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  /// An edited expense that stays on its day keeps its time: no question.
  bool get _askSlot {
    final e = widget.existing;
    return e == null || dateOnly(e.at) != dateOnly(_day);
  }

  List<DateTime> get _corrections => widget.days.correctionsOn(_day);

  SpendPreview? _preview() {
    final amount = Money.tryParse(_amount.text);
    if (widget.preview == null || amount == null) return null;
    final needsSlot = _askSlot && _corrections.isNotEmpty;
    return widget.preview!(amount, _day, needsSlot ? _slot : null, _cardId);
  }

  Future<void> _submit() async {
    if (_saving) return;
    final l10n = context.l10n;
    final value = Money.tryParse(_amount.text);
    final needsSlot = _askSlot && _corrections.isNotEmpty;
    setState(() {
      _amountError = value == null || value == 0
          ? l10n.expenseAmountError
          : null;
      _slotMissing = needsSlot && _slot == null;
    });
    if (_amountError != null || _slotMissing) return;

    setState(() => _saving = true);
    final error = await widget.onSave(
      value!,
      _day,
      _note.text,
      needsSlot ? _slot : null,
      _cardId,
      _categoryId,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _dateError = dateErrorText(l10n, error);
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
    final days = widget.days;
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
          if (widget.existing == null && widget.cards.isNotEmpty) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              key: const Key('expensePaidWith'),
              initialValue: _cardId,
              decoration: InputDecoration(
                labelText: l10n.paidWith,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.cash)),
                for (final c in widget.cards)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _cardId = v),
            ),
          ],
          if (widget.categories.isNotEmpty) ...[
            const SizedBox(height: 12),
            CategoryChips(
              categories: widget.categories,
              selected: _categoryId,
              onChanged: (c) => setState(() => _categoryId = c?.id),
            ),
          ],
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
          DaySlotField(
            day: _day,
            firstDay: days.firstDay,
            lastDay: days.lastDay,
            today: days.today,
            corrections: _corrections,
            slot: _slot,
            askSlot: _askSlot,
            dateError: _dateError,
            slotMissing: _slotMissing,
            onDayChanged: (d) => setState(() {
              _day = d;
              _slot = null;
              _dateError = null;
            }),
            onSlotChanged: (s) => setState(() {
              _slot = s;
              _slotMissing = false;
            }),
          ),
          if (_preview() case final p?) ...[
            const SizedBox(height: 12),
            SpendPreviewPanel(p),
          ],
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
