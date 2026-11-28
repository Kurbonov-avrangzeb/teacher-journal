// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/models.dart';
import 'data/teaching_models.dart';
import 'l10n/app_localizations.dart';
import 'ui/components.dart';
import 'ui/groups.dart';
import 'ui/journal_view_model.dart';
import 'ui/overview.dart';
import 'ui/settings.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(TeacherJournalApp(model: JournalViewModel()..load()));
}

class TeacherJournalApp extends StatelessWidget {
  const TeacherJournalApp({super.key, required this.model});

  final JournalViewModel model;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final settings = model.data?.settings ?? const JournalSettings();
      return MaterialApp(
        onGenerateTitle: (context) => context.strings.appTitle,
        debugShowCheckedModeBanner: false,
        locale: Locale(settings.language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          _TajikMaterialFallback(),
          _TajikWidgetsFallback(),
          _TajikCupertinoFallback(),
          ...AppLocalizations.localizationsDelegates,
        ],
        theme: journalTheme(Brightness.light),
        darkTheme: journalTheme(Brightness.dark),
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
      (s.today, Icons.today_outlined, Icons.today),
      (s.week, Icons.calendar_view_week_outlined, Icons.calendar_view_week),
      (s.groups, Icons.groups_outlined, Icons.groups),
      (s.settings, Icons.settings_outlined, Icons.settings),
    ];
    final now = schoolNow();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= 700 && constraints.maxHeight >= 340;
        final body = IndexedStack(
          index: _section,
          children: [
            TodayPage(model: model, now: now, openWeek: () => _select(1)),
            WeekPage(model: model, now: now),
            GroupsPage(model),
            SettingsPage(model),
          ],
        );
        return Scaffold(
          appBar: AppBar(
            title: Text(
              sections[_section].$1,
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
              : NavigationBar(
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
        );
      },
    );
  }
}
