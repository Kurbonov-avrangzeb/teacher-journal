import 'package:sqflite/sqflite.dart';

import 'teaching_models.dart';

typedef _Row = Map<String, Object?>;

class TeachingRepository {
  TeachingRepository(this._db);

  final Database _db;

  Future<CalendarConfig> calendar(DateTime anchor) => _calendar(_db, anchor);

  Future<CalendarConfig> _calendar(DatabaseExecutor db, DateTime anchor) async {
    final key = dateKey(anchor);
    final years = await db.query(
      'academic_years',
      where: 'starts_on <= ? AND ends_on >= ?',
      whereArgs: [key, key],
      orderBy: 'starts_on DESC',
      limit: 1,
    );
    final year = years.isEmpty
        ? DateRange.academic(anchor)
        : _range(years.first);
    final periods = await db.query(
      'academic_periods',
      where: 'starts_on >= ? AND ends_on <= ?',
      whereArgs: [dateKey(year.start), dateKey(year.end)],
      orderBy: 'starts_on',
    );
    return CalendarConfig(
      year,
      await _workDays(db),
      (await db.query('calendar_exceptions', orderBy: 'starts_on'))
          .map(
            (row) => CalendarException(
              row['id'] as int,
              _range(row),
              row['title'] as String,
            ),
          )
          .toList(),
      (await db.query('lesson_bells', orderBy: 'number')).map(_time).toList(),
      periods
          .map(
            (row) => AcademicPeriod(
              row['id'] as int,
              _range(row),
              row['title'] as String,
            ),
          )
          .toList(),
    );
  }

  Future<Set<int>> _workDays(DatabaseExecutor db) async {
    final rows = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['work_days'],
    );
    return rows.isEmpty
        ? {1, 2, 3, 4, 5, 6}
        : (rows.first['value'] as String).split(',').map(int.parse).toSet();
  }

  Future<void> saveWorkDays(Set<int> days) async {
    if (days.isEmpty || days.any((day) => day < 1 || day > 7)) {
      throw ArgumentError.value(days);
    }
    await _db.insert('settings', {
      'key': 'work_days',
      'value': days.join(','),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> saveYear(DateRange year, {DateRange? replace}) =>
      _db.transaction((db) async {
        _validateRange(year);
        if (replace != null) {
          await db.delete(
            'academic_years',
            where: 'starts_on = ? AND ends_on = ?',
            whereArgs: [dateKey(replace.start), dateKey(replace.end)],
          );
        }
        final conflicts = await db.query(
          'academic_years',
          where: 'starts_on <= ? AND ends_on >= ?',
          whereArgs: [dateKey(year.end), dateKey(year.start)],
        );
        if (conflicts.isNotEmpty)
          throw ArgumentError('Overlapping academic years');
        await db.insert('academic_years', _rangeValues(year));
      });

  Future<void> savePeriod(DateRange range, String title, {int? id}) =>
      _db.transaction((db) async {
        _validateRange(range);
        final year = (await _calendar(db, range.start)).year;
        if (range.start.isBefore(year.start) || range.end.isAfter(year.end)) {
          throw ArgumentError('Period is outside its academic year');
        }
        final values = {..._rangeValues(range), 'title': title.trim()};
        if (id == null) {
          await db.insert('academic_periods', values);
        } else {
          await db.update(
            'academic_periods',
            values,
            where: 'id = ?',
            whereArgs: [id],
          );
        }
      });

  Future<void> removePeriod(int id) =>
      _db.delete('academic_periods', where: 'id = ?', whereArgs: [id]);

  Future<void> saveException(DateRange range, String title, {int? id}) async {
    _validateRange(range);
    final values = {..._rangeValues(range), 'title': title.trim()};
    if (id == null) {
      await _db.insert('calendar_exceptions', values);
    } else {
      await _db.update(
        'calendar_exceptions',
        values,
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  Future<void> removeException(int id) =>
      _db.delete('calendar_exceptions', where: 'id = ?', whereArgs: [id]);

  Future<void> saveBell(LessonTime time) => _db.transaction((db) async {
    await db.insert(
      'lesson_bells',
      _timeValues(time),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  });

  Future<List<TeachingGroup>> availableGroups() =>
      _groups(_db, activeOnly: true);

  Future<List<TeachingGroup>> _groups(
    DatabaseExecutor db, {
    bool activeOnly = false,
    int? groupId,
  }) async {
    final rows = await db.rawQuery(
      '''
      SELECT gs.id, gs.group_id, gs.subject_id, gs.default_grade_scale,
             g.name AS group_name, s.name AS subject_name, g.is_demo
      FROM group_subjects gs JOIN groups g ON g.id = gs.group_id
      JOIN subjects s ON s.id = gs.subject_id
      WHERE 1 = 1
      ${activeOnly ? 'AND gs.active = 1 AND g.archived_on IS NULL' : ''}
      ${groupId != null ? 'AND gs.group_id = ?' : ''}
      ORDER BY g.name COLLATE NOCASE, s.name COLLATE NOCASE
    ''',
      [if (groupId != null) groupId],
    );
    return rows
        .map(
          (row) => TeachingGroup(
            id: row['id'] as int,
            groupId: row['group_id'] as int,
            subjectId: row['subject_id'] as int,
            groupName: row['group_name'] as String,
            subjectName: row['subject_name'] as String,
            scale: row['default_grade_scale'] as int,
            isDemo: row['is_demo'] == 1,
          ),
        )
        .toList();
  }

  Future<void> saveScale(int groupSubjectId, int scale) => _db.update(
    'group_subjects',
    {'default_grade_scale': scale},
    where: 'id = ?',
    whereArgs: [groupSubjectId],
  );

  Future<List<ScheduleRule>> rules(DateRange range) async {
    final rows = await _db.query(
      'schedule_rules',
      where: 'starts_on <= ? AND ends_on >= ? AND ends_on >= starts_on',
      whereArgs: [dateKey(range.end), dateKey(range.start)],
      orderBy: 'weekday, start_minute, starts_on',
    );
    final bindings = await _db.query('schedule_groups');
    final groups = {for (final group in await _groups(_db)) group.id: group};
    return rows.map((row) {
      final id = row['id'] as int;
      return ScheduleRule(
        id,
        row['weekday'] as int,
        _range(row),
        _time(row),
        row['room'] as String,
        [
          for (final bind in bindings)
            if (bind['rule_id'] == id) groups[bind['group_subject_id']]!,
        ],
      );
    }).toList();
  }

  Future<void> saveRule({
    required int weekday,
    required DateRange range,
    required LessonTime time,
    required String room,
    required Set<int> groupSubjects,
    int? previousId,
  }) => _db.transaction((db) async {
    _validateRange(range);
    await _requireCompatibleGroups(db, groupSubjects);
    int? series;
    if (previousId != null) {
      final start = dateKey(range.start);
      final previous = (await db.query(
        'schedule_rules',
        where: 'id = ?',
        whereArgs: [previousId],
      )).single;
      series = (previous['series_id'] as int?) ?? previousId;
      final overlaps = await db.rawQuery(
        '''
        SELECT id FROM schedule_rules WHERE COALESCE(series_id, id) = ?
        AND id <> ? AND ends_on >= starts_on AND starts_on <= ? AND ends_on >= ?
      ''',
        [series, previousId, dateKey(range.end), start],
      );
      if (overlaps.isNotEmpty)
        throw ArgumentError('Overlapping timetable versions');
      if (start.compareTo(previous['starts_on'] as String) < 0 ||
          start.compareTo(
                dateKey(
                  shiftDay(DateTime.parse(previous['ends_on'] as String), 1),
                ),
              ) >
              0) {
        throw ArgumentError('Effective date is outside the schedule version');
      }
      await db.update(
        'schedule_rules',
        {'ends_on': dateKey(shiftDay(range.start, -1))},
        where: 'id = ?',
        whereArgs: [previousId],
      );
      await db.rawDelete(
        '''
        DELETE FROM lessons WHERE rule_id = ? AND original_date >= ?
          AND overridden = 0 AND status = 'planned'
          AND NOT EXISTS (SELECT 1 FROM journal_entries WHERE lesson_id = lessons.id)
      ''',
        [previousId, start],
      );
    }
    final id = await db.insert('schedule_rules', {
      'series_id': series,
      'weekday': weekday,
      ..._rangeValues(range),
      ..._timeValues(time),
      'room': room.trim(),
    });
    final batch = db.batch();
    for (final group in groupSubjects) {
      batch.insert('schedule_groups', {
        'rule_id': id,
        'group_subject_id': group,
      });
    }
    await batch.commit(noResult: true);
  });

  Future<int> addLesson(
    DateTime date,
    LessonTime time,
    String room,
    Set<int> groupSubjects,
  ) => _db.transaction((db) async {
    await _requireCompatibleGroups(db, groupSubjects);
    final id = await db.insert('lessons', {
      ..._timeValues(time),
      'room': room.trim(),
      'original_date': dateKey(date),
      'lesson_date': dateKey(date),
      'overridden': 1,
    });
    await _bindLesson(db, id, groupSubjects);
    return id;
  });

  Future<void> moveLesson(
    int id,
    DateTime date,
    LessonTime time,
    String room,
  ) async {
    await _db.update(
      'lessons',
      {
        ..._timeValues(time),
        'lesson_date': dateKey(date),
        'room': room.trim(),
        'overridden': 1,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setStatus(int id, LessonStatus status) => _db.transaction((
    db,
  ) async {
    final lesson = (await db.query(
      'lessons',
      where: 'id = ?',
      whereArgs: [id],
    )).single;
    final current = LessonStatus.values.byName(lesson['status'] as String);
    final day = DateTime.parse(lesson['lesson_date'] as String);
    if (status == LessonStatus.held &&
        (day.isAfter(dayOnly(schoolNow())) ||
            (current == LessonStatus.planned &&
                lesson['overridden'] == 0 &&
                _holiday(day, await _calendar(db, day)) != null))) {
      throw StateError('The lesson cannot be marked held');
    }
    final restored =
        current == LessonStatus.canceled && status == LessonStatus.planned;
    await db.update(
      'lessons',
      {
        'status': restored ? lesson['status_before_cancel'] : status.name,
        if (status == LessonStatus.canceled && current != LessonStatus.canceled)
          'status_before_cancel': current.name,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  });

  Future<(List<Lesson>, Lesson?)> agenda(DateTime now) =>
      _db.transaction((db) async {
        final today = dayOnly(now);
        final config = await _calendar(db, today);
        final todayRange = DateRange(today, today);
        await _generate(db, todayRange);
        final todaysLessons = await _lessons(db, todayRange, config);
        final minutes = now.hour * 60 + now.minute;
        final nextToday = todaysLessons
            .where(
              (lesson) =>
                  lesson.status == LessonStatus.planned &&
                  !lesson.canceled &&
                  lesson.time.end > minutes,
            )
            .firstOrNull;
        if (nextToday != null) return (todaysLessons, nextToday);

        final candidates = await db.rawQuery('''
      SELECT max(last_date) AS last_date FROM (
        SELECT max(ends_on) AS last_date FROM schedule_rules WHERE ends_on >= starts_on
        UNION ALL SELECT max(lesson_date) FROM lessons WHERE status = 'planned'
      )
    ''');
        final last = DateTime.tryParse(
          candidates.single['last_date'] as String? ?? '',
        );
        if (last == null) return (todaysLessons, null);
        for (
          var start = shiftDay(today, 1);
          !start.isAfter(last);
          start = shiftDay(start, 28)
        ) {
          final end = shiftDay(start, 27);
          final range = DateRange(start, end.isAfter(last) ? last : end);
          await _generate(db, range);
          final next = (await _lessons(db, range, config))
              .where(
                (lesson) =>
                    lesson.status == LessonStatus.planned && !lesson.canceled,
              )
              .firstOrNull;
          if (next != null) return (todaysLessons, next);
        }
        return (todaysLessons, null);
      });

  Future<List<Lesson>> lessons(DateRange range) => _db.transaction((db) async {
    final config = await _calendar(db, range.start);
    await _generate(db, range);
    return _lessons(db, range, config);
  });

  Future<void> _generate(DatabaseExecutor db, DateRange range) async {
    final start = dateKey(range.start);
    final end = dateKey(range.end);
    final rows = await db.query(
      'schedule_rules',
      where: 'starts_on <= ? AND ends_on >= ? AND ends_on >= starts_on',
      whereArgs: [end, start],
    );
    final bindings = await db.query('schedule_groups');
    final existing = await db.rawQuery(
      '''
      SELECT COALESCE(r.series_id, r.id) AS series, l.original_date
      FROM lessons l JOIN schedule_rules r ON r.id = l.rule_id
      WHERE l.original_date BETWEEN ? AND ?
    ''',
      [start, end],
    );
    final known = {
      for (final row in existing) (row['series'], row['original_date']),
    };
    for (final row in rows) {
      final rule = row['id'] as int;
      final series = (row['series_id'] as int?) ?? rule;
      final validity = _range(row);
      final first = validity.start.isAfter(range.start)
          ? validity.start
          : dayOnly(range.start);
      final last = validity.end.isBefore(range.end)
          ? validity.end
          : dayOnly(range.end);
      final offset = ((row['weekday'] as int) - first.weekday + 7) % 7;
      final groups = bindings
          .where((bind) => bind['rule_id'] == rule)
          .map((bind) => bind['group_subject_id'] as int)
          .toSet();
      for (
        var day = shiftDay(first, offset);
        !day.isAfter(last);
        day = shiftDay(day, 7)
      ) {
        final date = dateKey(day);
        if (!known.add((series, date))) continue;
        final id = await db.insert('lessons', {
          ..._timeValues(_time(row)),
          'rule_id': rule,
          'original_date': date,
          'lesson_date': date,
          'room': row['room'],
        });
        await _bindLesson(db, id, groups);
      }
    }
  }

  Future<List<Lesson>> _lessons(
    DatabaseExecutor db,
    DateRange range,
    CalendarConfig config, {
    int? groupId,
    int? subjectId,
  }) async {
    final from = dateKey(range.start);
    final to = dateKey(range.end);
    final rows = await db.rawQuery(
      '''
      SELECT l.* FROM lessons l WHERE l.lesson_date BETWEEN ? AND ?
      ${groupId == null ? '' : '''
        AND EXISTS (
          SELECT 1 FROM lesson_groups lg JOIN group_subjects gs ON gs.id = lg.group_subject_id
          WHERE lg.lesson_id = l.id AND gs.group_id = ?
          ${subjectId == null ? '' : 'AND gs.subject_id = ?'}
        )'''}
      ORDER BY l.lesson_date, l.start_minute, l.number, l.id
    ''',
      [
        from,
        to,
        if (groupId != null) groupId,
        if (subjectId != null) subjectId,
      ],
    );
    final groupById = {for (final group in await _groups(db)) group.id: group};
    final byLesson = <int, List<TeachingGroup>>{};
    final links = await db.rawQuery(
      '''
      SELECT lg.* FROM lesson_groups lg JOIN lessons l ON l.id = lg.lesson_id
      WHERE l.lesson_date BETWEEN ? AND ?
    ''',
      [from, to],
    );
    for (final row in links) {
      byLesson
          .putIfAbsent(row['lesson_id'] as int, () => [])
          .add(groupById[row['group_subject_id']]!);
    }
    return rows.map((row) {
      final date = DateTime.parse(row['lesson_date'] as String);
      final status = LessonStatus.values.byName(row['status'] as String);
      return Lesson(
        id: row['id'] as int,
        ruleId: row['rule_id'] as int?,
        originalDate: DateTime.parse(row['original_date'] as String),
        date: date,
        time: _time(row),
        room: row['room'] as String,
        status: status,
        groups: byLesson[row['id']] ?? const [],
        holiday: status == LessonStatus.planned && row['overridden'] == 0
            ? _holiday(date, config)
            : null,
      );
    }).toList();
  }

  String? _holiday(DateTime date, CalendarConfig config) {
    for (final exception in config.exceptions) {
      if (!date.isBefore(exception.range.start) &&
          !date.isAfter(exception.range.end)) {
        return exception.title;
      }
    }
    if (!config.days.contains(date.weekday)) return '';
    return null;
  }

  Future<int?> lessonLimit(int group, int? subject) async {
    final rows = await _db.query(
      'journal_preferences',
      where: 'group_id = ? AND subject_filter = ?',
      whereArgs: [group, subject ?? 0],
    );
    return rows.isEmpty ? 5 : rows.single['lesson_limit'] as int?;
  }

  Future<void> saveLessonLimit(int group, int? subject, int? limit) =>
      _db.insert('journal_preferences', {
        'group_id': group,
        'subject_filter': subject ?? 0,
        'lesson_limit': limit,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<JournalSheet> journal({
    required int groupId,
    int? subjectId,
    required DateTime anchor,
    int? limit,
    int? focusLessonId,
    DateRange? dates,
  }) => _db.transaction((db) async {
    final config = await _calendar(db, anchor);
    final range = dates ?? config.year;
    await _generate(db, range);
    final lessons = await _lessons(
      db,
      range,
      config,
      groupId: groupId,
      subjectId: subjectId,
    );
    final held = lessons
        .where(
          (lesson) =>
              lesson.status == LessonStatus.held &&
              !lesson.date.isAfter(dayOnly(anchor)),
        )
        .toList();
    final nearest = lessons
        .where(
          (lesson) =>
              !lesson.canceled &&
              lesson.status == LessonStatus.planned &&
              !lesson.date.isBefore(dayOnly(anchor)),
        )
        .firstOrNull;
    var visible = limit == null
        ? lessons
        : held.skip(held.length > limit ? held.length - limit : 0).toList();
    if (focusLessonId != null &&
        !visible.any((lesson) => lesson.id == focusLessonId)) {
      final focus = lessons
          .where((lesson) => lesson.id == focusLessonId)
          .firstOrNull;
      if (focus != null)
        visible = [...visible, focus]
          ..sort((a, b) {
            final compare = a.date.compareTo(b.date);
            return compare != 0
                ? compare
                : a.time.start.compareTo(b.time.start);
          });
    }
    final members = await _members(db, groupId);
    final entries = await _entries(
      db,
      groupId,
      range,
      visible.map((lesson) => lesson.id).toSet(),
    );
    return JournalSheet(
      members,
      visible,
      entries,
      await _groups(db, groupId: groupId),
      nearest,
    );
  });

  Future<JournalMember?> memberForStudent(int groupId, int studentId) async =>
      (await _members(_db, groupId))
          .where(
            (member) => member.studentId == studentId && member.left == null,
          )
          .firstOrNull;

  Future<List<JournalMember>> _members(DatabaseExecutor db, int groupId) async {
    final rows = await db.rawQuery(
      '''
      SELECT m.id AS membership_id, m.joined_on, m.left_on, s.*
      FROM memberships m JOIN students s ON s.id = m.student_id
      WHERE m.group_id = ?
      ORDER BY s.last_name, s.first_name, m.id
    ''',
      [groupId],
    );
    return rows
        .map(
          (row) => JournalMember(
            row['membership_id'] as int,
            row['id'] as int,
            [
              row['last_name'],
              row['first_name'],
              row['middle_name'],
            ].where((part) => part != '').join(' '),
            row['note'] as String,
            DateTime.tryParse(row['joined_on'] as String? ?? ''),
            DateTime.tryParse(row['left_on'] as String? ?? ''),
          ),
        )
        .toList();
  }

  Future<Map<(int, int), JournalEntry>> _entries(
    DatabaseExecutor db,
    int group,
    DateRange range,
    Set<int> lessonIds,
  ) async {
    if (lessonIds.isEmpty) return {};
    const filter = '''
      JOIN memberships m ON m.id = item.membership_id
      JOIN lessons l ON l.id = item.lesson_id
      WHERE m.group_id = ? AND l.lesson_date BETWEEN ? AND ?
    ''';
    final args = [group, dateKey(range.start), dateKey(range.end)];
    final grades = <(int, int), List<Grade>>{};
    for (final row in await db.rawQuery(
      'SELECT item.* FROM grades item $filter ORDER BY item.position',
      args,
    )) {
      if (!lessonIds.contains(row['lesson_id'])) continue;
      grades
          .putIfAbsent(_entryKey(row), () => [])
          .add(
            Grade(
              row['value'] as int,
              row['scale'] as int,
              comment: row['comment'] as String,
            ),
          );
    }
    return {
      for (final row in await db.rawQuery(
        'SELECT item.* FROM journal_entries item $filter',
        args,
      ))
        if (lessonIds.contains(row['lesson_id']))
          _entryKey(row): JournalEntry(
            grades: List.unmodifiable(grades[_entryKey(row)] ?? []),
            absent: row['absent'] == 1,
            mark: LessonMark.values.byName(row['mark'] as String),
            text: row['custom_text'] as String,
            question: QuestionStatus.values.byName(row['question'] as String),
            questionText: row['question_text'] as String,
            comment: row['comment'] as String,
          ),
    };
  }

  Future<void> saveEntry(
    int lessonId,
    int memberId,
    JournalEntry entry, {
    bool markHeld = false,
  }) => _db.transaction((db) async {
    if (entry.grades.length > 2 || (entry.absent && entry.grades.isNotEmpty)) {
      throw ArgumentError('Invalid attendance and grade combination');
    }
    final matching = await db.rawQuery(
      '''
          SELECT l.status, l.lesson_date, l.overridden FROM lessons l JOIN lesson_groups lg ON lg.lesson_id = l.id
          JOIN group_subjects gs ON gs.id = lg.group_subject_id
          JOIN memberships m ON m.group_id = gs.group_id
          WHERE l.id = ? AND m.id = ? AND l.status <> 'canceled'
            AND (m.joined_on IS NULL OR m.joined_on <= l.lesson_date)
            AND (m.left_on IS NULL OR m.left_on >= l.lesson_date)
        ''',
      [lessonId, memberId],
    );
    final row = matching.firstOrNull;
    if (row == null || (!markHeld && row['status'] != 'held')) {
      throw StateError('The student or lesson is ineligible');
    }
    final date = DateTime.parse(row['lesson_date'] as String);
    if (date.isAfter(dayOnly(schoolNow())) ||
        (row['status'] == 'planned' &&
            row['overridden'] == 0 &&
            _holiday(date, await _calendar(db, date)) != null)) {
      throw StateError('The lesson is unavailable for entry');
    }
    if (markHeld) {
      await db.update(
        'lessons',
        {'status': 'held'},
        where: 'id = ?',
        whereArgs: [lessonId],
      );
    }
    await _writeEntry(db, lessonId, memberId, entry);
  });

  Future<void> undoEntry(
    int lessonId,
    int memberId,
    JournalEntry previous, {
    required bool restorePlanned,
  }) => _db.transaction((db) async {
    await _writeEntry(db, lessonId, memberId, previous);
    if (restorePlanned) {
      await db.rawUpdate(
        '''
            UPDATE lessons SET status = 'planned' WHERE id = ? AND status = 'held'
              AND NOT EXISTS (SELECT 1 FROM journal_entries WHERE lesson_id = lessons.id)
          ''',
        [lessonId],
      );
    }
  });

  Future<void> _writeEntry(
    DatabaseExecutor db,
    int lessonId,
    int memberId,
    JournalEntry entry,
  ) async {
    const where = 'lesson_id = ? AND membership_id = ?';
    final args = [lessonId, memberId];
    if (entry.isEmpty) {
      await db.delete('journal_entries', where: where, whereArgs: args);
      return;
    }
    await db.insert('journal_entries', {
      'lesson_id': lessonId,
      'membership_id': memberId,
      'absent': entry.absent ? 1 : 0,
      'mark': entry.mark.name,
      'custom_text': entry.text.trim(),
      'question': entry.question.name,
      'question_text': entry.questionText.trim(),
      'comment': entry.comment.trim(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    for (final (index, grade) in entry.grades.indexed) {
      await db.insert('grades', {
        'lesson_id': lessonId,
        'membership_id': memberId,
        'position': index + 1,
        'value': grade.value,
        'scale': grade.scale,
        'comment': grade.comment.trim(),
      });
    }
  }

  Future<void> _requireCompatibleGroups(
    DatabaseExecutor db,
    Set<int> ids,
  ) async {
    final groups = (await _groups(
      db,
    )).where((group) => ids.contains(group.id)).toList();
    if (ids.isEmpty ||
        groups.length != ids.length ||
        groups.map((group) => group.isDemo).toSet().length > 1 ||
        groups.map((group) => group.subjectId).toSet().length > 1) {
      throw ArgumentError('Select groups for a single subject');
    }
  }

  Future<void> _bindLesson(DatabaseExecutor db, int id, Set<int> groups) async {
    final batch = db.batch();
    for (final group in groups) {
      batch.insert('lesson_groups', {
        'lesson_id': id,
        'group_subject_id': group,
      });
    }
    await batch.commit(noResult: true);
  }

  static (int, int) _entryKey(_Row row) =>
      (row['lesson_id'] as int, row['membership_id'] as int);

  static void _validateRange(DateRange range) {
    if (dayOnly(range.end).isBefore(dayOnly(range.start)))
      throw ArgumentError('Invalid date range');
  }

  static DateRange _range(_Row row) => DateRange(
    DateTime.parse(row['starts_on'] as String),
    DateTime.parse(row['ends_on'] as String),
  );

  static _Row _rangeValues(DateRange range) => {
    'starts_on': dateKey(range.start),
    'ends_on': dateKey(range.end),
  };

  static LessonTime _time(_Row row) => LessonTime(
    row['number'] as int,
    row['start_minute'] as int,
    row['end_minute'] as int,
  );

  static _Row _timeValues(LessonTime time) => {
    'number': time.number,
    'start_minute': time.start,
    'end_minute': time.end,
  };
}
