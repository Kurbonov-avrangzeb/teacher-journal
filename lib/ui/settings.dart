// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'backup_page.dart';
import 'calendar_page.dart';
import 'comment_templates_page.dart';
import 'components.dart';
import 'personalization_page.dart';
import 'journal_view_model.dart';
import 'reminder_settings.dart';
import 'work_types_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage(this.model, {super.key});

  final JournalViewModel model;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final data = model.data!;
    final settings = data.settings;
    Widget section(String title, List<Widget> rows) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(title),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index != 0) const Divider(height: 1),
                  row,
                ],
              ],
            ),
          ),
        ],
      ),
    );
    Widget link(IconData icon, String title, Widget page, {String? subtitle}) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => page),
          ),
        );
    return PageList(
      children: [
        section(s.schoolSettings, [
          link(
            Icons.calendar_month_outlined,
            s.calendar,
            CalendarPage(model),
            subtitle: s.settingsCalendarHint,
          ),
          link(
            Icons.notifications_none_outlined,
            s.bells,
            CalendarPage(model, initialSection: CalendarSection.bells),
            subtitle: s.settingsBellsHint,
          ),
          link(
            Icons.fact_check_outlined,
            s.workTypes,
            WorkTypesPage(model),
            subtitle: s.settingsWorkTypesHint,
          ),
          link(
            Icons.notes_outlined,
            s.commentTemplates,
            CommentTemplatesPage(model),
          ),
        ]),
        section(s.settingsApp, [
          link(
            Icons.palette_outlined,
            s.personalization,
            PersonalizationPage(model),
            subtitle: s.settingsPersonalizationHint,
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(s.language),
            subtitle: Text(settings.language == 'tg' ? 'Тоҷикӣ' : 'Русский'),
            trailing: const Icon(Icons.chevron_right),
            onTap: model.busy
                ? null
                : () async {
                    final picked = await showDialog<String>(
                      context: context,
                      builder: (context) => SimpleDialog(
                        title: Text(s.language),
                        children: [
                          for (final (code, name) in [
                            ('ru', 'Русский'),
                            ('tg', 'Тоҷикӣ'),
                          ])
                            SimpleDialogOption(
                              onPressed: () => Navigator.pop(context, code),
                              child: Row(
                                children: [
                                  Expanded(child: Text(name)),
                                  if (code == settings.language)
                                    const Icon(Icons.check),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                    if (picked != null &&
                        context.mounted &&
                        !await model.setLanguage(picked) &&
                        context.mounted)
                      showSaveError(context);
                  },
          ),
          link(
            Icons.notifications_outlined,
            s.reminders,
            Scaffold(
              appBar: AppBar(title: Text(s.reminders)),
              body: SafeArea(
                child: ListenableBuilder(
                  listenable: model,
                  builder: (context, _) =>
                      PageList(children: [ReminderSettings(model)]),
                ),
              ),
            ),
            subtitle: settings.reminderMinutes == null
                ? s.reminderOff
                : '${settings.reminderMinutes} · ${s.reminderMinutes}',
          ),
        ]),
        section(s.settingsProtection, [
          link(Icons.backup_outlined, s.backup, BackupPage(model)),
        ]),
        EmptyCard(
          icon: data.hasDemo
              ? Icons.check_circle_outline
              : Icons.science_outlined,
          title: data.hasDemo ? s.demoAdded : s.demoTitle,
          description: data.hasDemo ? null : s.demoHint,
          action: data.hasDemo
              ? null
              : OutlinedButton(
                  onPressed: model.busy
                      ? null
                      : () async {
                          if (!await model.addDemo(
                                groupName: s.demoGroupName,
                                names: [
                                  (s.demoLastOne, s.demoFirstOne),
                                  (s.demoLastTwo, s.demoFirstTwo),
                                  (s.demoLastThree, s.demoFirstThree),
                                ],
                                subjects: [
                                  s.demoMath,
                                  s.demoPhysics,
                                  s.demoComputing,
                                  s.demoTajik,
                                ],
                              ) &&
                              context.mounted)
                            showSaveError(context);
                        },
                  child: Text(s.demo),
                ),
        ),
      ],
    );
  }
}
