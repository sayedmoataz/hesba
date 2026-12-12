/// Full copy of everything the app stores, as text the user can keep
/// somewhere safe and paste back later.
abstract interface class BackupService {
  /// Every table as JSON text.
  Future<String> export();

  /// Replaces all data with [text], made by [export]. Nothing changes when
  /// it throws.
  ///
  /// Throws [BackupFormatException] when [text] isn't a Hesba backup or
  /// comes from a newer app version.
  Future<void> restore(String text);
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.reason);

  final BackupProblem reason;

  @override
  String toString() => 'BackupFormatException($reason)';
}

enum BackupProblem { notBackup, newerVersion, invalidData }
