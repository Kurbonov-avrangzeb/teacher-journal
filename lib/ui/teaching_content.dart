// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/teaching_models.dart';
import 'components.dart';
import 'journal_view_model.dart';

String shortDate(DateTime date) => DateFormat('dd.MM').format(date);
String fullDate(DateTime date) => DateFormat('dd.MM.yyyy').format(date);

List<String> dayNames(BuildContext context) {
  final s = context.strings;
  return [
    s.monday,
    s.tuesday,
    s.wednesday,
    s.thursday,
    s.friday,
    s.saturday,
    s.sunday,
  ];
}

String statusLabel(BuildContext context, Lesson lesson) {
  final s = context.strings;
  if (lesson.archived) return s.archivedRecord;
  if (lesson.holiday != null) {
    return lesson.holiday!.isEmpty ? s.nonWorking : lesson.holiday!;
  }
  return switch (lesson.status) {
    LessonStatus.planned => s.planned,
    LessonStatus.held => s.held,
    LessonStatus.canceled => s.canceled,
  };
}

Future<DateTime?> pickDay(
  BuildContext context,
  DateTime date, {
  DateTime? earliest,
}) => showDatePicker(
  context: context,
  initialDate: dayOnly(date),
  firstDate: earliest ?? DateTime(1900),
  lastDate: DateTime(2200),
  switchToInputEntryModeIcon: const Icon(LucideIcons.pencil),
  switchToCalendarEntryModeIcon: const Icon(LucideIcons.calendar),
);

Future<DateRange?> pickRange(BuildContext context, DateRange range) async {
  final result = await showDateRangePicker(
    context: context,
    initialDateRange: DateTimeRange(start: range.start, end: range.end),
    firstDate: DateTime(1900),
    lastDate: DateTime(2200),
  );
  return result == null ? null : DateRange(result.start, result.end);
}

Future<bool> confirmAction(BuildContext context, String text) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.strings.confirm),
          ),
        ],
      ),
    ) ??
    false;

class TeachingContent<T> extends StatefulWidget {
  const TeachingContent({
    super.key,
    required this.model,
    required this.query,
    required this.load,
    required this.builder,
  });

  final JournalViewModel model;
  final Object query;
  final Future<T> Function() load;
  final Widget Function(BuildContext, T) builder;

  @override
  State<TeachingContent<T>> createState() => _TeachingContentState<T>();
}

class _TeachingContentState<T> extends State<TeachingContent<T>> {
  late Future<T> _future;
  late int _revision;

  @override
  void initState() {
    super.initState();
    _revision = widget.model.teachingRevision;
    _future = widget.load();
    widget.model.addListener(_changed);
  }

  @override
  void didUpdateWidget(TeachingContent<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model != widget.model) {
      oldWidget.model.removeListener(_changed);
      widget.model.addListener(_changed);
      _revision = widget.model.teachingRevision;
      _future = widget.load();
    } else if (oldWidget.query != widget.query) {
      _future = widget.load();
    }
  }

  void _changed() {
    final revision = widget.model.teachingRevision;
    if (_revision != revision) {
      setState(() {
        _revision = revision;
        _future = widget.load();
      });
    }
  }

  @override
  void dispose() {
    widget.model.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return PageList(
          children: [
            EmptyCard(
              icon: Icons.error_outline,
              title: context.strings.loadError,
              action: OutlinedButton(
                onPressed: () => setState(() => _future = widget.load()),
                child: Text(context.strings.retry),
              ),
            ),
          ],
        );
      }
      if (snapshot.hasData) {
        return widget.builder(context, snapshot.data as T);
      }
      return const Center(child: CircularProgressIndicator());
    },
  );
}
