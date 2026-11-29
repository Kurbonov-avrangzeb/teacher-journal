// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/teaching_models.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'schedule_editor.dart';
import 'teaching_content.dart';

enum CalendarSection { periods, bells, holidays }

class CalendarPage extends StatefulWidget {
  const CalendarPage(
    this.model, {
    super.key,
    this.initialSection = CalendarSection.periods,
  });

  final JournalViewModel model;
  final CalendarSection initialSection;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  JournalViewModel get model => widget.model;
  late int _section = widget.initialSection.index;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.calendar)),
      body: SafeArea(
        top: false,
        child: TeachingContent<CalendarConfig>(
          model: model,
          query: 'calendar',
          load: () => model.teaching.calendar(schoolNow()),
          builder: (context, config) => PageList(
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (final (index, label) in [
                    s.calendarPeriods,
                    s.calendarBells,
                    s.calendarHolidays,
                  ].indexed)
                    ChoiceChip(
                      label: Text(label),
                      selected: _section == index,
                      onSelected: (_) => setState(() => _section = index),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_section == 0) ...[
                SectionTitle(s.schoolYear),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.date_range_outlined),
                    title: Text(
                      '${fullDate(config.year.start)} — ${fullDate(config.year.end)}',
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: () async {
                      final range = await pickRange(context, config.year);
                      if (range != null && context.mounted) {
                        await _change(
                          context,
                          () => model.updateTeaching(
                            (data) =>
                                data.saveYear(range, replace: config.year),
                          ),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: 24),
                SectionTitle(s.periods),
                if (config.periods.isEmpty) Text(s.noPeriods),
                for (final period in config.periods)
                  Card(
                    child: ListTile(
                      title: Text(period.title),
                      subtitle: Text(
                        '${fullDate(period.range.start)} — ${fullDate(period.range.end)}',
                      ),
                      onTap: () => _editPeriod(context, config.year, period),
                      trailing: IconButton(
                        tooltip: s.remove,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          if (await confirmAction(
                                context,
                                s.deletePeriodDetails,
                              ) &&
                              context.mounted) {
                            await _change(
                              context,
                              () => model.updateTeaching(
                                (db) => db.removePeriod(period.id),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _editPeriod(context, config.year),
                    icon: const Icon(Icons.add),
                    label: Text(s.newPeriod),
                  ),
                ),
                const SizedBox(height: 24),
                SectionTitle(s.workingDays),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final (index, name) in dayNames(context).indexed)
                      FilterChip(
                        label: Text(name),
                        selected: config.days.contains(index + 1),
                        onSelected: (active) async {
                          final day = index + 1;
                          final days = active
                              ? {...config.days, day}
                              : config.days.difference({day});
                          if (days.isNotEmpty) {
                            await _change(
                              context,
                              () => model.updateTeaching(
                                (data) => data.saveWorkDays(days),
                              ),
                            );
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              if (_section == 1) ...[
                SectionTitle(s.bells),
                if (config.bells.isEmpty) Text(s.noBells),
                for (final bell in config.bells)
                  Card(
                    child: ListTile(
                      title: Text('${s.lessonNumber} ${bell.number}'),
                      subtitle: Text(bell.label),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _editBell(context, existing: bell),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _editBell(
                      context,
                      nextNumber: (config.bells.lastOrNull?.number ?? 0) + 1,
                    ),
                    icon: const Icon(Icons.add_alarm_outlined),
                    label: Text(s.setBell),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              if (_section == 2) ...[
                SectionTitle(s.holidays),
                if (config.exceptions.isEmpty) Text(s.noHolidays),
                for (final item in config.exceptions)
                  Card(
                    child: ListTile(
                      title: Text(item.title),
                      subtitle: Text(
                        '${fullDate(item.range.start)} — ${fullDate(item.range.end)}',
                      ),
                      onTap: () => _editHoliday(context, item),
                      trailing: IconButton(
                        tooltip: s.removeHoliday,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          if (await confirmAction(
                                context,
                                '${s.removeHoliday}: ${item.title}?',
                              ) &&
                              context.mounted) {
                            await _change(
                              context,
                              () => model.updateTeaching(
                                (data) => data.removeException(item.id),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: () => _editHoliday(context),
                    icon: const Icon(Icons.add),
                    label: Text(s.newHoliday),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editBell(
    BuildContext context, {
    LessonTime? existing,
    int nextNumber = 1,
  }) async {
    final result = await showDialog<LessonDraft>(
      context: context,
      builder: (_) => ScheduleEditor(
        title: context.strings.setBell,
        mode: ScheduleEditMode.bell,
        defaultDate: dayOnly(schoolNow()),
        initialTime: existing ?? LessonTime(nextNumber, 480, 525),
        lockNumber: existing != null,
      ),
    );
    if (result != null && context.mounted) {
      await _change(
        context,
        () => model.updateTeaching((db) => db.saveBell(result.time)),
      );
    }
  }

  Future<void> _editPeriod(
    BuildContext context,
    DateRange year, [
    AcademicPeriod? item,
  ]) async {
    final s = context.strings;
    final result = await showDialog<(String, DateRange)>(
      context: context,
      builder: (_) => _NamedRangeEditor(
        title: item == null ? s.newPeriod : s.editPeriod,
        label: s.periodName,
        name: item?.title,
        range: item?.range ?? year,
      ),
    );
    if (result != null && context.mounted) {
      await _change(
        context,
        () => model.updateTeaching(
          (db) => db.savePeriod(result.$2, result.$1, id: item?.id),
        ),
      );
    }
  }

  Future<void> _editHoliday(
    BuildContext context, [
    CalendarException? item,
  ]) async {
    final draft = await showDialog<(String, DateRange)>(
      context: context,
      builder: (_) => _NamedRangeEditor(
        title: item == null
            ? context.strings.newHoliday
            : context.strings.editHoliday,
        label: context.strings.holidayName,
        name: item?.title,
        range:
            item?.range ??
            DateRange(dayOnly(schoolNow()), dayOnly(schoolNow())),
      ),
    );
    if (draft != null && context.mounted) {
      await _change(
        context,
        () => model.updateTeaching(
          (db) => db.saveException(draft.$2, draft.$1, id: item?.id),
        ),
      );
    }
  }
}

Future<void> _change(
  BuildContext context,
  Future<bool> Function() action,
) async {
  if (!await action() && context.mounted) showSaveError(context);
}

class _NamedRangeEditor extends StatefulWidget {
  const _NamedRangeEditor({
    required this.title,
    required this.label,
    this.name,
    required this.range,
  });

  final String title;
  final String label;
  final String? name;
  final DateRange range;

  @override
  State<_NamedRangeEditor> createState() => _NamedRangeEditorState();
}

class _NamedRangeEditorState extends State<_NamedRangeEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);
  late DateRange _range = widget.range;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: widget.label),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? s.requiredField : null,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final selected = await pickRange(context, _range);
                if (selected != null && mounted)
                  setState(() => _range = selected);
              },
              icon: const Icon(Icons.date_range_outlined),
              label: Text(
                '${fullDate(_range.start)} — ${fullDate(_range.end)}',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate())
              Navigator.pop(context, (_name.text, _range));
          },
          child: Text(s.save),
        ),
      ],
    );
  }
}
