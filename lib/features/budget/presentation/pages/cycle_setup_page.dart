import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../domain/budget_repository.dart';
import '../../domain/cycle_rollover.dart';
import '../../domain/recurring.dart';
import '../cubit/budget_cubit.dart';
import '../widgets/expense_actions.dart';
import 'cards_page.dart';
import 'recurring_page.dart';

/// First cycle setup, or the next cycle's setup once the salary date came.
class CycleSetupPage extends StatefulWidget {
  const CycleSetupPage({super.key});

  @override
  State<CycleSetupPage> createState() => _CycleSetupPageState();
}

class _CommitmentRow {
  _CommitmentRow({
    String title = '',
    String amount = '',
    this.carriedId,
    this.carriedCardId,
    this.due,
  }) : title = TextEditingController(text: title),
       amount = TextEditingController(text: amount);

  _CommitmentRow.due(DueCommitment due)
    : this(title: due.title, amount: Money.format(due.amount), due: due);

  final TextEditingController title;
  final TextEditingController amount;

  /// Id of the previous cycle's commitment this row carries over.
  final int? carriedId;

  /// The card of a carried card installment month.
  final int? carriedCardId;

  /// A card installment month: the bank charges it, so it can't be
  /// removed or re-priced.
  bool get onCard => carriedCardId != null || due?.cardId != null;

  /// Set when the row is a recurring template's due date. Replaced when the
  /// plan changes (its "3 of 12" may move).
  DueCommitment? due;

  void dispose() {
    title.dispose();
    amount.dispose();
  }
}

enum _Error {
  balance,
  salaryMissing,
  salaryNotAfter,
  buffer,
  bill,
  overlap,
  cardDebt,
}

class _CycleSetupPageState extends State<CycleSetupPage> {
  final _balance = TextEditingController();
  final _buffer = TextEditingController();
  final _commitments = <_CommitmentRow>[];
  final _removedCarried = <int>{};

  /// Card debt to start with, by card id (prefilled with carried dues).
  final _cardDebt = <int, TextEditingController>{};

  TextEditingController _debtFor(int cardId) =>
      _cardDebt.putIfAbsent(cardId, () {
        final carried = _rollover?.carriedCardDues[cardId];
        // A card in credit isn't typed: it carries over as it is.
        return TextEditingController(
          text: carried == null || carried < 0 ? '' : Money.format(carried),
        );
      });

  /// Template due dates the user removed from this cycle, by [_dueKey].
  final _skippedDue = <String, DueCommitment>{};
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
          carriedCardId: c.cardId,
        ),
      );
    }
    _refreshDue();
    _buffer.addListener(() {
      if (_buffer.text != Money.format(_currentSuggestion())) {
        _bufferIsSuggestion = false;
      }
    });
  }

  static String _dueKey(DueCommitment d) => '${d.templateId}@${d.dueDate}';

  /// Puts the templates' due dates for the chosen dates in the list,
  /// keeping amounts the user already changed.
  void _refreshDue() {
    final salary = _salaryDate;
    final due = salary == null || !salary.isAfter(_startDate)
        ? const <DueCommitment>[]
        : context.read<BudgetCubit>().dueForNewCycle(
            startDate: _startDate,
            salaryDate: salary,
            keptCarriedIds: {
              for (final r in _commitments)
                if (r.carriedId != null) r.carriedId!,
            },
            skipped: _skippedDue.values,
          );
    final byKey = {for (final d in due) _dueKey(d): d};
    for (final row in [..._commitments]) {
      if (row.due == null) continue;
      final next = byKey[_dueKey(row.due!)];
      if (next == null) {
        _commitments.remove(row);
        row.dispose();
      } else {
        row.due = next;
      }
    }
    // Skips outside the chosen dates no longer apply.
    _skippedDue.removeWhere(
      (_, d) =>
          salary == null ||
          !d.dueDate.isBefore(salary) ||
          (!_isNext && d.dueDate.isBefore(_startDate)),
    );
    final present = {
      for (final r in _commitments)
        if (r.due != null) _dueKey(r.due!),
    };
    for (final d in due) {
      final key = _dueKey(d);
      if (present.contains(key)) continue;
      _commitments.add(_CommitmentRow.due(d));
    }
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
    for (final c in _cardDebt.values) {
      c.dispose();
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
    if (picked != null) {
      setState(() {
        _startDate = dateOnly(picked);
        _refreshDue();
      });
    }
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
    if (picked != null) {
      setState(() {
        _salaryDate = dateOnly(picked);
        _refreshDue();
      });
    }
  }

  void _removeRow(_CommitmentRow row) {
    setState(() {
      _commitments.remove(row);
      final due = row.due;
      if (due != null) {
        _skippedDue[_dueKey(due)] = due;
        // The freed installment payment may fit a later month.
        _refreshDue();
      }
      if (row.carriedId != null) {
        _removedCarried.add(row.carriedId!);
        if (_bufferIsSuggestion) {
          _buffer.text = Money.format(_currentSuggestion());
          _bufferIsSuggestion = true;
        }
        // A dropped installment frees its place for another month.
        _refreshDue();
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
      } else if (row.due != null) {
        newCommitments.add(NewCommitment.due(row.due!, amount: amount));
      } else {
        newCommitments.add(
          NewCommitment(title: row.title.text, amount: amount),
        );
      }
    }
    final skipped = [for (final d in _skippedDue.values) NewCommitment.due(d)];
    final cardDues = <int, int>{};
    for (final card in context.read<BudgetCubit>().state.recurring.cards) {
      final text = _debtFor(card.id).text;
      final credit = _rollover?.carriedCardDues[card.id];
      if (text.trim().isEmpty) {
        if (credit != null && credit < 0) cardDues[card.id] = credit;
        continue;
      }
      final debt = Money.tryParse(text);
      if (debt == null) {
        errors.add(_Error.cardDebt);
      } else if (debt > 0) {
        cardDues[card.id] = debt;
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
            skipped: skipped,
            cardDues: cardDues,
          )
        : await cubit.createCycle(
            startDate: _startDate,
            salaryDate: salary!,
            openingBalance: balance!,
            emergencyBuffer: buffer!,
            commitments: newCommitments,
            skipped: skipped,
            cardDues: cardDues,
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
    final rollover = context.watch<BudgetCubit>().state.rollover;

    String? salaryError;
    if (_errors.contains(_Error.salaryMissing)) {
      salaryError = l10n.salaryDateMissing;
    } else if (_errors.contains(_Error.salaryNotAfter)) {
      salaryError = l10n.salaryDateNotInFuture;
    }

    return BlocListener<BudgetCubit, BudgetState>(
      listenWhen: (a, b) => a.recurring != b.recurring,
      listener: (_, _) => setState(_refreshDue),
      child: _scaffold(context, rollover, salaryError),
    );
  }

  Widget _scaffold(
    BuildContext context,
    CycleRollover? rollover,
    String? salaryError,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cards = context.watch<BudgetCubit>().state.recurring.cards;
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
                onRemove: row.onCard ? null : () => _removeRow(row),
              ),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  key: const Key('addCommitment'),
                  onPressed: () =>
                      setState(() => _commitments.add(_CommitmentRow())),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addBill),
                ),
                TextButton.icon(
                  key: const Key('setupCards'),
                  onPressed: () =>
                      Navigator.of(context)
                          .push(CardsPage.route(context.read<BudgetCubit>())),
                  icon: const Icon(Icons.credit_card),
                  label: Text(l10n.cards),
                ),
                TextButton.icon(
                  key: const Key('setupRecurring'),
                  onPressed: () => Navigator.of(context)
                      .push(RecurringPage.route(context.read<BudgetCubit>())),
                  icon: const Icon(Icons.autorenew),
                  label: Text(l10n.manageRecurring),
                ),
              ],
            ),
            if (cards.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(l10n.cardDebtTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(l10n.cardDebtHelp, style: theme.textTheme.bodySmall),
              if (_errors.contains(_Error.cardDebt))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.invalidAmount,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              const SizedBox(height: 8),
              for (final card in cards)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: KeyedSubtree(
                    key: Key('cardDebt-${card.id}'),
                    child: MoneyField(
                      controller: _debtFor(card.id),
                      label: card.name,
                      dense: true,
                    ),
                  ),
                ),
            ],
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

  /// Null for a card installment month, which can't be removed.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final carried = row.carriedId != null;
    final due = row.due;
    String? helper;
    if (carried) {
      helper = l10n.carriedOver;
    } else if (due != null) {
      helper = [
        l10n.dueOn(context.date(due.dueDate)),
        if (due.sequence != null && due.sequenceTotal != null)
          l10n.sequenceOf(
            context.number(due.sequence!),
            context.number(due.sequenceTotal!),
          ),
      ].join(' · ');
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              key: Key('commitmentTitle$index'),
              controller: row.title,
              readOnly: carried || due != null,
              decoration: InputDecoration(
                labelText: l10n.billLabel,
                helperText: helper,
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
              child: carried || row.onCard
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
          if (onRemove != null)
            IconButton(
              key: Key('removeCommitment$index'),
              tooltip: l10n.remove,
              onPressed: onRemove,
              icon: const Icon(Icons.close),
            )
          else
            // Keeps the rows lined up.
            const SizedBox(width: 48),
        ],
      ),
    );
  }
}
