import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../../domain/budget_repository.dart';
import '../../domain/recurring.dart';
import '../cubit/budget_cubit.dart';

String recurringTypeLabel(AppLocalizations l10n, RecurringType type) =>
    switch (type) {
      RecurringType.installment => l10n.typeInstallment,
      RecurringType.bill => l10n.typeBill,
      RecurringType.subscription => l10n.typeSubscription,
      RecurringType.gam3eya => l10n.typeGam3eya,
    };

/// Adds a recurring template, or edits one ([existing]) for future cycles.
class TemplateFormPage extends StatefulWidget {
  const TemplateFormPage({super.key, this.existing});

  final RecurringTemplate? existing;

  static Route<void> route(BudgetCubit cubit, {RecurringTemplate? existing}) =>
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: TemplateFormPage(existing: existing),
        ),
      );

  @override
  State<TemplateFormPage> createState() => _TemplateFormPageState();
}

class _TemplateFormPageState extends State<TemplateFormPage> {
  late RecurringType _type = widget.existing?.type ?? RecurringType.installment;
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _amount = TextEditingController(
    text: _formatMoney(widget.existing?.amount),
  );
  late final _dueDay = TextEditingController(
    text: widget.existing?.dueDay.toString(),
  );
  late final _months = TextEditingController(
    text: widget.existing?.months?.toString(),
  );
  late final _alreadyPaid = TextEditingController(
    text: (widget.existing?.alreadyPaid ?? 0).toString(),
  );
  late final _payoutAmount = TextEditingController(
    text: _formatMoney(widget.existing?.payoutAmount),
  );
  late DateTime _firstDue = widget.existing == null
      ? context.read<BudgetCubit>().state.todayDate
      : widget.existing!.dueDateIn(widget.existing!.firstDueMonth);
  late DateTime? _payoutMonth = widget.existing?.payoutMonth;
  late bool _payoutReceived = widget.existing?.payoutAlreadyReceived ?? false;

  /// The payout amount still follows months x amount.
  late bool _payoutFollows = widget.existing == null;
  bool _invalid = false;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;
  bool get _counted =>
      _type == RecurringType.installment || _type == RecurringType.gam3eya;

  static String _formatMoney(int? piasters) =>
      piasters == null ? '' : Money.format(piasters);

  @override
  void initState() {
    super.initState();
    _amount.addListener(_updatePayout);
    _months.addListener(_updatePayout);
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _amount,
      _dueDay,
      _months,
      _alreadyPaid,
      _payoutAmount,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _updatePayout() {
    if (!_payoutFollows) return;
    final amount = Money.tryParse(_amount.text);
    final months = Money.tryParseWhole(_months.text);
    final text = amount == null || months == null
        ? ''
        : Money.format(amount * months);
    if (_payoutAmount.text != text) _payoutAmount.text = text;
  }

  static DateTime _local(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _pickFirstDue() async {
    final today = context.read<BudgetCubit>().state.todayDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: _local(_firstDue),
      firstDate: _local(DateTime.utc(today.year - 1, today.month)),
      lastDate: _local(DateTime.utc(today.year + 2, today.month)),
      helpText: context.l10n.nextPaymentDate,
    );
    if (picked != null) setState(() => _firstDue = dateOnly(picked));
  }

  Future<void> _pickPayoutMonth() async {
    final today = context.read<BudgetCubit>().state.todayDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: _local(_payoutMonth ?? today),
      firstDate: _local(DateTime.utc(today.year - 3, today.month)),
      lastDate: _local(DateTime.utc(today.year + 5, today.month)),
      helpText: context.l10n.payoutMonthLabel,
    );
    if (picked != null) {
      setState(() => _payoutMonth = DateTime.utc(picked.year, picked.month));
    }
  }

  TemplateInput? _input() {
    final amount = Money.tryParse(_amount.text);
    final dueDay = _isEdit ? Money.tryParseWhole(_dueDay.text) : _firstDue.day;
    final months = _counted ? Money.tryParseWhole(_months.text) : null;
    final alreadyPaid = _counted ? Money.tryParseWhole(_alreadyPaid.text) : 0;
    // A gam3eya without a payout month has no payout here (it can be a
    // standalone expected payout instead).
    final withPayout = _type == RecurringType.gam3eya && _payoutMonth != null;
    final payoutAmount = withPayout ? Money.tryParse(_payoutAmount.text) : null;
    final ok =
        _name.text.trim().isNotEmpty &&
        amount != null &&
        amount > 0 &&
        dueDay != null &&
        dueDay >= 1 &&
        dueDay <= 31 &&
        (!_counted ||
            (months != null &&
                months > 0 &&
                alreadyPaid != null &&
                alreadyPaid <= months)) &&
        (!withPayout || (payoutAmount != null && payoutAmount > 0));
    if (!ok) return null;
    return TemplateInput(
      name: _name.text,
      type: _type,
      amount: amount,
      dueDay: dueDay,
      firstDueMonth: widget.existing?.firstDueMonth ?? _firstDue,
      months: months,
      alreadyPaid: alreadyPaid ?? 0,
      payoutMonth: withPayout ? _payoutMonth : null,
      payoutAmount: payoutAmount,
      payoutAlreadyReceived: withPayout && _payoutReceived,
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final input = _input();
    setState(() => _invalid = input == null);
    if (input == null) return;
    setState(() => _saving = true);
    final cubit = context.read<BudgetCubit>();
    final error = _isEdit
        ? await cubit.updateTemplate(widget.existing!.id, input)
        : await cubit.addTemplate(input);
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

  Future<void> _end() async {
    final l10n = context.l10n;
    final t = widget.existing!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.endRecurringTitle(t.name)),
        content: Text(l10n.endRecurringHelp),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirmEndTemplate'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.endRecurring),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<BudgetCubit>().endTemplate(t.id);
    if (mounted) Navigator.of(context).pop();
  }

  Widget _countField(TextEditingController c, String label, String key) =>
      TextField(
        key: Key(key),
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]')),
        ],
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final existing = widget.existing;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          existing == null
              ? l10n.addRecurring
              : l10n.editRecurring(existing.name),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final type in RecurringType.values)
                  ChoiceChip(
                    key: Key('type-${type.name}'),
                    label: Text(recurringTypeLabel(l10n, type)),
                    selected: _type == type,
                    onSelected: _isEdit
                        ? null
                        : (_) => setState(() => _type = type),
                  ),
              ],
            ),
            if (_isEdit)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.recurringEditHelp,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('templateName'),
              controller: _name,
              decoration: InputDecoration(
                labelText: l10n.recurringName,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            KeyedSubtree(
              key: const Key('templateAmount'),
              child: MoneyField(
                controller: _amount,
                label: l10n.monthlyAmount,
                helper: _type == RecurringType.bill
                    ? l10n.billEstimateHelper
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            if (_isEdit)
              _countField(_dueDay, l10n.dueDayLabel, 'templateDueDay')
            else
              InkWell(
                key: const Key('templateFirstDue'),
                onTap: _pickFirstDue,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.nextPaymentDate,
                    helperText: l10n.dueOnDay(context.number(_firstDue.day)),
                    border: const OutlineInputBorder(),
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(context.date(_firstDue)),
                ),
              ),
            if (_counted) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _countField(
                      _months,
                      l10n.monthsCount,
                      'templateMonths',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _countField(
                      _alreadyPaid,
                      l10n.alreadyPaidLabel,
                      'templateAlreadyPaid',
                    ),
                  ),
                ],
              ),
            ],
            if (_type == RecurringType.gam3eya) ...[
              const SizedBox(height: 12),
              InkWell(
                key: const Key('templatePayoutMonth'),
                onTap: _pickPayoutMonth,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.payoutMonthLabel,
                    border: const OutlineInputBorder(),
                    suffixIcon: const Icon(Icons.calendar_month),
                  ),
                  child: Text(
                    _payoutMonth == null
                        ? l10n.notSet
                        : context.monthYear(_payoutMonth!),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              KeyedSubtree(
                key: const Key('templatePayoutAmount'),
                child: Focus(
                  onFocusChange: (focused) {
                    if (focused) _payoutFollows = false;
                  },
                  child: MoneyField(
                    controller: _payoutAmount,
                    label: l10n.payoutAmountLabel,
                  ),
                ),
              ),
              CheckboxListTile(
                key: const Key('templatePayoutReceived'),
                contentPadding: EdgeInsets.zero,
                value: _payoutReceived,
                onChanged: (v) => setState(() => _payoutReceived = v ?? false),
                title: Text(l10n.payoutAlreadyReceived),
              ),
            ],
            if (_invalid)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.templateInvalid,
                  key: const Key('templateInvalid'),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('saveTemplate'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.save),
            ),
            if (existing != null && !existing.ended) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                key: const Key('endTemplate'),
                onPressed: _end,
                child: Text(l10n.endRecurring),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
