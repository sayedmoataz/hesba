import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../../domain/budget_event.dart';
import '../../domain/budget_repository.dart';
import '../../domain/expense_date_rule.dart';
import 'day_slot_field.dart';
import 'expense_sheet.dart';
import 'storage_error_text.dart';

typedef SaveDated = Future<ExpenseDateError?> Function(
  int amount,
  DateTime day,
  int? slot,
);

typedef SaveIncome = Future<Object?> Function(
  int amount,
  IncomeMode mode,
  DateTime day,
  int? slot,
);

Future<void> _sheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: SingleChildScrollView(child: child),
      ),
    );

/// Pay a bill: the paid amount (prefilled with what was reserved) and day.
Future<void> showPaySheet(
  BuildContext context, {
  required String title,
  required int reserved,
  required EntryDays days,
  required SaveDated onSave,
}) => _sheet(
  context,
  _DatedAmountForm(
    title: context.l10n.payBillTitle(title),
    amountLabel: context.l10n.paidAmount,
    helper: context.l10n.reservedHint(context.money(reserved)),
    initialAmount: reserved,
    days: days,
    saveKey: const Key('savePayment'),
    onSave: (amount, day, slot, _) => onSave(amount, day, slot),
  ),
);

/// Pays a card: amount (prefilled with what it's owed) and day.
Future<void> showCardPaySheet(
  BuildContext context, {
  required String name,
  required int owed,
  required EntryDays days,
  required Future<Object?> Function(int amount, DateTime day, int? slot) onSave,
}) => _sheet(
  context,
  _DatedAmountForm(
    title: context.l10n.payCardTitle(name),
    amountLabel: context.l10n.paidAmount,
    helper: context.l10n.cardPayHint(context.money(owed)),
    initialAmount: owed,
    days: days,
    saveKey: const Key('saveCardPayment'),
    onSave: (amount, day, slot, _) => onSave(amount, day, slot),
  ),
);

/// Extra income: amount, day, and add to pot or spread over the days left.
Future<void> showIncomeSheet(
  BuildContext context, {
  required EntryDays days,
  required SaveIncome onSave,
}) => _sheet(
  context,
  _DatedAmountForm(
    title: context.l10n.extraIncome,
    amountLabel: context.l10n.amountLabel,
    days: days,
    incomeModes: const [IncomeMode.addToPot, IncomeMode.spreadOverDays],
    saveKey: const Key('saveIncome'),
    onSave: (amount, day, slot, mode) => onSave(amount, mode, day, slot),
  ),
);

/// A gam3eya payout: amount (prefilled), day, and where it goes. The
/// emergency buffer is the default.
Future<void> showPayoutSheet(
  BuildContext context, {
  required String name,
  required int expected,
  required EntryDays days,
  required SaveIncome onSave,
}) => _sheet(
  context,
  _DatedAmountForm(
    title: context.l10n.payoutName(name),
    amountLabel: context.l10n.amountLabel,
    initialAmount: expected,
    days: days,
    incomeModes: const [
      IncomeMode.addToBuffer,
      IncomeMode.addToPot,
      IncomeMode.spreadOverDays,
    ],
    saveKey: const Key('savePayout'),
    onSave: (amount, day, slot, mode) => onSave(amount, mode, day, slot),
  ),
);

class _DatedAmountForm extends StatefulWidget {
  const _DatedAmountForm({
    required this.title,
    required this.amountLabel,
    required this.days,
    required this.saveKey,
    required this.onSave,
    this.helper,
    this.initialAmount,
    this.incomeModes = const [],
  });

  final String title;
  final String amountLabel;
  final String? helper;
  final int? initialAmount;
  final EntryDays days;

  /// Where the money can go; the first is the default. Empty: not income.
  final List<IncomeMode> incomeModes;
  final Key saveKey;

  /// Returns null on success, an [ExpenseDateError] for a refused date, or
  /// [BudgetStorageError.overpaysCard].
  final Future<Object?> Function(
    int amount,
    DateTime day,
    int? slot,
    IncomeMode mode,
  )
  onSave;

  @override
  State<_DatedAmountForm> createState() => _DatedAmountFormState();
}

class _DatedAmountFormState extends State<_DatedAmountForm> {
  late final _amount = TextEditingController(
    text: widget.initialAmount == null
        ? ''
        : Money.format(widget.initialAmount!),
  );
  late DateTime _day = DaySlotField.local(widget.days.initialDay);
  late IncomeMode _mode = widget.incomeModes.firstOrNull ?? IncomeMode.addToPot;
  int? _slot;
  String? _amountError;
  String? _dateError;
  bool _slotMissing = false;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  List<DateTime> get _corrections => widget.days.correctionsOn(_day);

  Future<void> _submit() async {
    if (_saving) return;
    final l10n = context.l10n;
    final value = Money.tryParse(_amount.text);
    final needsSlot = _corrections.isNotEmpty;
    setState(() {
      _amountError = value == null || value == 0 ? l10n.amountAboveZero : null;
      _slotMissing = needsSlot && _slot == null;
    });
    if (_amountError != null || _slotMissing) return;

    setState(() => _saving = true);
    final error = await widget.onSave(
      value!,
      _day,
      needsSlot ? _slot : null,
      _mode,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        if (error is ExpenseDateError) {
          _dateError = dateErrorText(l10n, error);
        } else {
          _amountError = storageErrorText(
            l10n,
            error is BudgetStorageError ? error : null,
          );
        }
      });
      return;
    }
    Navigator.of(context).pop();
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
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          KeyedSubtree(
            key: const Key('entryAmount'),
            child: MoneyField(
              controller: _amount,
              label: widget.amountLabel,
              helper: widget.helper,
              error: _amountError,
              autofocus: widget.initialAmount == null,
            ),
          ),
          if (widget.incomeModes.isNotEmpty) ...[
            const SizedBox(height: 12),
            SegmentedButton<IncomeMode>(
              key: const Key('incomeMode'),
              showSelectedIcon: false,
              segments: [
                for (final mode in widget.incomeModes)
                  switch (mode) {
                    IncomeMode.addToPot => ButtonSegment(
                      value: mode,
                      icon: const Icon(Icons.savings_outlined),
                      label: Text(l10n.incomeAddToPot),
                    ),
                    IncomeMode.spreadOverDays => ButtonSegment(
                      value: mode,
                      icon: const Icon(Icons.calendar_view_week),
                      label: Text(l10n.incomeSpread),
                    ),
                    IncomeMode.addToBuffer => ButtonSegment(
                      value: mode,
                      icon: const Icon(Icons.shield_outlined),
                      label: Text(l10n.incomeToBuffer),
                    ),
                  },
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            if (_mode != IncomeMode.addToPot)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _mode == IncomeMode.spreadOverDays
                      ? l10n.incomeSpreadHelp
                      : l10n.incomeToBufferHelp,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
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
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              key: widget.saveKey,
              onPressed: _saving ? null : _submit,
              child: Text(l10n.save),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Money you have now", showing what Hesba expects.
Future<void> showCorrectionDialog(
  BuildContext context, {
  required int expected,
  required Future<Object?> Function(int actual) onSave,
}) => showDialog<void>(
  context: context,
  builder: (_) => _AmountDialog(
    title: context.l10n.correctBalance,
    intro:
        '${context.l10n.expectedBalance(context.money(expected))} '
        '${context.l10n.correctionHelp}',
    fields: [(label: context.l10n.moneyYouHaveNow, key: 'correctionAmount')],
    saveKey: const Key('saveCorrection'),
    allowZero: true,
    onSave: (values) => onSave(values.single.amount),
  ),
);

/// Adds a bill today.
Future<void> showAddBillDialog(
  BuildContext context, {
  required Future<Object?> Function(String title, int amount) onSave,
}) => showDialog<void>(
  context: context,
  builder: (_) => _AmountDialog(
    title: context.l10n.addBill,
    intro: context.l10n.addBillHelp,
    withTitle: true,
    fields: [(label: context.l10n.amountLabel, key: 'billAmount')],
    saveKey: const Key('saveBill'),
    onSave: (values) => onSave(values.single.title!, values.single.amount),
  ),
);

/// Asks before removing an unpaid bill.
Future<bool> confirmRemoveBill(BuildContext context, String title) async {
  final l10n = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.removeBillTitle(title)),
      content: Text(l10n.removeBillHelp),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('confirmRemoveBill'),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.remove),
        ),
      ],
    ),
  );
  return ok ?? false;
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({
    required this.title,
    required this.intro,
    required this.fields,
    required this.saveKey,
    required this.onSave,
    this.withTitle = false,
    this.allowZero = false,
  });

  final String title;
  final String intro;
  final List<({String label, String key})> fields;
  final Key saveKey;
  final bool withTitle;
  final bool allowZero;

  /// Returns null on success, or a [BudgetStorageError] to show.
  final Future<Object?> Function(List<({String? title, int amount})> values)
  onSave;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final _controllers = [
    for (final _ in widget.fields) TextEditingController(),
  ];
  final _title = TextEditingController();
  bool _invalid = false;
  bool _saving = false;
  String? _failed;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final amounts = [for (final c in _controllers) Money.tryParse(c.text)];
    final bad =
        amounts.any((a) => a == null || (!widget.allowZero && a == 0)) ||
        (widget.withTitle && _title.text.trim().isEmpty);
    if (bad) {
      setState(() => _invalid = true);
      return;
    }
    setState(() => _saving = true);
    final error = await widget.onSave([
      for (final a in amounts)
        (title: widget.withTitle ? _title.text.trim() : null, amount: a!),
    ]);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _failed = storageErrorText(
          context.l10n,
          error is BudgetStorageError ? error : null,
        );
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.intro),
            const SizedBox(height: 16),
            if (widget.withTitle) ...[
              TextField(
                key: const Key('billTitle'),
                controller: _title,
                decoration: InputDecoration(
                  labelText: l10n.billLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            for (final (i, field) in widget.fields.indexed)
              KeyedSubtree(
                key: Key(field.key),
                child: MoneyField(
                  controller: _controllers[i],
                  label: field.label,
                  autofocus: !widget.withTitle && i == 0,
                ),
              ),
            if (_invalid || _failed != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _failed ??
                      (widget.withTitle
                          ? l10n.billInvalid
                          : l10n.invalidAmount),
                  key: const Key('amountDialogError'),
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
          key: widget.saveKey,
          onPressed: _saving ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
