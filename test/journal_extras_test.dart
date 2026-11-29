import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/group_summary.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/models.dart';
import 'package:teacher_journal/data/record_management.dart';
import 'package:teacher_journal/data/student_photo.dart';
import 'package:teacher_journal/data/teaching_models.dart';

void main() {
  late Directory directory;
  late Database db;
  late JournalRepository repo;
  final date = DateTime(2026, 5, 5);
  final period = DateRange(DateTime(2026, 5, 1), DateTime(2026, 6, 30));

  setUp(() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp('journal_extras_');
    db = await openJournalDatabase(
      factory: databaseFactoryFfiNoIsolate,
      databasePath: path.join(directory.path, 'journal.db'),
    );
    repo = JournalRepository(db);
  });

  tearDown(() async {
    await db.close();
    await directory.delete(recursive: true);
  });

  Future<(int, TeachingGroup, JournalMember, AcademicPeriod)> seed() async {
    final group = await repo.saveGroup(name: 'Группа');
    final subject = await repo.saveSubject(
      groupId: group,
      name: 'Забони тоҷикӣ',
    );
    final student = await repo.saveStudent(
      groupId: group,
      lastName: 'Қурбонова',
      firstName: 'Сафия',
      middleName: '',
      note: '',
    );
    await repo.teaching.savePeriod(period, 'Второй семестр');
    final subjectGroup = (await repo.teaching.subjectsForGroup(group)).single;
    final member = (await repo.teaching.memberForStudent(group, student))!;
    expect(subjectGroup.subjectId, subject);
    return (
      group,
      subjectGroup,
      member,
      (await repo.teaching.calendar(date)).periods.single,
    );
  }

  test(
    'manual final grade stays separate from lesson grades and survives backup and restore',
    () async {
      final (group, subject, student, semester) = await seed();
      final lesson = await repo.teaching.addLesson(
        date,
        const LessonTime(1, 480, 525),
        '',
        {subject.id},
      );
      await repo.teaching.saveEntry(
        lesson,
        student.id,
        const JournalEntry(grades: [Grade(4, 5)]),
        markHeld: true,
      );
      await repo.extras.setTermGrade(
        semester.id,
        subject.id,
        student.id,
        const Grade(91, 100),
      );
      expect(
        await repo.management.hasHistory(
          CatalogRecord.student,
          student.studentId,
        ),
        isTrue,
      );
      await expectLater(
        repo.extras.setTermGrade(
          semester.id,
          subject.id,
          student.id,
          const Grade(6, 5),
        ),
        throwsA(isA<DatabaseException>()),
      );
      final otherGroup = await repo.saveGroup(name: 'Другая');
      await repo.setSubjects(otherGroup, {subject.subjectId});
      final otherSubject = (await repo.teaching.subjectsForGroup(
        otherGroup,
      )).single;
      await expectLater(
        repo.extras.setTermGrade(
          semester.id,
          otherSubject.id,
          student.id,
          const Grade(5, 5),
        ),
        throwsA(isA<DatabaseException>()),
      );

      final photo = compressSchedulePhoto(
        image.encodePng(image.Image(width: 2600, height: 1200)),
      );
      expect(image.decodeJpg(photo)?.width, 2400);
      await repo.extras.setSchedulePhoto(photo);
      await repo.saveJournalAppearance(
        const JournalAppearance(
          cellWidth: 144,
          rowHeight: 64,
          gradeSize: 20,
          serif: true,
        ),
      );
      final backup = await repo.backup.create();
      await repo.extras.setTermGrade(semester.id, subject.id, student.id, null);
      await repo.extras.setSchedulePhoto(null);
      await repo.saveJournalAppearance(const JournalAppearance());
      await repo.backup.restore(await repo.backup.inspect(backup));
      expect(
        (await repo.extras.termRoster(
          semester.id,
          subject.id,
        )).single.grade?.value,
        91,
      );
      expect(await repo.extras.schedulePhoto(), photo);
      final appearance = (await repo.read()).settings.journal;
      expect(
        (
          appearance.cellWidth,
          appearance.rowHeight,
          appearance.gradeSize,
          appearance.serif,
        ),
        (144, 64, 20, true),
      );
      final sheet = await repo.teaching.journal(
        groupId: group,
        anchor: date,
        dates: DateRange(date, date),
      );
      expect(sheet.entries.values.single.grades.single.value, 4);
    },
  );

  test(
    'a schema 3 backup and database can be upgraded without losing old records',
    () async {
      final (group, _, _, _) = await seed();
      final source = <String, dynamic>{'format': 'teacher-journal/1'};
      final bytes = await repo.backup.create();
      final offset = ascii.encode('teacher-journal/2\n').length + 1 + 32;
      final payload =
          jsonDecode(utf8.decode(gzip.decode(bytes.sublist(offset))))
              as Map<String, dynamic>;
      payload['schema'] = 3;
      (payload['tables'] as Map)
        ..remove('term_grades')
        ..remove('schedule_reference')
        ..remove('lesson_topics')
        ..remove('student_contacts')
        ..remove('work_types');
      final oldBytes = base64Encode(utf8.encode(jsonEncode(payload)));
      source['payload'] = oldBytes;
      source['checksum'] = sha256.convert(ascii.encode(oldBytes)).toString();
      await repo.backup.restore(
        await repo.backup.inspect(
          Uint8List.fromList(utf8.encode(jsonEncode(source))),
        ),
      );
      expect((await repo.read()).groups.single.id, group);
      expect(await repo.extras.schedulePhoto(), isNull);

      final dbPath = path.join(directory.path, 'old.db');
      final old = await openJournalDatabase(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: dbPath,
        schemaVersion: 3,
      );
      await old.insert('groups', {'name': 'До обновления'});
      await old.close();
      final migrated = await openJournalDatabase(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: dbPath,
      );
      addTearDown(migrated.close);
      expect(await migrated.getVersion(), journalSchemaVersion);
      expect(
        (await JournalRepository(migrated).read()).groups.single.name,
        'До обновления',
      );
      expect(await migrated.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  test(
    'group averages are weighted by individual grades and attendance excludes future lessons',
    () {
      const first = JournalMember(1, 1, 'A', '', null, null);
      const second = JournalMember(2, 2, 'B', '', null, null);
      Lesson lesson(int id, DateTime value, LessonStatus status) => Lesson(
        id: id,
        originalDate: value,
        date: value,
        time: const LessonTime(1, 480, 525),
        room: '',
        status: status,
        groups: const [],
      );
      final sheet = JournalSheet(
        [first, second],
        [
          lesson(1, date, LessonStatus.held),
          lesson(2, shiftDay(date, 1), LessonStatus.held),
          lesson(3, date, LessonStatus.canceled),
          lesson(4, shiftDay(date, 10), LessonStatus.held),
        ],
        {
          (1, 1): const JournalEntry(grades: [Grade(5, 5), Grade(4, 5)]),
          (1, 2): const JournalEntry(grades: [Grade(2, 5), Grade(80, 100)]),
          (2, 2): const JournalEntry(absent: true),
        },
        const [],
        null,
      );
      final summary = GroupSummary.fromSheet(sheet, shiftDay(date, 2));
      expect(
        (
          summary.lessons,
          summary.possibleVisits,
          summary.visits,
          summary.missed,
        ),
        (2, 4, 3, 1),
      );
      expect(summary.scales[5]?.count, 3);
      expect(summary.scales[5]?.mean, closeTo(11 / 3, .01));
      expect(summary.scales[100]?.mean, 80);
    },
  );
}
