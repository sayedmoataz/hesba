import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../allowance/presentation/pages/today_page.dart';
import '../cubit/cycle_setup_cubit.dart';
import 'cycle_setup_page.dart';

/// Shows setup on first launch and today's allowance once a cycle is saved.
class CycleFlowPage extends StatelessWidget {
  const CycleFlowPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CycleSetupCubit, CycleSetupState>(
      buildWhen: (a, b) => a.status != b.status || a.cycle != b.cycle,
      builder: (context, state) {
        switch (state.status) {
          case CycleSetupStatus.loading:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case CycleSetupStatus.failure:
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(context.l10n.loadError),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.read<CycleSetupCubit>().load(),
                      child: Text(context.l10n.tryAgain),
                    ),
                  ],
                ),
              ),
            );
          case CycleSetupStatus.saved:
            return TodayPage(cycle: state.cycle!);
          case CycleSetupStatus.editing:
          case CycleSetupStatus.saving:
            return CycleSetupPage(initial: state.cycle);
        }
      },
    );
  }
}
