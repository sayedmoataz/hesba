import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date_only.dart';
import '../../../../core/money/money.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../domain/cycle.dart';
import '../../domain/cycle_validation.dart';
import '../cubit/cycle_setup_cubit.dart';
import '../widgets/money_field.dart';

class CycleSetupPage extends StatefulWidget {
  const CycleSetupPage({super.key, this.initial});

  /// Existing cycle to edit; null on first launch.
  final Cycle? initial;

  @override
  State<CycleSetupPage> createState() => _CycleSetupPageState();
}

class _CommitmentRow {
  _CommitmentRow({String title = '', String amount = '', this.isPaid = false})
    : title = TextEditingController(text: title),
      amount = TextEditingController(text: amount);

  final TextEditingController title;
  final TextEditingController amount;
  bool isPaid;

  void dispose() {
    title.dispose();
    amount.dispose();
  }
}

class _CycleSetupPageState extends State<CycleSetupPage> {
  late final TextEditingController _balance;
  late final TextEditingController _buffer;
  late final List<_CommitmentRow> _commitments;
  DateTime? _salaryDate;

  @override
  void initState() {
    super.initState();
    final c = widget.initial;
    _balance = TextEditingController(
      text: c == null ? '' : Money.format(c.startingBalancePiasters),
    );
    _buffer = TextEditingController(
      text: c == null || c.emergencyBufferPiasters == 0
          ? ''
          : Money.format(c.emergencyBufferPiasters),
    );
    _salaryDate = c?.nextSalaryDate;
    _commitments = [
      for (final x in c?.commitments ?? const [])
        _CommitmentRow(
          title: x.title,
          amount: Money.format(x.amountPiasters),
          isPaid: x.isPaid,
        ),
    ];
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

  Future<void> _pickDate() async {
    final today = context.read<CycleSetupCubit>().today;
    final tomorrow = today.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _salaryDate != null && _salaryDate!.isAfter(today)
          ? _salaryDate!
          : tomorrow,
      firstDate: tomorrow,
      lastDate: today.add(const Duration(days: 92)),
      helpText: 'Next salary date',
    );
    if (picked != null) setState(() => _salaryDate = dateOnly(picked));
  }

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<CycleSetupCubit>().save(
      balance: _balance.text,
      nextSalaryDate: _salaryDate,
      emergencyBuffer: _buffer.text,
      commitments: [
        for (final r in _commitments)
          (title: r.title.text, amount: r.amount.text, isPaid: r.isPaid),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CycleSetupCubit>().state;
    final errors = state.errors;
    final saving = state.status == CycleSetupStatus.saving;
    final theme = Theme.of(context);

    String? salaryError;
    if (errors.contains(CycleError.salaryDateMissing)) {
      salaryError = 'Pick the day your next salary arrives';
    } else if (errors.contains(CycleError.salaryDateNotInFuture)) {
      salaryError = 'The salary date must be after today';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? 'Set up your cycle' : 'Edit cycle',
        ),
        actions: const [SettingsButton()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            MoneyField(
              key: const Key('balanceField'),
              controller: _balance,
              label: 'Current balance',
              helper: 'All the money you have right now',
              error: errors.contains(CycleError.balanceMissing)
                  ? 'Enter a valid amount'
                  : null,
            ),
            const SizedBox(height: 16),
            InkWell(
              key: const Key('salaryDateField'),
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Next salary date',
                  border: const OutlineInputBorder(),
                  errorText: salaryError,
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(
                  _salaryDate == null ? 'Not set' : _formatDate(_salaryDate!),
                ),
              ),
            ),
            const SizedBox(height: 16),
            MoneyField(
              key: const Key('bufferField'),
              controller: _buffer,
              label: 'Emergency buffer (optional)',
              helper: 'Money you never want to touch',
              error: errors.contains(CycleError.bufferInvalid)
                  ? 'Enter a valid amount'
                  : null,
            ),
            const SizedBox(height: 24),
            Text(
              'Bills to pay before salary',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Rent, installments, subscriptions... Paid ones are not deducted.',
              style: theme.textTheme.bodySmall,
            ),
            if (errors.contains(CycleError.commitmentInvalid))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Every bill needs a name and an amount above zero',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 8),
            for (final (i, row) in _commitments.indexed)
              _CommitmentTile(
                key: ObjectKey(row),
                row: row,
                index: i,
                onPaidChanged: (v) => setState(() => row.isPaid = v),
                onRemove: () => setState(() {
                  _commitments.remove(row);
                  row.dispose();
                }),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('addCommitment'),
                onPressed: () =>
                    setState(() => _commitments.add(_CommitmentRow())),
                icon: const Icon(Icons.add),
                label: const Text('Add a bill'),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('saveCycle'),
              onPressed: saving ? null : _save,
              child: saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save cycle'),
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
    required this.onPaidChanged,
    required this.onRemove,
  });

  final _CommitmentRow row;
  final int index;
  final ValueChanged<bool> onPaidChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              key: Key('commitmentTitle$index'),
              controller: row.title,
              decoration: const InputDecoration(
                labelText: 'Bill',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: MoneyField(
              key: Key('commitmentAmount$index'),
              controller: row.amount,
              label: 'Amount',
              dense: true,
            ),
          ),
          Tooltip(
            message: 'Already paid',
            child: Checkbox(
              value: row.isPaid,
              onChanged: (v) => onPaidChanged(v ?? false),
            ),
          ),
          IconButton(
            tooltip: 'Remove',
            onPressed: onRemove,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
