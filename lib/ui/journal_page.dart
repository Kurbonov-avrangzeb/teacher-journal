// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

import '../data/models.dart';
import '../data/personalization.dart';
import 'grade_cell_content.dart';
import '../data/student_summary.dart';
import '../data/teaching_models.dart';
import 'components.dart';
import 'comment_templates_page.dart';
import 'entry_editor.dart';
import 'export_journal.dart';
import 'group_insights_page.dart';
import 'journal_view_model.dart';
import 'overview.dart';
import 'student_photo_card.dart';
import 'student_contacts_page.dart';
import 'student_report_page.dart';
import 'teaching_content.dart';
import 'theme.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({
    super.key,
    required this.model,
    required this.groupId,
    required this.groupName,
    this.subject,
    this.focusLessonId,
    this.focusMemberId,
    this.focusDate,
  });

  final JournalViewModel model;
  final int groupId;
  final String groupName;
  final int? subject;
  final int? focusLessonId;
  final int? focusMemberId;
  final DateTime? focusDate;

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  late int? _subject = widget.subject;
  late DateTime _anchor = widget.focusDate ?? dayOnly(schoolNow());
  late int? _focus = widget.focusLessonId;
  late int? _focusMember = widget.focusMemberId;
  DateRange? _dates;

  Future<(int?, JournalSheet)> _load() async {
    final subject = _subject;
    final anchor = _anchor;
    final focus = _focus;
    final dates = _dates;
    final repository = widget.model.teaching;
    final limit = dates == null
        ? await repository.lessonLimit(widget.groupId, subject)
        : null;
    return (
      limit,
      await repository.journal(
        groupId: widget.groupId,
        subjectId: subject,
        anchor: anchor,
        limit: limit,
        focusLessonId: focus,
        dates: dates,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final key = (_subject, _anchor, _focus, _focusMember, _dates);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.groupName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: s.termGrades,
            icon: const Icon(LucideIcons.fileCheck),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GroupInsightsPage(
                  model: widget.model,
                  group: widget.groupId,
                  name: widget.groupName,
                  termGrades: true,
                  subject: _subject,
                  anchor: _anchor,
                ),
              ),
            ),
          ),

          IconButton(
            tooltip: s.exportJournal,
            icon: const Icon(LucideIcons.download),
            onPressed: () => exportJournal(
              context,
              widget.model,
              group: widget.groupId,
              groupName: widget.groupName,
              subject: _subject,
              anchor: _anchor,
              currentRange: _dates,
            ),
          ),

          IconButton(
            tooltip: s.todayAction,
            onPressed: () => setState(() {
              _anchor = dayOnly(schoolNow());
              _focus = null;
              _focusMember = null;
              _dates = null;
            }),
            icon: const Icon(LucideIcons.calendar),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: TeachingContent<(int?, JournalSheet)>(
          model: widget.model,
          query: key,
          load: _load,
          builder: (context, result) {
            final (limit, sheet) = result;
            final currentSubject = sheet.subjects
                .where((subject) => subject.subjectId == _subject)
                .firstOrNull;
            final subjectName = currentSubject?.subjectName ?? s.allSubjects;
            final limitLabel = switch (limit) {
              5 => s.lastFive,
              10 => s.lastTen,
              null => s.allLessons,
              _ => '${s.customLimit}: $limit',
            };
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListenableBuilder(
                  listenable: widget.model,
                  builder: (context, _) => widget.model.busy
                      ? Column(
                          children: [
                            const LinearProgressIndicator(),
                            Text(s.entrySaving),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: PopupMenuButton<int>(
                          tooltip: s.subjects,
                          onSelected: (value) => setState(() {
                            _subject = value == 0 ? null : value;
                            _focus = null;
                            _focusMember = null;
                          }),
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 0, child: Text(s.allSubjects)),
                            for (final subject in sheet.subjects)
                              PopupMenuItem(
                                value: subject.subjectId,
                                child: Text(subject.subjectName),
                              ),
                          ],
                          child: Container(
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.surfaceContainerLow,
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).colorScheme.outlineVariant,
                              ),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    subjectName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const Icon(LucideIcons.chevronDown),
                              ],
                            ),
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: s.lessonCount,
                        onSelected: (value) => _setFilter(context, value),
                        itemBuilder: (_) => [
                          PopupMenuItem(value: '5', child: Text(s.lastFive)),
                          PopupMenuItem(value: '10', child: Text(s.lastTen)),
                          PopupMenuItem(
                            value: 'all',
                            child: Text(s.allLessons),
                          ),
                          PopupMenuItem(
                            value: 'custom',
                            child: Text(s.customLimit),
                          ),
                          PopupMenuItem(
                            value: 'period',
                            child: Text(s.selectPeriod),
                          ),
                          PopupMenuItem(
                            value: 'range',
                            child: Text(s.dateRange),
                          ),
                        ],
                        child: Container(
                          margin: const EdgeInsetsDirectional.only(start: 6),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            _dates == null ? limitLabel : s.dateRange,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      IconButton.outlined(
                        tooltip: _dates == null
                            ? s.anchorDate
                            : s.clearDateRange,
                        icon: Icon(
                          _dates == null ? LucideIcons.calendar : LucideIcons.x,
                        ),
                        onPressed: () async {
                          if (_dates != null) {
                            setState(() => _dates = null);
                            return;
                          }
                          final date = await pickDay(context, _anchor);
                          if (date != null && mounted)
                            setState(() {
                              _anchor = date;
                              _focus = null;
                              _focusMember = null;
                            });
                        },
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 8, 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _dates == null
                              ? '${s.anchorDate} · ${fullDate(_anchor)}'
                              : '${fullDate(_dates!.start)} — ${fullDate(_dates!.end)}',
                        ),
                      ),
                      if (currentSubject != null)
                        PopupMenuButton<int>(
                          tooltip: s.gradingScale,
                          onSelected: (scale) async {
                            if (!await widget.model.updateTeaching(
                                  (db) =>
                                      db.saveScale(currentSubject.id, scale),
                                ) &&
                                context.mounted) {
                              showSaveError(context);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 5, child: Text(s.gradeScale5)),
                            PopupMenuItem(
                              value: 100,
                              child: Text(s.gradeScale100),
                            ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              currentSubject.scale == 5
                                  ? s.gradeScale5
                                  : s.gradeScale100,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: sheet.members.isEmpty || sheet.lessons.isEmpty
                      ? PageList(
                          children: [
                            EmptyCard(
                              icon: LucideIcons.table2,
                              title: sheet.members.isEmpty
                                  ? s.noStudents
                                  : limit == null
                                  ? s.noJournalLessons
                                  : s.noHeldLessons,
                              description: sheet.members.isEmpty
                                  ? null
                                  : s.emptyJournalHint,
                              action:
                                  sheet.nearest == null || sheet.members.isEmpty
                                  ? null
                                  : OutlinedButton(
                                      onPressed: () => setState(
                                        () => _focus = sheet.nearest!.id,
                                      ),
                                      child: Text(
                                        '${s.nextLesson} · ${shortDate(sheet.nearest!.date)}',
                                      ),
                                    ),
                            ),
                          ],
                        )
                      : _JournalGrid(
                          appearance: widget.model.data!.settings.journal,
                          singleSubject: _subject != null,
                          palette: widget
                              .model
                              .data!
                              .settings
                              .personalization
                              .palette,
                          key: ValueKey(key),
                          sheet: sheet,
                          focus: _focus,
                          focusMember: _focusMember,
                          reference: _dates == null ? _anchor : null,
                          openLesson: (lesson) =>
                              showLesson(context, widget.model, lesson),
                          openStudent: (member) =>
                              _openStudent(context, member),
                          openEntry: (lesson, member, entry) =>
                              _editEntry(context, lesson, member, entry, sheet),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _setFilter(BuildContext context, String choice) async {
    if (choice == 'period') {
      final calendar = await widget.model.teaching.calendar(_anchor);
      if (!context.mounted || !mounted) return;
      final s = context.strings;
      final period = await showDialog<AcademicPeriod>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(s.selectPeriod),
          children: [
            if (calendar.periods.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(s.noPeriods),
              ),
            for (final item in calendar.periods)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, item),
                child: Text(item.title),
              ),
          ],
        ),
      );
      if (period != null && mounted)
        setState(() {
          _dates = period.range;
          _focus = null;
          _focusMember = null;
        });
      return;
    }
    if (choice == 'range') {
      final range = await pickRange(
        context,
        _dates ?? DateRange(shiftDay(_anchor, -30), _anchor),
      );
      if (range != null && mounted)
        setState(() {
          _dates = range;
          _focus = null;
          _focusMember = null;
        });
      return;
    }
    final limit = choice == 'custom'
        ? await showDialog<int>(
            context: context,
            builder: (_) => const _LimitDialog(),
          )
        : int.tryParse(choice);
    if (!mounted || !context.mounted || (choice == 'custom' && limit == null))
      return;
    setState(() {
      _dates = null;
      _focus = null;
      _focusMember = null;
    });
    if (!await widget.model.updateTeaching(
          (db) => db.saveLessonLimit(widget.groupId, _subject, limit),
        ) &&
        context.mounted) {
      showSaveError(context);
    }
  }

  Future<void> _editEntry(
    BuildContext context,
    Lesson lesson,
    JournalMember member,
    JournalEntry previous,
    JournalSheet sheet,
  ) async {
    final s = context.strings;
    final group = lesson.groups.firstWhere(
      (group) => group.groupId == widget.groupId,
    );
    final wasPlanned = lesson.status == LessonStatus.planned;
    final readOnly =
        lesson.canceled ||
        lesson.archived ||
        !member.includes(lesson.date) ||
        lesson.date.isAfter(dayOnly(schoolNow()));
    final entry = await showModalBottomSheet<JournalEntry>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      enableDrag: false,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => EntryEditor(
        title: member.name,
        subtitle: '${shortDate(lesson.date)} · ${lesson.subjects}',
        entry: previous,
        defaultScale: group.scale,
        palette: widget.model.data!.settings.personalization.palette,
        readOnly: readOnly,
        templates: commentTemplates(context, widget.model),
      ),
    );
    if (entry == null || !context.mounted) return;
    if (wasPlanned &&
        (!await confirmAction(context, s.markHeldPrompt) || !context.mounted))
      return;
    final model = widget.model;
    Future<void> persist() async {
      final ok = await model.updateEntry(
        (db) => db.saveEntry(lesson.id, member.id, entry, markHeld: wasPlanned),
        changesStatus: wasPlanned,
      );
      if (!context.mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.saveError),
            action: SnackBarAction(label: s.retry, onPressed: persist),
          ),
        );
        return;
      }
      if (!wasPlanned)
        setState(() => sheet.entries[(lesson.id, member.id)] = entry);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(s.recordSaved),
            action: SnackBarAction(
              label: s.undo,
              onPressed: () async {
                final undone = await model.updateEntry(
                  (db) => db.undoEntry(
                    lesson.id,
                    member.id,
                    previous,
                    restorePlanned: wasPlanned,
                  ),
                  changesStatus: wasPlanned,
                );
                if (undone && !wasPlanned && context.mounted) {
                  setState(
                    () => sheet.entries[(lesson.id, member.id)] = previous,
                  );
                }
                if (!undone && context.mounted) {
                  showSaveError(context);
                }
              },
            ),
          ),
        );
    }

    await persist();
  }

  Future<void> _openStudent(BuildContext context, JournalMember member) async {
    final lesson = await Navigator.of(context).push<Lesson>(
      MaterialPageRoute(
        builder: (_) => StudentCardPage(
          model: widget.model,
          member: member,
          groupId: widget.groupId,
          groupName: widget.groupName,
          subject: _subject,
          anchor: _anchor,
        ),
      ),
    );
    if (lesson != null && mounted) {
      final group = lesson.groups.firstWhere(
        (group) => group.groupId == widget.groupId,
      );
      setState(() {
        _subject = group.subjectId;
        _anchor = lesson.date;
        _dates = null;
        _focus = lesson.id;
        _focusMember = member.id;
      });
    }
  }
}

class _LimitDialog extends StatefulWidget {
  const _LimitDialog();

  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  final _form = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      title: Text(s.customLimit),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: s.lessonCount),
          validator: (value) =>
              (int.tryParse(value ?? '') ?? 0) < 1 ? s.invalidNumber : null,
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
              Navigator.pop(context, int.parse(_controller.text));
          },
          child: Text(s.save),
        ),
      ],
    );
  }
}

class _JournalGrid extends StatefulWidget {
  const _JournalGrid({
    super.key,
    required this.sheet,
    required this.appearance,
    required this.singleSubject,
    required this.palette,
    required this.focus,
    required this.focusMember,
    required this.reference,
    required this.openLesson,
    required this.openStudent,
    required this.openEntry,
  });

  final JournalSheet sheet;
  final JournalAppearance appearance;
  final bool singleSubject;
  final ScorePalette palette;
  final int? focus;
  final int? focusMember;
  final DateTime? reference;
  final ValueChanged<Lesson> openLesson;
  final ValueChanged<JournalMember> openStudent;
  final void Function(Lesson, JournalMember, JournalEntry) openEntry;

  @override
  State<_JournalGrid> createState() => _JournalGridState();
}

class _JournalGridState extends State<_JournalGrid> {
  final _horizontal = ScrollController();
  final _vertical = ScrollController();
  bool _positioned = false;
  int? _selectedLesson, _selectedMember;

  @override
  void dispose() {
    _horizontal.dispose();
    _vertical.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final theme = Theme.of(context);
      final colors = theme.colorScheme;
      final s = context.strings;
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final appearance = widget.appearance;
      final nameWidth = (appearance.nameWidth * scale).clamp(
        0.0,
        bounds.maxWidth * .49,
      );
      final columnWidth = appearance.cellWidth * scale;
      final sheet = widget.sheet;
      final scaler = MediaQuery.textScalerOf(context);
      final largeText = scale >= 1.5;
      final nameStyle = theme.textTheme.labelLarge?.copyWith(
        fontFamily: appearance.fontFamily,
        fontSize: appearance.nameSize.toDouble(),
      );
      final dateStyle = theme.textTheme.labelSmall?.copyWith(
        fontFamily: appearance.fontFamily,
        fontSize: appearance.dateSize.toDouble(),
      );
      final gradeStyle = TextStyle(
        fontFamily: appearance.fontFamily,
        fontSize: appearance.gradeSize.toDouble(),
        fontWeight: FontWeight.w600,
      );
      String headerLabel(Lesson lesson) => [
        '${shortDate(lesson.date)} · №${lesson.time.number}',
        if (!widget.singleSubject) lesson.subjects,
        if (lesson.canceled || lesson.archived) statusLabel(context, lesson),
      ].join('\n');
      double height(String text, TextStyle? style, double width) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
          textScaler: scaler,
        )..layout(maxWidth: (width - 20).clamp(1.0, double.infinity));
        final result = painter.height + 12;
        painter.dispose();
        return result;
      }

      final rowHeight = (appearance.rowHeight * scale).clamp(
        38.0,
        double.infinity,
      );
      final rowHeights = [
        for (final member in sheet.members)
          largeText
              ? height(
                  member.name,
                  nameStyle,
                  nameWidth,
                ).clamp(rowHeight, double.infinity)
              : rowHeight,
      ];
      if (largeText) {
        final indexes = {
          for (final (index, member) in sheet.members.indexed) member.id: index,
        };
        for (final item in sheet.entries.entries) {
          final index = indexes[item.key.$2];
          if (index == null) continue;
          final required = height(
            item.value.label(s.absence),
            gradeStyle,
            columnWidth - 34,
          );
          if (required > rowHeights[index]) rowHeights[index] = required;
        }
      }
      var headerHeight = ((appearance.dateSize * 1.7 + 12) * scale).clamp(
        42.0,
        double.infinity,
      );
      if (largeText) {
        for (final lesson in sheet.lessons) {
          final required = height(headerLabel(lesson), dateStyle, columnWidth);
          if (required > headerHeight) headerHeight = required;
        }
        headerHeight = headerHeight.clamp(
          52.0,
          (bounds.maxHeight * .55).clamp(52.0, double.infinity),
        );
      }
      var focusIndex = sheet.lessons.indexWhere(
        (lesson) => lesson.id == widget.focus,
      );
      if (focusIndex < 0 && widget.reference != null) {
        focusIndex = sheet.lessons.lastIndexWhere(
          (lesson) => !lesson.date.isAfter(widget.reference!),
        );
        if (focusIndex < 0) focusIndex = 0;
      }
      if (!_positioned) {
        _positioned = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_horizontal.hasClients) return;
          final target = focusIndex < 0
              ? _horizontal.position.maxScrollExtent
              : focusIndex * columnWidth;
          _horizontal.jumpTo(
            target.clamp(0, _horizontal.position.maxScrollExtent).toDouble(),
          );
          final memberIndex = sheet.members.indexWhere(
            (member) => member.id == widget.focusMember,
          );
          if (memberIndex >= 0 && _vertical.hasClients) {
            _vertical.jumpTo(
              rowHeights
                  .take(memberIndex)
                  .fold(0.0, (sum, value) => sum + value)
                  .clamp(0.0, _vertical.position.maxScrollExtent),
            );
          }
        });
      }
      final now = schoolNow();
      final minute = now.hour * 60 + now.minute;
      TableSpan span(double size) => TableSpan(
        extent: FixedTableSpanExtent(size),
        foregroundDecoration: appearance.gridLines
            ? TableSpanDecoration(
                border: TableSpanBorder(
                  trailing: BorderSide(
                    color: colors.outline.withValues(
                      alpha: appearance.lineStrength / 100,
                    ),
                  ),
                ),
              )
            : null,
      );
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: colors.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: ColoredBox(
            color: colors.surface,
            child: DefaultTextStyle.merge(
              style: TextStyle(fontFamily: appearance.fontFamily),
              child: Scrollbar(
                controller: _horizontal,
                thumbVisibility: true,
                notificationPredicate: (notification) =>
                    notification.metrics.axis == Axis.horizontal,
                child: TableView.builder(
                  horizontalDetails: ScrollableDetails.horizontal(
                    controller: _horizontal,
                  ),
                  verticalDetails: ScrollableDetails.vertical(
                    controller: _vertical,
                  ),
                  diagonalDragBehavior: DiagonalDragBehavior.free,
                  columnCount: sheet.lessons.length + 1,
                  rowCount: sheet.members.length + 1,
                  pinnedColumnCount: 1,
                  pinnedRowCount: 1,
                  columnBuilder: (index) =>
                      span(index == 0 ? nameWidth : columnWidth),
                  rowBuilder: (index) =>
                      span(index == 0 ? headerHeight : rowHeights[index - 1]),
                  cellBuilder: (context, cell) {
                    final row = cell.row;
                    final col = cell.column;
                    final lesson = col == 0 ? null : sheet.lessons[col - 1];
                    final member = row == 0 ? null : sheet.members[row - 1];
                    var background = row == 0 || col == 0
                        ? colors.surfaceContainerHigh
                        : row.isEven
                        ? colors.surfaceContainerLow
                        : colors.surfaceContainerLowest;
                    final current =
                        appearance.highlightCurrent &&
                        lesson != null &&
                        !lesson.canceled &&
                        !lesson.archived &&
                        dateKey(lesson.date) == dateKey(now) &&
                        minute >= lesson.time.start &&
                        minute < lesson.time.end;
                    final selected =
                        appearance.highlightSelection &&
                        ((lesson != null && lesson.id == _selectedLesson) ||
                            (member != null && member.id == _selectedMember));
                    if (current || selected) {
                      background = Color.alphaBlend(
                        colors.primary.withValues(alpha: selected ? .21 : .13),
                        background,
                      );
                    }
                    Widget child;
                    VoidCallback? action;
                    if (lesson == null && member == null) {
                      child = Text(
                        s.studentName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontFamily: appearance.fontFamily,
                          fontSize: appearance.nameSize.toDouble(),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      );
                    } else if (member == null) {
                      final label = headerLabel(lesson!);
                      if (lesson.id == widget.focus)
                        background = colors.primaryContainer;
                      final text = Text(
                        label,
                        style: dateStyle,
                        maxLines: largeText ? null : 4,
                        overflow: largeText ? null : TextOverflow.ellipsis,
                      );
                      child = Tooltip(
                        message: [
                          label,
                          lesson.subjects,
                          lesson.time.label,
                          if (lesson.details.topic.isNotEmpty)
                            lesson.details.topic,
                          statusLabel(context, lesson),
                        ].join(' · '),
                        child: largeText
                            ? SingleChildScrollView(child: text)
                            : text,
                      );
                      action = () => widget.openLesson(lesson);
                    } else if (lesson == null) {
                      child = Tooltip(
                        message: member.name,
                        child: Text(
                          member.name,
                          maxLines: largeText ? null : 2,
                          overflow: largeText ? null : TextOverflow.ellipsis,
                          style: nameStyle,
                        ),
                      );
                      action = () => widget.openStudent(member);
                    } else {
                      final entry =
                          sheet.entries[(lesson.id, member.id)] ??
                          const JournalEntry();
                      final eligible =
                          member.includes(lesson.date) &&
                          !lesson.canceled &&
                          !lesson.archived &&
                          !lesson.date.isAfter(dayOnly(schoolNow()));
                      final focused =
                          lesson.id == widget.focus &&
                          member.id == widget.focusMember;
                      if (focused) background = colors.primaryContainer;
                      child = GradeCellContent(
                        entry: entry,
                        palette: widget.palette,
                        appearance: appearance,
                        surface: background,
                        placeholder: eligible ? '' : '—',
                        wrapFully: largeText,
                      );
                      child = Semantics(
                        label:
                            '${member.name}, ${shortDate(lesson.date)}, ${lesson.subjects}',
                        child: child,
                      );
                      if (focused) {
                        child = DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: colors.primary, width: 2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(child: child),
                        );
                      }
                      if (eligible || !entry.isEmpty)
                        action = () => widget.openEntry(lesson, member, entry);
                    }
                    return TableViewCell(
                      child: Padding(
                        padding: EdgeInsets.all(appearance.gridLines ? 0 : 1),
                        child: Material(
                          color: background,
                          borderRadius: BorderRadius.zero,
                          textStyle: theme.textTheme.bodyMedium?.copyWith(
                            fontFamily: appearance.fontFamily,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: action == null
                                ? null
                                : () {
                                    setState(() {
                                      _selectedLesson = lesson?.id;
                                      _selectedMember = member?.id;
                                    });
                                    action!();
                                  },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              child: Align(
                                alignment: col == 0
                                    ? Alignment.centerLeft
                                    : Alignment.center,
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class StudentCardPage extends StatefulWidget {
  const StudentCardPage({
    super.key,
    required this.model,
    required this.member,
    required this.groupId,
    required this.groupName,
    required this.anchor,
    this.subject,
  });

  final JournalViewModel model;
  final JournalMember member;
  final int groupId;
  final String groupName;
  final DateTime anchor;
  final int? subject;

  @override
  State<StudentCardPage> createState() => _StudentCardPageState();
}

class _StudentCardPageState extends State<StudentCardPage> {
  late int? _subject = widget.subject;
  DateRange? _range;
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final model = widget.model;
    final member = widget.member;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.studentCard),
        actions: [
          IconButton(
            tooltip: s.studentReport,
            icon: const Icon(LucideIcons.share),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) =>
                    StudentReportPage(model, widget.groupId, member),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: TeachingContent<JournalSheet>(
          model: model,
          query: (_subject, _range),
          load: () => model.teaching.journal(
            groupId: widget.groupId,
            subjectId: _subject,
            anchor: widget.anchor,
            dates: _range,
            limit: null,
          ),
          builder: (context, sheet) {
            final today = schoolNow();
            final summary = StudentSummary.fromSheet(sheet, member, today);
            final entered = sheet.lessons
                .where(
                  (lesson) =>
                      sheet.entries.containsKey((lesson.id, member.id)) ||
                      (lesson.status == LessonStatus.held &&
                          member.includes(lesson.date)),
                )
                .toList()
                .reversed;
            final open = entered
                .where(
                  (lesson) =>
                      sheet.entries[(lesson.id, member.id)]?.question ==
                      QuestionStatus.open,
                )
                .toList();
            return PageList(
              children: [
                Row(
                  children: [
                    StudentPhotoCard(
                      model,
                      member.studentId,
                      initials: member.name
                          .split(' ')
                          .where((part) => part.isNotEmpty)
                          .take(2)
                          .map((part) => part.characters.first)
                          .join(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(widget.groupName),
                        ],
                      ),
                    ),
                  ],
                ),
                if (member.note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: SelectableText(member.note),
                  ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    PopupMenuButton<int>(
                      tooltip: s.subjects,
                      onSelected: (value) =>
                          setState(() => _subject = value == 0 ? null : value),
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 0, child: Text(s.allSubjects)),
                        for (final subject in sheet.subjects)
                          PopupMenuItem(
                            value: subject.subjectId,
                            child: Text(subject.subjectName),
                          ),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          sheet.subjects
                                  .where(
                                    (subject) => subject.subjectId == _subject,
                                  )
                                  .firstOrNull
                                  ?.subjectName ??
                              s.allSubjects,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(LucideIcons.calendar),
                      onPressed: () async {
                        final current =
                            _range ??
                            (await model.teaching.calendar(widget.anchor)).year;
                        if (!context.mounted) return;
                        final next = await pickRange(context, current);
                        if (next != null && mounted)
                          setState(() => _range = next);
                      },
                      label: Text(
                        _range == null
                            ? s.dateRange
                            : '${shortDate(_range!.start)} — ${shortDate(_range!.end)}',
                      ),
                    ),
                    if (_range != null)
                      TextButton(
                        onPressed: () => setState(() => _range = null),
                        child: Text(s.clearDateRange),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: JournalMetric(
                        label: s.averageGrade,
                        value: summary.averages.isEmpty
                            ? '—'
                            : summary.averages.entries
                                  .map(
                                    (item) =>
                                        '${item.value.toStringAsFixed(2)} / ${item.key}',
                                  )
                                  .join(' · '),
                        color: journalScheduleGreen(context),
                        detail: summary.averages.isEmpty ? s.noGrades : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JournalMetric(
                        label: s.attendance,
                        value: summary.held == 0
                            ? '—'
                            : '${(summary.attended * 100 / summary.held).toStringAsFixed(0)}%',
                        detail: '${s.missed}: ${summary.missed}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                JournalSegments<int>(
                  options: [
                    (0, s.studentHistoryTab),
                    (1, s.termGrades),
                    (2, s.studentContactsTab),
                  ],
                  selected: _section,
                  onSelected: (index) => setState(() => _section = index),
                ),
                const SizedBox(height: 8),
                if (_section == 1) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      icon: const Icon(LucideIcons.fileCheck),
                      label: Text(s.termGrades),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GroupInsightsPage(
                            model: model,
                            group: widget.groupId,
                            name: member.name,
                            termGrades: true,
                            subject: _subject,
                            member: member.id,
                            anchor: widget.anchor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                if (_section == 2)
                  StudentContactsButton(model, member.studentId),
                if (_section == 0) ...[
                  if (open.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    SectionTitle('${s.questionOpen} · ${open.length}'),
                    for (final lesson in open)
                      _historyTile(
                        context,
                        lesson,
                        sheet.entries[(lesson.id, member.id)],
                      ),
                  ],
                  const SizedBox(height: 20),
                  SectionTitle(s.history),
                  if (entered.isEmpty) Text(s.noJournalLessons),
                  for (final lesson in entered)
                    _historyTile(
                      context,
                      lesson,
                      sheet.entries[(lesson.id, member.id)],
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _historyTile(
    BuildContext context,
    Lesson lesson,
    JournalEntry? entry,
  ) {
    final s = context.strings;
    final label = entry?.label(s.absence) ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          title: Text('${fullDate(lesson.date)} · ${lesson.subjects}'),
          subtitle: Text(
            [
              '${lesson.time.label} · ${statusLabel(context, lesson)}',
              if (label.isNotEmpty) label,
              if (entry?.questionText.isNotEmpty == true) entry!.questionText,
              if (entry?.comment.isNotEmpty == true) entry!.comment,
            ].join('\n'),
          ),
          trailing: const Icon(LucideIcons.chevronRight),
          onTap: () => Navigator.pop(context, lesson),
        ),
      ),
    );
  }
}
