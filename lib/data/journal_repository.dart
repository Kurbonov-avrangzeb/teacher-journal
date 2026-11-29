import 'dart:convert';

import 'name_order.dart';
import 'student_contacts.dart';

import 'package:sqflite/sqflite.dart';

import 'models.dart';
import 'personalization.dart';
import 'journal_backup.dart';
import 'journal_search.dart';
import 'journal_extras.dart';
import 'record_management.dart';
import 'roster_import.dart';
import 'teaching_repository.dart';

class JournalRepository {
  JournalRepository(this._database);

  final Database _database;
  late final search = JournalSearch(_database);
  late final contacts = StudentContacts(_database);
  late final extras = JournalExtras(_database);
  late final backup = JournalBackup(_database);
  late final management = RecordManagement(_database);
  late final teaching = TeachingRepository(_database);

  Future<JournalData> read() => _database.transaction((db) async {
    final groups =
        (await db.query('groups'))
            .map(
              (row) => JournalGroup(
                row['id'] as int,
                row['name'] as String,
                isDemo: row['is_demo'] == 1,
                archived: row['archived_on'] != null,
              ),
            )
            .toList()
          ..sort((a, b) => _compareLabel(a.name, b.name, a.id, b.id));
    final subjects =
        (await db.query('subjects'))
            .map(
              (row) => Subject(
                row['id'] as int,
                row['name'] as String,
                isDemo: row['is_demo'] == 1,
                archived: row['archived_on'] != null,
              ),
            )
            .toList()
          ..sort((a, b) => _compareLabel(a.name, b.name, a.id, b.id));

    final students = (await db.query(
      'students',
      columns: [
        'id',
        'last_name',
        'first_name',
        'middle_name',
        'note',
        'archived_on',
      ],
    )).map(_student).toList()..sort((a, b) => _compareStudents(a, b));

    final studentsByGroup = <int, List<Student>>{};
    final idsByGroup = <int, Set<int>>{};
    final members = await db.rawQuery('''
      SELECT m.group_id, m.left_on, s.id, s.last_name, s.first_name,
             s.middle_name, s.note, s.archived_on
      FROM memberships m JOIN students s ON s.id = m.student_id
      WHERE NOT EXISTS (
        SELECT 1 FROM memberships newer
        WHERE newer.group_id = m.group_id AND newer.student_id = m.student_id
          AND newer.id > m.id
      )
    ''');
    for (final row in members) {
      studentsByGroup
          .putIfAbsent(row['group_id'] as int, () => [])
          .add(_student(row));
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
    int preference(String key, int fallback, int min, int max) =>
        (int.tryParse(values[key] ?? '') ?? fallback).clamp(min, max);
    final reminder = int.tryParse(values['reminder_minutes'] ?? '');
    return JournalData(
      groups: groups,
      subjects: subjects,
      students: students,
      rosters: {
        for (final group in groups)
          group.id: GroupRoster(
            (studentsByGroup[group.id] ?? [])
              ..sort((a, b) => _compareStudents(a, b)),
            idsByGroup[group.id] ?? {},
          ),
      },
      settings: JournalSettings(
        commentTemplates: _commentTemplates(values['comment_templates']),
        termRoundAt: (int.tryParse(values['term_round_at'] ?? '') ?? 50).clamp(
          1,
          99,
        ),
        termMinimum: (int.tryParse(values['term_minimum'] ?? '') ?? 3).clamp(
          1,
          30,
        ),
        favoriteGroups: {
          for (final group in groups)
            if (values['favorite_group_${group.id}'] == '1') group.id,
        },
        personalization: Personalization.decode(values['personalization']),
        journal: JournalAppearance(
          cellWidth: preference(
            'journal_cell_width',
            const JournalAppearance().cellWidth,
            88,
            168,
          ),
          rowHeight: preference(
            'journal_row_height',
            const JournalAppearance().rowHeight,
            44,
            80,
          ),
          gradeSize: preference('journal_grade_size', 16, 14, 24),
          serif: values['journal_serif'] == '1',
          nameWidth: preference('journal_name_width', 136, 96, 220),
          nameSize: preference('journal_name_size', 14, 12, 22),
          dateSize: preference('journal_date_size', 12, 11, 22),
          density:
              JournalDensity.values
                  .where((item) => item.name == values['journal_density'])
                  .firstOrNull ??
              JournalDensity.normal,
          gridLines: values['journal_grid_lines'] != '0',
          lineStrength: preference('journal_line_strength', 36, 10, 100),
          highlightSelection: values['journal_highlight_selection'] != '0',
          highlightCurrent: values['journal_highlight_current'] != '0',
          showWorkTypes: values['journal_show_work_types'] != '0',
        ),
        reminderMinutes: reminder != null && reminder > 0 && reminder <= 60
            ? reminder
            : null,
        language: values['language'] == 'tg' ? 'tg' : 'ru',
        theme: JournalTheme.values.firstWhere(
          (item) => item.name == values['theme'],
          orElse: () => JournalTheme.system,
        ),
      ),
      hasDemo: values['demo_added'] == '1',
    );
  });

  static List<String>? _commentTemplates(String? source) {
    if (source == null) return null;
    try {
      final value = jsonDecode(source);
      if (value is! List ||
          value.length > 30 ||
          value.any((item) => item is! String || item.trim().isEmpty))
        return null;
      return List.unmodifiable(value.cast<String>());
    } on FormatException {
      return null;
    }
  }

  Future<void> saveCommentTemplates(List<String> values) {
    final encoded = jsonEncode(values);
    if (_commentTemplates(encoded) == null)
      throw ArgumentError('Invalid templates');
    return setSetting('comment_templates', encoded);
  }

  static Student _student(Map<String, Object?> row) => Student(
    row['id'] as int,
    row['last_name'] as String,
    row['first_name'] as String,
    row['middle_name'] as String,
    row['note'] as String,
    archived: row['archived_on'] != null,
    left: row['left_on'] != null,
  );

  static int _compareLabel(String a, String b, int aId, int bId) {
    final order = compareNames(a, b);
    return order == 0 ? aId.compareTo(bId) : order;
  }

  static int _compareStudents(Student a, Student b) => compareStudentNames(
    (a.lastName, a.firstName, a.middleName, a.id),
    (b.lastName, b.firstName, b.middleName, b.id),
  );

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
    int? groupId,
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
      if (groupId == null) throw ArgumentError('New students require a group');
      await db.insert('memberships', {
        'group_id': groupId,
        'student_id': studentId,
      });
    }
    return studentId;
  });

  Future<void> importStudents(int group, List<ImportedStudent> students) =>
      _database.transaction((db) async {
        final existing = await db.rawQuery(
          '''
          SELECT s.last_name, s.first_name, s.middle_name FROM students s
          JOIN memberships m ON m.student_id = s.id
          WHERE m.group_id = ? AND m.left_on IS NULL AND s.archived_on IS NULL
        ''',
          [group],
        );
        final names = {
          for (final row in existing)
            ImportedStudent.identity(
              row['last_name'] as String,
              row['first_name'] as String,
              row['middle_name'] as String,
            ),
        };
        for (final student in students) {
          if (student.last.trim().isEmpty ||
              student.first.trim().isEmpty ||
              (!names.add(student.key) && !student.allowDuplicate)) {
            throw const FormatException('Invalid or duplicate names');
          }
          final id = await db.insert('students', {
            'last_name': student.last.trim(),
            'first_name': student.first.trim(),
            'middle_name': student.middle.trim(),
          });
          await db.insert('memberships', {'group_id': group, 'student_id': id});
        }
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

  static Map<String, String> _appearanceValues(
    JournalAppearance appearance,
  ) => {
    'journal_cell_width': '${appearance.cellWidth}',
    'journal_row_height': '${appearance.rowHeight}',
    'journal_grade_size': '${appearance.gradeSize}',
    'journal_serif': appearance.serif ? '1' : '0',
    'journal_name_width': '${appearance.nameWidth}',
    'journal_name_size': '${appearance.nameSize}',
    'journal_date_size': '${appearance.dateSize}',
    'journal_density': appearance.density.name,
    'journal_grid_lines': appearance.gridLines ? '1' : '0',
    'journal_line_strength': '${appearance.lineStrength}',
    'journal_highlight_selection': appearance.highlightSelection ? '1' : '0',
    'journal_highlight_current': appearance.highlightCurrent ? '1' : '0',
    'journal_show_work_types': appearance.showWorkTypes ? '1' : '0',
  };

  Future<void> saveJournalAppearance(JournalAppearance appearance) =>
      _database.transaction((db) async {
        for (final entry in _appearanceValues(appearance).entries) {
          await _writeSetting(db, entry.key, entry.value);
        }
      });

  Future<void> savePersonalization(
    Personalization value, {
    JournalTheme? mode,
  }) => _database.transaction((db) async {
    await _writeSetting(db, 'personalization', value.encode());
    if (mode != null) await _writeSetting(db, 'theme', mode.name);
  });

  Future<void> resetPersonalization() => _database.transaction((db) async {
    final keys = [
      'personalization',
      'theme',
      ..._appearanceValues(const JournalAppearance()).keys,
    ];
    await db.delete(
      'settings',
      where: 'key IN (${List.filled(keys.length, '?').join(',')})',
      whereArgs: keys,
    );
  });

  Future<(int?, String)> readNotificationSettings() async {
    final rows = await _database.query(
      'settings',
      where: "key IN ('language', 'reminder_minutes')",
    );
    final values = {for (final row in rows) row['key']: row['value'] as String};
    final lead = int.tryParse(values['reminder_minutes'] ?? '');
    return (
      lead != null && lead > 0 && lead <= 60 ? lead : null,
      values['language'] == 'tg' ? 'tg' : 'ru',
    );
  }

  Future<void> saveTermRules(int roundAt, int minimum) =>
      _database.transaction((db) async {
        await _writeSetting(db, 'term_round_at', '$roundAt');
        await _writeSetting(db, 'term_minimum', '$minimum');
      });

  Future<void> setSetting(String key, String value) =>
      _writeSetting(_database, key, value);

  Future<void> addDemo({
    List<String>? subjects,
    String groupName = '10 «А»',
    List<(String, String)>? names,
  }) => _database.transaction((db) async {
    final existing = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['demo_added'],
    );
    if (existing.isNotEmpty) return;

    final group = await db.insert('groups', {'name': groupName, 'is_demo': 1});
    for (final name
        in subjects ??
            ['Математика', 'Физика', 'Информатика', 'Забони тоҷикӣ']) {
      final subject = await db.insert('subjects', {'name': name, 'is_demo': 1});
      await _attach(db, group, subject);
    }
    for (final (last, first)
        in names ??
            [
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
