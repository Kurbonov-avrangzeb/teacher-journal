import 'package:sqflite/sqflite.dart';

import 'models.dart';
import 'teaching_repository.dart';

class JournalRepository {
  JournalRepository(this._database);

  final Database _database;
  late final teaching = TeachingRepository(_database);

  Future<JournalData> read() => _database.transaction((db) async {
    final groups =
        (await db.query('groups', where: 'archived_on IS NULL'))
            .map(
              (row) => JournalGroup(
                row['id'] as int,
                row['name'] as String,
                isDemo: row['is_demo'] == 1,
              ),
            )
            .toList()
          ..sort((a, b) => _compare(a.name, b.name));
    final subjects =
        (await db.query('subjects'))
            .map(
              (row) => Subject(
                row['id'] as int,
                row['name'] as String,
                isDemo: row['is_demo'] == 1,
              ),
            )
            .toList()
          ..sort((a, b) => _compare(a.name, b.name));

    final studentsByGroup = <int, List<Student>>{};
    final idsByGroup = <int, Set<int>>{};
    final members = await db.rawQuery('''
      SELECT m.group_id, s.* FROM memberships m
      JOIN students s ON s.id = m.student_id
      WHERE m.left_on IS NULL AND s.archived_on IS NULL
    ''');
    for (final row in members) {
      studentsByGroup
          .putIfAbsent(row['group_id'] as int, () => [])
          .add(
            Student(
              row['id'] as int,
              row['last_name'] as String,
              row['first_name'] as String,
              row['middle_name'] as String,
              row['note'] as String,
            ),
          );
    }
    for (final row in await db.query('group_subjects', where: 'active = 1')) {
      idsByGroup
          .putIfAbsent(row['group_id'] as int, () => {})
          .add(row['subject_id'] as int);
    }
    final values = {
      for (final row in await db.query('settings'))
        row['key'] as String: row['value'] as String,
    };
    return JournalData(
      groups: groups,
      subjects: subjects,
      rosters: {
        for (final group in groups)
          group.id: GroupRoster(
            (studentsByGroup[group.id] ?? [])
              ..sort((a, b) => _compare(a.fullName, b.fullName)),
            idsByGroup[group.id] ?? {},
          ),
      },
      settings: JournalSettings(
        language: values['language'] == 'tg' ? 'tg' : 'ru',
        theme: JournalTheme.values.firstWhere(
          (item) => item.name == values['theme'],
          orElse: () => JournalTheme.system,
        ),
      ),
      hasDemo: values['demo_added'] == '1',
    );
  });

  static int _compare(String first, String second) =>
      first.toLowerCase().compareTo(second.toLowerCase());

  Future<int> saveGroup({int? id, required String name}) =>
      _save(_database, 'groups', id, {'name': name.trim()});

  Future<int> saveSubject({int? id, int? groupId, required String name}) =>
      _database.transaction((db) async {
        var isDemo = 0;
        if (id == null && groupId != null) {
          final group = await db.query(
            'groups',
            columns: ['is_demo'],
            where: 'id = ?',
            whereArgs: [groupId],
          );
          isDemo = (group.singleOrNull?['is_demo'] as int?) ?? 0;
        }
        final subjectId = await _save(db, 'subjects', id, {
          'name': name.trim(),
          if (id == null) 'is_demo': isDemo,
        });
        if (groupId != null) {
          await _attach(db, groupId, subjectId);
        }
        return subjectId;
      });

  Future<int> saveStudent({
    required int groupId,
    int? id,
    required String lastName,
    required String firstName,
    required String middleName,
    required String note,
  }) => _database.transaction((db) async {
    final studentId = await _save(db, 'students', id, {
      'last_name': lastName.trim(),
      'first_name': firstName.trim(),
      'middle_name': middleName.trim(),
      'note': note.trim(),
    });
    if (id == null) {
      await db.insert('memberships', {
        'group_id': groupId,
        'student_id': studentId,
      });
    }
    return studentId;
  });

  Future<void> setSubjects(int groupId, Set<int> subjectIds) =>
      _database.transaction((db) async {
        final active = await db.query(
          'group_subjects',
          columns: ['subject_id'],
          where: 'group_id = ? AND active = 1',
          whereArgs: [groupId],
        );
        for (final item in active) {
          final id = item['subject_id'] as int;
          if (!subjectIds.contains(id)) {
            await db.update(
              'group_subjects',
              {'active': 0},
              where: 'group_id = ? AND subject_id = ?',
              whereArgs: [groupId, id],
            );
          }
        }
        for (final id in subjectIds) {
          await _attach(db, groupId, id);
        }
      });

  Future<void> setSetting(String key, String value) =>
      _writeSetting(_database, key, value);

  Future<void> addDemo() => _database.transaction((db) async {
    final existing = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['demo_added'],
    );
    if (existing.isNotEmpty) return;

    final group = await db.insert('groups', {'name': '10 «А»', 'is_demo': 1});
    for (final name in [
      'Математика',
      'Физика',
      'Информатика',
      'Забони тоҷикӣ',
    ]) {
      final subject = await db.insert('subjects', {'name': name, 'is_demo': 1});
      await _attach(db, group, subject);
    }
    for (final (last, first) in [
      ('Раҳимзода', 'Меҳрона'),
      ('Каримов', 'Ҷамшед'),
      ('Алексеева', 'Анна'),
    ]) {
      final student = await db.insert('students', {
        'last_name': last,
        'first_name': first,
      });
      await db.insert('memberships', {
        'group_id': group,
        'student_id': student,
      });
    }
    await _writeSetting(db, 'demo_added', '1');
  });

  Future<void> _attach(DatabaseExecutor db, int group, int subject) async {
    await db.insert('group_subjects', {
      'group_id': group,
      'subject_id': subject,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    await db.update(
      'group_subjects',
      {'active': 1},
      where: 'group_id = ? AND subject_id = ?',
      whereArgs: [group, subject],
    );
  }

  Future<void> _writeSetting(
    DatabaseExecutor db,
    String key,
    String value,
  ) async {
    await db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> _save(
    DatabaseExecutor db,
    String table,
    int? id,
    Map<String, Object> values,
  ) async {
    if (id == null) return db.insert(table, values);
    final changed = await db.update(
      table,
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (changed != 1) throw StateError('Record is missing from $table: $id');
    return id;
  }
}
