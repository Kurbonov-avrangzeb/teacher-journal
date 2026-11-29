// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teacher_journal/data/teaching_models.dart';
import 'package:teacher_journal/l10n/app_localizations.dart';
import 'package:teacher_journal/ui/schedule_editor.dart';
import 'package:teacher_journal/ui/theme.dart';

void main() {
  testWidgets(
    'full-screen lesson form keeps save above the keyboard and keeps a failed draft',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      var saves = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: journalTheme(Brightness.light),
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: FilledButton(
                onPressed: () => openScheduleEditor(
                  context,
                  ScheduleEditor(
                    title: 'Перенести занятие',
                    mode: ScheduleEditMode.move,
                    defaultDate: DateTime(2026, 11, 29),
                    initialTime: const LessonTime(1, 480, 525),
                    onSave: (_) async {
                      saves++;
                      return false;
                    },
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
      expect(find.byType(AlertDialog), findsNothing);
      final room = find.byType(TextFormField).last;
      await tester.ensureVisible(room);
      await tester.enterText(room, '204');
      tester.view.viewInsets = const FakeViewPadding(bottom: 220);
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Сохранить');
      expect(tester.getBottomLeft(save).dy, lessThan(420));
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(saves, 1);
      expect(find.text('204'), findsOneWidget);
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Закрыть'));
      await tester.pumpAndSettle();
      expect(find.text('Изменения занятия не сохранены'), findsOneWidget);
      await tester.tap(find.text('Отказаться от изменений'));
      await tester.pumpAndSettle();
      expect(find.text('Открыть'), findsOneWidget);
    },
  );
}
