import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../cycle/presentation/widgets/money_field.dart';

/// Bottom sheet with one amount field and an optional note. Enter saves.
Future<void> showAddExpenseSheet(
  BuildContext context, {
  required Future<void> Function(int amount, String? note) onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: _AddExpenseForm(
        onSave: (amount, note) async {
          await onSave(amount, note);
          if (sheetContext.mounted) Navigator.of(sheetContext).pop();
        },
      ),
    ),
  );
}

class _AddExpenseForm extends StatefulWidget {
  const _AddExpenseForm({required this.onSave});

  final Future<void> Function(int amount, String? note) onSave;

  @override
  State<_AddExpenseForm> createState() => _AddExpenseFormState();
}

class _AddExpenseFormState extends State<_AddExpenseForm> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final value = Money.tryParse(_amount.text);
    if (value == null || value == 0) {
      setState(() => _error = context.l10n.expenseAmountError);
      return;
    }
    setState(() => _saving = true);
    await widget.onSave(value, _note.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.logExpenseTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          KeyedSubtree(
            key: const Key('expenseAmount'),
            child: MoneyField(
              controller: _amount,
              label: l10n.amountLabel,
              error: _error,
              autofocus: true,
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('expenseNote'),
            controller: _note,
            decoration: InputDecoration(
              labelText: l10n.noteOptional,
              border: OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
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
