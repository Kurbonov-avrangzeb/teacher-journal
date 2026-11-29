import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:excel_community/excel_community.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_export.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/lesson_reminders.dart';
import 'package:teacher_journal/data/roster_import.dart';
import 'package:teacher_journal/data/teaching_models.dart';

void main() {
  late Directory directory;
  late Database database;
  late JournalRepository repo;
  const slot = LessonTime(1, 480, 525);

  setUp(() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp('journal_reliability_');
    database = await openJournalDatabase(
      factory: databaseFactoryFfiNoIsolate,
      databasePath: path.join(directory.path, 'main.db'),
    );
    repo = JournalRepository(database);
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  Future<(int, int, int)> seed() async {
    final group = await repo.saveGroup(name: '10 А');
    await repo.saveSubject(groupId: group, name: 'Физика');
    final student = await repo.saveStudent(
      groupId: group,
      lastName: 'Ҷӯраев',
      firstName: 'Камол',
      middleName: '',
      note: '',
    );
    final pairing = (await repo.teaching.availableGroups()).single;
    final member = (await repo.teaching.memberForStudent(group, student))!;
    final date = DateTime(2026, 5, 5);
    final lesson = await repo.teaching.addLesson(date, slot, '203', {
      pairing.id,
    });
    await repo.teaching.saveEntry(
      lesson,
      member.id,
      const JournalEntry(
        grades: [Grade(4, 5), Grade(90, 100)],
        comment: 'Устный ответ',
      ),
      markHeld: true,
    );
    return (group, student, lesson);
  }

  test(
    'complete backup restores data and photos and retains the prior database as a safety copy',
    () async {
      final (group, student, lesson) = await seed();
      final photo = Uint8List.fromList([1, 2, 3, 250]);
      await repo.management.savePhoto(student, photo);
      await repo.setSetting('language', 'tg');
      await repo.setSetting('reminder_minutes', '15');
      final deleted = await repo.saveGroup(name: 'Deleted');
      await database.delete('groups', where: 'id = ?', whereArgs: [deleted]);
      final bytes = await repo.backup.create();
      final copy = await repo.backup.inspect(bytes);
      expect(
        (copy.groups, copy.students, copy.lessons, copy.grades),
        (1, 1, 1, 2),
      );

      final clean = await openJournalDatabase(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: path.join(directory.path, 'restore.db'),
      );
      addTearDown(clean.close);
      final target = JournalRepository(clean);
      await target.saveGroup(name: 'Before restore');
      await target.backup.restore(await target.backup.inspect(bytes));
      final state = await target.read();
      expect(state.groups.single.id, group);
      expect(state.settings.language, 'tg');
      expect(state.settings.reminderMinutes, 15);
      expect(await target.management.photo(student), photo);
      expect((await clean.query('grades')).map((row) => row['value']), [4, 90]);
      expect((await clean.query('lessons')).single['id'], lesson);
      expect(await clean.rawQuery('PRAGMA foreign_key_check'), isEmpty);
      expect(
        await target.saveGroup(name: 'After restore'),
        greaterThan(deleted),
      );

      final safety = (await target.backup.recovery())!;
      expect((await target.backup.inspect(safety)).groups, 1);
      await target.backup.restore(await target.backup.inspect(safety));
      expect((await target.read()).groups.single.name, 'Before restore');
    },
  );

  test(
    'invalid checksum and invalid relationships leave the original data unchanged',
    () async {
      await seed();
      final source = await repo.backup.create();
      final offset = ascii.encode('teacher-journal/2\n').length + 1 + 32;
      final compressed = Uint8List.sublistView(source, offset);
      final invalid = Uint8List.fromList(source)..[offset - 1] ^= 1;
      await expectLater(repo.backup.inspect(invalid), throwsFormatException);

      final payload =
          jsonDecode(utf8.decode(gzip.decode(compressed)))
              as Map<String, dynamic>;
      final envelope = <String, dynamic>{'format': 'teacher-journal/1'};
      payload['tables']['memberships'][0]['group_id'] = 100;
      final forged = base64Encode(utf8.encode(jsonEncode(payload)));
      envelope['payload'] = forged;
      envelope['checksum'] = sha256.convert(ascii.encode(forged)).toString();
      final copy = await repo.backup.inspect(
        Uint8List.fromList(utf8.encode(jsonEncode(envelope))),
      );
      await expectLater(repo.backup.restore(copy), throwsFormatException);
      expect((await repo.read()).groups.single.name, '10 А');
      expect(await database.query('grades'), hasLength(2));
      expect(await database.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  test(
    'import reads Excel and text and rejects duplicates atomically',
    () async {
      final (group, _, _) = await seed();
      final book = Excel.createExcel();
      final sheet = book[book.getDefaultSheet()!];
      for (final row in [
        ['Фамилия', 'Имя', 'Отчество'],
        ['Ҳакимова', 'Нигора', ''],
        ['Раҳимзода', 'Алишер', 'Мирзо'],
      ]) {
        sheet.appendRow(row.map(TextCellValue.new).toList());
      }
      final fromExcel = RosterImport.spreadsheet(
        Uint8List.fromList(book.encode()!),
      );
      expect(fromExcel.map((item) => item.name), [
        'Ҳакимова Нигора',
        'Раҳимзода Алишер Мирзо',
      ]);
      await repo.importStudents(group, fromExcel);
      final text = RosterImport.text('Саидова Марям\nҷӯраев   камол');
      await expectLater(
        repo.importStudents(group, text),
        throwsFormatException,
      );
      expect((await repo.read()).rosters[group]!.students, hasLength(3));
    },
  );

  test(
    'Excel export includes lesson columns, grades and notes, and PDF is generated with a local font',
    () async {
      final (group, _, _) = await seed();
      final date = DateTime(2026, 5, 5);
      final sheet = await repo.teaching.journal(
        groupId: group,
        anchor: date,
        dates: DateRange(date, date),
      );
      final export = JournalExport(
        sheet,
        '10 А · Физика',
        'ФИО',
        'н',
        (lesson) => lesson.status.name,
      );
      final workbook = Excel.decodeBytes(export.workbook());
      final rows = workbook.tables.values.single.rows;
      expect(rows[1][1]?.value.toString(), contains('2026-05-05'));
      expect(rows[2][0]?.value.toString(), 'Ҷӯраев Камол');
      expect(
        rows[2][1]?.value.toString(),
        allOf(contains('4 / 90'), contains('Устный ответ'), contains('90/100')),
      );
      final font = File('assets/fonts/DejaVuSans.ttf').readAsBytesSync();
      final pdf = await export.pdf(ByteData.sublistView(font));
      expect(ascii.decode(pdf.take(4).toList()), '%PDF');
      expect(pdf.length, greaterThan(1000));
    },
  );

  test(
    'reminder plan follows moved lessons and skips holiday, canceled, past and demo lessons',
    () {
      const group = TeachingGroup(
        id: 1,
        groupId: 1,
        subjectId: 1,
        groupName: '7 А',
        subjectName: 'Физика',
        scale: 5,
        isDemo: false,
      );
      const demo = TeachingGroup(
        id: 2,
        groupId: 2,
        subjectId: 2,
        groupName: 'Demo',
        subjectName: 'Физика',
        scale: 5,
        isDemo: true,
      );
      final date = DateTime(2026, 11, 28);
      Lesson lesson(
        int id,
        DateTime day, {
        LessonStatus status = LessonStatus.planned,
        String? holiday,
        bool archived = false,
        List<TeachingGroup> groups = const [group],
      }) => Lesson(
        id: id,
        originalDate: date,
        date: day,
        time: slot,
        room: '210',
        status: status,
        groups: groups,
        holiday: holiday,
        archived: archived,
      );
      final tomorrow = shiftDay(date, 1);
      final plan = ReminderPlan.fromLessons(
        [
          lesson(1, date),
          lesson(2, tomorrow),
          lesson(3, tomorrow, status: LessonStatus.canceled),
          lesson(4, tomorrow, holiday: 'Праздник'),
          lesson(5, tomorrow, archived: true),
          lesson(6, tomorrow, groups: const [demo]),
        ],
        DateTime(2026, 11, 28, 8, 1),
        15,
      );
      expect(plan.single.lesson.id, 2);
      expect(plan.single.alertAt, DateTime.utc(2026, 11, 29, 7, 45));
      final fortnight = ReminderPlan.fromLessons(
        [
          for (var day = 1; day <= 14; day++)
            for (var slot = 0; slot < 7; slot++)
              lesson(day * 10 + slot, shiftDay(date, day)),
        ],
        date,
        15,
      );
      expect(fortnight, hasLength(98));
      expect(fortnight.last.lesson.date, shiftDay(date, 14));
    },
  );
}
