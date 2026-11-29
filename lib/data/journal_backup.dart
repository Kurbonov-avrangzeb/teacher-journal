import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'backup_format.dart';
import 'database.dart';

export 'backup_format.dart'
    show
        BackupPasswordRequired,
        BackupWrongPassword,
        BackupTooLarge,
        backupSizeLimit;

class BackupContents {
  BackupContents._(this.createdAt, this._rows);
  final DateTime createdAt;
  final Map<String, List<Map<String, Object?>>> _rows;

  int get groups => _rows['groups']!.length;
  int get students => _rows['students']!.length;
  int get lessons => _rows['lessons']!.length;
  int get grades => _rows['grades']!.length;
}

class JournalBackup {
  JournalBackup(this._database, {File? recoveryFile})
    : _recoveryFile =
          recoveryFile ??
          File(
            path.join(
              path.dirname(_database.path),
              'before-restore.teacherjournal',
            ),
          );

  final Database _database;
  final File _recoveryFile;

  // Parent tables precede children. This includes application settings and
  // sequence counters, which prevent reusing previously allocated record IDs.
  static const _tables = [
    'groups',
    'students',
    'memberships',
    'subjects',
    'group_subjects',
    'settings',
    'academic_years',
    'academic_periods',
    'calendar_exceptions',
    'lesson_bells',
    'schedule_rules',
    'schedule_groups',
    'lessons',
    'lesson_groups',
    'journal_entries',
    'work_types',
    'grades',
    'journal_preferences',
    'skipped_occurrences',
    ..._schemaFourTables,
    ..._schemaFiveTables,
    'sqlite_sequence',
  ];

  static const _schemaFiveTables = ['lesson_topics', 'student_contacts'];
  static const _schemaFourTables = ['term_grades', 'schedule_reference'];

  Future<DateTime?> lastBackup() async {
    final rows = await _database.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['last_backup'],
    );
    return DateTime.tryParse((rows.singleOrNull?['value'] as String?) ?? '');
  }

  Future<void> recordBackup() => _database.insert('settings', {
    'key': 'last_backup',
    'value': DateTime.now().toUtc().toIso8601String(),
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<Uint8List> create({String? password, bool withPhotos = true}) async {
    final rows = await _database.transaction(
      (db) => _snapshot(db, withPhotos: withPhotos),
    );
    return BackupFormat.encode(rows, journalSchemaVersion, password);
  }

  Future<bool> hasRecovery() => _recoveryFile.exists();

  Future<Uint8List?> recovery() async =>
      await _recoveryFile.exists() ? _recoveryFile.readAsBytes() : null;

  Future<BackupRows> _snapshot(
    Transaction db, {
    bool withPhotos = true,
  }) async => {
    for (final table in _tables)
      table: withPhotos || table != 'students'
          ? await db.query(table)
          : await db.rawQuery(
              'SELECT id, last_name, first_name, middle_name, note, archived_on, NULL AS photo FROM students',
            ),
  };

  Future<BackupContents> inspect(Uint8List bytes, {String? password}) async {
    final columns = {
      for (final table in _tables)
        table: {
          for (final column in await _database.rawQuery(
            'PRAGMA table_info($table)',
          ))
            column['name'] as String: table == 'sqlite_sequence'
                ? (column['name'] == 'name' ? 'TEXT' : 'INTEGER')
                : column['type'] as String,
        },
    };
    final (date, rows) = await BackupFormat.decode(
      bytes,
      password,
      columns,
      journalSchemaVersion,
      {
        3: [..._schemaFourTables, ..._schemaFiveTables, 'work_types'],
        4: [..._schemaFiveTables, 'work_types'],
        5: ['work_types'],
      },
    );
    return BackupContents._(date, rows);
  }

  Future<void> restore(BackupContents contents) => _database.transaction((
    db,
  ) async {
    // Commit the safety copy to app-private storage before replacing any rows.
    final temporary = File('${_recoveryFile.path}.tmp');
    await temporary.writeAsBytes(
      await BackupFormat.encode(
        await _snapshot(db),
        journalSchemaVersion,
        null,
      ),
      flush: true,
    );
    await temporary.rename(_recoveryFile.path);

    await db.execute('PRAGMA defer_foreign_keys = ON');
    final batch = db.batch();
    for (final table in _tables.reversed) {
      batch.delete(table);
    }
    for (final table in _tables) {
      if (table == 'sqlite_sequence') batch.delete(table);
      for (final row in contents._rows[table]!) {
        batch.insert(table, row);
      }
    }
    for (final id in defaultWorkTypes) {
      batch.insert('work_types', {
        'id': id,
        'weight': 1,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
    if ((await db.rawQuery('PRAGMA foreign_key_check')).isNotEmpty ||
        (await db.rawQuery('PRAGMA integrity_check')).single.values.single !=
            'ok') {
      throw const FormatException('Inconsistent backup');
    }
  });
}
