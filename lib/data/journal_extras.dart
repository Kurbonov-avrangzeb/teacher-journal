import 'name_order.dart';

import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';

import 'teaching_models.dart';

class TermGradeRow {
  const TermGradeRow(this.member, this.name, this.grade);

  final int member;
  final String name;
  final Grade? grade;
}

class JournalExtras {
  JournalExtras(this._db);
  final Database _db;

  Future<Map<String, int>> workWeights() async => {
    for (final row in await _db.query('work_types'))
      row['id'] as String: row['weight'] as int,
  };

  Future<void> saveWorkWeights(Map<String, int> weights) =>
      _db.transaction((db) async {
        final batch = db.batch();
        for (final entry in weights.entries) {
          batch.update(
            'work_types',
            {'weight': entry.value},
            where: 'id = ?',
            whereArgs: [entry.key],
          );
        }
        await batch.commit(noResult: true);
      });

  Future<void> saveTermSuggestions(
    int period,
    int subject,
    Map<int, Grade> grades,
  ) => _db.transaction((db) async {
    for (final entry in grades.entries) {
      await db.insert('term_grades', {
        'period_id': period,
        'group_subject_id': subject,
        'membership_id': entry.key,
        'scale': entry.value.scale,
        'value': entry.value.value,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  });

  Future<Map<int, List<Grade>>> quarterGrades(
    AcademicPeriod year,
    int groupSubject,
  ) async {
    final rows = await _db.rawQuery(
      """
      SELECT g.membership_id, g.value, g.scale FROM term_grades g
      JOIN academic_periods p ON p.id = g.period_id
      WHERE g.group_subject_id = ? AND p.id <> ? AND p.starts_on >= ? AND p.ends_on <= ?
        AND (p.starts_on <> ? OR p.ends_on <> ?)
    """,
      [
        groupSubject,
        year.id,
        dateKey(year.range.start),
        dateKey(year.range.end),
        dateKey(year.range.start),
        dateKey(year.range.end),
      ],
    );
    final result = <int, List<Grade>>{};
    for (final row in rows) {
      (result[row['membership_id'] as int] ??= []).add(
        Grade(row['value'] as int, row['scale'] as int),
      );
    }
    return result;
  }

  Future<List<(String, Grade)>> studentTermGrades(
    int member,
    int groupSubject,
    DateRange range,
  ) async => [
    for (final row in await _db.rawQuery(
      """
      SELECT p.title, g.value, g.scale FROM term_grades g
      JOIN academic_periods p ON p.id = g.period_id
      WHERE g.membership_id = ? AND g.group_subject_id = ?
        AND p.ends_on <= ? AND p.ends_on >= ?
      ORDER BY p.ends_on, p.id
    """,
      [member, groupSubject, dateKey(range.end), dateKey(range.start)],
    ))
      (row['title'] as String, Grade(row['value'] as int, row['scale'] as int)),
  ];

  Future<List<TermGradeRow>> termRoster(int period, int groupSubject) async {
    final rows = await _db.rawQuery(
      '''
      SELECT m.id AS member, s.first_name, s.last_name, s.middle_name, g.value, g.scale
      FROM group_subjects gs JOIN memberships m ON m.group_id = gs.group_id
      JOIN students s ON s.id = m.student_id JOIN academic_periods p ON p.id = ?
      LEFT JOIN term_grades g ON g.membership_id = m.id AND g.period_id = p.id
        AND g.group_subject_id = gs.id
      WHERE gs.id = ? AND (
        (m.joined_on IS NULL OR m.joined_on <= p.ends_on)
        AND (m.left_on IS NULL OR m.left_on >= p.starts_on)
        OR g.value IS NOT NULL
      )
    ''',
      [period, groupSubject],
    );
    return [
      for (final row in [
        ...rows,
      ]..sort((a, b) => compareStudentRows(a, b, 'member')))
        TermGradeRow(
          row['member'] as int,
          [
            row['last_name'],
            row['first_name'],
            row['middle_name'],
          ].where((part) => part != '').join(' '),
          row['value'] == null
              ? null
              : Grade(row['value'] as int, row['scale'] as int),
        ),
    ];
  }

  Future<void> setTermGrade(
    int period,
    int groupSubject,
    int member,
    Grade? grade,
  ) async {
    if (grade == null) {
      await _db.delete(
        'term_grades',
        where: 'period_id = ? AND group_subject_id = ? AND membership_id = ?',
        whereArgs: [period, groupSubject, member],
      );
    } else {
      await _db.insert('term_grades', {
        'period_id': period,
        'group_subject_id': groupSubject,
        'membership_id': member,
        'scale': grade.scale,
        'value': grade.value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<Uint8List?> schedulePhoto() async =>
      (await _db.query(
            'schedule_reference',
            where: 'id = 1',
          )).singleOrNull?['photo']
          as Uint8List?;

  Future<void> setSchedulePhoto(Uint8List? photo) async {
    if (photo == null) {
      await _db.delete('schedule_reference', where: 'id = 1');
    } else {
      await _db.insert('schedule_reference', {
        'id': 1,
        'photo': photo,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }
}
