import 'dart:convert';

import 'package:drift/drift.dart';

import '../backup/backup_service.dart';
import 'app_database.dart';

/// [BackupService] that copies the raw rows of every table, so a backup
/// restores exactly what was stored.
class DriftBackupService implements BackupService {
  DriftBackupService(this._db);

  final AppDatabase _db;

  static const format = 'hesba-backup';

  @override
  Future<String> export() async {
    final tables = <String, Object?>{};
    await _db.transaction(() async {
      for (final table in _db.allTables) {
        final rows = await _db
            .customSelect('SELECT * FROM "${table.actualTableName}"')
            .get();
        tables[table.actualTableName] = [for (final r in rows) r.data];
      }
    });
    return const JsonEncoder.withIndent(' ').convert({
      'format': format,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': tables,
    });
  }

  @override
  Future<void> restore(String text) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(text.trim());
    } on FormatException {
      throw const BackupFormatException(BackupProblem.notBackup);
    }
    if (decoded is! Map<String, Object?> ||
        decoded['format'] != format ||
        decoded['tables'] is! Map<String, Object?>) {
      throw const BackupFormatException(BackupProblem.notBackup);
    }
    final version = decoded['schemaVersion'];
    if (version is! int) {
      throw const BackupFormatException(BackupProblem.notBackup);
    }
    if (version != _db.schemaVersion) {
      // Older backups would need the migrations replayed on their rows;
      // there is only one released schema with real data so far.
      throw BackupFormatException(
        version > _db.schemaVersion
            ? BackupProblem.newerVersion
            : BackupProblem.invalidData,
      );
    }
    final tables = decoded['tables']! as Map<String, Object?>;
    final known = {for (final t in _db.allTables) t.actualTableName: t};
    // Every table must be there: a missing one would wipe its data.
    if (tables.length != known.length ||
        tables.keys.any((k) => !known.containsKey(k))) {
      throw const BackupFormatException(BackupProblem.invalidData);
    }

    try {
      await _db.transaction(() async {
        await _db.customStatement('PRAGMA defer_foreign_keys = ON');
        // Children first so foreign keys never point at a missing row.
        for (final table in _db.allTables.toList().reversed) {
          await _db.customStatement('DELETE FROM "${table.actualTableName}"');
        }
        for (final table in _db.allTables) {
          final rows = tables[table.actualTableName];
          if (rows is! List) {
            throw const BackupFormatException(BackupProblem.invalidData);
          }
          final columns = {for (final c in table.$columns) c.name};
          for (final row in rows) {
            if (row is! Map<String, Object?> ||
                row.keys.any((k) => !columns.contains(k)) ||
                row.values.any(
                  (v) => v is! int? && v is! String && v is! double,
                )) {
              throw const BackupFormatException(BackupProblem.invalidData);
            }
            final names = row.keys.map((k) => '"$k"').join(', ');
            final marks = List.filled(row.length, '?').join(', ');
            await _db.customStatement(
              'INSERT INTO "${table.actualTableName}" ($names) VALUES ($marks)',
              row.values.toList(),
            );
          }
        }
      });
    } on BackupFormatException {
      rethrow;
    } on Exception {
      // A constraint or type problem: the transaction rolled back.
      throw const BackupFormatException(BackupProblem.invalidData);
    }
    // Wake up every watcher, since raw statements don't tell drift which
    // tables changed.
    _db.notifyUpdates({for (final t in _db.allTables) TableUpdate.onTable(t)});
  }
}
