import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/record_management.dart';
import 'package:teacher_journal/data/student_photo.dart';
import 'package:teacher_journal/data/teaching_models.dart';

void main() {
  late Database database;
  late JournalRepository catalog;
  const time = LessonTime(1, 480, 525);
  final today = dayOnly(schoolNow());
  final past = shiftDay(today, -14 - (today.weekday - DateTime.monday));
  final future = shiftDay(today, 14);

  setUp(() async {
    sqfliteFfiInit();
    database = await openJournalDatabase(
      factory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    catalog = JournalRepository(database);
  });
  tearDown(() => database.close());

  Future<(int, int, int, TeachingGroup, JournalMember)> create(
    String name,
  ) async {
    final group = await catalog.saveGroup(name: name);
    final subject = await catalog.saveSubject(
      groupId: group,
      name: 'Математика $name',
    );
    final student = await catalog.saveStudent(
      groupId: group,
      lastName: 'Учебный',
      firstName: name,
      middleName: '',
      note: '',
    );
    final pair = (await catalog.teaching.availableGroups()).singleWhere(
      (pair) => pair.groupId == group,
    );
    return (
      group,
      subject,
      student,
      pair,
      (await catalog.teaching.memberForStudent(group, student))!,
    );
  }

  test(
    'canceling membership, archiving a student, subject and group preserve grades',
    () async {
      final (group, subject, student, pair, member) = await create('7 А');
      final held = await catalog.teaching.addLesson(past, time, '', {pair.id});
      final planned = await catalog.teaching.addLesson(future, time, '', {
        pair.id,
      });
      await catalog.teaching.saveEntry(
        held,
        member.id,
        const JournalEntry(grades: [Grade(5, 5)]),
        markHeld: true,
      );
      for (final (kind, id) in [
        (CatalogRecord.group, group),
        (CatalogRecord.student, student),
        (CatalogRecord.subject, subject),
      ]) {
        expect(await catalog.management.hasHistory(kind, id), isTrue);
      }
      await catalog.management.removeFromGroup(group, student);
      expect(
        (await catalog.read()).rosters[group]!.students.single.left,
        isTrue,
      );
      expect((await catalog.read()).students.single.archived, isFalse);
      expect(
        (await catalog.teaching.memberForStudent(group, student))?.id,
        member.id,
      );

      await catalog.management.archive(CatalogRecord.student, student);
      await catalog.management.archive(CatalogRecord.subject, subject);
      await catalog.management.archive(CatalogRecord.group, group);
      final snapshot = await catalog.read();
      expect(snapshot.groups.single.archived, isTrue);
      expect(snapshot.subjects.single.archived, isTrue);
      expect(snapshot.students.single.archived, isTrue);
      expect(await catalog.teaching.availableGroups(), isEmpty);
      final sheet = await catalog.teaching.journal(
        groupId: group,
        anchor: past,
        dates: DateRange(past, future),
      );
      expect(sheet.lessons.map((item) => item.id), [held]);
      expect(sheet.entries[(held, member.id)]?.grades.single.value, 5);
      expect(
        (await database.query(
          'lessons',
          where: 'id = ?',
          whereArgs: [planned],
        )),
        isNotEmpty,
      );
      expect(await database.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  test(
    'full removal cleans only selected material, retaining shared lessons and profiles',
    () async {
      final (groupA, subject, studentA, pairA, memberA) = await create('А');
      final groupB = await catalog.saveGroup(name: 'Б');
      final studentB = await catalog.saveStudent(
        groupId: groupB,
        lastName: 'Бета',
        firstName: 'Ученик',
        middleName: '',
        note: '',
      );
      await catalog.setSubjects(groupB, {subject});
      final pairB = (await catalog.teaching.availableGroups()).singleWhere(
        (item) => item.groupId == groupB,
      );
      final memberB = (await catalog.teaching.memberForStudent(
        groupB,
        studentB,
      ))!;
      final held = await catalog.teaching.addLesson(past, time, '', {
        pairA.id,
        pairB.id,
      });
      await catalog.teaching.saveEntry(
        held,
        memberA.id,
        const JournalEntry(grades: [Grade(4, 5)]),
        markHeld: true,
      );
      await catalog.teaching.saveEntry(
        held,
        memberB.id,
        const JournalEntry(grades: [Grade(5, 5)]),
      );

      await catalog.management.delete(CatalogRecord.group, groupA);
      expect((await catalog.read()).groups.map((item) => item.id), [groupB]);
      expect(
        (await catalog.read()).students.map((item) => item.id),
        contains(studentA),
      );
      final shared = await catalog.teaching.journal(
        groupId: groupB,
        anchor: past,
        dates: DateRange(past, past),
      );
      expect(shared.lessons.single.groups.single.id, pairB.id);
      expect(shared.entries.values.single.grades.single.value, 5);

      await catalog.management.delete(CatalogRecord.student, studentB);
      expect(await database.query('grades'), isEmpty);
      expect(await database.query('lessons'), hasLength(1));
      await catalog.management.delete(CatalogRecord.subject, subject);
      expect(await database.query('lessons'), isEmpty);
      expect((await catalog.read()).subjects, isEmpty);
      expect(await database.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  test(
    'a versioned timetable stops at the chosen date and individual deletion does not reappear',
    () async {
      final (_, _, _, pair, member) = await create('7 Б');
      await catalog.teaching.saveRule(
        weekday: past.weekday,
        range: DateRange(past, future),
        time: time,
        room: '',
        groupSubjects: {pair.id},
      );
      final first = await catalog.teaching.lessons(DateRange(past, future));
      final old = first.first;
      await catalog.teaching.saveEntry(
        old.id,
        member.id,
        const JournalEntry(grades: [Grade(5, 5)]),
        markHeld: true,
      );
      await catalog.teaching.moveLesson(old.id, shiftDay(past, 1), time, '205');
      await catalog.teaching.saveRule(
        weekday: past.weekday,
        range: DateRange(today, future),
        time: const LessonTime(2, 540, 585),
        room: '',
        groupSubjects: {pair.id},
        previousId: old.ruleId,
      );
      final changed = await catalog.teaching.lessons(DateRange(past, future));
      expect(changed.last.time.start, 540);
      expect(changed.first.id, old.id);
      final missing = changed.last;
      await catalog.teaching.deleteLesson(missing.id);
      expect(
        (await catalog.teaching.lessons(
          DateRange(past, future),
        )).any((lesson) => lesson.originalDate == missing.originalDate),
        isFalse,
      );
      await catalog.teaching.archiveLesson(old.id);
      expect(
        (await catalog.teaching.lessons(
          DateRange(past, future),
        )).first.archived,
        isTrue,
      );
      await catalog.teaching.stopRule(changed.last.ruleId!, today);
      final retained = await catalog.teaching.lessons(DateRange(past, future));
      expect(retained.every((item) => item.date.isBefore(today)), isTrue);
      expect(await database.query('grades'), hasLength(1));
      await catalog.teaching.deleteRule(old.ruleId!);
      expect(await database.query('schedule_rules'), isEmpty);
      expect(await database.query('grades'), isEmpty);
      expect(await database.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  test(
    'migration from schema 2 keeps existing data and stores compressed optional photo after reopening',
    () async {
      final directory = await Directory.systemTemp.createTemp('journal_photo_');
      addTearDown(() => directory.delete(recursive: true));
      final file = path.join(directory.path, 'journal.db');
      final oldDb = await openJournalDatabase(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: file,
        schemaVersion: 2,
      );
      final oldCatalog = JournalRepository(oldDb);
      final groupId = await oldCatalog.saveGroup(name: 'До обновления');
      final subjectId = await oldCatalog.saveSubject(
        groupId: groupId,
        name: 'Физика',
      );
      final student = await oldCatalog.saveStudent(
        groupId: groupId,
        lastName: 'Ҷӯраев',
        firstName: 'Меҳрон',
        middleName: '',
        note: 'Заметка',
      );
      final pair = (await oldDb.query('group_subjects')).single['id'] as int;
      final member = (await oldDb.query('memberships')).single['id'] as int;
      final lesson = await oldDb.insert('lessons', {
        'original_date': dateKey(past),
        'lesson_date': dateKey(past),
        'number': 1,
        'start_minute': time.start,
        'end_minute': time.end,
        'status': 'held',
      });
      await oldDb.insert('lesson_groups', {
        'lesson_id': lesson,
        'group_subject_id': pair,
      });
      await oldDb.insert('journal_entries', {
        'lesson_id': lesson,
        'membership_id': member,
        'absent': 0,
        'mark': 'none',
        'question': 'none',
      });
      await oldDb.insert('grades', {
        'lesson_id': lesson,
        'membership_id': member,
        'position': 1,
        'scale': 5,
        'value': 4,
      });
      await oldDb.close();

      final current = await openJournalDatabase(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: file,
      );
      final migrated = JournalRepository(current);
      expect(await current.getVersion(), journalSchemaVersion);
      final sheet = await migrated.teaching.journal(
        groupId: groupId,
        anchor: past,
        limit: 5,
      );
      expect(sheet.entries[(lesson, member)]!.grades.single.value, 4);
      expect((await migrated.read()).rosters[groupId]!.subjectIds, {subjectId});
      expect(await migrated.management.photo(student), isNull);
      final source = image.Image(width: 1700, height: 1100);
      final random = Random(23);
      for (final pixel in source) {
        pixel.setRgb(
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
        );
      }
      final encoded = image.encodePng(source);
      final compressed = compressStudentPhoto(encoded);
      final decoded = image.decodeJpg(compressed)!;
      expect(decoded.width, studentPhotoMaxSide);
      expect(decoded.height, closeTo(621, 1));
      expect(compressed.length, lessThan(encoded.length));
      await migrated.management.savePhoto(student, compressed);
      await current.close();
      final reopened = await openJournalDatabase(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: file,
      );
      final records = JournalRepository(reopened).management;
      expect(await records.photo(student), compressed);
      await records.savePhoto(student, null);
      expect(await records.photo(student), isNull);
      expect(await reopened.rawQuery('PRAGMA foreign_key_check'), isEmpty);
      await reopened.close();
    },
  );
}
