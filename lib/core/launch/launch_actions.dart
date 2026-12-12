import 'dart:async';

import 'package:flutter/services.dart';

/// What the app was opened for from outside, e.g. an app icon shortcut.
enum LaunchAction { quickAdd }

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
        final action = _parse(call.arguments);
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
      return _parse(await _channel.invokeMethod<String>('takeLaunchAction'));
    } on MissingPluginException {
      return null; // Not Android.
    } on PlatformException {
      return null;
    }
  }

  static LaunchAction? _parse(Object? name) =>
      LaunchAction.values.where((a) => a.name == name).firstOrNull;
}
