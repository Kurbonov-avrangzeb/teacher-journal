// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/models.dart';
import '../data/personalization.dart';
import '../data/teaching_models.dart';
import 'backup_page.dart';
import 'export_journal.dart';
import 'import_students_page.dart';
import 'teaching_content.dart';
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
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(title),
          JournalRows(children: rows),
        ],
      ),
    );
    Widget link(IconData icon, String title, Widget page, {String? subtitle}) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: const Icon(LucideIcons.chevronRight),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => page),
          ),
        );
    return PageList(
      children: [
        section(s.schoolSettings, [
          link(
            LucideIcons.calendar,
            s.calendar,
            CalendarPage(model),
            subtitle: s.settingsCalendarHint,
          ),
          link(
            LucideIcons.bell,
            s.bells,
            CalendarPage(model, initialSection: CalendarSection.bells),
            subtitle: s.settingsBellsHint,
          ),
          link(
            LucideIcons.chartNoAxesColumnIncreasing,
            s.workTypes,
            WorkTypesPage(model),
            subtitle: s.settingsWorkTypesHint,
          ),
          link(
            LucideIcons.messageSquare,
            s.commentTemplates,
            CommentTemplatesPage(model),
            subtitle: s.settingsTemplatesHint,
          ),
        ]),
        section(s.settingsApp, [
          link(
            LucideIcons.palette,
            s.personalization,
            PersonalizationPage(model),
            subtitle: s.settingsPersonalizationHint,
          ),
          ListTile(
            leading: const Icon(LucideIcons.globe),
            title: Text(s.language),
            subtitle: Text(settings.language == 'tg' ? 'Тоҷикӣ' : 'Русский'),
            trailing: const Icon(LucideIcons.chevronRight),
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
                                    const Icon(LucideIcons.check),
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
            LucideIcons.bell,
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
                : s.settingsReminderDelay(settings.reminderMinutes!),
          ),
        ]),
        section(s.settingsProtection, [
          _BackupSettingsRow(model),
          link(
            LucideIcons.arrowLeftRight,
            s.settingsImportExport,
            _DataTransferPage(model),
            subtitle: s.settingsTransferFormats,
          ),
          link(
            LucideIcons.flaskConical,
            s.demoTitle,
            Scaffold(
              appBar: AppBar(title: Text(s.demoTitle)),
              body: ListenableBuilder(
                listenable: model,
                builder: (context, _) => PageList(
                  children: [
                    EmptyCard(
                      icon: model.data!.hasDemo
                          ? LucideIcons.circleCheck
                          : LucideIcons.flaskConical,
                      title: model.data!.hasDemo ? s.demoAdded : s.demoTitle,
                      description: model.data!.hasDemo ? null : s.demoHint,
                      action: model.data!.hasDemo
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
                                              (
                                                s.demoLastThree,
                                                s.demoFirstThree,
                                              ),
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
                ),
              ),
            ),
          ),
        ]),
        Center(
          child: Text(
            '${Personalization.standardTitle} · 0.12.0',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _BackupSettingsRow extends StatefulWidget {
  const _BackupSettingsRow(this.model);

  final JournalViewModel model;

  @override
  State<_BackupSettingsRow> createState() => _BackupSettingsRowState();
}

class _BackupSettingsRowState extends State<_BackupSettingsRow> {
  late Future<DateTime?> _lastBackup = widget.model.backup.lastBackup();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return FutureBuilder<DateTime?>(
      future: _lastBackup,
      builder: (context, snapshot) {
        final date = snapshot.data?.toLocal();
        return ListTile(
          leading: const Icon(LucideIcons.cloudUpload),
          title: Text(s.backup),
          subtitle: date == null
              ? null
              : Text('${s.lastBackup}: ${fullDate(date)}'),
          trailing: const Icon(LucideIcons.chevronRight),
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => BackupPage(widget.model)),
            );
            if (mounted) {
              final refresh = widget.model.backup.lastBackup();
              setState(() {
                _lastBackup = refresh;
              });
            }
          },
        );
      },
    );
  }
}

class _DataTransferPage extends StatelessWidget {
  const _DataTransferPage(this.model);

  final JournalViewModel model;

  Future<JournalGroup?> _chooseGroup(
    BuildContext context, {
    required bool includeArchived,
  }) {
    final s = context.strings;
    final groups = model.data!.groups
        .where((group) => includeArchived || !group.archived)
        .toList();
    return showDialog<JournalGroup>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(s.chooseLessonGroup),
        children: [
          if (groups.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Text(s.noGroups),
            ),
          for (final group in groups)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, group),
              child: Text(group.name),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.settingsImportExport)),
      body: PageList(
        children: [
          JournalRows(
            children: [
              ListTile(
                leading: const Icon(LucideIcons.upload),
                title: Text(s.importStudents),
                subtitle: Text(s.settingsImportFormats),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: () async {
                  final group = await _chooseGroup(
                    context,
                    includeArchived: false,
                  );
                  if (group == null || !context.mounted) return;
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ImportStudentsPage(model, group.id),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(LucideIcons.download),
                title: Text(s.exportJournal),
                subtitle: Text(s.settingsExportFormats),
                trailing: const Icon(LucideIcons.chevronRight),
                onTap: () async {
                  final group = await _chooseGroup(
                    context,
                    includeArchived: true,
                  );
                  if (group == null || !context.mounted) return;
                  await exportJournal(
                    context,
                    model,
                    group: group.id,
                    groupName: group.name,
                    subject: null,
                    anchor: schoolNow(),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
