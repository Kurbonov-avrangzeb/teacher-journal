// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';

import '../data/teaching_models.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

enum _Mode { grades, absences }

class LessonBulkPage extends StatefulWidget {
  const LessonBulkPage(this.model, this.lesson, this.group, {super.key});
  final JournalViewModel model;
  final Lesson lesson;
  final TeachingGroup group;

  @override
  State<LessonBulkPage> createState() => _LessonBulkPageState();
}

class _LessonBulkPageState extends State<LessonBulkPage> {
  late final _load = widget.model.teaching.journal(
    groupId: widget.group.groupId,
    subjectId: widget.group.subjectId,
    anchor: widget.lesson.date,
    focusLessonId: widget.lesson.id,
    dates: DateRange(widget.lesson.date, widget.lesson.date),
  );
  final _grades = <int, int>{};
  final _absences = <int, bool>{};
  final _input = TextEditingController();
  int _index = 0;
  _Mode _mode = _Mode.grades;
  bool _busy = false;
  bool _failed = false;
  bool _retryAllPresent = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _next(List<JournalMember> members, int? grade) {
    if (_index >= members.length) return;
    setState(() {
      if (grade != null) _grades[members[_index].id] = grade;
      _index++;
      _input.clear();
    });
  }

  Future<void> _save(
    JournalSheet sheet,
    List<JournalMember> members, {
    bool allPresent = false,
  }) async {
    if (_busy) return;
    final s = context.strings;
    final lesson = widget.lesson;
    final model = widget.model;
    final previous = <int, JournalEntry>{};
    final changes = <int, JournalEntry>{};
    var removesGrades = false;
    for (final member in members) {
      final id = member.id;
      final entry = sheet.entries[(lesson.id, id)] ?? const JournalEntry();
      final markAbsent = allPresent ? false : _absences[id];
      final grade = allPresent ? null : _grades[id];
      if (grade != null && markAbsent != true) {
        changes[id] = entry.copyWith(
          absent: false,
          grades: [
            Grade(
              grade,
              widget.group.scale,
              comment: entry.grades.firstOrNull?.comment ?? '',
              workType: entry.grades.isEmpty
                  ? 'current'
                  : entry.grades.first.workType,
            ),
            ...entry.grades.skip(1),
          ],
        );
      } else if (markAbsent != null && markAbsent != entry.absent) {
        removesGrades |= markAbsent && entry.grades.isNotEmpty;
        changes[id] = entry.copyWith(
          absent: markAbsent,
          grades: markAbsent ? const [] : null,
        );
      }
      if (changes.containsKey(id)) previous[id] = entry;
    }
    if (removesGrades && !await confirmAction(context, s.bulkClearGrade))
      return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final ok = await model.updateTeaching(
      (db) => db.saveLessonEntries(lesson.id, changes),
    );
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _busy = false;
        _failed = true;
        _retryAllPresent = allPresent;
      });
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(s.bulkReady),
        action: SnackBarAction(
          label: s.undo,
          onPressed: () async {
            final undone = await model.updateTeaching(
              (db) => db.undoLessonEntries(
                lesson.id,
                previous,
                restorePlanned: lesson.status == LessonStatus.planned,
              ),
            );
            if (!undone && messenger.mounted) {
              messenger.showSnackBar(SnackBar(content: Text(s.saveError)));
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final scale = widget.group.scale;
    return Scaffold(
      appBar: AppBar(title: Text(s.bulkInput)),
      body: SafeArea(
        child: FutureBuilder(
          future: _load,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Center(child: Text(s.loadError));
            final sheet = snapshot.data;
            if (sheet == null)
              return const Center(child: CircularProgressIndicator());
            final members = sheet.members
                .where((member) => member.includes(widget.lesson.date))
                .toList();
            final current = members.elementAtOrNull(_index);
            return PageList(
              children: [
                Text(
                  '${widget.group.groupName} · ${shortDate(widget.lesson.date)}',
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _save(sheet, members, allPresent: true),
                  child: Text(s.bulkEveryonePresent),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(s.bulkByRoster),
                      selected: _mode == _Mode.grades,
                      onSelected: _busy
                          ? null
                          : (_) => setState(() => _mode = _Mode.grades),
                    ),
                    ChoiceChip(
                      label: Text(s.bulkAbsent),
                      selected: _mode == _Mode.absences,
                      onSelected: _busy
                          ? null
                          : (_) => setState(() => _mode = _Mode.absences),
                    ),
                  ],
                ),
                if (_mode == _Mode.grades && current != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    '${_index + 1} / ${members.length} · ${current.name}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (scale == 5)
                    Wrap(
                      spacing: 8,
                      children: [
                        for (var value = 1; value <= 5; value++)
                          OutlinedButton(
                            onPressed: _busy
                                ? null
                                : () => _next(members, value),
                            child: Text('$value'),
                          ),
                      ],
                    ),
                  if (scale == 100)
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _input,
                            enabled: !_busy,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            decoration: InputDecoration(
                              labelText: s.grade,
                              errorText:
                                  _input.text.isNotEmpty &&
                                      (int.tryParse(_input.text) ?? 101) > 100
                                  ? s.invalidNumber
                                  : null,
                            ),
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (text) {
                              final value = int.tryParse(text);
                              if (value != null && value <= 100)
                                _next(members, value);
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: s.bulkNext,
                          onPressed:
                              _busy ||
                                  _input.text.isEmpty ||
                                  (int.tryParse(_input.text) ?? 101) > 100
                              ? null
                              : () => _next(members, int.parse(_input.text)),
                          icon: const Icon(LucideIcons.check),
                        ),
                      ],
                    ),
                  TextButton(
                    onPressed: _busy ? null : () => _next(members, null),
                    child: Text(s.bulkNext),
                  ),
                ],
                if (_mode == _Mode.absences)
                  for (final member in members)
                    CheckboxListTile(
                      value:
                          _absences[member.id] ??
                          sheet
                              .entries[(widget.lesson.id, member.id)]
                              ?.absent ??
                          false,
                      onChanged: _busy
                          ? null
                          : (value) =>
                                setState(() => _absences[member.id] = value!),
                      title: Text(member.name),
                    ),
                if (_grades.isNotEmpty)
                  for (final member in members.where(
                    (item) => _grades.containsKey(item.id),
                  ))
                    ListTile(
                      dense: true,
                      title: Text(member.name),
                      trailing: Text('${_grades[member.id]}'),
                      onTap: _busy
                          ? null
                          : () => setState(
                              () => _index = members.indexOf(member),
                            ),
                    ),
                if (_busy) const LinearProgressIndicator(),
                if (_failed) Text(s.saveError),
                FilledButton(
                  onPressed:
                      _busy ||
                          (!_failed && _grades.isEmpty && _absences.isEmpty)
                      ? null
                      : () => _save(
                          sheet,
                          members,
                          allPresent: _failed && _retryAllPresent,
                        ),
                  child: Text(_failed ? s.retry : s.save),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
