import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/money/money.dart';
import '../../../../core/widgets/money_field.dart';
import '../cubit/budget_cubit.dart';
import '../widgets/spend_preview_panel.dart';

/// "What if I spend X?" today, without saving anything. "Log it" returns
/// the amount so the caller can open quick add with it.
class WhatIfPage extends StatefulWidget {
  const WhatIfPage({super.key});

  static Route<int> route(BudgetCubit cubit) => MaterialPageRoute(
    builder: (_) => BlocProvider.value(value: cubit, child: const WhatIfPage()),
  );

  @override
  State<WhatIfPage> createState() => _WhatIfPageState();
}

class _WhatIfPageState extends State<WhatIfPage> {
  late final _amount = TextEditingController()
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.watch<BudgetCubit>();
    final amount = Money.tryParse(_amount.text);
    final preview = amount == null || amount <= 0
        ? null
        : cubit.previewSpend(amount: amount, day: cubit.state.todayDate);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.whatIfTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            KeyedSubtree(
              key: const Key('whatIfAmount'),
              child: MoneyField(
                controller: _amount,
                label: l10n.amountLabel,
                helper: l10n.whatIfHint,
                autofocus: true,
              ),
            ),
            if (preview != null) ...[
              const SizedBox(height: 16),
              SpendPreviewPanel(preview),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('whatIfLogIt'),
                onPressed: () => Navigator.of(context).pop(amount),
                icon: const Icon(Icons.add),
                label: Text(l10n.whatIfLogIt),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
