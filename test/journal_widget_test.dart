// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/teaching_models.dart';
import 'package:teacher_journal/l10n/app_localizations.dart';
import 'package:teacher_journal/ui/journal_page.dart';
import 'package:teacher_journal/ui/journal_view_model.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

void main() {
  testWidgets(
    'pinned grid, quick grade, second grade, comment and student card',
    (tester) async {
      tester.view.physicalSize = const Size(390, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      late Database database;
      late JournalViewModel model;
      late int group;
      final anchor = DateTime(2026, 5, 15);

      await tester.runAsync(() async {
        sqfliteFfiInit();
        database = await openJournalDatabase(
          factory: databaseFactoryFfiNoIsolate,
          databasePath: inMemoryDatabasePath,
        );
        final repo = JournalRepository(database);
        group = await repo.saveGroup(name: '11 Б');
        await repo.saveSubject(groupId: group, name: 'Алгебра');
        for (var i = 0; i < 18; i++) {
          await repo.saveStudent(
            groupId: group,
            lastName: 'Учебный ${i.toString().padLeft(2, '0')}',
            firstName: 'Ученик',
            middleName: '',
            note: i == 0 ? 'Заметка ученика' : '',
          );
        }
        final pairing = (await repo.teaching.availableGroups()).single;
        for (var i = 0; i < 6; i++) {
          final lesson = await repo.teaching.addLesson(
            shiftDay(anchor, i - 5),
            const LessonTime(1, 480, 525),
            '',
            {pairing.id},
          );
          await repo.teaching.setStatus(lesson, LessonStatus.held);
        }
        model = JournalViewModel(openRepository: () async => repo);
        await model.load();
      });
      addTearDown(() async {
        model.dispose();
        await database.close();
      });

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: JournalPage(
            model: model,
            groupId: group,
            groupName: '11 Б',
            focusDate: anchor,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final grid = find.byType(TableView);
      expect(grid, findsOneWidget);
      final corner = find.text('ФИО');
      final originalCornerPosition = tester.getTopLeft(corner);
      await tester.drag(grid, const Offset(320, 0));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(corner), originalCornerPosition);
      expect(find.textContaining('11.05 ·'), findsOneWidget);
      await tester.drag(grid, const Offset(0, -520));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(corner), originalCornerPosition);
      expect(find.textContaining('11.05 ·'), findsOneWidget);
      await tester.drag(grid, const Offset(0, 690));
      await tester.pumpAndSettle();

      final cell = find.bySemanticsLabel(
        RegExp(r'^Учебный 00 Ученик, 11\.05, Алгебра'),
      );
      expect(cell, findsOneWidget);
      await tester.tap(cell);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, '4'));
      await tester.pumpAndSettle();
      expect(find.text('4'), findsOneWidget);

      await tester.tap(cell);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Вторая оценка'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.ensureVisible(fields.at(2));
      await tester.enterText(fields.at(2), '5');
      await tester.ensureVisible(fields.last);
      await tester.enterText(fields.last, 'Устный ответ');
      await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
      await tester.pumpAndSettle();
      expect(find.text('4 / 5'), findsOneWidget);
      expect(find.byIcon(LucideIcons.stickyNote), findsOneWidget);

      await tester.tap(find.text('Учебный 00 Ученик'));
      await tester.pumpAndSettle();
      expect(find.text('Карточка ученика'), findsOneWidget);
      expect(find.text('Заметка ученика'), findsOneWidget);
      expect(find.text('4.50 / 5'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
