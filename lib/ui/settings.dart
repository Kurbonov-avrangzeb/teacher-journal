// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/models.dart';
import 'backup_page.dart';
import 'calendar_page.dart';
import 'components.dart';
import 'journal_appearance_page.dart';
import 'journal_view_model.dart';
import 'reminder_settings.dart';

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
            leading: const Icon(Icons.table_rows_outlined),
            title: Text(s.journalAppearance),
            subtitle: Text(s.appearanceHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => JournalAppearancePage(model),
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
                          if (!await model.addDemo() && context.mounted)
                            showSaveError(context);
                        },
                  child: Text(s.demo),
                ),
        ),
      ],
    );
  }
}
