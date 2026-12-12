import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/budget_repository.dart';
import '../../domain/json_import.dart';
import '../cubit/budget_cubit.dart';
import 'template_form_page.dart';

/// Paste a JSON file, check the items to import, confirm.
class ImportPage extends StatefulWidget {
  const ImportPage({super.key});

  static Route<void> route(BudgetCubit cubit) => MaterialPageRoute(
    builder: (_) => BlocProvider.value(value: cubit, child: const ImportPage()),
  );

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  final _text = TextEditingController();
  ImportFile? _file;
  final _unchecked = <String>{};
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// The owner's saved file, bundled with the app.
  static const builtInAsset = 'assets/data/hesba-import.json';

  Future<void> _loadBuiltIn() async {
    final text = await rootBundle.loadString(builtInAsset);
    if (!mounted) return;
    _text.text = text;
    _preview();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || !mounted) return;
    _text.text = text;
    _preview();
  }

  void _preview() {
    FocusScope.of(context).unfocus();
    setState(() {
      _file = context.read<BudgetCubit>().parseImport(_text.text);
      _unchecked.clear();
    });
  }

  bool _imports(ImportItem item, BudgetCubit cubit) =>
      item.isValid &&
      !cubit.alreadyImported(item) &&
      (!_unchecked.contains(importKey(item)) ||
          item.isOverdue(cubit.state.todayDate));

  Future<void> _confirm() async {
    final file = _file;
    if (file == null || _saving) return;
    setState(() => _saving = true);
    final cubit = context.read<BudgetCubit>();
    final result = await cubit.importFile(file, uncheckedIds: {..._unchecked});
    if (!mounted) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (result == null) {
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.importFailed)));
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.importDone(context.number(result.imported)))),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cubit = context.watch<BudgetCubit>();
    final file = _file;
    final count = file == null
        ? 0
        : file.items.where((i) => _imports(i, cubit)).length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.importJson)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              key: const Key('importText'),
              controller: _text,
              minLines: 3,
              maxLines: 6,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
              ),
              decoration: InputDecoration(
                hintText: l10n.importPasteHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const Key('importPaste'),
                  onPressed: _paste,
                  icon: const Icon(Icons.content_paste),
                  label: Text(l10n.paste),
                ),
                OutlinedButton.icon(
                  key: const Key('importBuiltIn'),
                  onPressed: _loadBuiltIn,
                  icon: const Icon(Icons.folder_special_outlined),
                  label: Text(l10n.loadBuiltIn),
                ),
                OutlinedButton.icon(
                  key: const Key('importPreview'),
                  onPressed: _preview,
                  icon: const Icon(Icons.visibility_outlined),
                  label: Text(l10n.preview),
                ),
              ],
            ),
            if (file != null) ...[
              const SizedBox(height: 16),
              if (file.problem != null)
                Text(
                  l10n.importBadFile,
                  key: const Key('importBadFile'),
                  style: TextStyle(color: theme.colorScheme.error),
                )
              else ...[
                if (file.salaryDay != null && file.expectedSalary != null)
                  Text(
                    l10n.importSalary(
                      context.number(file.salaryDay!),
                      context.money(file.expectedSalary!),
                    ),
                  ),
                if (file.items.isEmpty) Text(l10n.importNothing),
                for (final item in file.items) _itemTile(context, item, cubit),
              ],
            ],
          ],
        ),
      ),
      bottomNavigationBar: file == null || file.problem != null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  key: const Key('confirmImport'),
                  onPressed: _saving || count == 0 ? null : _confirm,
                  child: Text(
                    '${l10n.importConfirm} (${context.number(count)})',
                  ),
                ),
              ),
            ),
    );
  }

  Widget _itemTile(BuildContext context, ImportItem item, BudgetCubit cubit) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final key = importKey(item);
    final checked = !_unchecked.contains(key);
    final already = item.isValid && cubit.alreadyImported(item);
    final overdue = item.isValid && item.isOverdue(cubit.state.todayDate);

    final details = switch (item) {
      ImportTemplateItem(:final type, :final months) => [
        recurringTypeLabel(l10n, type),
        context.money(item.amount),
        l10n.dueOn(context.date(item.date)),
        months == null
            ? l10n.openEnded
            : l10n.paymentsCount(context.number(months)),
      ],
      ImportPayoutItem() => [
        l10n.payoutName(item.name),
        context.money(item.amount),
        context.date(item.date),
      ],
    }.join(' · ');

    final String? status;
    Color? statusColor;
    if (!item.isValid) {
      status = l10n.importInvalid;
      statusColor = theme.colorScheme.error;
    } else if (already) {
      status = l10n.importAlready;
    } else if (overdue) {
      status = checked
          ? l10n.importOverdueChecked
          : l10n.importOverdueUnchecked;
      statusColor = StatusColors.of(context).warning;
    } else {
      status = null;
    }

    return CheckboxListTile(
      key: Key('importItem-$key'),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: item.isValid && !already && checked,
      onChanged: !item.isValid || already
          ? null
          : (v) => setState(() {
              if (v ?? false) {
                _unchecked.remove(key);
              } else {
                _unchecked.add(key);
              }
            }),
      title: Text(item.name.isEmpty ? item.externalId : item.name),
      subtitle: Text.rich(
        TextSpan(
          children: [
            if (item.isValid) TextSpan(text: details),
            if (status != null)
              TextSpan(
                text: '${item.isValid ? '\n' : ''}$status',
                style: TextStyle(color: statusColor),
              ),
          ],
        ),
      ),
    );
  }
}
