import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';

import 'teaching_models.dart';

enum CatalogRecord {
  group('groups'),
  student('students'),
  subject('subjects');

  const CatalogRecord(this.table);
  final String table;
}

class RecordManagement {
  RecordManagement(this._db);
  final Database _db;

  static const _past = "(l.status <> 'planned' OR l.lesson_date < ?)";

  Future<bool> hasHistory(CatalogRecord kind, int id) async {
    final today = dateKey(schoolNow());
    final source = switch (kind) {
      CatalogRecord.group => 'gs.group_id = ?',
      CatalogRecord.subject => 'gs.subject_id = ?',
      CatalogRecord.student =>
        '''EXISTS (
        SELECT 1 FROM memberships m WHERE m.group_id = gs.group_id
          AND m.student_id = ?
          AND (m.joined_on IS NULL OR m.joined_on <= l.lesson_date)
          AND (m.left_on IS NULL OR m.left_on >= l.lesson_date)
      )''',
    };
    final history = await _db.rawQuery(
      '''
      SELECT 1 FROM lessons l JOIN lesson_groups lg ON lg.lesson_id = l.id
      JOIN group_subjects gs ON gs.id = lg.group_subject_id
      WHERE $source AND (
        $_past OR EXISTS (SELECT 1 FROM journal_entries WHERE lesson_id = l.id)
      ) LIMIT 1
    ''',
      [id, today],
    );
    if (history.isNotEmpty) return true;
    final termTarget = switch (kind) {
      CatalogRecord.group => 'gs.group_id',
      CatalogRecord.subject => 'gs.subject_id',
      CatalogRecord.student => 'm.student_id',
    };
    if ((await _db.rawQuery(
      '''
      SELECT 1 FROM term_grades t
      JOIN group_subjects gs ON gs.id = t.group_subject_id
      JOIN memberships m ON m.id = t.membership_id
      WHERE $termTarget = ? LIMIT 1
    ''',
      [id],
    )).isNotEmpty)
      return true;

    if (kind != CatalogRecord.student) return false;
    return (await _db.rawQuery(
      '''
      SELECT 1 FROM journal_entries e JOIN memberships m ON m.id = e.membership_id
      WHERE m.student_id = ? LIMIT 1
    ''',
      [id],
    )).isNotEmpty;
  }

  Future<void> archive(CatalogRecord kind, int id) =>
      _db.transaction((db) async {
        final today = dateKey(schoolNow());
        await db.update(
          kind.table,
          {'archived_on': today},
          where: 'id = ?',
          whereArgs: [id],
        );
        if (kind == CatalogRecord.student) {
          await _endMemberships(db, 'student_id = ?', [id], today);
        }
      });

  Future<void> restore(CatalogRecord kind, int id) => _db.update(
    kind.table,
    {'archived_on': null},
    where: 'id = ?',
    whereArgs: [id],
  );

  Future<void> removeFromGroup(int group, int student) => _endMemberships(
    _db,
    'group_id = ? AND student_id = ?',
    [group, student],
    dateKey(schoolNow()),
  );

  Future<void> _endMemberships(
    DatabaseExecutor db,
    String condition,
    List<int> ids,
    String today,
  ) => db.rawUpdate(
    '''
        UPDATE memberships
        SET left_on = CASE WHEN joined_on > ? THEN joined_on ELSE ? END
        WHERE left_on IS NULL AND $condition
      ''',
    [today, today, ...ids],
  );

  Future<void> delete(CatalogRecord kind, int id) =>
      _db.transaction((db) async {
        switch (kind) {
          case CatalogRecord.student:
            await _deleteMemberships(db, 'student_id', id);
          case CatalogRecord.group:
            await _deleteMemberships(db, 'group_id', id);
            await _deleteBindings(db, 'group_id', id);
            await db.delete(
              'journal_preferences',
              where: 'group_id = ?',
              whereArgs: [id],
            );
          case CatalogRecord.subject:
            await _deleteBindings(db, 'subject_id', id);
            await db.delete(
              'journal_preferences',
              where: 'subject_filter = ?',
              whereArgs: [id],
            );
        }
        await db.delete(kind.table, where: 'id = ?', whereArgs: [id]);
      });

  Future<void> _deleteMemberships(
    DatabaseExecutor db,
    String field,
    int id,
  ) async {
    await db.rawDelete(
      '''
      DELETE FROM journal_entries WHERE membership_id IN
        (SELECT id FROM memberships WHERE $field = ?)
    ''',
      [id],
    );
    await db.delete('memberships', where: '$field = ?', whereArgs: [id]);
  }

  Future<void> _deleteBindings(
    DatabaseExecutor db,
    String field,
    int id,
  ) async {
    final bindings = 'SELECT id FROM group_subjects WHERE $field = ?';
    final onlyTargetLessons =
        '''
      SELECT DISTINCT lg.lesson_id FROM lesson_groups lg
      WHERE lg.group_subject_id IN ($bindings) AND NOT EXISTS (
        SELECT 1 FROM lesson_groups other JOIN group_subjects gs ON gs.id = other.group_subject_id
        WHERE other.lesson_id = lg.lesson_id AND gs.$field <> ?
      )
    ''';
    final onlyTargetRules =
        '''
      SELECT DISTINCT sg.rule_id FROM schedule_groups sg
      WHERE sg.group_subject_id IN ($bindings) AND NOT EXISTS (
        SELECT 1 FROM schedule_groups other JOIN group_subjects gs ON gs.id = other.group_subject_id
        WHERE other.rule_id = sg.rule_id AND gs.$field <> ?
      )
    ''';
    await db.rawDelete(
      'DELETE FROM journal_entries WHERE lesson_id IN ($onlyTargetLessons)',
      [id, id],
    );
    await db.rawDelete('DELETE FROM lessons WHERE id IN ($onlyTargetLessons)', [
      id,
      id,
    ]);
    // A rule that still anchors another version or a shared historical lesson
    // remains as a reference, with its deleted catalog binding removed.
    await db.rawUpdate(
      'UPDATE schedule_rules SET ends_on = date(starts_on, \'-1 day\') WHERE id IN ($onlyTargetRules)',
      [id, id],
    );
    await db.rawDelete(
      'DELETE FROM lesson_groups WHERE group_subject_id IN ($bindings)',
      [id],
    );
    await db.rawDelete(
      'DELETE FROM schedule_groups WHERE group_subject_id IN ($bindings)',
      [id],
    );
    await db.delete('group_subjects', where: '$field = ?', whereArgs: [id]);
  }

  Future<Uint8List?> photo(int student) async {
    final row = await _db.query(
      'students',
      columns: ['photo'],
      where: 'id = ?',
      whereArgs: [student],
    );
    return row.singleOrNull?['photo'] as Uint8List?;
  }

  Future<void> savePhoto(int student, Uint8List? bytes) => _db.update(
    'students',
    {'photo': bytes},
    where: 'id = ?',
    whereArgs: [student],
  );
}
