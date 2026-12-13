import 'dart:async';

import 'package:flutter/services.dart';

/// What the app was opened for from outside: quick add, from the app icon
/// shortcut, the widget or a reminder. A category reminder picks its
/// [categoryId].
final class LaunchAction {
  const LaunchAction({this.categoryId});

  static const quickAdd = LaunchAction();

  final int? categoryId;

  /// `quickAdd`, or `quickAdd:<categoryId>`.
  static LaunchAction? parse(Object? name) {
    if (name is! String) return null;
    if (name == 'quickAdd') return quickAdd;
    const prefix = 'quickAdd:';
    if (!name.startsWith(prefix)) return null;
    final id = int.tryParse(name.substring(prefix.length));
    return id == null ? null : LaunchAction(categoryId: id);
  }

  @override
  bool operator ==(Object other) =>
      other is LaunchAction && other.categoryId == categoryId;

  @override
  int get hashCode => categoryId.hashCode;
}

abstract interface class LaunchActions {
  /// The action the app was started with, once; null after that or when it
  /// was started normally.
  Future<LaunchAction?> takeInitial();

  /// Actions that arrive while the app is running.
  Stream<LaunchAction> get actions;
}

/// [LaunchActions] from the Android shortcut handled in MainActivity.
class PlatformLaunchActions implements LaunchActions {
  PlatformLaunchActions() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'launchAction') {
        final action = LaunchAction.parse(call.arguments);
        if (action != null) _controller.add(action);
      }
    });
  }

  static const _channel = MethodChannel('hesba/launch');
  final _controller = StreamController<LaunchAction>.broadcast();

  @override
  Stream<LaunchAction> get actions => _controller.stream;

  @override
  Future<LaunchAction?> takeInitial() async {
    try {
      return LaunchAction.parse(
        await _channel.invokeMethod<String>('takeLaunchAction'),
      );
    } on MissingPluginException {
      return null; // Not Android.
    } on PlatformException {
      return null;
    }
  }
}
