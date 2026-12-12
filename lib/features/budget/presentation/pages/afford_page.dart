import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/money_field.dart';
import '../../domain/affordability.dart';
import '../../domain/budget_repository.dart';
import '../../domain/recurring.dart';
import '../cubit/budget_cubit.dart';

/// "Can I afford a new installment?": a preview of the daily in this cycle
/// and every future cycle it touches. Nothing is saved until "Add it".
class AffordPage extends StatefulWidget {
  const AffordPage({super.key});

  static Route<void> route(BudgetCubit cubit) => MaterialPageRoute(
    builder: (_) => BlocProvider.value(value: cubit, child: const AffordPage()),
  );

  @override
  State<AffordPage> createState() => _AffordPageState();
}

class _AffordPageState extends State<AffordPage> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _months = TextEditingController();
  final _salary = TextEditingController();
  final _minimum = TextEditingController();
  late DateTime _firstDue;
  int? _cardId;
  int? _savedSalaryDay;
  bool _saving = false;
  bool _nameMissing = false;
  late final BudgetCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<BudgetCubit>();
    final today = _cubit.state.todayDate;
    _firstDue = DateTime.utc(today.year, today.month + 1, today.day);
    if (_firstDue.month != (today.month % 12) + 1) {
      // Jan 31 -> the end of February, not March 3.
      _firstDue = DateTime.utc(today.year, today.month + 2, 0);
    }
    for (final c in [_name, _amount, _months, _salary, _minimum]) {
      c.addListener(_changed);
    }
    _cubit.loadSalaryHints().then((hints) {
      if (!mounted) return;
      _savedSalaryDay = hints.salaryDay;
      if (_salary.text.isEmpty && hints.expectedSalary != null) {
        _salary.text = Money.format(hints.expectedSalary!);
      }
      if (_minimum.text.isEmpty && hints.minimumDaily != null) {
        _minimum.text = Money.format(hints.minimumDaily!);
      }
      setState(() {});
    });
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    // Remember the salary and minimum for next time.
    final salary = Money.tryParse(_salary.text);
    final minimum = Money.tryParse(_minimum.text);
    if (salary != null || minimum != null) {
      _cubit.saveSalaryHints(expectedSalary: salary, minimumDaily: minimum);
    }
    for (final c in [_name, _amount, _months, _salary, _minimum]) {
      c.dispose();
    }
    super.dispose();
  }

  CreditCard? get _card => _cardId == null
      ? null
      : _cubit.state.recurring.cards.where((c) => c.id == _cardId).firstOrNull;

  /// The first due date: picked, or the card's next statement after today.
  DateTime get _effectiveFirstDue {
    final card = _card;
    if (card == null) return _firstDue;
    return CreditCard.nextDay(
      card.statementDay,
      _cubit.state.todayDate.add(const Duration(days: 1)),
    );
  }

  AffordabilityInput? _input() {
    final amount = Money.tryParse(_amount.text);
    final months = Money.tryParseWhole(_months.text);
    final salary = Money.tryParse(_salary.text);
    final minimum = Money.tryParse(_minimum.text) ?? 0;
    final replay = _cubit.state.replay;
    if (amount == null ||
        amount <= 0 ||
        months == null ||
        months <= 0 ||
        months > 120 ||
        salary == null ||
        replay == null) {
      return null;
    }
    return AffordabilityInput(
      monthlyAmount: amount,
      months: months,
      firstDue: _effectiveFirstDue,
      dueDay: _card?.statementDay,
      expectedSalary: salary,
      minimumDaily: minimum,
      salaryDay: _savedSalaryDay ?? replay.salaryDate.day,
    );
  }

  /// Null when the first due date has become a past day (past midnight).
  AffordabilityResult? _check(AffordabilityInput input) {
    try {
      return _cubit.checkAffordability(input);
    } on ArgumentError {
      return null;
    }
  }

  static DateTime _local(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _pickFirstDue() async {
    final today = _cubit.state.todayDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: _local(_firstDue),
      firstDate: _local(today),
      lastDate: _local(DateTime.utc(today.year + 2, today.month)),
      helpText: context.l10n.firstPaymentDate,
    );
    if (picked != null) setState(() => _firstDue = dateOnly(picked));
  }

  Future<void> _add(AffordabilityInput input) async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    final cardId = _cardId;
    final error = cardId != null
        ? await _cubit.addCardInstallment(
            cardId: cardId,
            name: name,
            monthlyAmount: input.monthlyAmount,
            months: input.months,
          )
        : await _cubit.addTemplate(
            TemplateInput(
              name: name,
              type: RecurringType.installment,
              amount: input.monthlyAmount,
              dueDay: input.dueDay,
              firstDueMonth: input.firstDue,
              months: input.months,
            ),
          );
    if (!mounted) return;
    if (error != null) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.affordAddFailed)));
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.affordAdded(name))));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<BudgetCubit>().state;
    final cards = state.recurring.cards;
    final input = _input();
    final result = input == null ? null : _check(input);
    final firstDue = _effectiveFirstDue;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.affordTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              key: const Key('affordName'),
              controller: _name,
              decoration: InputDecoration(
                labelText: l10n.recurringName,
                helperText: l10n.affordNameHelper,
                errorText: _nameMissing && _name.text.trim().isEmpty
                    ? l10n.affordNameMissing
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            KeyedSubtree(
              key: const Key('affordAmount'),
              child: MoneyField(controller: _amount, label: l10n.monthlyAmount),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('affordMonths'),
              controller: _months,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]')),
              ],
              decoration: InputDecoration(
                labelText: l10n.monthsCount,
                border: const OutlineInputBorder(),
              ),
            ),
            if (cards.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<int?>(
                key: const Key('affordPaidWith'),
                initialValue: _cardId,
                decoration: InputDecoration(
                  labelText: l10n.paidWith,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.cash)),
                  for (final c in cards)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _cardId = v),
              ),
            ],
            const SizedBox(height: 12),
            InkWell(
              key: const Key('affordFirstDue'),
              onTap: _cardId == null ? _pickFirstDue : null,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.firstPaymentDate,
                  helperText: _cardId == null
                      ? l10n.dueOnDay(context.number(firstDue.day))
                      : l10n.affordCardFirstDue,
                  border: const OutlineInputBorder(),
                  suffixIcon: _cardId == null
                      ? const Icon(Icons.calendar_today)
                      : null,
                ),
                child: Text(context.date(firstDue)),
              ),
            ),
            const SizedBox(height: 12),
            KeyedSubtree(
              key: const Key('affordSalary'),
              child: MoneyField(
                controller: _salary,
                label: l10n.expectedSalary,
                helper: l10n.expectedSalaryHelper,
              ),
            ),
            const SizedBox(height: 12),
            KeyedSubtree(
              key: const Key('affordMinimum'),
              child: MoneyField(controller: _minimum, label: l10n.minimumDaily),
            ),
            const SizedBox(height: 20),
            if (state.replay?.today == null)
              Text(l10n.affordNeedsCycle)
            else if (result == null)
              Text(
                l10n.affordFillIn,
                style: Theme.of(context).textTheme.bodySmall,
              )
            else ...[
              _Verdict(result.worst),
              const SizedBox(height: 12),
              for (final c in result.cycles) _CycleCard(c),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('affordAdd'),
                onPressed: _saving ? null : () => _add(input!),
                icon: const Icon(Icons.add),
                label: Text(l10n.affordAddIt),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Color? _levelColor(BuildContext context, AffordabilityLevel level) =>
    switch (level) {
      AffordabilityLevel.ok => null,
      AffordabilityLevel.belowMinimum => StatusColors.of(context).warning,
      AffordabilityLevel.negative => Theme.of(context).colorScheme.error,
    };

class _Verdict extends StatelessWidget {
  const _Verdict(this.level);

  final AffordabilityLevel level;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = _levelColor(context, level) ?? Colors.green.shade700;
    final (icon, text) = switch (level) {
      AffordabilityLevel.ok => (Icons.check_circle_outline, l10n.affordOk),
      AffordabilityLevel.belowMinimum => (
        Icons.warning_amber_outlined,
        l10n.affordBelowMinimum,
      ),
      AffordabilityLevel.negative => (Icons.error_outline, l10n.affordNegative),
    };
    return Row(
      key: Key('affordVerdict-${level.name}'),
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _CycleCard extends StatelessWidget {
  const _CycleCard(this.cycle);

  final CycleAffordability cycle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = cycle;
    final lastDay = c.salaryDate.subtract(const Duration(days: 1));
    final title = c.isCurrent
        ? l10n.affordThisCycle(context.date(lastDay))
        : l10n.affordCycleRange(context.date(c.start), context.date(lastDay));
    final key = c.isCurrent ? 'current' : '${c.start.year}-${c.start.month}';

    Widget row(String label, String value, {Color? color, Key? key}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(
            value,
            key: key,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: color == null ? null : FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    return Card(
      key: Key('affordCycle-$key'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            Text(
              l10n.affordDays(context.number(c.days)),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            row(
              c.isCurrent ? l10n.affordLeftNow : l10n.expectedSalary,
              context.money(c.money),
            ),
            if (!c.isCurrent && c.commitments > 0)
              row(l10n.affordPlanned, '-${context.money(c.commitments)}'),
            if (c.hasPayouts)
              row(l10n.affordPayouts, '+${context.money(c.payouts)}'),
            row(l10n.affordNewPayments, '-${context.money(c.newPayments)}'),
            const Divider(),
            row(
              l10n.affordDailyBefore,
              context.money(c.dailyBefore),
              color: _levelColor(context, c.levelBefore),
              key: Key('affordBefore-$key'),
            ),
            row(
              l10n.affordDailyAfter,
              context.money(c.dailyAfter),
              color: _levelColor(context, c.levelAfter),
              key: Key('affordAfter-$key'),
            ),
            if (c.hasPayouts)
              row(
                l10n.affordWithoutPayouts,
                context.money(c.dailyAfterWithoutPayouts),
                color: _levelColor(context, c.levelAfterWithoutPayouts),
                key: Key('affordWithout-$key'),
              ),
          ],
        ),
      ),
    );
  }
}
