import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:excel_community/excel_community.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/grade_proposals.dart';
import 'package:teacher_journal/data/group_summary.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/journal_search.dart';
import 'package:teacher_journal/data/roster_import.dart';
import 'package:teacher_journal/data/student_attention.dart';
import 'package:teacher_journal/data/student_report.dart';
import 'package:teacher_journal/data/student_summary.dart';
import 'package:teacher_journal/data/teaching_models.dart';
import 'package:teacher_journal/l10n/app_localizations_tg.dart';

void main() {
  test('localization bundles contain the same messages', () {
    Set<String> keys(String locale) =>
        (jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync()) as Map)
            .keys
            .cast<String>()
            .where((key) => !key.startsWith('@'))
            .toSet();
    expect(keys('ru'), keys('tg'));
  });

  test(
    'numbered lines and named Excel columns preserve record line numbers',
    () {
      final text = RosterImport.text(
        '1. Иванов Иван\n\n2) Ғафуров Ҷамшед\n3\tЁлкин\tАнтон',
      );
      expect(text.map((entry) => entry.line), [1, 3, 4]);
      expect(text.map((entry) => entry.name), [
        'Иванов Иван',
        'Ғафуров Ҷамшед',
        'Ёлкин Антон',
      ]);
      final book = Excel.createExcel();
      final sheet = book[book.getDefaultSheet()!];
      sheet.appendRow(
        ['№', 'Ном', 'Насаб', 'Номи падар'].map(TextCellValue.new).toList(),
      );
      sheet.appendRow([
        IntCellValue(1),
        TextCellValue('Ҷамшед'),
        TextCellValue('Ғафуров'),
        TextCellValue('Ҳакимович'),
      ]);
      final parsed = RosterImport.spreadsheet(
        Uint8List.fromList(book.encode()!),
      ).single;
      expect(parsed.name, 'Ғафуров Ҷамшед Ҳакимович');
      expect(parsed.line, 2);
    },
  );

  test('rounding respects the threshold and never mixes grade scales', () {
    expect(
      gradeProposal(
        [const Grade(4, 5, weight: 3), const Grade(5, 5, weight: 2)],
        5,
        50,
      )!.grade.value,
      4,
    );
    expect(
      gradeProposal(
        [const Grade(4, 5), const Grade(5, 5), const Grade(100, 100)],
        5,
        50,
      )!.grade.value,
      5,
    );
    expect(
      gradeProposal([const Grade(4, 5), const Grade(5, 5)], 5, 55)!.grade.value,
      4,
    );
    expect(
      gradeProposal(
        [const Grade(5, 5), const Grade(3, 5, weight: 3)],
        5,
        50,
      )!.mean,
      3.5,
    );
  });

  test(
    'migrates v5, restores weights, protects manual totals and searches journal records',
    () async {
      sqfliteFfiInit();
      final folder = await Directory.systemTemp.createTemp('lkts_academic_');
      addTearDown(() => folder.delete(recursive: true));
      final location = path.join(folder.path, 'journal.db');
      Future<Database> open(int version) => openJournalDatabase(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: location,
        schemaVersion: version,
      );
      final old = await open(5);
      final oldRepo = JournalRepository(old);
      final group = await oldRepo.saveGroup(name: '10 «Б»');
      final subject = await oldRepo.saveSubject(
        name: 'Алгебра',
        groupId: group,
      );
      final student = await oldRepo.saveStudent(
        groupId: group,
        lastName: 'Ёлкин',
        firstName: 'Антон',
        middleName: '',
        note: '',
      );
      await old.close();

      final db = await open(journalSchemaVersion);
      addTearDown(db.close);
      expect(await File('$location.before-v6').exists(), isTrue);
      final repo = JournalRepository(db);
      final pairing = (await repo.teaching.availableGroups()).single;
      final member = (await repo.teaching.memberForStudent(group, student))!;
      final today = dayOnly(schoolNow());
      final prior = shiftDay(today, -1);
      final first = await repo.teaching.addLesson(
        prior,
        const LessonTime(1, 480, 525),
        '',
        {pairing.id},
      );
      final second = await repo.teaching.addLesson(
        today,
        const LessonTime(1, 480, 525),
        '',
        {pairing.id},
      );
      await repo.extras.saveWorkWeights({'test': 3, 'current': 2});
      await repo.teaching.saveEntry(
        first,
        member.id,
        const JournalEntry(grades: [Grade(5, 5)]),
        markHeld: true,
      );
      await repo.teaching.saveEntry(
        second,
        member.id,
        const JournalEntry(
          grades: [Grade(3, 5, workType: 'test')],
          comment: 'Готовил чертёж',
        ),
        markHeld: true,
      );
      await repo.teaching.saveLessonDetails(
        first,
        const LessonDetails(topic: 'Числа'),
      );
      final sheet = await repo.teaching.journal(
        groupId: group,
        subjectId: subject,
        anchor: today,
      );
      expect(StudentSummary.fromSheet(sheet, member, today).averages[5], 3.5);
      expect(GroupSummary.fromSheet(sheet, today).scales[5]!.mean, 3.5);

      final year = DateRange.academic(today);
      await repo.teaching.savePeriod(
        DateRange(year.start, shiftDay(year.start, 30)),
        'Четверть',
      );
      await repo.teaching.savePeriod(year, 'Год');
      final calendar = await repo.teaching.calendar(today);
      final quarter = calendar.periods.firstWhere(
        (period) => period.title == 'Четверть',
      );
      final annual = calendar.periods.firstWhere(
        (period) => period.title == 'Год',
      );
      await repo.extras.setTermGrade(
        quarter.id,
        pairing.id,
        member.id,
        const Grade(4, 5),
      );
      await repo.extras.saveTermSuggestions(quarter.id, pairing.id, {
        member.id: const Grade(5, 5),
      });
      expect(
        (await repo.extras.termRoster(
          quarter.id,
          pairing.id,
        )).single.grade!.value,
        4,
      );
      expect(
        (await repo.extras.quarterGrades(
          annual,
          pairing.id,
        ))[member.id]!.single.value,
        4,
      );

      final seed = db.batch();
      for (var i = 0; i < 2000; i++) {
        seed.insert('students', {
          'last_name': 'Фамилия $i',
          'first_name': 'Имя',
        });
      }
      seed.insert('students', {'last_name': 'Ҷамшедов', 'first_name': 'Ӯктам'});
      await seed.commit(noResult: true);
      final catalog = await repo.read();
      expect((await repo.search.find(catalog, 'Елкин')).single.id, student);
      expect(
        (await repo.search.find(catalog, 'ҷам')).single.kind,
        SearchKind.student,
      );
      expect((await repo.search.find(catalog, 'чам')), isEmpty);
      expect(
        (await repo.search.find(catalog, 'чертеж')).single.member,
        member.id,
      );
      expect((await repo.search.find(catalog, 'ЧИСЛА')).single.id, first);

      await repo.importStudents(group, const [
        ImportedStudent('Ёлкин', 'Антон', '', 7, true),
      ]);
      expect(
        (await repo.read()).rosters[group]!.students.where(
          (item) => item.fullName == 'Ёлкин Антон',
        ),
        hasLength(2),
      );
      final backup = await repo.backup.create();
      await repo.extras.saveWorkWeights({'test': 1});
      await repo.backup.restore(await repo.backup.inspect(backup));
      expect((await repo.extras.workWeights())['test'], 3);
    },
  );

  test(
    'student report contains only the selected pupil and renders Tajik',
    () async {
      final day = DateTime(2026, 11, 12);
      const member = JournalMember(
        1,
        1,
        'Ғ Ӣ Қ Ӯ Ҳ Ҷ ғ ӣ қ ӯ ҳ ҷ',
        '',
        null,
        null,
      );
      const other = JournalMember(2, 2, 'Другой ученик', '', null, null);
      final lesson = Lesson(
        id: 1,
        originalDate: day,
        date: day,
        time: const LessonTime(1, 480, 525),
        room: '',
        status: LessonStatus.held,
        groups: [],
      );
      final sheet = JournalSheet(
        [member, other],
        [lesson],
        {
          (1, 1): const JournalEntry(
            grades: [Grade(5, 5), Grade(3, 5, weight: 3)],
            comment: 'Шарҳи интихобшуда',
          ),
          (1, 2): const JournalEntry(comment: 'Чужой комментарий'),
        },
        [],
        null,
      );
      final report = StudentReport(member, DateRange(day, day), [
        StudentReportSubject('Физика', sheet, [('Чоряк', const Grade(4, 5))]),
      ], AppLocalizationsTg());
      final content = report.lines(day).join('\n');
      expect(content, contains('3.50'));
      expect(content, contains('Шарҳи интихобшуда'));
      expect(content, isNot(contains('Чужой комментарий')));
      expect(content, isNot(contains(other.name)));
      final font = await File('assets/fonts/DejaVuSans.ttf').readAsBytes();
      final pdf = await report.pdf(ByteData.sublistView(font), day);
      expect(ascii.decode(pdf.take(5).toList()), '%PDF-');
    },
  );

  test('attention flags an ungraded pupil with three consecutive absences', () {
    final day = DateTime(2026, 11, 12);
    const member = JournalMember(1, 1, 'Ученик', '', null, null);
    final sheet = JournalSheet(
      [member],
      [
        for (int i = 0; i < 3; i++)
          Lesson(
            id: i,
            originalDate: shiftDay(day, i - 2),
            date: shiftDay(day, i - 2),
            time: const LessonTime(1, 480, 525),
            room: '',
            status: LessonStatus.held,
            groups: [],
          ),
      ],
      {for (int i = 0; i < 3; i++) (i, 1): const JournalEntry(absent: true)},
      [],
      null,
    );
    final flags = studentAttention(
      sheet,
      day,
      DateRange(shiftDay(day, -2), day),
      {AttentionRule.absences: false, AttentionRule.noGrades: true},
      dropTenths: 5,
      absenceCount: 3,
      questionCount: 5,
    );
    expect(flags[member.id], {AttentionRule.noGrades});
    final both = studentAttention(
      sheet,
      day,
      DateRange(shiftDay(day, -2), day),
      {AttentionRule.absences: true, AttentionRule.noGrades: true},
      dropTenths: 5,
      absenceCount: 3,
      questionCount: 5,
    );
    expect(both[member.id], {AttentionRule.absences, AttentionRule.noGrades});
  });
}
