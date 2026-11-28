// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

import '../data/teaching_models.dart';
import 'calendar_page.dart';
import 'components.dart';
import 'journal_page.dart';
import 'journal_view_model.dart';
import 'schedule_editor.dart';
import 'teaching_content.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({
    super.key,
    required this.model,
    required this.now,
    required this.openWeek,
  });

  final JournalViewModel model;
  final DateTime now;
  final VoidCallback openWeek;

  @override
  Widget build(BuildContext context) {
    final today = dayOnly(now);
    return TeachingContent<(List<Lesson>, Lesson?)>(
      model: model,
      query: dateKey(today),
      load: () => model.teaching.agenda(now),
      builder: (context, result) {
        final (todayLessons, upcoming) = result;
        final s = context.strings;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        return PageList(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.inverseSurface,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.wb_sunny_outlined,
                      color: colors.inversePrimary,
                      size: 32,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      fullDate(today),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.inversePrimary,
                      ),
                    ),
                    Text(
                      dayNames(context)[today.weekday - 1],
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: colors.onInverseSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (upcoming != null) ...[
              SectionTitle(s.nextLesson),
              _LessonTile(
                lesson: upcoming,
                onTap: () => showLesson(context, model, upcoming),
                showDate: true,
              ),
              const SizedBox(height: 20),
            ],
            SectionTitle(s.schedule),
            if (todayLessons.isEmpty)
              EmptyCard(
                icon: Icons.event_available_outlined,
                title: s.noLessons,
                action: OutlinedButton.icon(
                  onPressed: openWeek,
                  icon: const Icon(Icons.calendar_view_week_outlined),
                  label: Text(s.week),
                ),
              ),
            for (final lesson in todayLessons)
              _LessonTile(
                lesson: lesson,
                onTap: () => showLesson(context, model, lesson),
              ),
          ],
        );
      },
    );
  }
}

class WeekPage extends StatefulWidget {
  const WeekPage({super.key, required this.model, required this.now});

  final JournalViewModel model;
  final DateTime now;

  @override
  State<WeekPage> createState() => _WeekPageState();
}

class _WeekPageState extends State<WeekPage> {
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final model = widget.model;
    final now = widget.now;
    final start = shiftDay(now, 1 - now.weekday + 7 * _offset);
    final end = shiftDay(start, 6);
    final range = DateRange(start, end);
    return PageList(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: s.previousWeek,
                      onPressed: () => setState(() => _offset--),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        '${shortDate(start)} — ${fullDate(end)}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: s.nextWeek,
                      onPressed: () => setState(() => _offset++),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                if (_offset != 0)
                  TextButton(
                    onPressed: () => setState(() => _offset = 0),
                    child: Text(s.currentWeek),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            FilledButton.icon(
              onPressed: () => _editSchedule(context, start, recurring: true),
              icon: const Icon(Icons.add),
              label: Text(s.newRule),
            ),
            OutlinedButton(
              onPressed: () => _editSchedule(context, start, recurring: false),
              child: Text(s.oneOff),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => CalendarPage(model)),
              ),
              child: Text(s.calendar),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TeachingContent<(CalendarConfig, List<Lesson>, List<ScheduleRule>)>(
          model: model,
          query: dateKey(start),
          load: () async {
            final config = await model.teaching.calendar(start);
            final lessons = await model.teaching.lessons(range);
            return (config, lessons, await model.teaching.rules(config.year));
          },
          builder: (context, result) {
            final (config, lessons, rules) = result;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lessons.isEmpty && config.bells.isEmpty)
                  EmptyCard(
                    icon: Icons.calendar_view_week_outlined,
                    title: s.noSchedule,
                    description: s.weekHint,
                  )
                else
                  _WeekGrid(
                    model: model,
                    start: start,
                    config: config,
                    lessons: lessons,
                  ),
                const SizedBox(height: 20),
                SectionTitle(s.rules),
                if (rules.isEmpty) Text(s.noRules),
                for (final rule in rules)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        title: Text(
                          rule.groups
                              .map((item) => item.subjectName)
                              .toSet()
                              .join(', '),
                        ),
                        subtitle: Text(
                          [
                            '${dayNames(context)[rule.weekday - 1]} · ${rule.time.label}',
                            rule.groups
                                .map((item) => item.groupName)
                                .join(', '),
                            '${fullDate(rule.range.start)} — ${fullDate(rule.range.end)}',
                          ].join('\n'),
                        ),
                        trailing: IconButton(
                          tooltip: s.editRule,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _editSchedule(
                            context,
                            start,
                            recurring: true,
                            rule: rule,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _editSchedule(
    BuildContext context,
    DateTime weekStart, {
    required bool recurring,
    ScheduleRule? rule,
  }) async {
    final model = widget.model;
    final anchor = _offset == 0 ? dayOnly(widget.now) : weekStart;
    final config = await model.teaching.calendar(anchor);
    final available = await model.teaching.availableGroups();
    if (!context.mounted) return;
    final s = context.strings;
    if (available.isEmpty && rule == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.groupSubjectsRequired)));
      return;
    }
    var start = anchor;
    if (rule != null) {
      if (anchor.isBefore(rule.range.start)) start = rule.range.start;
      if (anchor.isAfter(rule.range.end)) start = shiftDay(rule.range.end, 1);
    }
    final end = rule == null
        ? config.year.end
        : (rule.range.end.isBefore(start) ? config.year.end : rule.range.end);
    final groups = {
      for (final group in available) group.id: group,
      for (final group in rule?.groups ?? <TeachingGroup>[]) group.id: group,
    }.values.toList();
    final draft = await showDialog<LessonDraft>(
      context: context,
      builder: (_) => ScheduleEditor(
        title: !recurring
            ? s.oneOff
            : rule == null
            ? s.newRule
            : s.editRule,
        mode: recurring ? ScheduleEditMode.recurring : ScheduleEditMode.oneTime,
        defaultDate: start,
        endDate: end.isBefore(start) ? start : end,
        initialTime:
            rule?.time ??
            config.bells.firstOrNull ??
            const LessonTime(1, 480, 525),
        weekday: rule?.weekday,
        room: rule?.room ?? '',
        groups: groups,
        initialGroups:
            rule?.groups.map((group) => group.id).toSet() ?? const {},
        bells: config.bells,
        workDays: config.days,
        editingRule: rule != null,
      ),
    );
    if (draft == null || !context.mounted) return;
    final success = await model.updateTeaching((db) async {
      if (recurring) {
        await db.saveRule(
          weekday: draft.weekday,
          range: draft.range,
          time: draft.time,
          room: draft.room,
          groupSubjects: draft.groupIds,
          previousId: rule?.id,
        );
      } else {
        await db.addLesson(
          draft.range.start,
          draft.time,
          draft.room,
          draft.groupIds,
        );
      }
    });
    if (!success && context.mounted) showSaveError(context);
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.onTap,
    this.showDate = false,
  });
  final Lesson lesson;
  final VoidCallback onTap;
  final bool showDate;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      child: ListTile(
        leading: Icon(
          lesson.canceled
              ? Icons.event_busy_outlined
              : Icons.event_note_outlined,
        ),
        title: Text(lesson.subjects),
        subtitle: Text(
          [
            [
              if (showDate) shortDate(lesson.date),
              lesson.time.label,
              lesson.groupNames,
            ].join(' · '),
            if (lesson.room.isNotEmpty)
              '${context.strings.room}: ${lesson.room}',
            statusLabel(context, lesson),
          ].join('\n'),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    ),
  );
}

class _WeekGrid extends StatelessWidget {
  const _WeekGrid({
    required this.model,
    required this.start,
    required this.config,
    required this.lessons,
  });

  final JournalViewModel model;
  final DateTime start;
  final CalendarConfig config;
  final List<Lesson> lessons;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final slots =
        {
          for (final bell in config.bells) (bell.number, bell.start, bell.end),
          for (final lesson in lessons)
            (lesson.time.number, lesson.time.start, lesson.time.end),
        }.toList()..sort(
          (a, b) => a.$2 != b.$2 ? a.$2.compareTo(b.$2) : a.$1.compareTo(b.$1),
        );
    final days = {
      ...config.days,
      for (final lesson in lessons) lesson.date.weekday,
    }.toList()..sort();
    final header = 52 * scale;
    final rowHeight = 86 * scale;
    final grid = BorderSide(color: colors.outlineVariant);
    TableSpan span(double size) => TableSpan(
      extent: FixedTableSpanExtent(size),
      foregroundDecoration: TableSpanDecoration(
        border: TableSpanBorder(trailing: grid),
      ),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: header + rowHeight * days.length,
        child: TableView.builder(
          columnCount: slots.length + 1,
          rowCount: days.length + 1,
          pinnedColumnCount: 1,
          pinnedRowCount: 1,
          columnBuilder: (index) => span(index == 0 ? 78 * scale : 152 * scale),
          rowBuilder: (index) => span(index == 0 ? header : rowHeight),
          cellBuilder: (context, cell) {
            final column = cell.column;
            final row = cell.row;
            Widget child;
            if (row == 0 && column == 0) {
              child = Text(
                context.strings.week,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
            } else if (row == 0) {
              final (number, start, end) = slots[column - 1];
              child = Text(
                '${context.strings.lessonNumber} $number\n${minuteLabel(start)}–${minuteLabel(end)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              );
            } else if (column == 0) {
              final day = days[row - 1];
              child = Text(
                '${dayNames(context)[day - 1]}\n${shortDate(shiftDay(start, day - 1))}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              );
            } else {
              final day = days[row - 1];
              final (number, start, end) = slots[column - 1];
              final items = lessons
                  .where(
                    (lesson) =>
                        lesson.date.weekday == day &&
                        lesson.time.number == number &&
                        lesson.time.start == start &&
                        lesson.time.end == end,
                  )
                  .toList();
              child = items.isEmpty
                  ? const Text('—')
                  : InkWell(
                      onTap: () async {
                        if (items.length == 1) {
                          await showLesson(context, model, items.single);
                          return;
                        }
                        final chosen = await showDialog<Lesson>(
                          context: context,
                          builder: (context) => SimpleDialog(
                            title: Text(context.strings.schedule),
                            children: [
                              for (final lesson in items)
                                SimpleDialogOption(
                                  onPressed: () =>
                                      Navigator.pop(context, lesson),
                                  child: Text(
                                    '${lesson.subjects} · ${lesson.groupNames}',
                                  ),
                                ),
                            ],
                          ),
                        );
                        if (chosen != null && context.mounted)
                          await showLesson(context, model, chosen);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Text(
                          [
                            items.first.subjects,
                            items.first.groupNames,
                            if (items.length > 1)
                              '+${items.length - 1}'
                            else
                              statusLabel(context, items.first),
                          ].join('\n'),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
            }
            return TableViewCell(
              child: ColoredBox(
                color: row == 0 || column == 0
                    ? colors.surfaceContainerHigh
                    : colors.surfaceContainerLowest,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Center(child: child),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

Future<void> showLesson(
  BuildContext context,
  JournalViewModel model,
  Lesson lesson,
) async {
  final s = context.strings;
  final action = await showDialog<(String, TeachingGroup?)>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(lesson.subjects),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: Text(
            [
              '${fullDate(lesson.date)} · ${lesson.time.label}',
              lesson.groupNames,
              if (lesson.room.isNotEmpty) '${s.room}: ${lesson.room}',
              statusLabel(context, lesson),
            ].join('\n'),
          ),
        ),
        for (final group in lesson.groups)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('journal', group)),
            child: Text('${s.openJournal} · ${group.groupName}'),
          ),
        if (!lesson.canceled &&
            lesson.status == LessonStatus.planned &&
            !lesson.date.isAfter(dayOnly(schoolNow())))
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('held', null)),
            child: Text(s.markHeld),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, ('move', null)),
          child: Text(s.moveLesson),
        ),
        if (lesson.status == LessonStatus.canceled)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('restore', null)),
            child: Text(s.restoreLesson),
          )
        else if (!lesson.canceled)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('cancel', null)),
            child: Text(s.cancelLesson),
          ),
      ],
    ),
  );
  if (action == null || !context.mounted) return;
  switch (action.$1) {
    case 'journal':
      final group = action.$2!;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => JournalPage(
            model: model,
            groupId: group.groupId,
            groupName: group.groupName,
            subject: group.subjectId,
            focusLessonId: lesson.id,
            focusDate: lesson.date,
          ),
        ),
      );
    case 'move':
      final draft = await showDialog<LessonDraft>(
        context: context,
        builder: (_) => ScheduleEditor(
          title: s.moveLesson,
          mode: ScheduleEditMode.move,
          defaultDate: lesson.date,
          initialTime: lesson.time,
          room: lesson.room,
        ),
      );
      if (draft == null || !context.mounted) return;
      if (!await confirmAction(context, s.keepRecords) || !context.mounted)
        return;
      if (!await model.updateTeaching(
            (db) => db.moveLesson(
              lesson.id,
              draft.range.start,
              draft.time,
              draft.room,
            ),
          ) &&
          context.mounted) {
        showSaveError(context);
      }
    default:
      final status = switch (action.$1) {
        'held' => LessonStatus.held,
        'cancel' => LessonStatus.canceled,
        _ => LessonStatus.planned,
      };
      if (status == LessonStatus.canceled &&
          (!await confirmAction(context, s.keepRecords) || !context.mounted))
        return;
      if (!await model.updateTeaching(
            (db) => db.setStatus(lesson.id, status),
          ) &&
          context.mounted) {
        showSaveError(context);
      }
  }
}
