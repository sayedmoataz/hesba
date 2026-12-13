import 'package:flutter/services.dart';

/// Saving a backup to a file the user picks, and opening one.
abstract interface class BackupFiles {
  /// Asks where to save [text], suggesting [fileName]. False when cancelled.
  Future<bool> save(String fileName, String text);

  /// Asks for a file and returns its text; null when cancelled.
  Future<String?> open();
}

/// [BackupFiles] through the Android file picker in MainActivity.
class PlatformBackupFiles implements BackupFiles {
  static const _channel = MethodChannel('hesba/files');

  @override
  Future<bool> save(String fileName, String text) async =>
      await _channel.invokeMethod<bool>('save', {
        'name': fileName,
        'text': text,
      }) ??
      false;

  @override
  Future<String?> open() => _channel.invokeMethod<String>('open');
}
