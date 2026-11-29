import 'dart:async';
import 'dart:convert';

// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/models.dart';
import 'data/reminder_work.dart';
import 'data/lesson_reminders.dart';
import 'data/teaching_models.dart';
import 'l10n/app_localizations.dart';
import 'ui/components.dart';
import 'ui/groups.dart';
import 'ui/editors.dart';
import 'ui/global_search_page.dart';
import 'ui/journal_view_model.dart';
import 'ui/journal_page.dart';
import 'ui/overview.dart';
import 'ui/settings.dart';
import 'ui/theme.dart';

void main() async {
  LucideIcons.forceCompileTimeTreeShaking();
  WidgetsFlutterBinding.ensureInitialized();
  final reminders = LessonReminders();
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final model = JournalViewModel(
    reminders: reminders,
    scheduleReminderRefresh: android ? queueReminderRefresh : null,
    applyLauncherIcon: (icon) async {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await const MethodChannel(
          'teacher_journal/launcher',
        ).invokeMethod<void>('apply', icon.name);
      }
    },
  );
  final navigator = GlobalKey<NavigatorState>();
  runApp(TeacherJournalApp(model: model, navigatorKey: navigator));
  await model.load();
  try {
    final pending = await reminders.initialize(
      (payload) => _openReminder(navigator, model, payload),
    );
    if (pending != null) unawaited(_openReminder(navigator, model, pending));
    if (android) {
      try {
        await initializeReminderWork();
      } catch (error) {
        debugPrint('Could not register background reminder work: $error');
      }
    }
    AppLifecycleListener(onResume: model.refreshReminders);
    await model.refreshReminders();
  } catch (error) {
    debugPrint('Could not initialize reminders: $error');
  }
}

Future<void> _openReminder(
  GlobalKey<NavigatorState> navigator,
  JournalViewModel model,
  String payload,
) async {
  try {
    final data = model.data;
    if (navigator.currentState == null)
      await WidgetsBinding.instance.endOfFrame;
    final state = navigator.currentState;
    if (data == null || state == null) return;
    final message = jsonDecode(payload) as Map<String, Object?>;
    final candidates = <(JournalGroup, int)>[];
    for (final row
        in (message['groups'] as List).cast<Map<String, Object?>>()) {
      final group = data.groups
          .where((group) => group.id == row['group'])
          .firstOrNull;
      final subject = row['subject'] as int;
      if (group != null &&
          !group.archived &&
          data.rosters[group.id]!.subjectIds.contains(subject)) {
        candidates.add((group, subject));
      }
    }
    if (candidates.isEmpty) return;
    final context = state.overlay!.context;
    final choice = candidates.length == 1
        ? candidates.single
        : await showDialog<(JournalGroup, int)>(
            context: context,
            builder: (context) => SimpleDialog(
              title: Text(context.strings.openJournal),
              children: [
                for (final item in candidates)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, item),
                    child: Text(item.$1.name),
                  ),
              ],
            ),
          );
    if (choice == null || !state.mounted) return;
    await state.push(
      MaterialPageRoute<void>(
        builder: (_) => JournalPage(
          model: model,
          groupId: choice.$1.id,
          groupName: choice.$1.name,
          subject: choice.$2,
          focusLessonId: message['lesson'] as int,
          focusDate: DateTime.parse(message['date'] as String),
        ),
      ),
    );
  } catch (error) {
    debugPrint('Could not open reminder: $error');
  }
}

class TeacherJournalApp extends StatelessWidget {
  const TeacherJournalApp({super.key, required this.model, this.navigatorKey});

  final JournalViewModel model;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final settings = model.data?.settings ?? const JournalSettings();
      return MaterialApp(
        navigatorKey: navigatorKey,
        onGenerateTitle: (context) => settings.personalization.title,
        debugShowCheckedModeBanner: false,
        locale: Locale(settings.language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          _TajikMaterialFallback(),
          _TajikWidgetsFallback(),
          _TajikCupertinoFallback(),
          ...AppLocalizations.localizationsDelegates,
        ],
        theme: journalTheme(Brightness.light, settings.personalization),
        darkTheme: journalTheme(Brightness.dark, settings.personalization),
        themeMode: switch (settings.theme) {
          JournalTheme.system => ThemeMode.system,
          JournalTheme.light => ThemeMode.light,
          JournalTheme.dark => ThemeMode.dark,
        },
        home: _JournalHome(model: model),
      );
    },
  );
}

// Flutter has no built-in Tajik Material strings. Prefer Russian for the
// remaining framework labels, while application strings use the Tajik ARB.
class _TajikMaterialFallback
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _TajikMaterialFallback();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'tg';

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      // ignore: deprecated_member_use
      GlobalMaterialLocalizations.delegate.load(const Locale('ru'));

  @override
  bool shouldReload(_TajikMaterialFallback old) => false;
}

class _TajikWidgetsFallback
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _TajikWidgetsFallback();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'tg';

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      GlobalWidgetsLocalizations.delegate.load(const Locale('ru'));

  @override
  bool shouldReload(_TajikWidgetsFallback old) => false;
}

class _TajikCupertinoFallback
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _TajikCupertinoFallback();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'tg';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      // ignore: deprecated_member_use
      GlobalCupertinoLocalizations.delegate.load(const Locale('ru'));

  @override
  bool shouldReload(_TajikCupertinoFallback old) => false;
}

class _JournalHome extends StatefulWidget {
  const _JournalHome({required this.model});

  final JournalViewModel model;

  @override
  State<_JournalHome> createState() => _JournalHomeState();
}

class _JournalHomeState extends State<_JournalHome> {
  int _section = 0;

  void _select(int index) => setState(() => _section = index);

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final model = widget.model;
    final data = model.data;
    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.appTitle)),
        body: model.loadFailed
            ? PageList(
                children: [
                  EmptyCard(
                    icon: Icons.error_outline,
                    title: s.loadError,
                    action: FilledButton(
                      onPressed: model.load,
                      child: Text(s.retry),
                    ),
                  ),
                ],
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }
    final sections = [
      (s.schedule, LucideIcons.calendar, LucideIcons.calendar),
      (s.groups, LucideIcons.users, LucideIcons.users),
      (s.settings, LucideIcons.settings, LucideIcons.settings),
    ];
    final now = schoolNow();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= 700 && constraints.maxHeight >= 340;
        final body = IndexedStack(
          index: _section,
          children: [
            SchedulePage(model: model, now: now),
            GroupsPage(model),
            SettingsPage(model),
          ],
        );
        return Scaffold(
          appBar: AppBar(
            actions: [
              if (_section == 1)
                IconButton(
                  tooltip: s.newGroup,
                  icon: const Icon(LucideIcons.plus),
                  onPressed: model.busy
                      ? null
                      : () => editGroup(context, model),
                )
              else
                IconButton(
                  tooltip: s.globalSearch,
                  icon: const Icon(LucideIcons.search),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => GlobalSearchPage(model),
                    ),
                  ),
                ),
            ],
            title: Text(
              _section == 0
                  ? data.settings.personalization.title
                  : sections[_section].$1,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          body: SafeArea(
            top: false,
            child: wide
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _section,
                        onDestinationSelected: _select,
                        labelType: NavigationRailLabelType.all,
                        scrollable: true,
                        destinations: [
                          for (final (label, icon, selected) in sections)
                            NavigationRailDestination(
                              icon: Icon(icon),
                              selectedIcon: Icon(selected),
                              label: Text(label),
                            ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: body),
                    ],
                  )
                : body,
          ),
          bottomNavigationBar: wide
              ? null
              : DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                  position: DecorationPosition.foreground,
                  child: NavigationBar(
                    selectedIndex: _section,
                    onDestinationSelected: _select,
                    destinations: [
                      for (final (label, icon, selected) in sections)
                        NavigationDestination(
                          icon: Icon(icon),
                          selectedIcon: Icon(selected),
                          label: label,
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
