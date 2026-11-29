import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/teaching_models.dart';
import 'package:teacher_journal/main.dart';
import 'package:teacher_journal/ui/journal_view_model.dart';

void main() {
  late Directory directory;
  late Database db;
  late JournalRepository repo;
  late JournalViewModel model;
  const picker = MethodChannel('plugins.flutter.io/image_picker');
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp('journal_extras_flow_');
    db = await openJournalDatabase(
      factory: databaseFactoryFfiNoIsolate,
      databasePath: path.join(directory.path, 'journal.db'),
    );
    repo = JournalRepository(db);
    model = JournalViewModel(openRepository: () async => repo);
    await model.load();
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(picker, null);
    model.dispose();
    await db.close();
    await directory.delete(recursive: true);
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    if (finder.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
      await tester.pumpAndSettle();
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(480, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(TeacherJournalApp(model: model));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'appearance settings visibly change the journal, and final grades remain separate',
    (tester) async {
      await tester.runAsync(() async {
        final group = await repo.saveGroup(name: '11 Ю');
        await repo.saveSubject(groupId: group, name: 'Геометрия');
        final student = await repo.saveStudent(
          groupId: group,
          lastName: 'Ҳакимова-Назарзода',
          firstName: 'Меҳринисо',
          middleName: 'Бахтиёровна',
          note: '',
        );
        final pairing = (await repo.teaching.availableGroups()).single;
        final member = (await repo.teaching.memberForStudent(group, student))!;
        final date = dayOnly(schoolNow());
        await repo.teaching.savePeriod(DateRange.academic(date), 'Семестр');
        final lesson = await repo.teaching.addLesson(
          date,
          const LessonTime(1, 480, 525),
          '',
          {pairing.id},
        );
        await repo.teaching.saveEntry(
          lesson,
          member.id,
          const JournalEntry(grades: [Grade(4, 5)]),
          markHeld: true,
        );
        await model.load();
      });
      await launch(tester);
      await tap(
        tester,
        find.widgetWithText(NavigationDestination, 'Настройки'),
      );
      await tap(tester, find.text('Персонализация'));
      await tap(tester, find.text('Оформление журнала'));
      final gradeSlider = find.byKey(const ValueKey('journal-grade-size'));
      final editorList = find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(gradeSlider, 190, scrollable: editorList);
      await tester.pumpAndSettle();
      final slider = tester.getRect(gradeSlider);
      await tester.tapAt(Offset(slider.right - 12, slider.center.dy));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Системный'),
        -180,
        scrollable: editorList,
      );
      await tester.pumpAndSettle();
      await tap(tester, find.text('Системный'));
      await tap(tester, find.text('С засечками').last);
      await tap(tester, find.text('Сохранить'));
      expect(model.data!.settings.journal.gradeSize, 24);
      expect(model.data!.settings.journal.serif, isTrue);
      await tap(tester, find.byType(BackButton));

      await tap(tester, find.widgetWithText(NavigationDestination, 'Группы'));
      await tap(tester, find.text('11 Ю'));
      await tap(tester, find.text('Открыть журнал'));
      final grade = tester.widget<Text>(find.text('4'));
      expect(grade.style?.fontSize, 24);
      expect(grade.style?.fontFamily, 'Journal Serif');
      expect(
        find.ancestor(
          of: find.text('4'),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.clipBehavior == Clip.antiAlias &&
                widget.decoration is BoxDecoration &&
                (widget.decoration! as BoxDecoration).borderRadius != null,
          ),
        ),
        findsOneWidget,
      );
      const studentName = 'Ҳакимова-Назарзода Меҳринисо Бахтиёровна';
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(find.text(studentName), findsOneWidget);
      expect(tester.widget<Text>(find.text(studentName)).overflow, isNull);
      expect(tester.takeException(), isNull);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Итоговые оценки'));
      expect(find.text('Итоговая оценка не выставлена'), findsOneWidget);
      await tap(tester, find.text(studentName));
      await tester.enterText(find.byType(TextFormField), '5');
      await tap(tester, find.text('Сохранить'));
      expect(find.text('5 / 5'), findsOneWidget);

      await tap(tester, find.byType(BackButton));
      expect(find.text('4'), findsOneWidget);
      await tap(tester, find.byType(BackButton));
      await tap(tester, find.widgetWithText(ChoiceChip, 'Обзор'));
      await tap(tester, find.text('Статистика группы'));
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('4.00'), findsOneWidget);
    },
  );

  testWidgets('schedule photo can be added, opened for zoom, and removed', (
    tester,
  ) async {
    final source = File(path.join(directory.path, 'schedule.png'));
    await tester.runAsync(
      () => source.writeAsBytes(
        image.encodePng(image.Image(width: 400, height: 200)),
      ),
    );
    messenger.setMockMethodCallHandler(picker, (_) async => source.path);
    await launch(tester);
    await tap(tester, find.widgetWithText(Tab, 'Неделя'));
    await tap(tester, find.byTooltip('Действия расписания'));
    await tap(tester, find.text('Фото расписания'));
    expect(find.text('Добавить фото'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Добавить фото'));
      for (var attempt = 0; attempt < 100; attempt++) {
        if (await repo.extras.schedulePhoto() != null && !model.busy) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 15));
      }
      fail('Schedule photo was not saved');
    });
    await tester.pumpAndSettle();
    await tap(tester, find.text('Увеличить фото'));
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(viewer.maxScale, 6);
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Удалить фото'));
    await tap(tester, find.text('Подтвердить'));
    expect(await repo.extras.schedulePhoto(), isNull);
    expect(find.text('Добавить фото'), findsOneWidget);
  });
}
