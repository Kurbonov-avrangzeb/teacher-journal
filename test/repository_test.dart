import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/models.dart';

void main() {
  late Directory directory;
  late Database database;
  late JournalRepository repository;
  late String databasePath;

  setUp(() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp('teacher_journal_test');
    databasePath = path.join(directory.path, 'journal.db');
    database = await openJournalDatabase(
      factory: databaseFactoryFfi,
      databasePath: databasePath,
    );
    repository = JournalRepository(database);
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  test('one roster and four subjects survive renaming and reopening', () async {
    expect((await repository.read()).groups, isEmpty);
    expect(await database.getVersion(), journalSchemaVersion);
    final groupId = await repository.saveGroup(name: '10 А');
    final studentId = await repository.saveStudent(
      groupId: groupId,
      lastName: 'Раҳимзода',
      firstName: 'Меҳрона',
      middleName: '',
      note: '',
    );
    final subjectIds = <int>{
      for (final name in ['Физика', 'Алгебра', 'История', 'Забони тоҷикӣ'])
        await repository.saveSubject(groupId: groupId, name: name),
    };
    final otherGroup = await repository.saveGroup(name: '10 Б');
    await repository.setSubjects(otherGroup, {subjectIds.first});
    final initial = (await database.query(
      'group_subjects',
      where: 'group_id = ? AND subject_id = ?',
      whereArgs: [groupId, subjectIds.first],
    )).single;
    await repository.setSubjects(
      groupId,
      subjectIds.difference({subjectIds.first}),
    );
    expect(
      (await repository.read()).rosters[groupId]!.subjectIds,
      isNot(contains(subjectIds.first)),
    );
    await repository.setSubjects(groupId, subjectIds);
    final restored = (await database.query(
      'group_subjects',
      where: 'group_id = ? AND subject_id = ?',
      whereArgs: [groupId, subjectIds.first],
    )).single;
    expect(restored['id'], initial['id']);

    await repository.saveGroup(id: groupId, name: '11 А');
    await repository.saveSubject(
      id: subjectIds.first,
      name: 'Физика и астрономия',
    );
    await repository.saveStudent(
      groupId: groupId,
      id: studentId,
      lastName: 'Ҷӯраева',
      firstName: 'Меҳрона',
      middleName: 'Ализода',
      note: 'Заметка',
    );
    await repository.setSetting('language', 'tg');
    await repository.setSetting('theme', 'dark');
    await database.close();
    database = await openJournalDatabase(
      factory: databaseFactoryFfi,
      databasePath: databasePath,
    );
    final state = await JournalRepository(database).read();

    expect(
      state.groups.firstWhere((group) => group.id == groupId).name,
      '11 А',
    );
    expect(state.rosters[groupId]!.students.single.id, studentId);
    expect(
      state.rosters[groupId]!.students.single.fullName,
      'Ҷӯраева Меҳрона Ализода',
    );
    expect(state.rosters[groupId]!.students.single.note, 'Заметка');
    expect(state.rosters[groupId]!.subjectIds, subjectIds);
    expect(state.rosters[otherGroup]!.subjectIds, {subjectIds.first});
    expect(state.rosters[otherGroup]!.students, isEmpty);
    expect(
      state.subjects
          .firstWhere((subject) => subject.id == subjectIds.first)
          .name,
      'Физика и астрономия',
    );
    expect(state.settings.language, 'tg');
    expect(state.settings.theme, JournalTheme.dark);
  });

  test('demo is opt-in, transactional and idempotent', () async {
    final realGroup = await repository.saveGroup(name: 'Моя группа');
    expect((await repository.read()).hasDemo, isFalse);
    await Future.wait([repository.addDemo(), repository.addDemo()]);
    final data = await repository.read();
    expect(data.hasDemo, isTrue);
    expect(data.groups, hasLength(2));
    expect(data.subjects, hasLength(4));
    final demo = data.groups.singleWhere((group) => group.isDemo);
    expect(data.rosters[demo.id]!.students, hasLength(3));
    expect(data.rosters[demo.id]!.subjectIds, hasLength(4));
    expect(data.subjects.every((subject) => subject.isDemo), isTrue);
    await expectLater(
      repository.setSubjects(realGroup, {data.subjects.first.id}),
      throwsA(isA<DatabaseException>()),
    );
    expect((await repository.read()).rosters[realGroup]!.subjectIds, isEmpty);
  });

  test('invalid group rolls back student and subject inserts', () async {
    await expectLater(
      repository.saveStudent(
        groupId: 999,
        lastName: 'Тест',
        firstName: 'Имя',
        middleName: '',
        note: '',
      ),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      repository.saveSubject(groupId: 999, name: 'Тест'),
      throwsA(isA<DatabaseException>()),
    );
    expect(await database.query('students'), isEmpty);
    expect(await database.query('subjects'), isEmpty);
  });
}
