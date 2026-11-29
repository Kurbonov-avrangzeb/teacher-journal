import 'dart:convert';
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:excel_community/excel_community.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/backup_format.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_export.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/student_contacts.dart';
import 'package:teacher_journal/data/teaching_models.dart';
import 'package:teacher_journal/l10n/app_localizations.dart';
import 'package:teacher_journal/ui/comment_templates_page.dart';
import 'package:teacher_journal/ui/journal_view_model.dart';
import 'package:teacher_journal/ui/lesson_bulk_page.dart';

void main() {
  late Directory directory;
  late Database db;

  Future<Database> open({int version = journalSchemaVersion}) =>
      openJournalDatabase(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: path.join(directory.path, 'journal.db'),
        schemaVersion: version,
      );

  setUp(() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp('lkts_learning_');
    db = await open();
  });

  tearDown(() async {
    await db.close();
    await directory.delete(recursive: true);
  });

  test(
    'copies the schema-4 database and restores v4 and v5 archives',
    () async {
      await db.close();
      await databaseFactoryFfiNoIsolate.deleteDatabase(
        path.join(directory.path, 'journal.db'),
      );
      db = await open(version: 4);
      final oldRepo = JournalRepository(db);
      final group = await oldRepo.saveGroup(name: '10 А');
      await oldRepo.saveSubject(name: 'Алгебра', groupId: group);
      final students = [
        for (var i = 0; i < 25; i++)
          await oldRepo.saveStudent(
            groupId: group,
            lastName: 'Ғафуров',
            firstName: 'Ученик $i',
            middleName: '',
            note: '',
          ),
      ];
      await db.close();
      db = await open();
      expect(await db.getVersion(), journalSchemaVersion);
      final oldPath = '${db.path}.before-v5';
      final copy = await databaseFactoryFfiNoIsolate.openDatabase(
        oldPath,
        options: OpenDatabaseOptions(readOnly: true),
      );
      try {
        expect(await copy.getVersion(), 4);
        expect(await copy.query('students'), hasLength(25));
      } finally {
        await copy.close();
      }
      final repo = JournalRepository(db);
      final day = dayOnly(schoolNow());
      final selected = (await repo.teaching.availableGroups()).single;
      final slot = const LessonTime(1, 480, 525);
      final yesterday = shiftDay(day, -1);
      final first = await repo.teaching.addLesson(yesterday, slot, '', {
        selected.id,
      });
      final second = await repo.teaching.addLesson(day, slot, '', {
        selected.id,
      });
      await repo.teaching.saveLessonEntries(first, {});
      await repo.teaching.saveLessonDetails(
        first,
        LessonDetails(topic: 'Уравнения', homework: '§ 4', dueOn: day),
      );
      expect(await repo.teaching.previousTopic(second), 'Уравнения');
      expect((await repo.teaching.findLessonTopics('УРАВН')).single.$1, first);
      await repo.contacts.save(
        students.first,
        const StudentContact(
          1,
          'Мунира',
          ContactRole.mother,
          '+992 900-00-00-00',
        ),
      );
      await repo.saveCommentTemplates([
        'Сначала прочитать',
        'Повторить формулы',
      ]);
      final sheet = await repo.teaching.journal(groupId: group, anchor: day);
      final excel = JournalExport(
        sheet,
        'Журнал',
        'ФИО',
        'н',
        (_) => '',
      ).workbook();
      final cells = Excel.decodeBytes(excel).tables.values.single.rows.expand(
        (row) => row.map((cell) => cell?.value.toString() ?? ''),
      );
      expect(cells.any((cell) => cell.contains('Уравнения')), isTrue);
      expect(cells.any((cell) => cell.contains('+992900000000')), isFalse);
      expect(
        sheet.lessons.firstWhere((item) => item.id == first).details.topic,
        'Уравнения',
      );
      final bytes = await repo.backup.create();
      final offset = ascii.encode('teacher-journal/2\n').length + 1 + 32;
      final object =
          jsonDecode(utf8.decode(gzip.decode(bytes.sublist(offset))))
              as Map<String, dynamic>;
      final rows = <String, List<Map<String, Object?>>>{
        for (final e in (object['tables'] as Map<String, dynamic>).entries)
          e.key: (e.value as List).cast<Map<String, Object?>>(),
      };
      rows.remove('lesson_topics');
      rows.remove('student_contacts');
      rows.remove('work_types');
      final legacy = await BackupFormat.encode(rows, 4, null);
      await repo.backup.restore(await repo.backup.inspect(legacy));
      expect(await repo.contacts.read(students.first), isEmpty);
      expect(await repo.teaching.findLessonTopics('Уравнения'), isEmpty);
      await repo.backup.restore(await repo.backup.inspect(bytes));
      expect(
        (await repo.contacts.read(students.first)).single.phone,
        '+992900000000',
      );
      expect((await repo.read()).settings.commentTemplates, [
        'Сначала прочитать',
        'Повторить формулы',
      ]);
      expect(
        (await repo.teaching.findLessonTopics('уравнения')).single.$1,
        first,
      );
      expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  test(
    'queues 20 separate grades without rereading the catalog and atomically undoes 25',
    () async {
      final repo = JournalRepository(db);
      final group = await repo.saveGroup(name: '11 А');
      await repo.saveSubject(name: 'Физика', groupId: group);
      for (var i = 0; i < 25; i++) {
        await repo.saveStudent(
          groupId: group,
          lastName: 'Ҳакимов',
          firstName: 'Ученик $i',
          middleName: '',
          note: '',
        );
      }
      final groupSubject = (await repo.teaching.availableGroups()).single;
      final date = dayOnly(schoolNow());
      final lesson = await repo.teaching.addLesson(
        date,
        const LessonTime(1, 480, 525),
        '',
        {groupSubject.id},
      );
      final sheet = await repo.teaching.journal(groupId: group, anchor: date);
      final model = JournalViewModel(openRepository: () async => repo);
      addTearDown(model.dispose);
      await model.load();
      final original = model.data;
      await repo.teaching.saveLessonEntries(lesson, {});
      const grade = JournalEntry(grades: [Grade(5, 5)]);
      final results = await Future.wait([
        model.updateEntry((_) async => throw StateError('test failure')),
        for (final member in sheet.members.take(20))
          model.updateEntry((db) => db.saveEntry(lesson, member.id, grade)),
      ]);
      expect(results.first, isFalse);
      expect(results.skip(1), everyElement(isTrue));
      expect(await db.query('grades'), hasLength(20));
      expect(model.data, same(original));
      expect(model.busy, isFalse);
      final previous = {
        for (final (index, member) in sheet.members.indexed)
          member.id: index < 20 ? grade : const JournalEntry(),
      };
      await repo.teaching.saveLessonEntries(lesson, {
        for (final member in sheet.members) member.id: grade,
      });
      expect(await db.query('grades'), hasLength(25));
      await repo.teaching.undoLessonEntries(
        lesson,
        previous,
        restorePlanned: false,
      );
      expect(await db.query('grades'), hasLength(20));
      await expectLater(
        repo.teaching.saveLessonEntries(lesson, {
          sheet.members.first.id: const JournalEntry(absent: true),
          -1: grade,
        }),
        throwsStateError,
      );
      expect(await db.query('grades'), hasLength(20));
    },
  );

  testWidgets('inserting a template at the cursor preserves typed text', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Текст до и после')
      ..selection = const TextSelection.collapsed(offset: 8);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  insertCommentTemplate(context, controller, ['Отлично!']),
              child: const Text('Шаблоны'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Шаблоны'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отлично!'));
    await tester.pumpAndSettle();
    expect(controller.text, 'Текст до Отлично! и после');
  });

  testWidgets('a whole roster can be graded in the bulk entry screen', (
    tester,
  ) async {
    final repo = JournalRepository(db);
    final model = JournalViewModel(openRepository: () async => repo);
    addTearDown(model.dispose);
    final date = dayOnly(schoolNow());
    final (lesson, subject) = (await tester.runAsync(() async {
      final group = await repo.saveGroup(name: '10 Б');
      await repo.saveSubject(name: 'Физика', groupId: group);
      for (var i = 0; i < 25; i++) {
        await repo.saveStudent(
          groupId: group,
          firstName: 'Иван',
          lastName: 'Ученик $i',
          middleName: '',
          note: '',
        );
      }
      final subject = (await repo.teaching.availableGroups()).single;
      await repo.teaching.addLesson(date, const LessonTime(1, 480, 525), '', {
        subject.id,
      });
      await model.load();
      return (
        (await repo.teaching.lessons(DateRange(date, date))).single,
        subject,
      );
    }))!;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => LessonBulkPage(model, lesson, subject),
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    for (var index = 1; index <= 25; index++) {
      expect(find.textContaining('$index / 25 ·'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, '5'));
      await tester.pump();
    }
    final save = find.widgetWithText(FilledButton, 'Сохранить');
    await tester.scrollUntilVisible(save, 270);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(await db.query('grades'), hasLength(25));
    await tester.tap(find.text('Отменить ввод'));
    await tester.pumpAndSettle();
    expect(await db.query('grades'), isEmpty);
  });
}
