import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../../domain/expense_date_rule.dart';
import 'category_chips.dart';
import 'day_slot_field.dart';
import '../../domain/spend_preview.dart';
import 'expense_sheet.dart';
import 'spend_preview_panel.dart';

/// Bottom sheet for logging a new expense in two taps: the amount is
/// focused when it opens, the payment method starts on the last one used,
/// and the note and day stay folded away until asked for.
///
/// On a day with a balance correction it still asks whether the expense
/// came before or after it.
Future<void> showQuickAddSheet(
  BuildContext context, {
  required EntryDays days,
  required SaveExpense onSave,
  List<CardChoice> cards = const [],
  int? initialCardId,
  int? initialAmount,
  List<CategoryChoice> categories = const [],
  int? initialCategoryId,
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
        child: _QuickAddForm(
          days: days,
          onSave: onSave,
          cards: cards,
          initialCardId: cards.any((c) => c.id == initialCardId)
              ? initialCardId
              : null,
          initialAmount: initialAmount,
          categories: categories,
          initialCategory: categories
              .where((c) => c.id == initialCategoryId)
              .firstOrNull,
          preview: preview,
        ),
      ),
    ),
  );
}

class _QuickAddForm extends StatefulWidget {
  const _QuickAddForm({
    required this.days,
    required this.onSave,
    required this.cards,
    required this.initialCardId,
    this.initialAmount,
    this.categories = const [],
    this.initialCategory,
    this.preview,
  });

  final int? initialAmount;
  final List<CategoryChoice> categories;

  /// Picked when opened from a category reminder; its usual amount is
  /// prefilled unless [initialAmount] is given.
  final CategoryChoice? initialCategory;
  final PreviewSpend? preview;
  final EntryDays days;
  final SaveExpense onSave;
  final List<CardChoice> cards;
  final int? initialCardId;

  @override
  State<_QuickAddForm> createState() => _QuickAddFormState();
}

class _QuickAddFormState extends State<_QuickAddForm> {
  late final _amount = TextEditingController(
    text: switch (widget.initialAmount ?? widget.initialCategory?.usualAmount) {
      null => '',
      final amount => Money.format(amount),
    },
  )..addListener(() => setState(() {}));
  late int? _categoryId = widget.initialCategory?.id;

  /// The amount a chip filled in, so another chip may replace it.
  late String? _prefilled =
      widget.initialAmount == null &&
          widget.initialCategory?.usualAmount != null
      ? Money.format(widget.initialCategory!.usualAmount!)
      : null;
  final _note = TextEditingController();
  late DateTime _day = DaySlotField.local(widget.days.initialDay);
  late int? _cardId = widget.initialCardId;
  int? _slot;
  bool _showNote = false;
  bool _showDay = false;
  String? _amountError;
  String? _dateError;
  bool _slotMissing = false;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  List<DateTime> get _corrections => widget.days.correctionsOn(_day);

  SpendPreview? _preview() {
    final amount = Money.tryParse(_amount.text);
    if (widget.preview == null || amount == null || amount <= 0) return null;
    final needsSlot = _corrections.isNotEmpty;
    return widget.preview!(amount, _day, needsSlot ? _slot : null, _cardId);
  }

  /// Picking a category fills in its usual amount, unless an amount was
  /// typed.
  void _pickCategory(CategoryChoice? c) {
    setState(() => _categoryId = c?.id);
    final usual = c?.usualAmount;
    if (usual == null) return;
    final text = _amount.text.trim();
    if (text.isEmpty || text == _prefilled) {
      final formatted = Money.format(usual);
      _amount.text = formatted;
      _prefilled = formatted;
    }
  }

  bool get _isToday => dateOnly(_day) == dateOnly(widget.days.today);

  Future<void> _submit() async {
    if (_saving) return;
    final l10n = context.l10n;
    final value = Money.tryParse(_amount.text);
    final needsSlot = _corrections.isNotEmpty;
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
        _showDay = true;
        _dateError = error == ExpenseDateError.beforeBillAdded
            ? l10n.billDateError
            : l10n.expenseDateError;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final days = widget.days;
    final showDayField = _showDay || _corrections.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyedSubtree(
            key: const Key('expenseAmount'),
            child: MoneyField(
              controller: _amount,
              label: l10n.amountLabel,
              error: _amountError,
              autofocus: true,
              onSubmitted: (_) => _submit(),
            ),
          ),
          if (widget.categories.isNotEmpty) ...[
            const SizedBox(height: 8),
            CategoryChips(
              categories: widget.categories,
              selected: _categoryId,
              onChanged: _pickCategory,
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (widget.cards.isNotEmpty) ...[
                ChoiceChip(
                  key: const Key('payCash'),
                  avatar: const Icon(Icons.payments_outlined, size: 18),
                  label: Text(l10n.cash),
                  selected: _cardId == null,
                  onSelected: (_) => setState(() => _cardId = null),
                ),
                for (final c in widget.cards)
                  ChoiceChip(
                    key: Key('payCard-${c.id}'),
                    avatar: const Icon(Icons.credit_card, size: 18),
                    label: Text(c.name),
                    selected: _cardId == c.id,
                    onSelected: (_) => setState(() => _cardId = c.id),
                  ),
              ],
              if (!showDayField)
                ActionChip(
                  key: const Key('quickAddDay'),
                  avatar: const Icon(Icons.event, size: 18),
                  label: Text(_isToday ? l10n.today : context.date(_day)),
                  onPressed: () => setState(() => _showDay = true),
                ),
              if (!_showNote)
                ActionChip(
                  key: const Key('quickAddNote'),
                  avatar: const Icon(Icons.notes, size: 18),
                  label: Text(l10n.addNote),
                  onPressed: () => setState(() => _showNote = true),
                ),
            ],
          ),
          if (_showNote) ...[
            const SizedBox(height: 12),
            TextField(
              key: const Key('expenseNote'),
              controller: _note,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.noteOptional,
                border: const OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ],
          if (showDayField) ...[
            const SizedBox(height: 12),
            DaySlotField(
              day: _day,
              firstDay: days.firstDay,
              lastDay: days.lastDay,
              today: days.today,
              corrections: _corrections,
              slot: _slot,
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
          ],
          if (_preview() case final p?) ...[
            const SizedBox(height: 12),
            SpendPreviewPanel(p),
          ],
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('saveExpense'),
            onPressed: _saving ? null : _submit,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
