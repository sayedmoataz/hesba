import 'package:flutter/services.dart';

/// Sends the home screen widget what to show. [snapshot] is JSON with
/// already formatted, localized text, so the device never formats money.
abstract interface class HomeWidgetBridge {
  Future<void> update(String snapshot);
}

/// [HomeWidgetBridge] for the Android widget in HesbaWidget.kt.
class PlatformHomeWidgetBridge implements HomeWidgetBridge {
  static const _channel = MethodChannel('hesba/widget');

  @override
  Future<void> update(String snapshot) async {
    try {
      await _channel.invokeMethod<void>('update', {'snapshot': snapshot});
    } on MissingPluginException {
      // Not Android.
    } on PlatformException {
      // The widget keeps what it had.
    }
  }
}
