import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/student_summary.dart';
import 'package:teacher_journal/data/teaching_models.dart';
import 'package:teacher_journal/data/teaching_repository.dart';

void main() {
  late Directory directory;
  late String file;
  late Database database;
  late JournalRepository catalog;
  late TeachingRepository teaching;
  final may = DateTime(2026, 5, 1);
  final august = DateTime(2026, 8, 31);
  final window = DateRange(may, august);

  setUp(() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp('teaching_repository_');
    file = path.join(directory.path, 'journal.db');
    database = await openJournalDatabase(
      factory: databaseFactoryFfi,
      databasePath: file,
      schemaVersion: 1,
    );
    catalog = JournalRepository(database);
  });

  tearDown(() async {
    if (database.isOpen) await database.close();
    await directory.delete(recursive: true);
  });

  Future<void> upgrade() async {
    await database.close();
    database = await openJournalDatabase(
      factory: databaseFactoryFfi,
      databasePath: file,
    );
    catalog = JournalRepository(database);
    teaching = catalog.teaching;
  }

  Future<(int, TeachingGroup, JournalMember)> enroll() async {
    final groupId = await catalog.saveGroup(name: '11 Б');
    await catalog.saveSubject(name: 'Физика', groupId: groupId);
    await catalog.saveStudent(
      groupId: groupId,
      lastName: 'Ҷӯраев',
      firstName: 'Ҷамшед',
      middleName: '',
      note: 'Ёддошт',
    );
    final pairing = (await teaching.availableGroups()).single;
    final sheet = await teaching.journal(groupId: groupId, anchor: may);
    return (groupId, pairing, sheet.members.single);
  }

  test(
    'adds the current schema while preserving identifiers, demo records and settings',
    () async {
      final groupId = await catalog.saveGroup(name: '10 Б');
      final subjectId = await catalog.saveSubject(
        name: 'Забони тоҷикӣ',
        groupId: groupId,
      );
      final studentId = await catalog.saveStudent(
        groupId: groupId,
        lastName: 'Раҳимзода',
        firstName: 'Меҳрона',
        middleName: '',
        note: 'Санҷиш',
      );
      await catalog.setSetting('language', 'tg');
      await catalog.addDemo();
      await upgrade();
      final data = await catalog.read();
      expect(await database.getVersion(), journalSchemaVersion);
      expect(data.settings.language, 'tg');
      expect(data.hasDemo, isTrue);
      expect(data.rosters[groupId]!.students.single.id, studentId);
      expect(data.rosters[groupId]!.students.single.note, 'Санҷиш');
      expect(data.rosters[groupId]!.subjectIds, {subjectId});
      expect(await database.rawQuery('PRAGMA foreign_key_check'), isEmpty);
      expect((await teaching.calendar(may)).days, {1, 2, 3, 4, 5, 6});
    },
  );

  test(
    'recurrences, holidays, independent slots, versioned edits and a moved grade',
    () async {
      await upgrade();
      final (group, pairing, member) = await enroll();
      const first = LessonTime(1, 480, 525);
      const second = LessonTime(2, 535, 580);
      await teaching.saveRule(
        weekday: 1,
        range: window,
        time: first,
        room: '',
        groupSubjects: {pairing.id},
      );
      await teaching.saveRule(
        weekday: 1,
        range: window,
        time: second,
        room: '',
        groupSubjects: {pairing.id},
      );
      final holiday = DateTime(2026, 5, 11);
      await teaching.saveException(DateRange(holiday, holiday), 'Праздник');
      final mayLessons = await teaching.lessons(
        DateRange(may, DateTime(2026, 5, 31)),
      );
      final missed = mayLessons
          .where((lesson) => lesson.date == holiday)
          .toList();
      expect(missed.map((lesson) => lesson.holiday), everyElement('Праздник'));
      await expectLater(
        teaching.setStatus(missed.first.id, LessonStatus.held),
        throwsStateError,
      );

      final completed = mayLessons.where((lesson) => !lesson.canceled).toList();
      for (final lesson in completed) {
        await teaching.setStatus(lesson.id, LessonStatus.held);
      }
      expect(completed.first.date, completed[1].date);
      expect(completed.first.id, isNot(completed[1].id));
      await teaching.saveEntry(
        completed.first.id,
        member.id,
        const JournalEntry(grades: [Grade(5, 5)]),
      );
      await teaching.saveEntry(
        completed[1].id,
        member.id,
        const JournalEntry(grades: [Grade(4, 5)]),
      );
      final moved = DateTime(2026, 5, 5);
      await teaching.moveLesson(completed.first.id, moved, first, '203');
      final rule = (await teaching.rules(window)).first;
      await teaching.saveRule(
        weekday: 2,
        range: DateRange(DateTime(2026, 6, 1), august),
        time: first,
        room: '204',
        groupSubjects: {pairing.id},
        previousId: rule.id,
      );
      final sheet = await teaching.journal(
        groupId: group,
        anchor: DateTime(2026, 5, 31),
        limit: 5,
      );
      expect(sheet.lessons, hasLength(5));
      final movedLesson = sheet.lessons.singleWhere(
        (lesson) => lesson.id == completed.first.id,
      );
      expect(movedLesson.date, moved);
      expect(movedLesson.originalDate, DateTime(2026, 5, 4));
      expect(
        sheet.entries[(movedLesson.id, member.id)]!.grades.single.value,
        5,
      );
      final full = await teaching.journal(
        groupId: group,
        anchor: DateTime(2026, 5, 31),
        limit: 10,
      );
      expect(
        full.entries[(completed[1].id, member.id)]!.grades.single.value,
        4,
      );
      final june = await teaching.lessons(
        DateRange(DateTime(2026, 6, 1), DateTime(2026, 6, 3)),
      );
      expect(
        june.where((lesson) => lesson.time.number == 1).single.date,
        DateTime(2026, 6, 2),
      );
      await teaching.setStatus(movedLesson.id, LessonStatus.canceled);
      expect(
        (await teaching.journal(
          groupId: group,
          anchor: DateTime(2026, 5, 31),
          limit: 10,
        )).lessons.map((lesson) => lesson.id),
        isNot(contains(movedLesson.id)),
      );
      await teaching.setStatus(movedLesson.id, LessonStatus.planned);
      final restored = await teaching.journal(
        groupId: group,
        anchor: DateTime(2026, 5, 31),
      );
      expect(
        restored.lessons
            .singleWhere((lesson) => lesson.id == movedLesson.id)
            .status,
        LessonStatus.held,
      );
      expect(
        restored.entries[(movedLesson.id, member.id)]!.grades.single.value,
        5,
      );
    },
  );

  test(
    'preserves scales, remarks and open questions, and counts held eligible lessons only',
    () async {
      await upgrade();
      final (group, pairing, member) = await enroll();
      const time = LessonTime(1, 480, 525);
      final days = [
        4,
        5,
        6,
        7,
        8,
      ].map((day) => DateTime(2026, 5, day)).toList();
      final lessons = [
        for (final date in days)
          await teaching.addLesson(date, time, '', {pairing.id}),
      ];
      await teaching.saveEntry(
        lessons[0],
        member.id,
        const JournalEntry(
          grades: [
            Grade(4, 5, comment: 'Устно'),
            Grade(100, 100),
          ],
          mark: LessonMark.plus,
          question: QuestionStatus.open,
          questionText: 'Қоида?',
          comment: 'Хуб',
        ),
        markHeld: true,
      );
      await teaching.saveEntry(
        lessons[1],
        member.id,
        const JournalEntry(absent: true),
        markHeld: true,
      );
      await teaching.saveEntry(
        lessons[2],
        member.id,
        const JournalEntry(mark: LessonMark.text, text: 'Зачёт'),
        markHeld: true,
      );
      await teaching.setStatus(lessons[3], LessonStatus.canceled);
      await teaching.saveScale(pairing.id, 100);
      await teaching.saveLessonLimit(group, pairing.subjectId, 2);
      expect(await teaching.lessonLimit(group, pairing.subjectId), 2);
      expect(await teaching.lessonLimit(group, null), 5);

      final sheet = await teaching.journal(
        groupId: group,
        anchor: days.last,
        limit: null,
      );
      final summary = StudentSummary.fromSheet(sheet, member, days.last);
      expect(summary.averages, {5: 4.0, 100: 100.0});
      expect((summary.attended, summary.held, summary.missed), (2, 3, 1));
      final grades = sheet.entries[(lessons[0], member.id)]!;
      expect(grades.hasComment, isTrue);
      expect(grades.label('н'), '4 / 100 • +');
      expect(grades.questionText, 'Қоида?');
      await expectLater(
        teaching.saveEntry(
          lessons[0],
          member.id,
          const JournalEntry(absent: true, grades: [Grade(4, 5)]),
        ),
        throwsArgumentError,
      );
      await expectLater(
        teaching.saveEntry(
          lessons[0],
          member.id,
          const JournalEntry(grades: [Grade(101, 100)]),
        ),
        throwsA(isA<DatabaseException>()),
      );
      final unchanged = await teaching.journal(
        groupId: group,
        anchor: days.last,
      );
      expect(unchanged.entries[(lessons[0], member.id)]?.grades.length, 2);

      await teaching.undoEntry(
        lessons[2],
        member.id,
        const JournalEntry(),
        restorePlanned: true,
      );
      final afterUndo = await teaching.journal(
        groupId: group,
        anchor: days.last,
        limit: 2,
      );
      expect(afterUndo.lessons.map((lesson) => lesson.id), [
        lessons[0],
        lessons[1],
      ]);
    },
  );

  test(
    'agenda finds the next scheduled lesson beyond a month and skips a holiday',
    () async {
      await upgrade();
      final (_, pairing, _) = await enroll();
      final starts = DateTime(2026, 7, 6);
      await teaching.saveRule(
        weekday: DateTime.monday,
        range: DateRange(starts, august),
        time: const LessonTime(1, 480, 525),
        room: '',
        groupSubjects: {pairing.id},
      );
      await teaching.saveException(DateRange(starts, starts), 'Holiday');
      final (today, next) = await teaching.agenda(may);
      expect(today, isEmpty);
      expect(next?.date, shiftDay(starts, 7));
      expect(next?.groups.single.id, pairing.id);
    },
  );

  test('a shared lesson keeps group rosters distinct', () async {
    await upgrade();
    final (first, pairing, member) = await enroll();
    final second = await catalog.saveGroup(name: '11 В');
    await catalog.setSubjects(second, {pairing.subjectId});
    final secondPairing = (await teaching.availableGroups()).singleWhere(
      (item) => item.groupId == second,
    );
    final date = DateTime(2026, 5, 5);
    final id = await teaching.addLesson(
      date,
      const LessonTime(1, 480, 525),
      '',
      {pairing.id, secondPairing.id},
    );
    await teaching.saveEntry(
      id,
      member.id,
      const JournalEntry(mark: LessonMark.minus),
      markHeld: true,
    );
    final other = await teaching.journal(
      groupId: second,
      anchor: date,
      limit: 5,
    );
    expect(other.lessons.single.id, id);
    expect(other.members, isEmpty);
    expect(other.entries, isEmpty);
    expect(
      (await teaching.journal(
        groupId: first,
        anchor: date,
        limit: 5,
      )).entries.values.single.mark,
      LessonMark.minus,
    );
  });
}
