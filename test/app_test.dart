// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/models.dart';
import 'package:teacher_journal/main.dart';
import 'package:teacher_journal/ui/journal_view_model.dart';
import 'package:teacher_journal/ui/settings.dart';

void main() {
  late Database database;
  late JournalViewModel model;

  setUp(() async {
    sqfliteFfiInit();
    database = await openJournalDatabase(
      factory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    model = JournalViewModel(
      openRepository: () async => JournalRepository(database),
    );
    await model.load();
  });

  tearDown(() async {
    model.dispose();
    await database.close();
  });

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('navigates, validates and edits the shared group catalog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(TeacherJournalApp(model: model));
    await tester.pumpAndSettle();
    expect(find.text('Занятий на сегодня нет'), findsOneWidget);

    await tap(tester, find.widgetWithText(Tab, 'Неделя'));
    await tap(tester, find.byTooltip('Следующая неделя'));
    await tap(tester, find.widgetWithText(OutlinedButton, 'Сегодня'));
    await tap(tester, find.widgetWithText(NavigationDestination, 'Группы'));
    expect(find.text('Групп пока нет'), findsOneWidget);
    await tap(tester, find.byTooltip('Новая группа'));
    await tap(tester, find.text('Сохранить'));
    expect(find.text('Заполните это поле'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '11 «Б»');
    await tap(tester, find.text('Сохранить'));
    await tap(tester, find.text('11 «Б»'));
    await tap(tester, find.byTooltip('Редактировать группу'));
    await tester.enterText(find.byType(TextFormField), '11 «В»');
    await tap(tester, find.text('Сохранить'));
    expect(find.text('11 «В»'), findsOneWidget);

    await tap(tester, find.text('Добавить ученика'));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ҷӯраева');
    await tester.enterText(fields.at(1), 'Меҳрона');
    await tap(tester, find.text('Сохранить'));
    expect(find.text('Ҷӯраева Меҳрона'), findsOneWidget);
    await tap(tester, find.byTooltip('Редактировать ученика'));
    await tester.enterText(fields.at(1), 'Нигора');
    await tap(tester, find.text('Сохранить'));
    expect(find.text('Ҷӯраева Нигора'), findsOneWidget);

    await tap(tester, find.widgetWithText(ChoiceChip, 'Предметы'));
    await tap(tester, find.text('Новый предмет'));
    await tester.enterText(fields, 'Физика');
    await tap(tester, find.text('Сохранить'));
    await tap(tester, find.byTooltip('Редактировать предмет'));
    await tester.enterText(fields, 'Астрономия');
    await tap(tester, find.text('Сохранить'));
    expect(find.text('Астрономия'), findsOneWidget);
    expect(model.data!.rosters.values.single.students, hasLength(1));
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.byTooltip('Добавить в избранное'));
    expect(
      model.data!.settings.favoriteGroups,
      contains(model.data!.groups.single.id),
    );
    await tap(tester, find.widgetWithText(ChoiceChip, 'Избранные'));
    await tester.enterText(find.byType(TextField), 'ҷӯра');
    await tester.pumpAndSettle();
    expect(find.text('11 «В»'), findsOneWidget);
    await tap(tester, find.byTooltip('Убрать из избранного'));
    expect(find.text('11 «В»'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'switches theme and Tajik language with larger text and wide layout',
    (tester) async {
      tester.view.physicalSize = const Size(375, 760);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(TeacherJournalApp(model: model));
      await tester.pumpAndSettle();
      await tap(
        tester,
        find.widgetWithText(NavigationDestination, 'Настройки'),
      );
      final settingsList = find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(Scrollable),
      );
      await tester.drag(settingsList, const Offset(0, -390));
      await tester.pumpAndSettle();
      expect(find.text('Персонализация').hitTestable(), findsOneWidget);
      await tap(tester, find.text('Персонализация'));
      await tap(tester, find.widgetWithText(ChoiceChip, 'Тёмная'));
      await tap(tester, find.byType(BackButton));
      expect(model.data!.settings.theme, JournalTheme.dark);
      expect(
        Theme.of(tester.element(find.byType(SettingsPage))).brightness,
        Brightness.dark,
      );
      await tap(tester, find.text('Русский'));
      await tap(tester, find.text('Тоҷикӣ').last);
      expect(find.text('Танзимот'), findsWidgets);
      expect(tester.takeException(), isNull);

      tester.view.physicalSize = const Size(830, 400);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('Танзимот'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}
