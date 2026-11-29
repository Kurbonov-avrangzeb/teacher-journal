import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/models.dart';
import 'package:teacher_journal/data/personalization.dart';
import 'package:teacher_journal/data/teaching_models.dart';
import 'package:teacher_journal/l10n/app_localizations.dart';
import 'package:teacher_journal/main.dart';
import 'package:teacher_journal/ui/grade_cell_content.dart';
import 'package:teacher_journal/ui/journal_view_model.dart';
import 'package:teacher_journal/ui/theme.dart';

void main() {
  test('the new brand replaces the old default and keeps custom titles', () {
    expect(Personalization.decode(null).title, 'Журнал ЛКТС');
    expect(
      Personalization.decode('{"title":"Teacher Journal"}').title,
      'Журнал ЛКТС',
    );
    expect(
      Personalization.decode('{"title":"Мой журнал"}').title,
      'Мой журнал',
    );
  });

  test('score ranges cover every integer, irrespective of editing order', () {
    expect(
      ScorePalette.validate(ScorePalette.defaultBands.reversed.toList()),
      isNull,
    );
    expect(ScorePalette.validate(const [ScoreBand(0, 100, 0)]), isNull);
    expect(
      ScorePalette.validate(const [ScoreBand(1, 100, 0)]),
      ScoreRangeError.gap,
    );
    expect(
      ScorePalette.validate(const [ScoreBand(0, 99, 0)]),
      ScoreRangeError.gap,
    );
    expect(
      ScorePalette.validate(const [ScoreBand(0, 50, 0), ScoreBand(50, 100, 1)]),
      ScoreRangeError.overlap,
    );
    expect(
      ScorePalette.validate(const [ScoreBand(0, 101, 0)]),
      ScoreRangeError.bounds,
    );
    expect(
      ScorePalette.validate(const [ScoreBand(55, 50, 0)]),
      ScoreRangeError.bounds,
    );
    const palette = ScorePalette();
    expect(palette.grade(0, 100), palette.bands.first.color);
    expect(palette.grade(49, 100), palette.bands.first.color);
    expect(palette.grade(50, 100), palette.bands[1].color);
    expect(palette.grade(100, 100), palette.bands.last.color);
  });

  test('all themes and seed overrides retain readable grades and note ink', () {
    for (final preset in JournalPreset.values) {
      for (final brightness in Brightness.values) {
        for (final accent in [null, 0xffffff, 0x000000, 0xFFDC03]) {
          final colors = journalTheme(
            brightness,
            Personalization(preset: preset, accent: accent),
          ).colorScheme;
          for (final surface in [
            colors.surface,
            colors.surfaceContainerLowest,
            colors.secondaryContainer,
            colors.tertiaryContainer,
          ]) {
            for (final rgb in [
              ...ScorePalette.defaultColors.values,
              0xD7A80A,
            ]) {
              final color = preferenceColor(rgb);
              final fill = Color.alphaBlend(
                color.withValues(alpha: .30),
                surface,
              );
              for (final background in [fill, surface]) {
                final a = readableColor(color, background).computeLuminance();
                final b = background.computeLuminance();
                expect(
                  a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05),
                  greaterThanOrEqualTo(4.5),
                );
              }
            }
          }
        }
      }
    }
  });

  testWidgets(
    'dual marks have independent ink and fill, with independent note',
    (tester) async {
      Future<void> render(HighlightMode mode, {bool notes = true}) =>
          tester.pumpWidget(
            MaterialApp(
              locale: const Locale('ru'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: Material(
                child: GradeCellContent(
                  entry: const JournalEntry(
                    grades: [Grade(4, 5), Grade(5, 5)],
                    comment: 'Полный текст',
                  ),
                  palette: ScorePalette(mode: mode, comments: notes),
                  appearance: const JournalAppearance(),
                  surface: Colors.white,
                ),
              ),
            ),
          );

      List<TextSpan> spans() =>
          (tester.widget<Text>(find.text('4 / 5')).textSpan! as TextSpan)
              .children!
              .cast<TextSpan>()
              .where((span) => span.text!.trim() != '/')
              .toList();

      await render(HighlightMode.both);
      expect(spans()[0].style!.color, isNot(spans()[1].style!.color));
      expect(
        spans()[0].style!.backgroundColor,
        isNot(spans()[1].style!.backgroundColor),
      );
      expect(find.byIcon(LucideIcons.stickyNote), findsOneWidget);
      await render(HighlightMode.background);
      expect(
        spans()[0].style!.backgroundColor,
        isNot(spans()[1].style!.backgroundColor),
      );
      await render(HighlightMode.off);
      expect(spans()[0].style!.color, spans()[1].style!.color);
      expect(spans()[0].style!.backgroundColor, isNull);
      expect(spans()[1].style!.backgroundColor, isNull);
      expect(find.byIcon(LucideIcons.stickyNote), findsOneWidget);
      await render(HighlightMode.off, notes: false);
      expect(find.byIcon(LucideIcons.stickyNote), findsNothing);
    },
  );

  group('database and interface', () {
    late Directory directory;
    late Database db;
    late JournalRepository repo;
    late JournalViewModel model;
    late List<LauncherIcon> icons;

    Future<Database> open() => openJournalDatabase(
      factory: databaseFactoryFfiNoIsolate,
      databasePath: path.join(directory.path, 'journal.db'),
    );

    setUp(() async {
      sqfliteFfiInit();
      directory = await Directory.systemTemp.createTemp(
        'journal_personalization_',
      );
      db = await open();
      repo = JournalRepository(db);
      icons = [];
      model = JournalViewModel(
        openRepository: () async => repo,
        applyLauncherIcon: (icon) async => icons.add(icon),
      );
      await model.load();
    });

    tearDown(() async {
      model.dispose();
      await db.close();
      await directory.delete(recursive: true);
    });

    test(
      'preferred settings survive a reopened database and backup restore',
      () async {
        final group = await repo.saveGroup(name: '10 А');
        final student = await repo.saveStudent(
          groupId: group,
          firstName: 'Фарҳод',
          lastName: 'Ҳакимов',
          middleName: '',
          note: 'Ёддошт',
        );
        await repo.saveSubject(groupId: group, name: 'Математика');
        final pairing = (await repo.teaching.availableGroups()).single;
        final member = (await repo.teaching.memberForStudent(group, student))!;
        final date = dayOnly(schoolNow());
        final lesson = await repo.teaching.addLesson(
          date,
          const LessonTime(1, 480, 525),
          '',
          {pairing.id},
        );
        await repo.teaching.saveEntry(
          lesson,
          member.id,
          const JournalEntry(
            grades: [Grade(4, 5), Grade(5, 5)],
            comment: 'Полный комментарий',
          ),
          markHeld: true,
        );
        await repo.setSetting('language', 'tg');
        final palette = ScorePalette(
          colors: {
            for (final (index, color)
                in ScorePalette.defaultColors.keys.indexed)
              color: 0x222220 + index,
          },
          bands: const [
            ScoreBand(0, 34, 0x111111),
            ScoreBand(35, 100, 0x113311),
          ],
          mode: HighlightMode.both,
          comments: false,
        );
        final settings = Personalization(
          palette: palette,
          preset: JournalPreset.lavender,
          accent: 0x332211,
          title: 'Маҷаллаи ман',
          icon: LauncherIcon.book,
        );
        expect(
          await model.savePersonalization(settings, mode: JournalTheme.dark),
          isTrue,
        );
        expect(
          await model.setJournalAppearance(
            const JournalAppearance(
              nameWidth: 210,
              nameSize: 19,
              dateSize: 22,
              gradeSize: 24,
              cellWidth: 149,
              rowHeight: 75,
              serif: true,
              density: JournalDensity.spacious,
              lineStrength: 85,
              gridLines: true,
              highlightSelection: false,
              highlightCurrent: false,
            ),
          ),
          isTrue,
        );
        final bytes = await model.backup.create();
        expect(icons, [LauncherIcon.journal, LauncherIcon.book]);
        await db.close();
        db = await open();
        repo = JournalRepository(db);
        model.dispose();
        model = JournalViewModel(
          openRepository: () async => repo,
          applyLauncherIcon: (icon) async => icons.add(icon),
        );
        await model.load();
        final restored = model.data!.settings;
        expect(restored.personalization.encode(), settings.encode());
        expect(restored.theme, JournalTheme.dark);
        expect(restored.journal.nameWidth, 210);
        expect(restored.journal.dateSize, 22);
        expect(restored.journal.gridLines, isTrue);
        expect(restored.journal.highlightSelection, isFalse);
        expect(icons.last, LauncherIcon.book);
        expect(await model.resetPersonalization(), isTrue);
        expect(icons.last, LauncherIcon.journal);
        expect(
          model.data!.settings.personalization.title,
          Personalization.standardTitle,
        );
        expect(model.data!.settings.journal.gradeSize, 16);
        expect(model.data!.settings.language, 'tg');
        expect(model.data!.groups.single.name, '10 А');
        expect(model.data!.students.single.note, 'Ёддошт');
        final entries = await db.query('grades');
        expect(entries, hasLength(2));
        expect(
          await model.restoreBackup(await model.backup.inspect(bytes)),
          isTrue,
        );
        expect(
          model.data!.settings.personalization.encode(),
          settings.encode(),
        );
        expect(model.data!.settings.journal.lineStrength, 85);
        expect(icons.last, LauncherIcon.book);
        expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
      },
    );

    testWidgets(
      'palette editor rejects gaps and overlaps and keeps the edited colors',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(TeacherJournalApp(model: model));
        await tester.pumpAndSettle();

        Future<void> tap(Finder finder) async {
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        await tap(find.widgetWithText(NavigationDestination, 'Настройки'));
        await tap(find.text('Персонализация'));
        await tap(find.text('Цвета оценок и отметок'));
        final firstColor = find.byKey(const ValueKey('palette-1'));
        final scroll = find
            .descendant(
              of: find.byType(ListView).hitTestable().last,
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(firstColor, 150, scrollable: scroll);
        await tap(firstColor);
        await tester.enterText(find.byType(TextField).last, '#12AB34');
        await tester.pumpAndSettle();
        await tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.widgetWithText(FilledButton, 'Сохранить'),
          ),
        );

        final scale = find.text('100-балльная');
        await tester.scrollUntilVisible(scale, -190, scrollable: scroll);
        await tester.pumpAndSettle();
        await tap(scale);
        final band = find.widgetWithText(TextFormField, '49');
        await tester.scrollUntilVisible(band, 285, scrollable: scroll);
        await tester.pumpAndSettle();
        await tester.enterText(band, '48');
        await tester.pumpAndSettle();
        final save = find.widgetWithText(FilledButton, 'Сохранить');
        expect(find.textContaining('без пропусков'), findsOneWidget);
        expect(tester.widget<FilledButton>(save).onPressed, isNull);
        final bandField = find.byType(TextFormField).at(1);
        await tester.enterText(bandField, '50');
        await tester.pumpAndSettle();
        expect(find.textContaining('Диапазоны пересекаются'), findsOneWidget);
        expect(tester.widget<FilledButton>(save).onPressed, isNull);
        await tester.enterText(bandField, '49');
        await tester.pumpAndSettle();
        await tap(save);
        expect(
          model.data!.settings.personalization.palette.colors['1'],
          0x12AB34,
        );
        expect(
          model.data!.settings.personalization.palette.bands.first.high,
          49,
        );
      },
    );

    testWidgets('schedule swipes, title validation and Tajik large text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(TeacherJournalApp(model: model));
      await tester.pumpAndSettle();

      Future<void> swipe(double distance) async {
        await tester.dragFrom(
          Offset(distance > 0 ? 85 : 350, 175),
          Offset(distance, 0),
        );
        await tester.pumpAndSettle();
      }

      int tab() => tester.widget<TabBar>(find.byType(TabBar)).controller!.index;
      await swipe(-220);
      expect(tab(), 1);
      await swipe(-220);
      expect(tab(), 2);
      await swipe(220);
      expect(tab(), 1);
      await swipe(220);
      expect(tab(), 0);

      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.widgetWithText(NavigationDestination, 'Настройки'));
      await tap(find.text('Персонализация'));
      await tap(find.text('Название и значок'));
      final input = find.byType(TextField);
      await tester.enterText(input, '   ');
      await tester.pumpAndSettle();
      expect(find.text('Введите название.'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Сохранить'),
            )
            .onPressed,
        isNull,
      );
      const title = 'Маҷаллаи таълимии омӯзгори соли 2026';
      await tester.enterText(input, title);
      await tester.pumpAndSettle();
      await tap(find.widgetWithText(FilledButton, 'Сохранить'));
      expect(model.data!.settings.personalization.title, title);
      await tap(find.byType(BackButton));
      await tap(find.widgetWithText(NavigationDestination, 'Расписание'));
      expect(find.widgetWithText(AppBar, title), findsOneWidget);
      await tester.runAsync(() async {
        await repo.setSetting('language', 'tg');
        await model.load();
      });
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, title), findsOneWidget);
      expect(find.text('Имрӯз'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
