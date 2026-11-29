// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/main.dart';
import 'package:teacher_journal/ui/journal_view_model.dart';
import 'dart:io';

void main() {
  late Directory directory;
  late Database database;
  late JournalRepository repo;
  late JournalViewModel model;
  late int group;
  const documents = MethodChannel('teacher_journal/documents');
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      (binding as TestDefaultBinaryMessengerBinding).defaultBinaryMessenger;

  setUp(() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp(
      'journal_reliability_flow_',
    );
    database = await openJournalDatabase(
      factory: databaseFactoryFfiNoIsolate,
      databasePath: path.join(directory.path, 'journal.db'),
    );
    repo = JournalRepository(database);
    group = await repo.saveGroup(name: 'Проверка');
    await repo.saveStudent(
      groupId: group,
      lastName: 'Ҷӯраев',
      firstName: 'Камол',
      middleName: '',
      note: '',
    );
    model = JournalViewModel(openRepository: () async => repo);
    await model.load();
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(documents, null);
    model.dispose();
    await database.close();
    await directory.delete(recursive: true);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> launch(WidgetTester tester, String tab) async {
    tester.view.physicalSize = const Size(500, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(TeacherJournalApp(model: model));
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(NavigationDestination, tab));
  }

  testWidgets(
    'backup confirmation can be declined before restoring through the interface',
    (tester) async {
      final original = await tester.runAsync(repo.backup.create);
      await tester.runAsync(() => model.saveGroup('После копии', id: group));
      messenger.setMockMethodCallHandler(
        documents,
        (call) async => call.method == 'open' ? original : true,
      );
      await launch(tester, 'Настройки');
      await tap(tester, find.text('Резервные копии'));
      Future<void> inspectThroughUi() async {
        await tester.tap(find.text('Восстановить из файла'));
        final confirmation = find.textContaining(
          'Текущие данные будут заменены',
        );
        for (
          var attempt = 0;
          attempt < 100 && confirmation.evaluate().isEmpty;
          attempt++
        ) {
          await tester.pump(const Duration(milliseconds: 20));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 15)),
          );
        }
        await tester.pump(const Duration(milliseconds: 320));
      }

      await inspectThroughUi();
      expect(
        find.textContaining('Текущие данные будут заменены'),
        findsOneWidget,
      );
      await tap(tester, find.text('Отмена'));
      expect(model.data!.groups.single.name, 'После копии');

      await inspectThroughUi();
      await tester.tap(find.text('Подтвердить'));
      for (var attempt = 0; attempt < 100; attempt++) {
        await tester.pump(const Duration(milliseconds: 20));
        if (!model.busy && model.data!.groups.single.name == 'Проверка') break;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
      }
      expect(model.data!.groups.single.name, 'Проверка');
      await tester.pumpAndSettle();
      expect(model.data!.groups.single.name, 'Проверка');
      expect(await tester.runAsync(repo.backup.hasRecovery), isTrue);
    },
  );

  testWidgets(
    'student import previews valid names and duplicates before applying',
    (tester) async {
      await launch(tester, 'Группы');
      await tap(tester, find.text('Проверка'));
      await tap(tester, find.byTooltip('Импорт учеников'));
      await tester.enterText(
        find.byType(TextField),
        'Ҷӯраев Камол\nСаидова Марям\nОшибочная',
      );
      await tap(tester, find.text('Проверить список'));
      expect(find.text('Возможный дубль'), findsOneWidget);
      expect(find.text('Проверьте фамилию и имя'), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, 'Импорт учеников'));
      expect(find.text('Саидова Марям'), findsOneWidget);
      expect(find.text('Ошибочная'), findsNothing);
      expect(model.data!.rosters[group]!.students, hasLength(2));
    },
  );
}
