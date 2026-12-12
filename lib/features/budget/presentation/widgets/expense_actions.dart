import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../../domain/budget_event.dart';
import '../../domain/budget_repository.dart';
import '../../domain/recurring.dart';
import '../cubit/budget_cubit.dart';
import 'entry_sheets.dart';
import 'expense_sheet.dart';

/// Days an entry of the active cycle can be dated on: the cycle's days up
/// to today, not before [notBefore].
EntryDays entryDays(BudgetCubit cubit, {DateTime? notBefore}) {
  final state = cubit.state;
  final replay = state.replay!;
  final today = state.todayDate;
  final lastCycleDay = replay.salaryDate.subtract(const Duration(days: 1));
  final lastDay = today.isBefore(lastCycleDay) ? today : lastCycleDay;
  final start = replay.cycle.startDate;
  final first = notBefore != null && dateOnly(notBefore).isAfter(start)
      ? dateOnly(notBefore)
      : start;
  return EntryDays(
    initialDay: lastDay,
    firstDay: first.isAfter(lastDay) ? lastDay : first,
    lastDay: lastDay,
    today: today,
    correctionsOn: cubit.correctionsOn,
  );
}

/// Opens the expense sheet for the active cycle: new when [existing] is null,
/// edit (with delete) otherwise. Days are limited to the cycle and today.
Future<void> openExpenseSheet(BuildContext context, {ExpenseEvent? existing}) {
  final cubit = context.read<BudgetCubit>();
  return showExpenseSheet(
    context,
    existing: existing,
    days: entryDays(cubit),
    cards: [
      for (final c in cubit.state.recurring.cards) (id: c.id, name: c.name),
    ],
    onSave: (amount, day, note, slot, cardId) => existing == null
        ? cardId != null
              ? cubit.addCardPurchase(
                  cardId: cardId,
                  amount: amount,
                  day: day,
                  note: note,
                  correctionSlot: slot,
                )
              : cubit.addExpense(
                  amount: amount,
                  day: day,
                  note: note,
                  correctionSlot: slot,
                )
        : cubit.updateExpense(
            id: existing.id,
            originalAt: existing.at,
            amount: amount,
            day: day,
            note: note,
            correctionSlot: slot,
          ),
    onDelete: existing == null ? null : () => cubit.deleteExpense(existing.id),
  );
}

/// Pays an unpaid bill of the active cycle.
Future<void> openPaySheet(BuildContext context, StoredCommitment bill) {
  final cubit = context.read<BudgetCubit>();
  final added = cubit.state.record!.events
      .whereType<CommitmentAddedEvent>()
      .where((e) => e.commitment.id == bill.id)
      .firstOrNull;
  return showPaySheet(
    context,
    title: bill.title,
    reserved: bill.amount,
    days: entryDays(cubit, notBefore: added?.at),
    onSave: (amount, day, slot) => cubit.payCommitment(
      commitmentId: bill.id,
      paidAmount: amount,
      day: day,
      correctionSlot: slot,
    ),
  );
}

Future<void> openIncomeSheet(BuildContext context) {
  final cubit = context.read<BudgetCubit>();
  return showIncomeSheet(
    context,
    days: entryDays(cubit),
    onSave: (amount, mode, day, slot) => cubit.addIncome(
      amount: amount,
      mode: mode,
      day: day,
      correctionSlot: slot,
    ),
  );
}

/// Records a payout as received.
Future<void> openPayoutSheet(BuildContext context, ExpectedPayout payout) {
  final cubit = context.read<BudgetCubit>();
  return showPayoutSheet(
    context,
    name: payout.name,
    expected: payout.amount,
    days: entryDays(cubit),
    onSave: (amount, mode, day, slot) => cubit.receivePayout(
      payout: payout,
      amount: amount,
      mode: mode,
      day: day,
      correctionSlot: slot,
    ),
  );
}

/// Pays part or all of a card's due.
Future<void> openCardPaySheet(BuildContext context, CreditCard card) {
  final cubit = context.read<BudgetCubit>();
  final owed = cubit.state.replay!.cardDues[card.id] ?? 0;
  return showCardPaySheet(
    context,
    name: card.name,
    owed: owed,
    days: entryDays(cubit),
    onSave: (amount, day, slot) => cubit.payCard(
      cardId: card.id,
      amount: amount,
      day: day,
      correctionSlot: slot,
    ),
  );
}

Future<void> openCorrectionDialog(BuildContext context) {
  final cubit = context.read<BudgetCubit>();
  return showCorrectionDialog(
    context,
    expected: cubit.state.replay!.balance,
    onSave: cubit.correctBalance,
  );
}

Future<void> openAddBillDialog(BuildContext context) {
  final cubit = context.read<BudgetCubit>();
  return showAddBillDialog(
    context,
    onSave: (title, amount) =>
        cubit.addCommitment(title: title, amount: amount),
  );
}

Future<void> removeBill(BuildContext context, StoredCommitment bill) async {
  final cubit = context.read<BudgetCubit>();
  if (await confirmRemoveBill(context, bill.title)) {
    await cubit.removeCommitment(bill.id);
  }
}

/// Asks for a new salary date after today and saves it as a change event.
Future<void> pickSalaryDate(BuildContext context, {String? helpText}) async {
  final cubit = context.read<BudgetCubit>();
  final today = cubit.state.todayDate;
  final first = DateTime(today.year, today.month, today.day + 1);
  final current = cubit.state.replay?.salaryDate;
  final initial = current != null && current.isAfter(today)
      ? DateTime(current.year, current.month, current.day)
      : first;
  final picked = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: first,
    lastDate: DateTime(today.year, today.month, today.day + 92),
    helpText: helpText ?? context.l10n.nextSalaryDate,
  );
  if (picked != null) await cubit.changeSalaryDate(picked);
}

/// Typo fix for the opening balance and buffer.
Future<void> openFixSetupDialog(BuildContext context) {
  final cubit = context.read<BudgetCubit>();
  final cycle = cubit.state.record!.cycle;
  return showDialog<void>(
    context: context,
    builder: (_) => _FixSetupDialog(
      openingBalance: cycle.openingBalance,
      emergencyBuffer: cycle.emergencyBuffer,
      startDate: cycle.startDate,
      onSave: (balance, buffer) =>
          cubit.fixCycleSetup(openingBalance: balance, emergencyBuffer: buffer),
    ),
  );
}

class _FixSetupDialog extends StatefulWidget {
  const _FixSetupDialog({
    required this.openingBalance,
    required this.emergencyBuffer,
    required this.startDate,
    required this.onSave,
  });

  final int openingBalance;
  final int emergencyBuffer;
  final DateTime startDate;
  final Future<void> Function(int balance, int buffer) onSave;

  @override
  State<_FixSetupDialog> createState() => _FixSetupDialogState();
}

class _FixSetupDialogState extends State<_FixSetupDialog> {
  late final _balance = TextEditingController(
    text: Money.format(widget.openingBalance),
  );
  late final _buffer = TextEditingController(
    text: Money.format(widget.emergencyBuffer),
  );
  bool _invalid = false;

  @override
  void dispose() {
    _balance.dispose();
    _buffer.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final balance = Money.tryParse(_balance.text);
    final buffer = _buffer.text.trim().isEmpty
        ? 0
        : Money.tryParse(_buffer.text);
    if (balance == null || buffer == null) {
      setState(() => _invalid = true);
      return;
    }
    await widget.onSave(balance, buffer);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.fixCycleSetup),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.fixCycleSetupHelp),
            const SizedBox(height: 16),
            KeyedSubtree(
              key: const Key('fixBalance'),
              child: MoneyField(
                controller: _balance,
                label: l10n.balanceOn(context.date(widget.startDate)),
                error: _invalid ? l10n.invalidAmount : null,
              ),
            ),
            const SizedBox(height: 12),
            KeyedSubtree(
              key: const Key('fixBuffer'),
              child: MoneyField(
                controller: _buffer,
                label: l10n.emergencyBuffer,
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
          key: const Key('saveFix'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
