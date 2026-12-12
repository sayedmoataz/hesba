import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../cubit/budget_cubit.dart';
import '../widgets/launch_action_handler.dart';
import 'cycle_setup_page.dart';
import 'home_page.dart';

/// Setup on first launch, home while a cycle runs, next cycle setup once
/// the salary date came. Refreshes when the app comes back to the front.
class BudgetFlowPage extends StatefulWidget {
  const BudgetFlowPage({super.key});

  @override
  State<BudgetFlowPage> createState() => _BudgetFlowPageState();
}

class _BudgetFlowPageState extends State<BudgetFlowPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<BudgetCubit>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BudgetCubit, BudgetState>(
      buildWhen: (a, b) => a.status != b.status || a.record?.id != b.record?.id,
      builder: (context, state) => switch (state.status) {
        BudgetStatus.loading => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        BudgetStatus.failure => Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.loadError),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: context.read<BudgetCubit>().start,
                  child: Text(context.l10n.tryAgain),
                ),
              ],
            ),
          ),
        ),
        BudgetStatus.noCycle => const CycleSetupPage(key: Key('firstSetup')),
        BudgetStatus.ended => CycleSetupPage(
          key: ValueKey('nextSetup-${state.record!.id}'),
        ),
        BudgetStatus.active => const LaunchActionHandler(child: HomePage()),
      },
    );
  }
}
