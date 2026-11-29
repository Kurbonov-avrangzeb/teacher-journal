// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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
import 'package:teacher_journal/ui/schedule_editor.dart';
import 'package:teacher_journal/ui/teaching_content.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';
import 'dart:io';

void main() {
  late Directory directory;
  late Database database;
  late JournalRepository repository;
  late JournalViewModel model;
  final today = dayOnly(schoolNow());

  Future<void> open() async {
    database = await openJournalDatabase(
      factory: databaseFactoryFfiNoIsolate,
      databasePath: path.join(directory.path, 'journal.db'),
    );
    repository = JournalRepository(database);
    model = JournalViewModel(openRepository: () async => repository);
    await model.load();
  }

  setUp(() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp(
      'journal_management_flow_',
    );
    await open();
  });

  tearDown(() async {
    model.dispose();
    await database.close();
    await directory.delete(recursive: true);
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(500, 1050);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(TeacherJournalApp(model: model));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    if (finder.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
      await tester.pumpAndSettle();
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) =>
      tap(tester, find.byType(BackButton));
  Future<void> tab(WidgetTester tester, String name) async {
    if (name == 'Сегодня' || name == 'Неделя' || name == 'Месяц') {
      await tap(
        tester,
        find.widgetWithText(NavigationDestination, 'Расписание'),
      );
      await tap(tester, find.widgetWithText(Tab, name));
    } else {
      await tap(tester, find.widgetWithText(NavigationDestination, name));
    }
  }

  Future<void> hold(WidgetTester tester, Finder finder) async {
    if (finder.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
      await tester.pumpAndSettle();
    }
    await tester.longPress(finder);
    await tester.pumpAndSettle();
  }

  Finder actionFor(String title) => find.descendant(
    of: find
        .ancestor(of: find.text(title), matching: find.byType(ListTile))
        .first,
    matching: find.byTooltip('Действия с записью'),
  );

  testWidgets('week shows compact lesson cards and complete times on a phone', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final group = await repository.saveGroup(name: 'Группа 118');
      await repository.saveSubject(groupId: group, name: 'Информатика');
      final pairing = (await repository.teaching.availableGroups()).single;
      final monday = shiftDay(today, 1 - today.weekday);
      final time = LessonTime(1, 540, 585);
      await repository.teaching.saveBell(time);
      await repository.teaching.saveBell(const LessonTime(6, 735, 780));
      await repository.teaching.addLesson(monday, time, '', {pairing.id});
      await model.load();
    });
    await launch(tester);
    tester.view.physicalSize = const Size(360, 800);
    await tester.pumpAndSettle();
    await tab(tester, 'Неделя');

    final grid = find.byType(TableView);
    expect(grid, findsOneWidget);
    final number = find.descendant(of: grid, matching: find.text('№6'));
    final lastTime = find.descendant(
      of: grid,
      matching: find.text('12:15\n13:00'),
    );
    final numberStyle = tester.widget<Text>(number).style!;
    final timeStyle = tester.widget<Text>(lastTime).style!;
    expect(
      tester.getCenter(number).dy,
      lessThan(tester.getCenter(lastTime).dy),
    );
    expect(numberStyle.fontSize, lessThan(timeStyle.fontSize!));
    expect(numberStyle.color, isNot(timeStyle.color));
    expect(
      find.descendant(of: grid, matching: find.text('09:00\n09:45')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: grid, matching: find.text('118')).hitTestable(),
      findsOneWidget,
    );
    expect(
      find
          .descendant(of: grid, matching: find.text('Информатика'))
          .hitTestable(),
      findsOneWidget,
    );
    expect(find.descendant(of: grid, matching: find.text('—')), findsWidgets);
    expect(tester.takeException(), isNull);

    await tap(tester, find.text('Список'));
    expect(find.byType(TableView), findsNothing);
    expect(find.text('Группа 118'), findsOneWidget);
    await tap(tester, find.text('Сетка'));

    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: grid, matching: find.text('09:00\n09:45')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'create group, assign Monday and Thursday, edit time, cancel and reopen the same database',
    (tester) async {
      await tester.runAsync(() async {
        await repository.teaching.saveBell(const LessonTime(1, 480, 525));
        await repository.teaching.saveBell(const LessonTime(2, 540, 585));
      });
      await launch(tester);
      await tab(tester, 'Группы');
      await tap(tester, find.byTooltip('Новая группа'));
      await tester.enterText(find.byType(TextFormField), 'Проверка');
      await tap(tester, find.text('Сохранить'));
      await tap(tester, find.text('Проверка'));
      await tap(tester, find.text('Добавить ученика'));
      await tester.enterText(find.byType(TextFormField).at(0), 'Холиқов');
      await tester.enterText(find.byType(TextFormField).at(1), 'Камол');
      await tap(tester, find.text('Сохранить'));
      await tap(tester, find.text('Предметы').hitTestable().first);
      await tap(tester, find.text('Новый предмет'));
      await tester.enterText(find.byType(TextFormField), 'Физика');
      await tap(tester, find.text('Сохранить'));
      await tap(tester, find.text('Физика'));
      await tap(tester, find.text('Назначить уроки'));
      final chips = tester
          .widgetList<FilterChip>(find.byType(FilterChip))
          .toList();
      for (final chip in chips) {
        final name = (chip.label as Text).data!;
        final shouldSelect = name == 'Понедельник' || name == 'Четверг';
        if (chip.selected != shouldSelect) {
          await tap(tester, find.widgetWithText(FilterChip, name));
        }
      }
      await tap(tester, find.text('Сохранить'));
      final monday = find.textContaining('Понедельник · 08:00–08:45');
      expect(monday, findsOneWidget);
      expect(find.textContaining('Четверг · 08:00–08:45'), findsOneWidget);

      await tap(tester, monday);
      await tap(tester, find.text('Изменить регулярное расписание'));
      await tap(tester, find.byTooltip('Расписание звонков'));
      await tap(tester, find.text('2 · 09:00–09:45'));
      await tap(tester, find.text('Сохранить'));
      expect(find.textContaining('Понедельник · 09:00–09:45'), findsOneWidget);
      await back(tester);
      await back(tester);
      await tab(tester, 'Неделя');
      await tap(tester, find.byTooltip('Следующая неделя'));
      final weekTile = find.byTooltip(
        RegExp(r'Проверка · Физика · Запланировано'),
      );
      final table = find.byType(TableView);
      final mondayHeader = find.textContaining('Пн ').first;
      final tuesdayHeader = find.textContaining('Вт ').first;
      expect(
        tester.getCenter(mondayHeader).dy,
        closeTo(tester.getCenter(tuesdayHeader).dy, 1),
      );
      final firstSlot = find.text('08:00\n08:45');
      final secondSlot = find.text('09:00\n09:45');
      expect(
        tester.getCenter(firstSlot).dx,
        closeTo(tester.getCenter(secondSlot).dx, 1),
      );
      expect(
        tester.getCenter(firstSlot).dy,
        lessThan(tester.getCenter(secondSlot).dy),
      );
      await tester.drag(table, const Offset(-395, 0));
      await tester.pumpAndSettle();
      await tap(tester, weekTile.hitTestable().first);
      expect(find.text('Холиқов Камол'), findsOneWidget);
      expect(find.byTooltip(RegExp(r'Физика.*Запланировано')), findsOneWidget);
      await back(tester);
      await tester.drag(table, const Offset(780, 0));
      await tester.pumpAndSettle();
      await tap(tester, weekTile.hitTestable().first);
      expect(find.text('Холиқов Камол'), findsOneWidget);
      expect(find.byTooltip(RegExp(r'Физика.*Запланировано')), findsOneWidget);
      await back(tester);
      await hold(tester, weekTile.hitTestable().first);
      await tap(tester, find.text('Отменить занятие'));
      await tap(tester, find.text('Подтвердить'));
      expect(
        find.byTooltip(RegExp(r'Проверка · Физика · Отменено')),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        model.dispose();
        await database.close();
        await open();
      });
      await tester.pumpWidget(TeacherJournalApp(model: model));
      await tester.pumpAndSettle();
      await tab(tester, 'Неделя');
      await tap(tester, find.byTooltip('Следующая неделя'));
      expect(find.text('09:00\n09:45'), findsWidgets);
      await tap(
        tester,
        find.byTooltip(RegExp(r'Проверка · Физика · Отменено')),
      );
      expect(find.text('Холиқов Камол'), findsOneWidget);
      expect(find.byTooltip(RegExp(r'Физика.*Отменено')), findsOneWidget);
      await back(tester);
      await tab(tester, 'Группы');
      await tap(tester, find.text('Проверка'));
      await tap(tester, find.text('Предметы').hitTestable().first);
      await tap(tester, find.text('Физика'));
      await tap(tester, find.textContaining('Четверг · 08:00–08:45'));
      await tap(tester, find.text('Прекратить будущие повторения'));
      await tap(
        tester,
        find
            .descendant(
              of: find.byType(DatePickerDialog),
              matching: find.byType(TextButton),
            )
            .last,
      );
      await tap(tester, find.text('Подтвердить'));
      final allRules = await repository.teaching.rules(
        DateRange.academic(today),
      );
      expect(
        allRules
            .singleWhere((rule) => rule.weekday == DateTime.thursday)
            .range
            .end,
        shiftDay(today, -1),
      );
      expect(find.textContaining('Понедельник · 09:00–09:45'), findsOneWidget);

      expect(await database.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  testWidgets('historical start, month navigation, and journal gestures', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final group = await repository.saveGroup(name: 'Сентябрь');
      await repository.saveSubject(groupId: group, name: 'Алгебра');
      await repository.saveStudent(
        groupId: group,
        lastName: 'Раҳимзода',
        firstName: 'Меҳрона',
        middleName: '',
        note: '',
      );
      await model.load();
    });
    await launch(tester);
    expect(find.byType(NavigationDestination), findsNWidgets(3));
    expect(find.byType(Tab), findsNWidgets(3));
    await tab(tester, 'Неделя');
    await tap(tester, find.byTooltip('Добавить занятие'));
    await tap(tester, find.text('Добавить в расписание'));

    final year = DateRange.academic(today).start.year - 1;
    final september = DateTime(year, 9, 1);
    final historic = shiftDay(
      september,
      (DateTime.monday - september.weekday + 7) % 7,
    );
    Future<void> enterDate(DateTime value) async {
      final dialog = find.byType(DatePickerDialog);
      final toggle = find.descendant(
        of: dialog,
        matching: find.byIcon(LucideIcons.pencil),
      );
      await tap(tester, toggle);
      final field = find.descendant(
        of: dialog,
        matching: find.byType(TextField),
      );
      await tester.enterText(field, fullDate(value));
      await tap(
        tester,
        find.descendant(of: dialog, matching: find.byType(TextButton)).last,
      );
    }

    await tap(tester, find.textContaining('Дата начала'));
    await enterDate(historic);
    expect(find.text('Дата начала ${fullDate(historic)}'), findsOneWidget);
    final chips = tester
        .widgetList<FilterChip>(find.byType(FilterChip))
        .toList();
    for (final chip in chips) {
      final label = (chip.label as Text).data!;
      if (chip.selected != (label == 'Понедельник')) {
        await tap(tester, find.widgetWithText(FilterChip, label));
      }
    }
    await tap(tester, find.text('Сохранить'));
    expect(
      (await database.query('schedule_rules')).single['starts_on'],
      dateKey(historic),
    );

    await tab(tester, 'Месяц');
    await tap(tester, find.byTooltip('Перейти к дате'));
    await enterDate(historic);
    expect(find.text('сентябрь $year'), findsOneWidget);
    expect(
      find.bySemanticsLabel('${fullDate(historic)} · Занятия: 1'),
      findsOneWidget,
    );
    final nextDay = shiftDay(historic, 1);
    await tap(
      tester,
      find.bySemanticsLabel('${fullDate(nextDay)} · Занятия: 0'),
    );
    expect(find.text('На эту дату занятий нет'), findsOneWidget);
    await tap(
      tester,
      find.bySemanticsLabel('${fullDate(historic)} · Занятия: 1'),
    );
    await tap(tester, find.text('Алгебра'));
    expect(find.text('Раҳимзода Меҳрона'), findsOneWidget);
    expect(find.byType(SimpleDialog), findsNothing);
    await back(tester);
    await hold(tester, find.text('Алгебра'));
    expect(find.text('Перенести занятие'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Следующий месяц'));
    expect(find.text('октябрь $year'), findsOneWidget);
  });

  testWidgets(
    'tap on a shared lesson selects a group before opening its journal',
    (tester) async {
      await tester.runAsync(() async {
        final first = await repository.saveGroup(name: 'Первая группа');
        final second = await repository.saveGroup(name: 'Вторая группа');
        final subject = await repository.saveSubject(
          groupId: first,
          name: 'Сольфеджио',
        );
        await repository.setSubjects(second, {subject});
        await repository.saveStudent(
          groupId: second,
          lastName: 'Каримова',
          firstName: 'Сафия',
          middleName: '',
          note: '',
        );
        final groups = (await repository.teaching.availableGroups())
            .map((group) => group.id)
            .toSet();
        await repository.teaching.addLesson(
          today,
          const LessonTime(1, 480, 525),
          '',
          groups,
        );
        await model.load();
      });
      await launch(tester);
      await tap(tester, find.text('Сольфеджио').last);
      expect(find.text('Выберите группу'), findsOneWidget);
      expect(find.text('Перенести занятие'), findsNothing);
      await tap(tester, find.text('Вторая группа'));
      expect(find.text('Каримова Сафия'), findsOneWidget);
      expect(find.byType(SimpleDialog), findsNothing);
    },
  );

  testWidgets(
    'delete four erroneous entities, decline deletion, detach and archive a student with marks',
    (tester) async {
      await tester.runAsync(() async {
        final group = await repository.saveGroup(name: 'Рабочая');
        final subject = await repository.saveSubject(
          groupId: group,
          name: 'Физика',
        );
        await repository.saveSubject(groupId: group, name: 'Ошибочный предмет');
        final student = await repository.saveStudent(
          groupId: group,
          lastName: 'История',
          firstName: 'Ученик',
          middleName: '',
          note: '',
        );
        await repository.saveStudent(
          groupId: group,
          lastName: 'Ошибочный',
          firstName: 'Ученик',
          middleName: '',
          note: '',
        );
        await repository.saveGroup(name: 'Ошибочная группа');
        final groupSubject = (await repository.teaching.availableGroups())
            .singleWhere((group) => group.subjectId == subject);
        final date = shiftDay(today, -7);
        final lesson = await repository.teaching.addLesson(
          date,
          const LessonTime(1, 480, 525),
          '',
          {groupSubject.id},
        );
        final member = (await repository.teaching.memberForStudent(
          group,
          student,
        ))!;
        await repository.teaching.saveEntry(
          lesson,
          member.id,
          const JournalEntry(grades: [Grade(5, 5)]),
          markHeld: true,
        );
        final future = shiftDay(today, 7);
        await repository.teaching.saveRule(
          weekday: future.weekday,
          range: DateRange(future, future),
          time: const LessonTime(1, 480, 525),
          room: '099',
          groupSubjects: {groupSubject.id},
        );
        await model.load();
      });
      await launch(tester);
      await tab(tester, 'Группы');
      await tap(tester, find.text('Ошибочная группа'));
      await tap(tester, find.byTooltip('Действия с записью'));
      await tap(tester, find.text('Удалить навсегда'));
      expect(find.textContaining('Будут удалены группа'), findsOneWidget);
      await tap(tester, find.text('Отмена'));
      expect(find.text('Ошибочная группа'), findsOneWidget);
      await tap(tester, find.byTooltip('Действия с записью'));
      await tap(tester, find.text('Удалить навсегда'));
      await tap(tester, find.text('Подтвердить'));
      expect(find.text('Ошибочная группа'), findsNothing);

      await tap(tester, find.text('Рабочая'));
      await tap(tester, actionFor('Ошибочный Ученик'));
      await tap(tester, find.text('Удалить навсегда'));
      await tap(tester, find.text('Подтвердить'));
      expect(find.text('Ошибочный Ученик'), findsNothing);
      await tap(tester, find.text('Предметы').hitTestable().first);
      await tap(tester, actionFor('Ошибочный предмет'));
      await tap(tester, find.text('Удалить навсегда'));
      await tap(tester, find.text('Подтвердить'));
      expect(find.text('Ошибочный предмет'), findsNothing);

      await tap(tester, find.text('Ученики').hitTestable().first);
      await tap(tester, actionFor('История Ученик'));
      expect(find.textContaining('Есть история занятий'), findsOneWidget);
      await tap(tester, find.text('Исключить из группы'));
      await tap(tester, find.text('Подтвердить'));
      expect(find.text('Выбыл из группы'), findsOneWidget);
      await tap(tester, actionFor('История Ученик'));
      expect(find.text('Исключить из группы'), findsNothing);
      await tap(tester, find.text('В архив'));
      expect(find.text('В архиве'), findsOneWidget);
      await tap(tester, find.text('Предметы').hitTestable().first);
      await tap(tester, find.text('Физика'));
      await tap(tester, actionFor('Физика'));
      await tap(tester, find.text('Удалить навсегда'));
      await tap(tester, find.text('Подтвердить'));
      expect(find.text('Регулярных занятий пока нет'), findsOneWidget);
      await back(tester);
      await tap(tester, actionFor('Физика'));
      expect(find.textContaining('Есть история занятий'), findsOneWidget);
      await tap(tester, find.text('В архив'));
      expect(model.data!.subjects.single.archived, isTrue);
      await tap(
        tester,
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byTooltip('Действия с записью'),
        ),
      );
      expect(find.textContaining('Есть история занятий'), findsOneWidget);
      await tap(tester, find.text('В архив'));
      expect(model.data!.groups.single.archived, isTrue);
      await tap(tester, find.text('Открыть журнал'));
      await tap(tester, find.byTooltip(RegExp(r'Физика.*Проведено')));
      await tap(tester, find.text('Архивировать занятие'));
      expect(find.byTooltip(RegExp(r'Физика.*В архиве')), findsOneWidget);
      expect(find.text('5'), findsOneWidget);

      expect(await database.query('grades'), hasLength(1));
      expect(await database.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  testWidgets(
    'create, reassign, move and remove a one-time lesson through its interface',
    (tester) async {
      await tester.runAsync(() async {
        final group = await repository.saveGroup(name: 'Разовое');
        await repository.saveSubject(groupId: group, name: 'Физика');
        await repository.saveSubject(groupId: group, name: 'История');
        await model.load();
      });
      await launch(tester);
      await tab(tester, 'Неделя');
      await tap(tester, find.byTooltip('Добавить занятие'));
      await tap(tester, find.text('Добавить в расписание'));
      await tap(
        tester,
        find.descendant(
          of: find.byType(SegmentedButton<ScheduleEditMode>),
          matching: find.text('Разовое'),
        ),
      );
      await tap(tester, find.widgetWithText(CheckboxListTile, 'Физика'));
      await tap(tester, find.text('Сохранить'));
      expect(await database.query('schedule_rules'), isEmpty);
      await tab(tester, 'Сегодня');

      await hold(tester, find.text('Физика').last);
      await tap(tester, find.text('Редактировать разовый урок'));
      await tap(tester, find.byType(DropdownButtonFormField<int>).first);
      await tap(tester, find.text('История').last);
      await tap(tester, find.widgetWithText(CheckboxListTile, 'История'));
      await tap(tester, find.text('Сохранить'));
      expect(find.text('Физика'), findsNothing);
      await hold(tester, find.text('История').last);
      await tap(tester, find.text('Перенести занятие'));
      await tap(tester, find.textContaining('Дата '));
      final tomorrow = shiftDay(today, 1);
      if (tomorrow.month != today.month) {
        await tap(tester, find.byIcon(Icons.chevron_right).last);
      }
      await tap(
        tester,
        find
            .descendant(
              of: find.byType(DatePickerDialog),
              matching: find.text('${tomorrow.day}'),
            )
            .last,
      );
      await tap(
        tester,
        find
            .descendant(
              of: find.byType(DatePickerDialog),
              matching: find.byType(TextButton),
            )
            .last,
      );
      await tap(tester, find.text('Сохранить'));
      await tap(tester, find.text('Подтвердить'));
      expect(
        (await database.query('lessons')).single['lesson_date'],
        dateKey(tomorrow),
      );
      await hold(tester, find.text('История').last);
      await tap(tester, find.text('Удалить навсегда'));
      await tap(tester, find.text('Подтвердить'));
      expect(await database.query('lessons'), isEmpty);
      expect(await database.rawQuery('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  testWidgets(
    'student card photo placeholder, gallery result and explicit removal',
    (tester) async {
      const picker = MethodChannel('plugins.flutter.io/image_picker');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final source = File(path.join(directory.path, 'student.png'));
      await tester.runAsync(() async {
        await source.writeAsBytes(
          image.encodePng(image.Image(width: 64, height: 48)),
        );
        final group = await repository.saveGroup(name: 'Фотографии');
        await repository.saveStudent(
          groupId: group,
          lastName: 'Карточка',
          firstName: 'Ученик',
          middleName: '',
          note: '',
        );
        await model.load();
      });
      messenger.setMockMethodCallHandler(picker, (_) async => source.path);
      addTearDown(() => messenger.setMockMethodCallHandler(picker, null));
      await launch(tester);
      await tab(tester, 'Группы');
      await tap(tester, find.text('Фотографии'));
      await tap(tester, find.text('Карточка Ученик'));
      final student = model.data!.students.single.id;
      expect(find.byTooltip('Добавить фото'), findsOneWidget);
      await tap(tester, find.byTooltip('Добавить фото'));
      await tester.tap(find.text('Добавить фото'));
      for (var retry = 0; retry < 100; retry++) {
        await tester.pump(const Duration(milliseconds: 20));
        if (await repository.management.photo(student) != null && !model.busy)
          break;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      expect(await repository.management.photo(student), isNotNull);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Заменить фото'), findsOneWidget);
      await tap(tester, find.byTooltip('Заменить фото'));
      await tap(tester, find.text('Удалить фото'));
      await tap(tester, find.text('Подтвердить'));
      expect(find.byTooltip('Добавить фото'), findsOneWidget);
      expect(await repository.management.photo(student), isNull);
    },
  );
}
