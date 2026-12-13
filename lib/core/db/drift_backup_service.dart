import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../backup/backup_service.dart';
import 'app_database.dart';
import 'backup_schemas.dart';

/// [BackupService] that copies the raw rows of every table, so a backup
/// restores exactly what was stored.
class DriftBackupService implements BackupService {
  DriftBackupService(this._db);

  final AppDatabase _db;

  static const format = 'hesba-backup';

  /// The CREATE statements of every schema a backup may come from, so
  /// older backups can be rebuilt and migrated. A schema change must add
  /// its version here (a test checks it).
  static const schemas = backupSchemas;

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

  /// The backup's top level, after the checks every restore makes.
  ({Map<String, Object?> json, int version}) _read(String text) {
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
    if (version > _db.schemaVersion) {
      throw const BackupFormatException(BackupProblem.newerVersion);
    }
    return (json: decoded, version: version);
  }

  @override
  BackupInfo inspect(String text) {
    final (:json, version: _) = _read(text);
    final at = json['exportedAt'];
    return BackupInfo(
      exportedAt: at is String ? DateTime.tryParse(at)?.toUtc() : null,
    );
  }

  @override
  Future<void> restore(String text) async {
    final (json: decoded, :version) = _read(text);
    final tables = decoded['tables']! as Map<String, Object?>;
    if (version < _db.schemaVersion) {
      // Rebuilt on its own schema, then moved forward by the app's real
      // migrations, then restored like a current backup.
      return restore(await _upgrade(version, tables));
    }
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

  /// Rebuilds an older backup in a temporary database at [version],
  /// migrates it to the current schema and exports it again.
  Future<String> _upgrade(int version, Map<String, Object?> tables) async {
    final statements = schemas[version];
    if (statements == null) {
      throw const BackupFormatException(BackupProblem.invalidData);
    }
    final names = {
      for (final sql in statements)
        if (_tableName.firstMatch(sql) case final m?) m.group(1)!,
    };
    if (tables.length != names.length ||
        tables.keys.any((k) => !names.contains(k))) {
      throw const BackupFormatException(BackupProblem.invalidData);
    }
    final inserts = <(String, List<Object?>)>[];
    for (final MapEntry(key: table, value: rows) in tables.entries) {
      if (rows is! List) {
        throw const BackupFormatException(BackupProblem.invalidData);
      }
      for (final row in rows) {
        if (row is! Map<String, Object?> ||
            row.keys.any((k) => !_identifier.hasMatch(k)) ||
            row.values.any((v) => v is! int? && v is! String && v is! double)) {
          throw const BackupFormatException(BackupProblem.invalidData);
        }
        final columns = row.keys.map((k) => '"$k"').join(', ');
        final marks = List.filled(row.length, '?').join(', ');
        inserts.add((
          'INSERT INTO "$table" ($columns) VALUES ($marks)',
          row.values.toList(),
        ));
      }
    }
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final sql in statements) {
            raw.execute(sql);
          }
          for (final (sql, values) in inserts) {
            raw.execute(sql, values);
          }
          raw.execute('PRAGMA user_version = $version');
        },
      ),
    );
    try {
      return await DriftBackupService(old).export();
    } on Exception {
      // A row that doesn't fit its schema, or a migration that failed.
      throw const BackupFormatException(BackupProblem.invalidData);
    } finally {
      await old.close();
    }
  }

  static final _tableName = RegExp(r'^CREATE TABLE "([a-z_]+)"');
  static final _identifier = RegExp(r'^[a-z_]+$');
}
