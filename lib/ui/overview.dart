// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

import '../data/teaching_models.dart';
import 'calendar_page.dart';
import 'components.dart';
import 'journal_page.dart';
import 'lesson_details_page.dart';
import 'lesson_bulk_page.dart';
import 'journal_view_model.dart';
import 'schedule_editor.dart';
import 'schedule_management.dart';
import 'schedule_photo_page.dart';
import 'teaching_content.dart';
import 'theme.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key, required this.model, required this.now});

  final JournalViewModel model;
  final DateTime now;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 3, vsync: this);
  int _current = 0;
  final _visited = {0};
  double _drag = 0;
  double _edge = 0;
  bool _atStart = false, _atEnd = false;
  static const _threshold = 65.0;

  void _select(int index) {
    if (index == _current || index < 0 || index >= _tabs.length) return;
    setState(() {
      _current = index;
      _visited.add(index);
    });
    _tabs.animateTo(index);
  }

  bool _weekScroll(ScrollNotification event) {
    if (_current != 1 || event.metrics.axis != Axis.horizontal) return false;
    if (event is ScrollStartNotification) {
      _edge = 0;
      _atStart = event.metrics.extentBefore <= 1;
      _atEnd = event.metrics.extentAfter <= 1;
    }
    if (event is ScrollUpdateNotification) _edge = 0;
    if (event is OverscrollNotification &&
        event.dragDetails != null &&
        ((event.overscroll < 0 && _atStart) ||
            (event.overscroll > 0 && _atEnd))) {
      _edge += event.overscroll;
    }
    if (event is ScrollEndNotification && _edge.abs() >= _threshold) {
      final target = _current + _edge.sign.toInt();
      _edge = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _current == 1) _select(target);
      });
    }
    return false;
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabs,
              indicator: BoxDecoration(
                gradient: journalActionGradient(context),
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: journalActionForeground(context),
              unselectedLabelColor: Theme.of(
                context,
              ).colorScheme.onSurfaceVariant,
              labelPadding: const EdgeInsets.symmetric(horizontal: 3),
              tabs: [
                Tab(height: 44, text: s.today),
                Tab(height: 44, text: s.week),
                Tab(height: 44, text: s.month),
              ],
              onTap: _select,
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => _drag = 0,
            onHorizontalDragUpdate: (event) => _drag += event.primaryDelta ?? 0,
            onHorizontalDragEnd: (_) {
              if (_drag.abs() >= _threshold)
                _select(_current - _drag.sign.toInt());
            },
            child: NotificationListener<ScrollNotification>(
              onNotification: _weekScroll,
              child: IndexedStack(
                index: _current,
                children: [
                  TodayPage(model: widget.model, now: widget.now),
                  if (_visited.contains(1))
                    WeekPage(model: widget.model, now: widget.now)
                  else
                    const SizedBox.shrink(),
                  if (_visited.contains(2))
                    MonthPage(model: widget.model, now: widget.now)
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.model, required this.now});

  final JournalViewModel model;
  final DateTime now;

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
            Card(
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Row(
                  children: [
                    Icon(LucideIcons.calendar, color: colors.primary, size: 19),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        '${dayNames(context)[today.weekday - 1]}, ${fullDate(today)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      s.todayLessonCount(todayLessons.length),
                      style: theme.textTheme.bodySmall,
                    ),
                    IconButton(
                      tooltip: s.topicSearch,
                      icon: const Icon(LucideIcons.search),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => LessonTopicSearchPage(
                            model,
                            (context, lesson) =>
                                showLesson(context, model, lesson),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (upcoming != null) ...[
              SectionTitle(s.nextLesson),
              _NextLessonCard(lesson: upcoming, model: model),
              const SizedBox(height: 18),
            ],
            SectionTitle(s.todayLessons),
            if (todayLessons.isEmpty)
              Card(
                child: ListTile(
                  leading: const Icon(LucideIcons.calendarCheck),
                  title: Text(s.noLessons),
                  trailing: IconButton(
                    tooltip: s.oneOff,
                    icon: const Icon(LucideIcons.plus),
                    onPressed: () =>
                        editSchedule(context, model, today, recurring: false),
                  ),
                ),
              ),
            for (final lesson in todayLessons)
              _LessonTile(lesson: lesson, model: model),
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
  DateTime? _selectedWeek;
  bool _grid = true;

  DateTime _monday(DateTime date) => shiftDay(date, 1 - date.weekday);

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final model = widget.model;
    final now = widget.now;
    final current = _monday(now);
    final start = _selectedWeek ?? current;
    final end = shiftDay(start, 6);
    final range = DateRange(start, end);
    return PageList(
      children: [
        Row(
          children: [
            _PeriodArrow(
              tooltip: s.previousWeek,
              icon: LucideIcons.chevronLeft,
              onPressed: () =>
                  setState(() => _selectedWeek = shiftDay(start, -7)),
            ),
            Expanded(
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                onPressed: () async {
                  final date = await pickDay(context, start);
                  if (date != null && mounted) {
                    setState(() => _selectedWeek = _monday(date));
                  }
                },
                child: Text(
                  '${shortDate(start)} — ${shortDate(end)}',
                  textAlign: TextAlign.center,
                  semanticsLabel:
                      '${s.chooseScheduleDate}: ${fullDate(start)} — ${fullDate(end)}',
                ),
              ),
            ),
            _PeriodArrow(
              tooltip: s.nextWeek,
              icon: LucideIcons.chevronRight,
              onPressed: () =>
                  setState(() => _selectedWeek = shiftDay(start, 7)),
            ),
            const SizedBox(width: 6),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 9),
                foregroundColor: Theme.of(context).colorScheme.onSurface,
              ),
              onPressed: () => setState(() => _selectedWeek = null),
              icon: const Icon(LucideIcons.calendar, size: 16),
              label: Text(s.today),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _WeekViewSwitch(
                grid: _grid,
                onChanged: (value) => setState(() => _grid = value),
              ),
            ),
            const SizedBox(width: 4),
            IconButton.outlined(
              tooltip: s.schedulePhoto,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SchedulePhotoPage(model),
                ),
              ),
              icon: const Icon(LucideIcons.image, size: 20),
            ),
            PopupMenuButton<bool>(
              tooltip: s.addScheduleLesson,
              icon: const Icon(LucideIcons.plus),
              onSelected: (recurring) => editSchedule(
                context,
                model,
                start == current ? dayOnly(now) : start,
                recurring: recurring,
              ),
              itemBuilder: (_) => [
                PopupMenuItem(value: true, child: Text(s.newRule)),
                PopupMenuItem(value: false, child: Text(s.oneOff)),
              ],
            ),
            PopupMenuButton<int>(
              tooltip: s.scheduleActions,
              icon: const Icon(LucideIcons.ellipsis),
              onSelected: (action) => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => switch (action) {
                    0 => SchedulePhotoPage(model),
                    1 => CalendarPage(model),
                    _ => Scaffold(
                      appBar: AppBar(title: Text(s.scheduleManagement)),
                      body: SafeArea(
                        child: TeachingContent<List<ScheduleRule>>(
                          model: model,
                          query: dateKey(start),
                          load: () async => model.teaching.rules(
                            (await model.teaching.calendar(start)).year,
                          ),
                          builder: (context, rules) => PageList(
                            children: [
                              if (rules.isEmpty) Text(s.noRules),
                              for (final rule in rules) RuleCard(model, rule),
                            ],
                          ),
                        ),
                      ),
                    ),
                  },
                ),
              ),
              itemBuilder: (_) => [
                PopupMenuItem(value: 0, child: Text(s.schedulePhoto)),
                PopupMenuItem(value: 1, child: Text(s.calendar)),
                PopupMenuItem(value: 2, child: Text(s.scheduleManagement)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        TeachingContent<(CalendarConfig, List<Lesson>)>(
          model: model,
          query: dateKey(start),
          load: () async {
            final config = await model.teaching.calendar(start);
            final lessons = await model.teaching.lessons(range);
            return (config, lessons);
          },
          builder: (context, result) {
            final (config, lessons) = result;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lessons.isEmpty && config.bells.isEmpty)
                  EmptyCard(
                    icon: LucideIcons.calendarDays,
                    title: s.noSchedule,
                    description: s.weekHint,
                  )
                else if (_grid)
                  _WeekGrid(
                    model: model,
                    start: start,
                    today: dayOnly(now),
                    now: now,
                    config: config,
                    lessons: lessons,
                  )
                else if (lessons.isEmpty)
                  Text(s.noSchedule)
                else
                  for (final (index, lesson) in lessons.indexed) ...[
                    if (index == 0 || lessons[index - 1].date != lesson.date)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 6),
                        child: SectionTitle(
                          '${dayNames(context)[lesson.date.weekday - 1]} · ${shortDate(lesson.date)}',
                        ),
                      ),
                    _LessonTile(lesson: lesson, model: model),
                  ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class MonthPage extends StatefulWidget {
  const MonthPage({super.key, required this.model, required this.now});

  final JournalViewModel model;
  final DateTime now;

  @override
  State<MonthPage> createState() => _MonthPageState();
}

class _MonthPageState extends State<MonthPage> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final today = dayOnly(widget.now);
    final day = _selected ?? today;
    final start = DateTime(day.year, day.month);
    final end = DateTime(day.year, day.month + 1, 0);
    final range = DateRange(start, end);
    final label = '${s.monthNames.split(';')[start.month - 1]} ${start.year}';
    final current = day.year == today.year && day.month == today.month;
    return PageList(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: s.prevMonth,
                      onPressed: () => setState(
                        () => _selected = DateTime(start.year, start.month - 1),
                      ),
                      icon: const Icon(LucideIcons.chevronLeft),
                    ),
                    Expanded(
                      child: Tooltip(
                        message: s.chooseScheduleDate,
                        child: TextButton(
                          onPressed: () async {
                            final date = await pickDay(context, day);
                            if (date != null && mounted)
                              setState(() => _selected = date);
                          },
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: s.nextMonth,
                      onPressed: () => setState(
                        () => _selected = DateTime(start.year, start.month + 1),
                      ),
                      icon: const Icon(LucideIcons.chevronRight),
                    ),
                  ],
                ),
                if (!current)
                  TextButton(
                    onPressed: () => setState(() => _selected = null),
                    child: Text(s.currentMonth),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        TeachingContent<(CalendarConfig, List<Lesson>)>(
          model: widget.model,
          query: dateKey(start),
          load: () async => (
            await widget.model.teaching.calendar(start),
            await widget.model.teaching.lessons(range),
          ),
          builder: (context, result) {
            final (calendar, lessons) = result;
            final byDay = <DateTime, List<Lesson>>{};
            for (final lesson in lessons) {
              byDay.putIfAbsent(lesson.date, () => []).add(lesson);
            }
            final selectedLessons = byDay[day] ?? const [];
            final holiday = calendar.exceptions
                .where(
                  (item) =>
                      !day.isBefore(item.range.start) &&
                      !day.isAfter(item.range.end),
                )
                .firstOrNull;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MonthGrid(
                  start: start,
                  end: end,
                  today: today,
                  selected: day,
                  lessons: byDay,
                  choose: (date) => setState(() => _selected = date),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    s.scheduleDots,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SectionTitle(
                        '${dayNames(context)[day.weekday - 1]} · ${fullDate(day)}',
                      ),
                    ),
                    IconButton(
                      tooltip: s.oneOff,
                      icon: const Icon(LucideIcons.plus),
                      onPressed: () => editSchedule(
                        context,
                        widget.model,
                        day,
                        recurring: false,
                      ),
                    ),
                  ],
                ),
                if (holiday != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(holiday.title),
                  ),
                if (holiday == null && !calendar.days.contains(day.weekday))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(s.nonWorking),
                  ),
                if (selectedLessons.isEmpty)
                  EmptyCard(
                    icon: LucideIcons.calendarCheck,
                    title: s.noLessonsForDate,
                  ),
                for (final lesson in selectedLessons)
                  _LessonTile(lesson: lesson, model: widget.model),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.start,
    required this.end,
    required this.today,
    required this.selected,
    required this.lessons,
    required this.choose,
  });

  final DateTime start;
  final DateTime end;
  final DateTime today;
  final DateTime selected;
  final Map<DateTime, List<Lesson>> lessons;
  final ValueChanged<DateTime> choose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.strings;
    final colors = theme.colorScheme;
    final blank = start.weekday - 1;
    final rows = (blank + end.day + 6) ~/ 7;
    final weekdays = [s.mon, s.tue, s.wed, s.thu, s.fri, s.sat, s.sun];
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Table(
          children: [
            TableRow(
              children: [
                for (final name in weekdays)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
              ],
            ),
            for (var row = 0; row < rows; row++)
              TableRow(
                children: [
                  for (var col = 0; col < 7; col++)
                    if (row * 7 + col < blank ||
                        row * 7 + col >= blank + end.day)
                      const SizedBox(height: 48)
                    else
                      _day(
                        context,
                        shiftDay(start, row * 7 + col - blank),
                        colors,
                      ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _day(BuildContext context, DateTime date, ColorScheme colors) {
    final count = lessons[date]?.length ?? 0;
    final active = date == selected;
    return Padding(
      padding: const EdgeInsets.all(1),
      child: Semantics(
        label: '${fullDate(date)} · ${context.strings.lessonRecords}: $count',
        selected: active,
        child: Material(
          color: active ? colors.primary : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: date == today
                ? BorderSide(color: colors.primary)
                : BorderSide.none,
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            onTap: () => choose(date),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      '${date.day}',
                      maxLines: 1,
                      style: TextStyle(
                        color: active ? colors.onPrimary : colors.onSurface,
                      ),
                    ),
                  ),
                  if (count > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.circle,
                        size: 5,
                        color: active
                            ? colors.onPrimary
                            : journalScheduleGreen(context),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NextLessonCard extends StatelessWidget {
  const _NextLessonCard({required this.lesson, required this.model});
  final Lesson lesson;
  final JournalViewModel model;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final s = context.strings;
    return Card(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.primary.withValues(alpha: .6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                colors.primary.withValues(alpha: .20),
                colors.surfaceContainerLowest,
              ),
              colors.surfaceContainerLowest,
            ],
          ),
        ),
        child: InkWell(
          onTap: () => openLessonJournal(context, model, lesson),
          onLongPress: () => showLesson(context, model, lesson),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: colors.onSurface),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.clock3,
                        size: 18,
                        color: colors.onSurface,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(shortDate(lesson.date))),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    lesson.groupNames,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  Text(lesson.subjects),
                  const SizedBox(height: 6),
                  Text(
                    [
                      lesson.time.label,
                      if (lesson.room.isNotEmpty) '${s.room} ${lesson.room}',
                    ].join(' · '),
                  ),
                  const SizedBox(height: 11),
                  FilledButton.icon(
                    onPressed: () => openLessonJournal(context, model, lesson),
                    icon: const Icon(LucideIcons.bookOpen),
                    label: Text(s.openJournal),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PeriodArrow extends StatelessWidget {
  const _PeriodArrow({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.outlined(
    tooltip: tooltip,
    icon: Icon(icon, size: 21),
    onPressed: onPressed,
  );
}

class _WeekViewSwitch extends StatelessWidget {
  const _WeekViewSwitch({required this.grid, required this.onChanged});

  final bool grid;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final s = context.strings;
    return Material(
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      color: colors.surfaceContainerLow,
      child: Row(
        children: [
          for (final (value, icon, label) in [
            (true, LucideIcons.layoutGrid, s.scheduleGrid),
            (false, LucideIcons.list, s.scheduleList),
          ])
            Expanded(
              child: Semantics(
                selected: grid == value,
                child: Ink(
                  decoration: grid == value
                      ? BoxDecoration(
                          gradient: journalActionGradient(context),
                          borderRadius: BorderRadius.circular(9),
                        )
                      : null,
                  child: InkWell(
                    onTap: () => onChanged(value),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (MediaQuery.sizeOf(context).width >= 365) ...[
                            Icon(
                              icon,
                              size: 16,
                              color: grid == value
                                  ? journalActionForeground(context)
                                  : colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Flexible(
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: grid == value
                                    ? journalActionForeground(context)
                                    : colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({required this.lesson, required this.model});

  final Lesson lesson;
  final JournalViewModel model;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = _lessonAccent(context, lesson);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openLessonJournal(context, model, lesson),
          onLongPress: () => showLesson(context, model, lesson),
          child: Padding(
            padding: const EdgeInsets.only(left: 11),
            child: Row(
              children: [
                Text(
                  '${minuteLabel(lesson.time.start)}\n${minuteLabel(lesson.time.end)}',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.32,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 9),
                _LessonStripe(accent),
                const SizedBox(width: 9),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson.groupNames,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          lesson.subjects,
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (lesson.room.isNotEmpty || lesson.canceled)
                          Text(
                            [
                              if (lesson.room.isNotEmpty)
                                '${context.strings.room} ${lesson.room}',
                              if (lesson.canceled) statusLabel(context, lesson),
                            ].join(' · '),
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: context.strings.lessonActions,
                  onPressed: () => showLesson(context, model, lesson),
                  icon: const Icon(LucideIcons.chevronRight),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Color _lessonAccent(BuildContext context, Lesson lesson) {
  final colors = Theme.of(context).colorScheme;
  if (lesson.canceled) return colors.error;
  final tones = [
    journalScheduleGreen(context),
    colors.primary,
    colors.tertiary,
  ];
  final subject = lesson.groups.firstOrNull?.subjectId ?? 1;
  return tones[((subject - 1) % tones.length)];
}

class _LessonStripe extends StatelessWidget {
  const _LessonStripe(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 4,
    height: 32,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(3),
    ),
  );
}

class _WeekGrid extends StatelessWidget {
  const _WeekGrid({
    required this.model,
    required this.start,
    required this.today,
    required this.now,
    required this.config,
    required this.lessons,
  });

  final JournalViewModel model;
  final DateTime start;
  final DateTime today;
  final DateTime now;
  final CalendarConfig config;
  final List<Lesson> lessons;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final bySlot = <(int, int, int, int), List<Lesson>>{};
    for (final lesson in lessons) {
      final time = lesson.time;
      bySlot
          .putIfAbsent((
            lesson.date.weekday,
            time.number,
            time.start,
            time.end,
          ), () => [])
          .add(lesson);
    }
    final slots =
        {
          for (final bell in config.bells) (bell.number, bell.start, bell.end),
          for (final (_, number, from, to) in bySlot.keys) (number, from, to),
        }.toList()..sort((a, b) {
          final number = a.$1.compareTo(b.$1);
          return number == 0 ? a.$2.compareTo(b.$2) : number;
        });
    final days = {
      ...config.days,
      for (final lesson in lessons) lesson.date.weekday,
      if (!today.isBefore(start) && !today.isAfter(shiftDay(start, 6)))
        today.weekday,
    }.toList()..sort();
    final mondayToSunday = context.strings.scheduleWeekdaysShort.split(';');
    final header = 42 * scale;
    final rowHeight = 61 * scale;
    final timeWidth = 63 * scale;
    final grid = BorderSide(color: colors.outlineVariant);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = ((constraints.maxWidth - timeWidth) / 3).clamp(
            80 * scale,
            112 * scale,
          );
          return SizedBox(
            height: (header + rowHeight * slots.length).clamp(
              header,
              (MediaQuery.sizeOf(context).height * .64).clamp(
                header,
                double.infinity,
              ),
            ),
            child: TableView.builder(
              key: ValueKey(dateKey(start)),
              columnCount: days.length + 1,
              rowCount: slots.length + 1,
              pinnedColumnCount: 1,
              pinnedRowCount: 1,
              columnBuilder: (index) => TableSpan(
                extent: FixedTableSpanExtent(index == 0 ? timeWidth : width),
              ),
              rowBuilder: (index) => TableSpan(
                extent: FixedTableSpanExtent(index == 0 ? header : rowHeight),
              ),
              cellBuilder: (context, cell) {
                final column = cell.column;
                final row = cell.row;
                final date = column == 0
                    ? null
                    : shiftDay(start, days[column - 1] - 1);
                final isToday = date == today;
                final dark = colors.brightness == Brightness.dark;
                final background = isToday
                    ? Color.alphaBlend(
                        colors.primary.withValues(alpha: row == 0 ? .22 : .12),
                        colors.surface,
                      )
                    : row == 0 || column == 0
                    ? colors.surfaceContainerLow
                    : colors.surface;
                Widget content;
                if (row == 0) {
                  content = Center(
                    child: Text(
                      date == null
                          ? context.strings.lessonTimeHeader
                          : '${mondayToSunday[date.weekday - 1]} ${date.day}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isToday && dark
                            ? colors.primary
                            : colors.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                } else {
                  final (number, from, to) = slots[row - 1];
                  final items = date == null
                      ? null
                      : bySlot[(date.weekday, number, from, to)];
                  if (date == null) {
                    content = Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '№$number',
                            semanticsLabel:
                                '${context.strings.lessonNumber} $number',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: journalLessonNumber(colors),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${minuteLabel(from)}\n${minuteLabel(to)}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.23,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  } else if (items == null) {
                    content = Center(
                      child: Text(
                        '—',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    );
                  } else {
                    final lesson = items.first;
                    final accent = _lessonAccent(context, lesson);
                    final active =
                        isToday &&
                        !lesson.canceled &&
                        now.hour * 60 + now.minute >= from &&
                        now.hour * 60 + now.minute < to;
                    final shape = RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: active ? colors.primary : colors.outlineVariant,
                        width: active ? 1.5 : 1,
                      ),
                    );
                    content = Padding(
                      padding: const EdgeInsets.all(2.5),
                      child: Tooltip(
                        message:
                            '${lesson.groupNames} · ${lesson.subjects} · ${statusLabel(context, lesson)}',
                        child: Material(
                          shape: shape,
                          clipBehavior: Clip.antiAlias,
                          color: Color.alphaBlend(
                            accent.withValues(alpha: active ? .22 : .045),
                            colors.surfaceContainerLowest,
                          ),
                          child: InkWell(
                            onTap: () => _choose(context, items, false),
                            onLongPress: () => _choose(context, items, true),
                            onSecondaryTap: () => _choose(context, items, true),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Row(
                                children: [
                                  _LessonStripe(accent),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${lesson.groupNames.replaceAll(RegExp(r"(?:Группа|Гурӯҳи?) (?=\d)", caseSensitive: false), "")}${items.length > 1 ? " +${items.length - 1}" : ""}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            height: 1.15,
                                          ),
                                        ),
                                        Text(
                                          lesson.subjects,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            height: 1.2,
                                            color: colors.onSurfaceVariant,
                                            decoration: lesson.canceled
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                }
                return TableViewCell(
                  child: Container(
                    decoration: BoxDecoration(
                      color: background,
                      border: Border(right: grid, bottom: grid),
                    ),
                    child: content,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _choose(
    BuildContext context,
    List<Lesson> items,
    bool actions,
  ) async {
    final lesson = items.length == 1
        ? items.single
        : await showDialog<Lesson>(
            context: context,
            builder: (context) => SimpleDialog(
              title: Text(context.strings.chooseLesson),
              children: [
                for (final lesson in items)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, lesson),
                    child: Text('${lesson.subjects} · ${lesson.groupNames}'),
                  ),
              ],
            ),
          );
    if (lesson == null || !context.mounted) return;
    if (actions) {
      await showLesson(context, model, lesson);
    } else {
      await openLessonJournal(context, model, lesson);
    }
  }
}

Future<void> openLessonJournal(
  BuildContext context,
  JournalViewModel model,
  Lesson lesson, {
  TeachingGroup? group,
}) async {
  group ??= lesson.groups.length == 1
      ? lesson.groups.single
      : await showDialog<TeachingGroup>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(context.strings.chooseLessonGroup),
            children: [
              for (final choice in lesson.groups)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, choice),
                  child: Text(choice.groupName),
                ),
            ],
          ),
        );
  if (group == null || !context.mounted) return;
  final selected = group;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => JournalPage(
        model: model,
        groupId: selected.groupId,
        groupName: selected.groupName,
        subject: selected.subjectId,
        focusLessonId: lesson.id,
        focusDate: lesson.date,
      ),
    ),
  );
}

Future<void> showLesson(
  BuildContext context,
  JournalViewModel model,
  Lesson lesson,
) async {
  final s = context.strings;
  final history = await model.teaching.lessonHasHistory(lesson.id);
  if (!context.mounted) return;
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
              if (lesson.details.topic.isNotEmpty)
                '${s.lessonTopic} · ${lesson.details.topic}',
              if (lesson.details.homework.isNotEmpty)
                '${s.lessonHomework} · ${lesson.details.homework}',
              if (lesson.details.dueOn != null)
                '${s.homeworkDue} · ${fullDate(lesson.details.dueOn!)}',
            ].join('\n'),
          ),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, ('details', null)),
          child: Text(s.lessonDetails),
        ),
        if (!lesson.archived &&
            !lesson.canceled &&
            !lesson.date.isAfter(dayOnly(schoolNow())))
          for (final group in lesson.groups)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, ('bulk', group)),
              child: Text(
                lesson.groups.length == 1
                    ? s.bulkInput
                    : '${s.bulkInput} · ${group.groupName}',
              ),
            ),
        for (final group in lesson.groups)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('journal', group)),
            child: Text('${s.openJournal} · ${group.groupName}'),
          ),
        if (!lesson.archived &&
            !lesson.canceled &&
            lesson.status == LessonStatus.planned &&
            !lesson.date.isAfter(dayOnly(schoolNow())))
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('held', null)),
            child: Text(s.markHeld),
          ),
        if (lesson.ruleId == null && !history && !lesson.archived)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('edit', null)),
            child: Text(s.editOneOff),
          ),
        if (!lesson.archived)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('move', null)),
            child: Text(s.moveLesson),
          ),
        if (!lesson.archived && lesson.status == LessonStatus.canceled)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('restore', null)),
            child: Text(s.restoreLesson),
          )
        else if (!lesson.archived && !lesson.canceled)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('cancel', null)),
            child: Text(s.cancelLesson),
          ),
        if (history && !lesson.archived)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('archive', null)),
            child: Text(s.archiveLesson),
          ),
        if (lesson.archived)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ('unarchive', null)),
            child: Text(s.restoreArchive),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, ('delete', null)),
          child: Text(
            s.deleteForever,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ],
    ),
  );
  if (action == null || !context.mounted) return;
  switch (action.$1) {
    case 'details':
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => LessonDetailsPage(model, lesson),
        ),
      );
    case 'bulk':
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => LessonBulkPage(model, lesson, action.$2!),
        ),
      );
    case 'journal':
      await openLessonJournal(context, model, lesson, group: action.$2);
    case 'edit':
      final groups = await model.teaching.availableGroups();
      if (!context.mounted) return;
      final activeIds = groups.map((group) => group.id).toSet();
      await openScheduleEditor(
        context,
        ScheduleEditor(
          title: s.editOneOff,
          mode: ScheduleEditMode.oneTime,
          defaultDate: lesson.date,
          initialTime: lesson.time,
          room: lesson.room,
          groups: groups,
          initialGroups: lesson.groups
              .map((group) => group.id)
              .toSet()
              .intersection(activeIds),
          onSave: (draft) => model.updateTeaching(
            (db) => db.editOneOff(
              lesson.id,
              draft.range.start,
              draft.time,
              draft.room,
              draft.groupIds,
            ),
          ),
        ),
      );
    case 'move':
      await openScheduleEditor(
        context,
        ScheduleEditor(
          title: s.moveLesson,
          mode: ScheduleEditMode.move,
          defaultDate: lesson.date,
          initialTime: lesson.time,
          room: lesson.room,
          onSave: (draft) async {
            if (!await confirmAction(context, s.keepRecords) ||
                !context.mounted)
              return null;
            return model.updateTeaching(
              (db) => db.moveLesson(
                lesson.id,
                draft.range.start,
                draft.time,
                draft.room,
              ),
            );
          },
        ),
      );
    case 'archive':
    case 'unarchive':
    case 'delete':
      if (action.$1 == 'delete' &&
          (!await confirmAction(context, s.deleteLessonDetails) ||
              !context.mounted))
        return;
      if (!await model.updateTeaching(
            (db) => switch (action.$1) {
              'archive' => db.archiveLesson(lesson.id),
              'unarchive' => db.unarchiveLesson(lesson.id),
              _ => db.deleteLesson(lesson.id),
            },
          ) &&
          context.mounted)
        showSaveError(context);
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
