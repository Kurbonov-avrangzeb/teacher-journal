// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/models.dart';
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
    return PageList(
      children: [
        SectionTitle(s.schoolSettings),
        Card(
          child: ListTile(
            leading: const Icon(Icons.fact_check_outlined),
            title: Text(s.workTypes),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => WorkTypesPage(model)),
            ),
          ),
        ),

        Card(
          child: ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: Text(s.calendar),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => CalendarPage(model)),
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.notes_outlined),
            title: Text(s.commentTemplates),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => CommentTemplatesPage(model),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SectionTitle(s.appearance),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DropdownButtonFormField<JournalTheme>(
                  key: ValueKey(settings.theme),
                  initialValue: settings.theme,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: s.theme,
                    prefixIcon: const Icon(Icons.contrast_outlined),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: JournalTheme.system,
                      child: Text(s.systemTheme),
                    ),
                    DropdownMenuItem(
                      value: JournalTheme.light,
                      child: Text(s.lightTheme),
                    ),
                    DropdownMenuItem(
                      value: JournalTheme.dark,
                      child: Text(s.darkTheme),
                    ),
                  ],
                  onChanged: model.busy
                      ? null
                      : (value) async {
                          if (value != null &&
                              !await model.setTheme(value) &&
                              context.mounted) {
                            showSaveError(context);
                          }
                        },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: ValueKey(settings.language),
                  initialValue: settings.language,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: s.language,
                    prefixIcon: const Icon(Icons.language),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'ru', child: Text('Русский')),
                    DropdownMenuItem(value: 'tg', child: Text('Тоҷикӣ')),
                  ],
                  onChanged: model.busy
                      ? null
                      : (value) async {
                          if (value != null &&
                              !await model.setLanguage(value) &&
                              context.mounted) {
                            showSaveError(context);
                          }
                        },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(s.personalization),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PersonalizationPage(model),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ReminderSettings(model),
        const SizedBox(height: 24),
        SectionTitle(s.dataSection),
        Card(
          child: ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: Text(s.backup),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => BackupPage(model))),
          ),
        ),
        const SizedBox(height: 12),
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
