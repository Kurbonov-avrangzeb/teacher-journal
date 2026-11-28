import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'database.dart';

const backupSizeLimit = 64 * 1024 * 1024;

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
    'grades',
    'journal_preferences',
    'skipped_occurrences',
    ..._newTables,
    'sqlite_sequence',
  ];

  static const _newTables = ['term_grades', 'schedule_reference'];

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

  Future<Uint8List> create() => _database.transaction(_snapshot);

  Future<bool> hasRecovery() => _recoveryFile.exists();

  Future<Uint8List?> recovery() async =>
      await _recoveryFile.exists() ? _recoveryFile.readAsBytes() : null;

  Future<Uint8List> _snapshot(Transaction db) async {
    final tables = <String, Object>{};
    for (final table in _tables) {
      tables[table] = [
        for (final row in await db.query(table))
          {
            for (final entry in row.entries)
              entry.key: entry.value is Uint8List
                  ? base64Encode(entry.value as Uint8List)
                  : entry.value,
          },
      ];
    }
    final payload = base64Encode(
      utf8.encode(
        jsonEncode({
          'schema': journalSchemaVersion,
          'createdAt': DateTime.now().toUtc().toIso8601String(),
          'tables': tables,
        }),
      ),
    );
    final encoded = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'format': 'teacher-journal/1',
          'checksum': sha256.convert(ascii.encode(payload)).toString(),
          'payload': payload,
        }),
      ),
    );
    if (encoded.length > backupSizeLimit)
      throw const FormatException('Backup too large');
    return encoded;
  }

  Future<BackupContents> inspect(Uint8List bytes) async {
    if (bytes.length > backupSizeLimit)
      throw const FormatException('Backup too large');
    final envelope = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
    final payload = envelope['payload'] as String;
    if (envelope['format'] != 'teacher-journal/1' ||
        sha256.convert(ascii.encode(payload)).toString() !=
            envelope['checksum']) {
      throw const FormatException('Invalid backup or checksum');
    }
    final data =
        jsonDecode(utf8.decode(base64Decode(payload))) as Map<String, Object?>;
    final version = data['schema'];
    if (version != 3 && version != journalSchemaVersion)
      throw const FormatException('Unsupported schema');
    final tables = data['tables'] as Map<String, Object?>;
    final expected = version == 3
        ? _tables.length - _newTables.length
        : _tables.length;
    if (tables.length != expected)
      throw const FormatException('Invalid tables');
    final rows = <String, List<Map<String, Object?>>>{};
    for (final table in _tables) {
      if (version == 3 && _newTables.contains(table)) {
        rows[table] = [];
        continue;
      }
      final columns = {
        for (final column in await _database.rawQuery(
          'PRAGMA table_info($table)',
        ))
          column['name'] as String: table == 'sqlite_sequence'
              ? (column['name'] == 'name' ? 'TEXT' : 'INTEGER')
              : column['type'] as String,
      };
      rows[table] = [
        for (final source in tables[table] as List<Object?>)
          _readRow(source as Map<String, Object?>, columns),
      ];
    }
    return BackupContents._(DateTime.parse(data['createdAt'] as String), rows);
  }

  Map<String, Object?> _readRow(
    Map<String, Object?> row,
    Map<String, String> columns,
  ) {
    if (row.length != columns.length || !columns.keys.every(row.containsKey)) {
      throw const FormatException('Invalid column');
    }
    return {
      for (final key in columns.keys)
        key: switch ((columns[key], row[key])) {
          (_, null) => null,
          ('INTEGER', final int value) => value,
          ('TEXT', final String value) => value,
          ('BLOB', final String value) => base64Decode(value),
          _ => throw const FormatException('Invalid column type'),
        },
    };
  }

  Future<void> restore(BackupContents contents) => _database.transaction((
    db,
  ) async {
    // Commit the safety copy to app-private storage before replacing any rows.
    final temporary = File('${_recoveryFile.path}.tmp');
    await temporary.writeAsBytes(await _snapshot(db), flush: true);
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
    await batch.commit(noResult: true);
    if ((await db.rawQuery('PRAGMA foreign_key_check')).isNotEmpty ||
        (await db.rawQuery('PRAGMA integrity_check')).single.values.single !=
            'ok') {
      throw const FormatException('Inconsistent backup');
    }
  });
}
