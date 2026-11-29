// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';

import '../data/teaching_models.dart';
import 'components.dart';
import 'teaching_content.dart';

enum ScheduleEditMode { recurring, oneTime, move, bell }

class LessonDraft {
  const LessonDraft(
    this.range,
    this.weekday,
    this.time,
    this.room,
    this.groupIds,
    this.additionalWeekdays,
    this.mode,
  );

  final DateRange range;
  final int weekday;
  final LessonTime time;
  final String room;
  final Set<int> groupIds;
  final Set<int> additionalWeekdays;
  final ScheduleEditMode mode;
}

Future<LessonDraft?> openScheduleEditor(
  BuildContext context,
  ScheduleEditor editor,
) => editor.mode == ScheduleEditMode.bell
    ? showDialog<LessonDraft>(context: context, builder: (_) => editor)
    : Navigator.push(
        context,
        MaterialPageRoute<LessonDraft>(
          fullscreenDialog: true,
          builder: (_) => editor,
        ),
      );

class ScheduleEditor extends StatefulWidget {
  const ScheduleEditor({
    super.key,
    required this.title,
    required this.mode,
    required this.defaultDate,
    required this.initialTime,
    this.endDate,
    this.otherModeDate,
    this.weekday,
    this.room = '',
    this.groups = const [],
    this.initialGroups = const {},
    this.bells = const [],
    this.workDays = const {1, 2, 3, 4, 5, 6, 7},
    this.lockNumber = false,
    this.editingRule = false,
    this.earliestDate,
    this.onSave,
  });

  final String title;
  final ScheduleEditMode mode;
  final DateTime defaultDate;
  final DateTime? endDate;
  final DateTime? otherModeDate;
  final LessonTime initialTime;
  final int? weekday;
  final String room;
  final List<TeachingGroup> groups;
  final Set<int> initialGroups;
  final List<LessonTime> bells;
  final Set<int> workDays;
  final bool lockNumber;
  final bool editingRule;
  final DateTime? earliestDate;
  final Future<bool?> Function(LessonDraft)? onSave;

  @override
  State<ScheduleEditor> createState() => _ScheduleEditorState();
}

class _ScheduleEditorState extends State<ScheduleEditor> {
  final _form = GlobalKey<FormState>();
  late final _number = TextEditingController(
    text: '${widget.initialTime.number}',
  );
  late final _room = TextEditingController(text: widget.room);
  late DateTime _date = widget.defaultDate;
  late DateTime? _otherDate = widget.otherModeDate;
  late ScheduleEditMode _mode = widget.mode;
  late DateTime _end = widget.endDate ?? _date;
  late int _weekday =
      widget.weekday ??
      (widget.workDays.contains(_date.weekday)
          ? _date.weekday
          : widget.workDays.first);
  late final Set<int> _days = {_weekday};
  late int _startMinute = widget.initialTime.start;
  late int _endMinute = widget.initialTime.end;
  late final _selected = {...widget.initialGroups};
  late int? _subject = widget.groups
      .where((g) => _selected.contains(g.id))
      .firstOrNull
      ?.subjectId;
  String? _error;
  bool _saving = false;

  bool get _recurring => _mode == ScheduleEditMode.recurring;
  bool get _multipleDays => _recurring && !widget.editingRule;
  bool get _bell => widget.mode == ScheduleEditMode.bell;
  bool get _pickGroups => _recurring || _mode == ScheduleEditMode.oneTime;

  @override
  void dispose() {
    _number.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<void> _setTime(bool start) async {
    final minutes = start ? _startMinute : _endMinute;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (time == null || !mounted) return;
    setState(() {
      final value = time.hour * 60 + time.minute;
      if (start) {
        _startMinute = value;
      } else {
        _endMinute = value;
      }
    });
  }

  Future<void> _setDate(bool start) async {
    final date = await pickDay(
      context,
      start ? _date : _end,
      earliest: widget.earliestDate,
    );
    if (date == null || !mounted) return;
    setState(() {
      if (start) {
        _date = date;
        if (_recurring && _end.isBefore(date)) _end = date;
      } else {
        _end = date;
      }
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_form.currentState!.validate()) return;
    final s = context.strings;
    final error = _endMinute <= _startMinute
        ? s.invalidTimes
        : _recurring && _end.isBefore(_date)
        ? s.invalidDates
        : _multipleDays && _days.isEmpty
        ? s.selectWeekday
        : _pickGroups && _selected.isEmpty
        ? s.emptySelection
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final draft = LessonDraft(
      DateRange(_date, _recurring ? _end : _date),
      _multipleDays ? _days.first : _weekday,
      LessonTime(int.parse(_number.text), _startMinute, _endMinute),
      _room.text.trim(),
      {..._selected},
      _multipleDays ? _days.skip(1).toSet() : const {},
      _mode,
    );
    final save = widget.onSave;
    if (save != null) {
      setState(() {
        _saving = true;
        _error = null;
      });
      final ok = await save(draft);
      if (!mounted) return;
      if (ok != true) {
        setState(() {
          _saving = false;
          _error = ok == false ? s.saveError : null;
        });
        return;
      }
    }
    Navigator.pop(context, draft);
  }

  bool get _dirty =>
      _mode != widget.mode ||
      _number.text != '${widget.initialTime.number}' ||
      _room.text != widget.room ||
      _date != widget.defaultDate ||
      _end != (widget.endDate ?? widget.defaultDate) ||
      _startMinute != widget.initialTime.start ||
      _endMinute != widget.initialTime.end ||
      _selected.length != widget.initialGroups.length ||
      !_selected.containsAll(widget.initialGroups) ||
      (_multipleDays &&
          (_days.length != 1 || !_days.contains(_initialWeekday))) ||
      (!_multipleDays && _recurring && _weekday != _initialWeekday);

  int get _initialWeekday =>
      widget.weekday ??
      (widget.workDays.contains(widget.defaultDate.weekday)
          ? widget.defaultDate.weekday
          : widget.workDays.first);

  Future<void> _close() async {
    if (_saving) return;
    if (!_dirty) {
      Navigator.pop(context);
      return;
    }
    final s = context.strings;
    final action = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.scheduleDraft),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 0),
            child: Text(s.discardDraft),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 1),
            child: Text(s.save),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (action == 0) Navigator.pop(context);
    if (action == 1) _save();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final selectedGroup = widget.groups
        .where((g) => _selected.contains(g.id))
        .firstOrNull;
    final weekdays = {...widget.workDays, _weekday}.toList()..sort();
    final subjectNames = {
      for (final group in widget.groups) group.subjectId: group.subjectName,
    };
    final fields = <Widget>[
      if (widget.otherModeDate != null) ...[
        JournalSegments<ScheduleEditMode>(
          options: [
            (ScheduleEditMode.recurring, s.recurringShort),
            (ScheduleEditMode.oneTime, s.oneTimeShort),
          ],
          selected: _mode,
          onSelected: _saving
              ? null
              : (mode) => setState(() {
                  if (mode == _mode) return;
                  final previous = _date;
                  _date = _otherDate ?? _date;
                  _otherDate = previous;
                  _mode = mode;
                  _error = null;
                }),
        ),
        const SizedBox(height: 8),
      ],
      if (_pickGroups) ...[
        if (subjectNames.length > 1)
          DropdownButtonFormField<int>(
            initialValue: _subject ?? 0,
            isExpanded: true,
            decoration: InputDecoration(labelText: s.subjects),
            items: [
              DropdownMenuItem(value: 0, child: Text(s.allSubjects)),
              for (final subject in subjectNames.entries)
                DropdownMenuItem(
                  value: subject.key,
                  child: Text(subject.value, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: _saving
                ? null
                : (value) => setState(() {
                    _subject = value == 0 ? null : value;
                    if (_subject != null) {
                      final matching = widget.groups
                          .where((group) => group.subjectId == _subject)
                          .map((group) => group.id)
                          .toSet();
                      _selected.removeWhere((id) => !matching.contains(id));
                    }
                  }),
          ),
        Text(
          s.selectGroupSubjects,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (widget.groups.isEmpty)
          Text(s.groupSubjectsRequired)
        else
          Text(s.selectSameSubject),
        for (final group in widget.groups.where(
          (group) => _subject == null || group.subjectId == _subject,
        ))
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(group.groupName),
            subtitle: Text(
              group.isDemo
                  ? '${group.subjectName} · ${s.demoLabel}'
                  : group.subjectName,
            ),
            value: _selected.contains(group.id),
            onChanged:
                selectedGroup != null &&
                    (group.subjectId != selectedGroup.subjectId ||
                        group.isDemo != selectedGroup.isDemo)
                ? null
                : (selected) => setState(() {
                    if (selected == true) {
                      _selected.add(group.id);
                    } else {
                      _selected.remove(group.id);
                    }
                  }),
          ),
      ],
      if (_recurring) ...[
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(s.scheduleHelp),
          children: [
            Text(widget.editingRule ? s.ruleHistory : s.historicalRuleHint),
          ],
        ),
        const SizedBox(height: 12),
      ],
      if (!_bell) ...[
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => _setDate(true),
              child: Text(
                '${_recurring ? s.startsOn : s.dayDate} ${fullDate(_date)}',
              ),
            ),
            if (_recurring)
              OutlinedButton(
                onPressed: () => _setDate(false),
                child: Text('${s.endsOn} ${fullDate(_end)}'),
              ),
          ],
        ),
        if (_multipleDays) ...[
          Text(s.multiWeekdays),
          Wrap(
            spacing: 6,
            children: [
              for (final day in weekdays)
                FilterChip(
                  label: Text(dayNames(context)[day - 1]),
                  selected: _days.contains(day),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _days.add(day);
                    } else {
                      _days.remove(day);
                    }
                  }),
                ),
            ],
          ),
        ] else if (_recurring)
          DropdownButtonFormField<int>(
            initialValue: _weekday,
            isExpanded: true,
            decoration: InputDecoration(labelText: s.weekday),
            items: [
              for (final day in weekdays)
                DropdownMenuItem(
                  value: day,
                  child: Text(dayNames(context)[day - 1]),
                ),
            ],
            onChanged: (value) => setState(() => _weekday = value!),
          ),
        const SizedBox(height: 12),
      ],
      if (widget.bells.isNotEmpty)
        PopupMenuButton<LessonTime>(
          tooltip: s.bells,
          onSelected: (bell) => setState(() {
            _number.text = '${bell.number}';
            _startMinute = bell.start;
            _endMinute = bell.end;
          }),
          itemBuilder: (_) => [
            for (final bell in widget.bells)
              PopupMenuItem(
                value: bell,
                child: Text('${bell.number} · ${bell.label}'),
              ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              s.bells,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ),
      TextFormField(
        controller: _number,
        readOnly: widget.lockNumber,
        decoration: InputDecoration(labelText: s.lessonNumber),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) =>
            (int.tryParse(value ?? '') ?? 0) <= 0 ? s.invalidNumber : null,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          OutlinedButton(
            onPressed: () => _setTime(true),
            child: Text('${s.startTime} ${minuteLabel(_startMinute)}'),
          ),
          OutlinedButton(
            onPressed: () => _setTime(false),
            child: Text('${s.endTime} ${minuteLabel(_endMinute)}'),
          ),
        ],
      ),
      if (!_bell)
        TextFormField(
          controller: _room,
          decoration: InputDecoration(
            labelText: s.room,
            helperText: s.optional,
          ),
        ),
    ];
    if (_bell) {
      return AlertDialog(
        scrollable: true,
        title: Text(widget.title),
        content: Form(
          key: _form,
          child: Column(mainAxisSize: MainAxisSize.min, children: fields),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          FilledButton(onPressed: _save, child: Text(s.save)),
        ],
      );
    }
    return PopScope<LessonDraft>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          leading: IconButton(
            tooltip: s.close,
            icon: const Icon(LucideIcons.x),
            onPressed: _close,
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Form(
                  key: _form,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: fields,
                    ),
                  ),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              Material(
                color: Theme.of(context).colorScheme.surface,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(LucideIcons.save),
                      label: Text(s.save),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
