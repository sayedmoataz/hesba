import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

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
                    const Text('Something went wrong reading your data.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.read<CycleSetupCubit>().load(),
                      child: const Text('Try again'),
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
