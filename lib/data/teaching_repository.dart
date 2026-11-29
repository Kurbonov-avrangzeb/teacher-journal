import 'name_order.dart';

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

  Future<List<TeachingGroup>> subjectsForGroup(int groupId) =>
      _groups(_db, groupId: groupId);

  Future<List<TeachingGroup>> _groups(
    DatabaseExecutor db, {
    bool activeOnly = false,
    int? groupId,
  }) async {
    final rows = await db.rawQuery(
      '''
      SELECT gs.id, gs.group_id, gs.subject_id, gs.default_grade_scale,
             g.name AS group_name, s.name AS subject_name, g.is_demo,
             (gs.active = 1 AND g.archived_on IS NULL AND s.archived_on IS NULL) AS is_active
      FROM group_subjects gs JOIN groups g ON g.id = gs.group_id
      JOIN subjects s ON s.id = gs.subject_id
      WHERE 1 = 1
      ${activeOnly ? 'AND gs.active = 1 AND g.archived_on IS NULL AND s.archived_on IS NULL' : ''}
      ${groupId != null ? 'AND gs.group_id = ?' : ''}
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
            isActive: row['is_active'] == 1,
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

  Future<List<ScheduleRule>> rules(
    DateRange range, {
    int? groupId,
    int? subjectId,
  }) async {
    final rows = await _db.query(
      'schedule_rules',
      where: 'starts_on <= ? AND ends_on >= ? AND ends_on >= starts_on',
      whereArgs: [dateKey(range.end), dateKey(range.start)],
      orderBy: 'weekday, start_minute, starts_on',
    );
    final bindings = await _db.query('schedule_groups');
    final groups = {for (final group in await _groups(_db)) group.id: group};
    return rows
        .map((row) {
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
        })
        .where(
          (rule) => rule.groups.any(
            (group) =>
                (groupId == null || group.groupId == groupId) &&
                (subjectId == null || group.subjectId == subjectId),
          ),
        )
        .toList();
  }

  Future<void> saveRule({
    required int weekday,
    required DateRange range,
    required LessonTime time,
    required String room,
    required Set<int> groupSubjects,
    int? previousId,
    Set<int> additionalWeekdays = const {},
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
          AND NOT EXISTS (SELECT 1 FROM lesson_topics WHERE lesson_id = lessons.id)
      ''',
        [previousId, start],
      );
    }
    if (previousId != null && additionalWeekdays.isNotEmpty) {
      throw ArgumentError('Edit one existing weekday at a time');
    }
    for (final day in {weekday, ...additionalWeekdays}) {
      final id = await db.insert('schedule_rules', {
        'series_id': series,
        'weekday': day,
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
    }
  });

  Future<int> _series(DatabaseExecutor db, int rule) async {
    final row = (await db.query(
      'schedule_rules',
      where: 'id = ?',
      whereArgs: [rule],
    )).single;
    return (row['series_id'] as int?) ?? rule;
  }

  static const _seriesLessons = '''
    SELECT l.id FROM lessons l JOIN schedule_rules r ON r.id = l.rule_id
    WHERE COALESCE(r.series_id, r.id) = ?
  ''';

  Future<bool> ruleHasHistory(int rule) async {
    final root = await _series(_db, rule);
    return _hasLessonHistory('l.id IN ($_seriesLessons)', root);
  }

  Future<bool> lessonHasHistory(int id) => _hasLessonHistory('l.id = ?', id);

  Future<bool> _hasLessonHistory(String selector, int id) async =>
      (await _db.rawQuery(
        '''
        SELECT 1 FROM lessons l WHERE $selector AND (
          l.lesson_date < ? OR l.original_date < ? OR l.status <> 'planned' OR l.archived_on IS NOT NULL
          OR EXISTS (SELECT 1 FROM journal_entries e WHERE e.lesson_id = l.id)
          OR EXISTS (SELECT 1 FROM lesson_topics t WHERE t.lesson_id = l.id)
        ) LIMIT 1
      ''',
        [id, dateKey(schoolNow()), dateKey(schoolNow())],
      )).isNotEmpty;

  Future<void> stopRule(int rule, DateTime effective) =>
      _db.transaction((db) async {
        if (dayOnly(effective).isBefore(dayOnly(schoolNow()))) {
          throw ArgumentError('The stop date must be today or later');
        }
        final root = await _series(db, rule);
        final day = dateKey(effective);
        await db.rawUpdate(
          '''
      UPDATE schedule_rules SET ends_on = ?
      WHERE COALESCE(series_id, id) = ? AND ends_on >= ?
    ''',
          [dateKey(shiftDay(effective, -1)), root, day],
        );
        await db.rawDelete(
          '''
      DELETE FROM lessons WHERE id IN ($_seriesLessons)
      AND original_date >= ? AND lesson_date >= ? AND status = 'planned'
      AND archived_on IS NULL
      AND NOT EXISTS (SELECT 1 FROM journal_entries WHERE lesson_id = lessons.id)
          AND NOT EXISTS (SELECT 1 FROM lesson_topics WHERE lesson_id = lessons.id)
    ''',
          [root, day, day],
        );
      });

  Future<void> deleteRule(int rule) => _db.transaction((db) async {
    final root = await _series(db, rule);
    await db.rawDelete(
      'DELETE FROM journal_entries WHERE lesson_id IN ($_seriesLessons)',
      [root],
    );
    await db.rawDelete('DELETE FROM lessons WHERE id IN ($_seriesLessons)', [
      root,
    ]);
    await db.rawDelete(
      '''
      DELETE FROM schedule_groups WHERE rule_id IN (
        SELECT id FROM schedule_rules WHERE COALESCE(series_id, id) = ?
      )
    ''',
      [root],
    );
    await db.rawDelete(
      'DELETE FROM schedule_rules WHERE COALESCE(series_id, id) = ?',
      [root],
    );
  });

  Future<void> archiveLesson(int id) async {
    await _db.update(
      'lessons',
      {'archived_on': dateKey(schoolNow())},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> unarchiveLesson(int id) async {
    await _db.update(
      'lessons',
      {'archived_on': null},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteLesson(int id) => _db.transaction((db) async {
    final row = (await db.query(
      'lessons',
      where: 'id = ?',
      whereArgs: [id],
    )).single;
    final rule = row['rule_id'] as int?;
    if (rule != null) {
      await db.insert('skipped_occurrences', {
        'series_id': await _series(db, rule),
        'original_date': row['original_date'],
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await db.delete('journal_entries', where: 'lesson_id = ?', whereArgs: [id]);
    await db.delete('lessons', where: 'id = ?', whereArgs: [id]);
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

  Future<void> editOneOff(
    int id,
    DateTime date,
    LessonTime time,
    String room,
    Set<int> groupSubjects,
  ) => _db.transaction((db) async {
    final row = (await db.query(
      'lessons',
      where: 'id = ?',
      whereArgs: [id],
    )).single;
    final entries = await db.query(
      'journal_entries',
      columns: ['lesson_id'],
      where: 'lesson_id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (row['rule_id'] != null ||
        row['status'] != 'planned' ||
        row['archived_on'] != null ||
        (row['lesson_date'] as String).compareTo(dateKey(schoolNow())) < 0 ||
        entries.isNotEmpty) {
      throw StateError('Only an upcoming one-time lesson can be reassigned');
    }
    await _requireCompatibleGroups(db, groupSubjects);
    await _updateLesson(db, id, date, time, room);
    await db.delete('lesson_groups', where: 'lesson_id = ?', whereArgs: [id]);
    await _bindLesson(db, id, groupSubjects);
  });

  Future<void> moveLesson(
    int id,
    DateTime date,
    LessonTime time,
    String room,
  ) => _updateLesson(_db, id, date, time, room);

  Future<void> _updateLesson(
    DatabaseExecutor db,
    int id,
    DateTime date,
    LessonTime time,
    String room,
  ) async {
    await db.update(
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
                  !lesson.archived &&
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
    final bindings = await db.rawQuery('''
      SELECT sg.*, g.archived_on AS group_archived, s.archived_on AS subject_archived
      FROM schedule_groups sg JOIN group_subjects gs ON gs.id = sg.group_subject_id
      JOIN groups g ON g.id = gs.group_id JOIN subjects s ON s.id = gs.subject_id
    ''');
    final skipped = await db.query(
      'skipped_occurrences',
      where: 'original_date BETWEEN ? AND ?',
      whereArgs: [start, end],
    );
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
      for (final row in skipped) (row['series_id'], row['original_date']),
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
      for (
        var day = shiftDay(first, offset);
        !day.isAfter(last);
        day = shiftDay(day, 7)
      ) {
        final date = dateKey(day);
        final groups = bindings
            .where(
              (bind) =>
                  bind['rule_id'] == rule &&
                  [bind['group_archived'], bind['subject_archived']]
                      .whereType<String>()
                      .every((archived) => date.compareTo(archived) < 0),
            )
            .map((bind) => bind['group_subject_id'] as int)
            .toSet();
        if (groups.isEmpty || !known.add((series, date))) continue;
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
      SELECT l.*, t.topic, t.homework, t.due_on FROM lessons l
      LEFT JOIN lesson_topics t ON t.lesson_id = l.id WHERE l.lesson_date BETWEEN ? AND ?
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
      JOIN group_subjects gs ON gs.id = lg.group_subject_id
      JOIN groups g ON g.id = gs.group_id JOIN subjects s ON s.id = gs.subject_id
      WHERE l.lesson_date BETWEEN ? AND ?
        AND (l.status <> 'planned' OR l.archived_on IS NOT NULL
          OR EXISTS (SELECT 1 FROM journal_entries e WHERE e.lesson_id = l.id)
          OR ((g.archived_on IS NULL OR l.lesson_date < g.archived_on)
            AND (s.archived_on IS NULL OR l.lesson_date < s.archived_on)))
    ''',
      [from, to],
    );
    for (final row in links) {
      byLesson
          .putIfAbsent(row['lesson_id'] as int, () => [])
          .add(groupById[row['group_subject_id']]!);
    }
    return rows
        .map((row) {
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
            archived: row['archived_on'] != null,
            details: LessonDetails(
              topic: row['topic'] as String? ?? '',
              homework: row['homework'] as String? ?? '',
              dueOn: DateTime.tryParse(row['due_on'] as String? ?? ''),
            ),
            groups: byLesson[row['id']] ?? const [],
            holiday: status == LessonStatus.planned && row['overridden'] == 0
                ? _holiday(date, config)
                : null,
          );
        })
        .where(
          (lesson) => lesson.groups.any(
            (group) =>
                (groupId == null || group.groupId == groupId) &&
                (subjectId == null || group.subjectId == subjectId),
          ),
        )
        .toList();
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
              !lesson.archived &&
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
      (await _members(
        _db,
        groupId,
      )).where((member) => member.studentId == studentId).lastOrNull;

  Future<List<JournalMember>> _members(DatabaseExecutor db, int groupId) async {
    final rows = await db.rawQuery(
      '''
      SELECT m.id AS membership_id, m.joined_on, m.left_on, s.id, s.last_name, s.first_name, s.middle_name, s.note
      FROM memberships m JOIN students s ON s.id = m.student_id
      WHERE m.group_id = ?
    ''',
      [groupId],
    );
    return ([...rows]
          ..sort((a, b) => compareStudentRows(a, b, 'membership_id')))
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
      'SELECT item.*, (SELECT weight FROM work_types WHERE id = item.work_type_id) AS weight FROM grades item $filter ORDER BY item.position',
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
              workType: row['work_type_id'] as String?,
              weight: row['weight'] as int? ?? 1,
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

  Future<List<(int, DateTime, String)>> findLessonTopics(String query) async {
    String normalize(String value) =>
        value.toLowerCase().replaceAll('ё', 'е').trim();
    final needle = normalize(query);
    final rows = await _db.rawQuery("""
      SELECT l.id, l.lesson_date, t.topic FROM lesson_topics t JOIN lessons l ON l.id = t.lesson_id
      WHERE t.topic <> ''
      ORDER BY l.lesson_date DESC, l.start_minute DESC, l.id DESC
    """);
    return rows
        .where((row) => normalize(row['topic'] as String).contains(needle))
        .take(50)
        .map(
          (row) => (
            row['id'] as int,
            DateTime.parse(row['lesson_date'] as String),
            row['topic'] as String,
          ),
        )
        .toList();
  }

  Future<void> saveLessonDetails(int lessonId, LessonDetails details) async {
    if (details.isEmpty) {
      await _db.delete(
        'lesson_topics',
        where: 'lesson_id = ?',
        whereArgs: [lessonId],
      );
      return;
    }
    await _db.insert('lesson_topics', {
      'lesson_id': lessonId,
      'topic': details.topic.trim(),
      'homework': details.homework.trim(),
      'due_on': details.dueOn == null ? null : dateKey(details.dueOn!),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> previousTopic(int lessonId) async {
    final rows = await _db.rawQuery(
      """
      SELECT t.topic FROM lesson_topics t JOIN lessons l ON l.id = t.lesson_id
      JOIN lessons current ON current.id = ?
      WHERE t.topic <> '' AND l.status = 'held' AND
        (l.lesson_date, l.start_minute) < (current.lesson_date, current.start_minute)
        AND EXISTS (SELECT 1 FROM lesson_groups previous
          JOIN lesson_groups target ON target.group_subject_id = previous.group_subject_id
          WHERE previous.lesson_id = l.id AND target.lesson_id = current.id)
      ORDER BY l.lesson_date DESC, l.start_minute DESC, l.id DESC LIMIT 1
    """,
      [lessonId],
    );
    return rows.firstOrNull?['topic'] as String?;
  }

  Future<void> saveEntry(
    int lessonId,
    int memberId,
    JournalEntry entry, {
    bool markHeld = false,
  }) => _db.transaction(
    (db) => _saveEntry(db, lessonId, memberId, entry, markHeld: markHeld),
  );

  Future<void> _saveEntry(
    DatabaseExecutor db,
    int lessonId,
    int memberId,
    JournalEntry entry, {
    required bool markHeld,
  }) async {
    if (entry.grades.length > 2 || (entry.absent && entry.grades.isNotEmpty)) {
      throw ArgumentError('Invalid attendance and grade combination');
    }
    final matching = await db.rawQuery(
      '''
          SELECT l.status, l.lesson_date, l.overridden FROM lessons l JOIN lesson_groups lg ON lg.lesson_id = l.id
          JOIN group_subjects gs ON gs.id = lg.group_subject_id
          JOIN memberships m ON m.group_id = gs.group_id
          WHERE l.id = ? AND m.id = ? AND l.status <> 'canceled' AND l.archived_on IS NULL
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
  }

  Future<void> saveLessonEntries(
    int lessonId,
    Map<int, JournalEntry> entries,
  ) => _db.transaction((db) async {
    await _requireMarkableLesson(db, lessonId);
    await db.update(
      'lessons',
      {'status': 'held'},
      where: 'id = ?',
      whereArgs: [lessonId],
    );
    for (final item in entries.entries) {
      await _saveEntry(db, lessonId, item.key, item.value, markHeld: false);
    }
  });

  Future<void> undoLessonEntries(
    int lessonId,
    Map<int, JournalEntry> previous, {
    required bool restorePlanned,
  }) => _db.transaction((db) async {
    await _requireMarkableLesson(db, lessonId);
    for (final item in previous.entries) {
      await _saveEntry(db, lessonId, item.key, item.value, markHeld: false);
    }
    if (restorePlanned) {
      await db.rawUpdate(
        """
            UPDATE lessons SET status = 'planned' WHERE id = ?
              AND NOT EXISTS (SELECT 1 FROM journal_entries WHERE lesson_id = lessons.id)
          """,
        [lessonId],
      );
    }
  });

  Future<void> _requireMarkableLesson(DatabaseExecutor db, int id) async {
    final lesson = (await db.query(
      'lessons',
      where: 'id = ?',
      whereArgs: [id],
    )).single;
    final date = DateTime.parse(lesson['lesson_date'] as String);
    if (lesson['status'] == 'canceled' ||
        lesson['archived_on'] != null ||
        date.isAfter(dayOnly(schoolNow())) ||
        (lesson['status'] == 'planned' &&
            lesson['overridden'] == 0 &&
            _holiday(date, await _calendar(db, date)) != null)) {
      throw StateError('The lesson is unavailable for entry');
    }
  }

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
        'work_type_id': grade.workType,
      });
    }
  }

  Future<void> _requireCompatibleGroups(
    DatabaseExecutor db,
    Set<int> ids,
  ) async {
    final groups = (await _groups(
      db,
      activeOnly: true,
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
