import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../domain/budget_repository.dart';
import '../../domain/cycle_rollover.dart';
import '../cubit/budget_cubit.dart';
import '../widgets/expense_actions.dart';

/// First cycle setup, or the next cycle's setup once the salary date came.
class CycleSetupPage extends StatefulWidget {
  const CycleSetupPage({super.key});

  @override
  State<CycleSetupPage> createState() => _CycleSetupPageState();
}

class _CommitmentRow {
  _CommitmentRow({String title = '', String amount = '', this.carriedId})
    : title = TextEditingController(text: title),
      amount = TextEditingController(text: amount);

  final TextEditingController title;
  final TextEditingController amount;

  /// Id of the previous cycle's commitment this row carries over.
  final int? carriedId;

  void dispose() {
    title.dispose();
    amount.dispose();
  }
}

enum _Error { balance, salaryMissing, salaryNotAfter, buffer, bill, overlap }

class _CycleSetupPageState extends State<CycleSetupPage> {
  final _balance = TextEditingController();
  final _buffer = TextEditingController();
  final _commitments = <_CommitmentRow>[];
  final _removedCarried = <int>{};
  late DateTime _startDate;
  DateTime? _salaryDate;
  Set<_Error> _errors = {};
  bool _saving = false;

  /// The buffer field still shows the suggestion (not edited by hand).
  bool _bufferIsSuggestion = true;

  bool get _isNext => _rollover != null;
  CycleRollover? get _rollover => context.read<BudgetCubit>().state.rollover;
  DateTime get _today => context.read<BudgetCubit>().state.todayDate;

  @override
  void initState() {
    super.initState();
    final state = context.read<BudgetCubit>().state;
    final rollover = state.rollover;
    if (rollover == null) {
      _startDate = state.todayDate;
      return;
    }
    _startDate = rollover.startDate;
    _buffer.text = Money.format(rollover.suggestedBuffer);
    final titles = {for (final c in state.record!.commitments) c.id: c.title};
    for (final c in rollover.carriedCommitments) {
      _commitments.add(
        _CommitmentRow(
          title: titles[c.id] ?? '',
          amount: Money.format(c.amount),
          carriedId: c.id,
        ),
      );
    }
    _buffer.addListener(() {
      if (_buffer.text != Money.format(_currentSuggestion())) {
        _bufferIsSuggestion = false;
      }
    });
  }

  int _currentSuggestion() {
    final replay = context.read<BudgetCubit>().state.replay!;
    return CycleRolloverPlanner.plan(
      replay,
      deletedCommitmentIds: _removedCarried,
    ).suggestedBuffer;
  }

  @override
  void dispose() {
    _balance.dispose();
    _buffer.dispose();
    for (final r in _commitments) {
      r.dispose();
    }
    super.dispose();
  }

  /// Local-midnight copy for the date picker.
  static DateTime _local(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _pickStartDate() async {
    final today = _today;
    final first =
        _rollover?.startDate ?? today.subtract(const Duration(days: 31));
    final picked = await showDatePicker(
      context: context,
      initialDate: _local(_startDate),
      firstDate: _local(first.isAfter(today) ? today : first),
      lastDate: _local(today),
      helpText: context.l10n.startDate,
    );
    if (picked != null) setState(() => _startDate = dateOnly(picked));
  }

  Future<void> _pickSalaryDate() async {
    final today = _today;
    final first = today.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _local(
        _salaryDate != null && _salaryDate!.isAfter(today)
            ? _salaryDate!
            : first,
      ),
      firstDate: _local(first),
      lastDate: _local(today.add(const Duration(days: 92))),
      helpText: context.l10n.nextSalaryDate,
    );
    if (picked != null) setState(() => _salaryDate = dateOnly(picked));
  }

  void _removeRow(_CommitmentRow row) {
    setState(() {
      _commitments.remove(row);
      if (row.carriedId != null) {
        _removedCarried.add(row.carriedId!);
        if (_bufferIsSuggestion) {
          _buffer.text = Money.format(_currentSuggestion());
          _bufferIsSuggestion = true;
        }
      }
      row.dispose();
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final errors = <_Error>{};
    final balance = Money.tryParse(_balance.text);
    if (balance == null) errors.add(_Error.balance);
    final buffer = _buffer.text.trim().isEmpty
        ? 0
        : Money.tryParse(_buffer.text);
    if (buffer == null) errors.add(_Error.buffer);
    final salary = _salaryDate;
    if (salary == null) {
      errors.add(_Error.salaryMissing);
    } else if (!salary.isAfter(_today) || !salary.isAfter(_startDate)) {
      errors.add(_Error.salaryNotAfter);
    }
    final newCommitments = <NewCommitment>[];
    for (final row in _commitments.where((r) => r.carriedId == null)) {
      final amount = Money.tryParse(row.amount.text);
      if (row.title.text.trim().isEmpty || amount == null || amount == 0) {
        errors.add(_Error.bill);
      } else {
        newCommitments.add(
          NewCommitment(title: row.title.text, amount: amount),
        );
      }
    }
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    setState(() => _saving = true);
    final cubit = context.read<BudgetCubit>();
    final error = _isNext
        ? await cubit.startNextCycle(
            removedCommitmentIds: _removedCarried,
            startDate: _startDate,
            salaryDate: salary!,
            openingBalance: balance!,
            emergencyBuffer: buffer!,
            newCommitments: newCommitments,
          )
        : await cubit.createCycle(
            startDate: _startDate,
            salaryDate: salary!,
            openingBalance: balance!,
            emergencyBuffer: buffer!,
            commitments: newCommitments,
          );
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (error == BudgetStorageError.overlapsPreviousCycle) {
        _errors = {_Error.overlap};
      }
    });
    if (error != null && error != BudgetStorageError.overlapsPreviousCycle) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saveError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final rollover = context.watch<BudgetCubit>().state.rollover;

    String? salaryError;
    if (_errors.contains(_Error.salaryMissing)) {
      salaryError = l10n.salaryDateMissing;
    } else if (_errors.contains(_Error.salaryNotAfter)) {
      salaryError = l10n.salaryDateNotInFuture;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNext ? l10n.newCycleTitle : l10n.setupTitle),
        actions: const [SettingsButton()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (rollover != null) ...[
              _EndedCard(rollover: rollover),
              const SizedBox(height: 24),
            ],
            InkWell(
              key: const Key('startDateField'),
              onTap: _pickStartDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.startDate,
                  border: const OutlineInputBorder(),
                  errorText: _errors.contains(_Error.overlap)
                      ? l10n.startDateOverlap(
                          context.date(rollover?.startDate ?? _startDate),
                        )
                      : null,
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(context.date(_startDate)),
              ),
            ),
            const SizedBox(height: 16),
            KeyedSubtree(
              key: const Key('balanceField'),
              child: MoneyField(
                controller: _balance,
                label: l10n.balanceOn(context.date(_startDate)),
                helper: rollover == null
                    ? l10n.balanceHelper
                    : l10n.balanceHintRollover(
                        context.money(rollover.moneyHeld),
                      ),
                error: _errors.contains(_Error.balance)
                    ? l10n.invalidAmount
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              key: const Key('salaryDateField'),
              onTap: _pickSalaryDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.nextSalaryDate,
                  border: const OutlineInputBorder(),
                  errorText: salaryError,
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(
                  _salaryDate == null
                      ? l10n.notSet
                      : context.date(_salaryDate!),
                ),
              ),
            ),
            const SizedBox(height: 16),
            KeyedSubtree(
              key: const Key('bufferField'),
              child: MoneyField(
                controller: _buffer,
                label: l10n.emergencyBuffer,
                helper: rollover == null
                    ? l10n.emergencyBufferHelper
                    : l10n.bufferSuggestedHelper,
                error: _errors.contains(_Error.buffer)
                    ? l10n.invalidAmount
                    : null,
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.billsTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.billsHelper, style: theme.textTheme.bodySmall),
            if (_errors.contains(_Error.bill))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.billInvalid,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 8),
            for (final (i, row) in _commitments.indexed)
              _CommitmentTile(
                key: ObjectKey(row),
                row: row,
                index: i,
                onRemove: () => _removeRow(row),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('addCommitment'),
                onPressed: () =>
                    setState(() => _commitments.add(_CommitmentRow())),
                icon: const Icon(Icons.add),
                label: Text(l10n.addBill),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('saveCycle'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.startCycle),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when the salary date came: what was left, and the two ways to keep
/// the old cycle going a little longer.
class _EndedCard extends StatelessWidget {
  const _EndedCard({required this.rollover});

  final CycleRollover rollover;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final leftover = rollover.leftover;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.cycleEndedTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              leftover >= 0
                  ? l10n.leftFromLastCycle(context.money(leftover))
                  : l10n.usedBufferLastCycle(context.money(-leftover)),
              key: const Key('leftover'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('salaryNotReceived'),
              onPressed: () =>
                  pickSalaryDate(context, helpText: l10n.salaryNotReceivedHelp),
              icon: const Icon(Icons.schedule),
              label: Text(l10n.salaryNotReceived),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('addMissedExpense'),
              onPressed: () => openExpenseSheet(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.addMissedExpense),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommitmentTile extends StatelessWidget {
  const _CommitmentTile({
    super.key,
    required this.row,
    required this.index,
    required this.onRemove,
  });

  final _CommitmentRow row;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final carried = row.carriedId != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              key: Key('commitmentTitle$index'),
              controller: row.title,
              readOnly: carried,
              decoration: InputDecoration(
                labelText: l10n.billLabel,
                helperText: carried ? l10n.carriedOver : null,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: KeyedSubtree(
              key: Key('commitmentAmount$index'),
              child: carried
                  ? InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.amountLabel,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      child: Text(row.amount.text),
                    )
                  : MoneyField(
                      controller: row.amount,
                      label: l10n.amountLabel,
                      dense: true,
                    ),
            ),
          ),
          IconButton(
            key: Key('removeCommitment$index'),
            tooltip: l10n.remove,
            onPressed: onRemove,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}
