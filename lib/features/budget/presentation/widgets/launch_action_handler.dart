import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/launch/launch_actions.dart';
import 'expense_actions.dart';

/// Opens quick add when the app is launched from its "Add expense"
/// shortcut. Wraps the home page, so it only acts while a cycle runs.
class LaunchActionHandler extends StatefulWidget {
  const LaunchActionHandler({super.key, required this.child});

  final Widget child;

  @override
  State<LaunchActionHandler> createState() => _LaunchActionHandlerState();
}

class _LaunchActionHandlerState extends State<LaunchActionHandler> {
  StreamSubscription<LaunchAction>? _subscription;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    final actions = context.read<LaunchActions?>();
    if (actions == null) return;
    _subscription = actions.actions.listen(_handle);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initial = await actions.takeInitial();
      if (initial != null) _handle(initial);
    });
  }

  Future<void> _handle(LaunchAction action) async {
    if (!mounted || _open) return;
    switch (action) {
      case LaunchAction.quickAdd:
        _open = true;
        // Close whatever sheet or page is on top of home first.
        Navigator.of(context).popUntil((route) => route.isFirst);
        await openQuickAdd(context);
        _open = false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
