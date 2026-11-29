import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:excel_community/excel_community.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_backup.dart';
import 'package:teacher_journal/data/journal_export.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/teaching_models.dart';

void main() {
  late Directory directory;
  late Database db;
  late JournalRepository repository;

  setUp(() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp(
      'teacher_journal_spec12_',
    );
    db = await openJournalDatabase(
      factory: databaseFactoryFfiNoIsolate,
      databasePath: path.join(directory.path, 'journal.db'),
    );
    repository = JournalRepository(db);
  });

  tearDown(() async {
    await db.close();
    await directory.delete(recursive: true);
  });

  test(
    'the same school alphabet is used in the roster, journal, terms and Excel',
    () async {
      const names = [
        'Алексеева',
        'Ғафурова',
        'Ёлкин',
        'Ӣсоев',
        'Каримов',
        'Қосимов',
        'Рахимов',
        'Ӯрунов',
        'Ҳакимов',
        'Ҷамшед',
        'Ширинов',
        'Яхъёев',
      ];
      final group = await repository.saveGroup(name: '10 А');
      final subject = await repository.saveSubject(
        groupId: group,
        name: 'Физика',
      );
      for (final name in names.reversed) {
        await repository.saveStudent(
          groupId: group,
          lastName: name,
          firstName: 'А',
          middleName: '',
          note: '',
        );
      }
      final date = DateTime(2026, 11, 27);
      await repository.teaching.savePeriod(
        DateRange.academic(date),
        'Четверть',
      );
      final period = (await repository.teaching.calendar(date)).periods.single;
      final pairing = (await repository.teaching.availableGroups()).single;
      final sheet = await repository.teaching.journal(
        groupId: group,
        subjectId: subject,
        anchor: date,
      );
      final expected = [for (final name in names) '$name А'];
      expect(
        (await repository.read()).rosters[group]!.students.map(
          (s) => s.fullName,
        ),
        expected,
      );
      expect(sheet.members.map((m) => m.name), expected);
      expect(
        (await repository.extras.termRoster(
          period.id,
          pairing.id,
        )).map((m) => m.name),
        expected,
      );
      final file = JournalExport(
        sheet,
        'Журнал',
        'ФИО',
        'н',
        (_) => '',
      ).workbook();
      final rows = Excel.decodeBytes(file).tables.values.single.rows;
      expect(
        rows.map((row) => row.first?.value.toString()).where(expected.contains),
        expected,
      );
    },
  );

  test(
    'password is authenticated before restore and photo omission is explicit',
    () async {
      final group = await repository.saveGroup(name: '10 Б');
      final student = await repository.saveStudent(
        groupId: group,
        firstName: 'А',
        lastName: 'Ғаниев',
        middleName: '',
        note: '',
      );
      final photo = Uint8List.fromList([8, 4, 2, 1]);
      await db.update(
        'students',
        {'photo': photo},
        where: 'id = ?',
        whereArgs: [student],
      );
      final backup = repository.backup;
      final encrypted = await backup.create(password: 'дарси ман 2026');
      await expectLater(
        backup.inspect(encrypted),
        throwsA(isA<BackupPasswordRequired>()),
      );
      await expectLater(
        backup.inspect(encrypted, password: 'wrong'),
        throwsA(isA<BackupWrongPassword>()),
      );
      expect((await db.query('students')).single['photo'], photo);
      await backup.restore(
        await backup.inspect(encrypted, password: 'дарси ман 2026'),
      );
      expect((await db.query('students')).single['photo'], photo);
      final noPhotos = await backup.create(withPhotos: false);
      await backup.restore(await backup.inspect(noPhotos));
      expect((await db.query('students')).single['photo'], isNull);
    },
  );

  test('400 photos of 150 KiB fit and can be restored', () async {
    final random = Random(12);
    final photo = Uint8List.fromList(
      List.generate(150 * 1024, (_) => random.nextInt(256)),
    );
    final batch = db.batch();
    for (var i = 0; i < 400; i++) {
      batch.insert('students', {
        'last_name': 'Ғаниев',
        'first_name': '$i',
        'photo': photo,
      });
    }
    await batch.commit(noResult: true);
    final backup = repository.backup;
    final file = await backup.create();
    expect(file.length, lessThan(backupSizeLimit));
    final contents = await backup.inspect(file);
    expect(contents.students, 400);
    await db.delete('students');
    await backup.restore(contents);
    expect(
      await db.rawQuery(
        'SELECT count(*) AS n FROM students WHERE length(photo) = 153600',
      ),
      [
        {'n': 400},
      ],
    );
  }, timeout: const Timeout(Duration(minutes: 2)));
}
