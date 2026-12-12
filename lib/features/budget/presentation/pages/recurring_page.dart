import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/recurring.dart';
import '../cubit/budget_cubit.dart';
import 'template_form_page.dart';
import 'afford_page.dart';

/// Installments, bills, subscriptions and gam3eyas. Every new cycle gets
/// their due dates.
class RecurringPage extends StatelessWidget {
  const RecurringPage({super.key});

  static Route<void> route(BudgetCubit cubit) => MaterialPageRoute(
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const RecurringPage()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.watch<BudgetCubit>();
    final snapshot = cubit.state.recurring;
    final templates = [...snapshot.templates]
      ..sort((a, b) {
        // Active first, then by name.
        final aDone = a.ended || snapshot.isFinished(a);
        final bDone = b.ended || snapshot.isFinished(b);
        if (aDone != bDone) return aDone ? 1 : -1;
        return a.name.compareTo(b.name);
      });
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.manageRecurring),
        actions: [
          IconButton(
            key: const Key('openAfford'),
            tooltip: l10n.affordTitle,
            icon: const Icon(Icons.calculate_outlined),
            onPressed: () =>
                Navigator.of(context)
                    .push(AffordPage.route(context.read<BudgetCubit>())),
          ),
        ],
      ),
      body: templates.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.recurringEmpty, textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final t in templates)
                  _TemplateTile(template: t, snapshot: snapshot),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addTemplate'),
        onPressed: () =>
            Navigator.of(context)
                .push(TemplateFormPage.route(context.read<BudgetCubit>())),
        icon: const Icon(Icons.add),
        label: Text(l10n.addRecurring),
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({required this.template, required this.snapshot});

  final RecurringTemplate template;
  final RecurringSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = template;
    final lines = <String>[
      '${recurringTypeLabel(l10n, t.type)} · ${context.money(t.amount)} · '
          '${l10n.dueOnDay(context.number(t.dueDay))}',
      if (t.ended)
        l10n.recurringEnded
      else if (snapshot.isFinished(t))
        l10n.recurringDone
      else if (t.isCounted)
        l10n.paidOfTotal(
          context.number(snapshot.paidCount(t)),
          context.number(t.months!),
        ),
      if (t.payoutDate != null)
        snapshot.payoutReceived(t)
            ? l10n.payoutDone
            : '${l10n.payoutOn(context.date(t.payoutDate!))} · '
                  '${context.money(t.payoutAmount ?? 0)}',
    ];
    return ListTile(
      key: Key('template-${t.id}'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(switch (t.type) {
        RecurringType.installment => Icons.credit_score_outlined,
        RecurringType.bill => Icons.receipt_outlined,
        RecurringType.subscription => Icons.autorenew,
        RecurringType.gam3eya => Icons.groups_outlined,
      }),
      title: Text(t.name),
      subtitle: Text(lines.join('\n')),
      isThreeLine: lines.length > 1,
      onTap: () => Navigator.of(
        context,
      ).push(TemplateFormPage.route(context.read<BudgetCubit>(), existing: t)),
    );
  }
}
