// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';

import '../data/teaching_models.dart';
import '../data/database.dart';
import '../data/personalization.dart';
import 'grade_cell_content.dart';
import 'work_types_page.dart';
import 'components.dart';
import 'comment_templates_page.dart';
import 'teaching_content.dart';

class EntryEditor extends StatefulWidget {
  const EntryEditor({
    super.key,
    required this.title,
    this.subtitle,
    required this.entry,
    required this.defaultScale,
    this.palette = const ScorePalette(),
    this.readOnly = false,
    this.templates = const [],
  });

  final String title;
  final String? subtitle;
  final JournalEntry entry;
  final int defaultScale;
  final ScorePalette palette;
  final bool readOnly;
  final List<String> templates;

  @override
  State<EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<EntryEditor> {
  final _form = GlobalKey<FormState>();
  late final _values = [
    for (var index = 0; index < 2; index++)
      TextEditingController(text: _grade(index)?.value.toString()),
  ];
  late final _gradeComments = [
    for (var index = 0; index < 2; index++)
      TextEditingController(text: _grade(index)?.comment),
  ];
  late final _scales = [
    for (var index = 0; index < 2; index++)
      _grade(index)?.scale ?? widget.defaultScale,
  ];
  late final _comment = TextEditingController(text: widget.entry.comment);
  late final _text = TextEditingController(text: widget.entry.text);
  late final _questionText = TextEditingController(
    text: widget.entry.questionText,
  );
  late bool _absent = widget.entry.absent;
  late LessonMark _mark = widget.entry.mark;
  late QuestionStatus _question = widget.entry.question;
  bool _expanded = false;
  late final _workTypes = [
    for (var i = 0; i < 2; i++)
      _grade(i)?.workType ?? (_grade(i) == null ? 'current' : null),
  ];

  Grade? _grade(int index) =>
      index < widget.entry.grades.length ? widget.entry.grades[index] : null;

  @override
  void dispose() {
    for (final item in [
      ..._values,
      ..._gradeComments,
      _comment,
      _text,
      _questionText,
    ]) {
      item.dispose();
    }
    super.dispose();
  }

  void _quickGrade(int number) {
    final current = widget.entry.grades;
    Navigator.pop(
      context,
      widget.entry.copyWith(
        absent: false,
        grades: [
          Grade(
            number,
            widget.defaultScale,
            comment: current.firstOrNull?.comment ?? '',
            workType: _workTypes[0],
          ),
          if (current.length > 1) current[1],
        ],
      ),
    );
  }

  Future<void> _quickAbsent() async {
    if (widget.entry.grades.isNotEmpty) {
      if (!await confirmAction(context, context.strings.absenceClearsGrades) ||
          !mounted)
        return;
    }
    Navigator.pop(
      context,
      widget.entry.copyWith(absent: true, grades: const []),
    );
  }

  Future<void> _setAbsent(bool value) async {
    if (value && _values.any((item) => item.text.isNotEmpty)) {
      if (!await confirmAction(context, context.strings.absenceClearsGrades) ||
          !mounted)
        return;
      for (final item in _values) {
        item.clear();
      }
    }
    setState(() => _absent = value);
  }

  void _saveExpanded() {
    if (!_form.currentState!.validate()) return;
    final grades = [
      if (!_absent)
        for (final (index, controller) in _values.indexed)
          if (controller.text.isNotEmpty)
            Grade(
              int.parse(controller.text),
              _scales[index],
              comment: _gradeComments[index].text.trim(),
              workType: _workTypes[index],
            ),
    ];
    Navigator.pop(
      context,
      widget.entry.copyWith(
        grades: grades,
        absent: _absent,
        mark: _mark,
        text: _mark == LessonMark.text ? _text.text.trim() : '',
        comment: _comment.text.trim(),
        question: _question,
        questionText: _question == QuestionStatus.none
            ? ''
            : _questionText.text.trim(),
      ),
    );
  }

  Widget? _templatesButton(TextEditingController controller) =>
      widget.templates.isEmpty
      ? null
      : IconButton(
          tooltip: context.strings.commentTemplates,
          onPressed: () =>
              insertCommentTemplate(context, controller, widget.templates),
          icon: const Icon(LucideIcons.messagesSquare),
        );

  Widget _gradeFields(BuildContext context, int index) {
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          index == 0 ? s.firstGrade : s.secondGrade,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          initialValue: _scales[index],
          isExpanded: true,
          decoration: InputDecoration(labelText: s.gradingScale),
          items: [
            DropdownMenuItem(value: 5, child: Text(s.gradeScale5)),
            DropdownMenuItem(value: 100, child: Text(s.gradeScale100)),
          ],
          onChanged: (value) => setState(() => _scales[index] = value!),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _values[index],
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: s.grade),
          validator: (input) {
            if ((input ?? '').isEmpty) return null;
            final number = int.tryParse(input!);
            return number == null ||
                    number < (_scales[index] == 5 ? 1 : 0) ||
                    number > _scales[index]
                ? s.invalidNumber
                : null;
          },
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _gradeComments[index],
          decoration: InputDecoration(
            labelText: s.gradeComment,
            suffixIcon: _templatesButton(_gradeComments[index]),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _workTypes[index] ?? '',
          isExpanded: true,
          decoration: InputDecoration(labelText: s.workType),
          items: [
            DropdownMenuItem(value: '', child: Text(s.noMark)),
            for (final id in defaultWorkTypes)
              DropdownMenuItem(
                value: id,
                child: Text(workTypeLabel(context, id)),
              ),
          ],
          onChanged: (value) =>
              setState(() => _workTypes[index] = value == '' ? null : value),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  bool get _dirty =>
      _expanded &&
      (_absent != widget.entry.absent ||
          _mark != widget.entry.mark ||
          _question != widget.entry.question ||
          _comment.text != widget.entry.comment ||
          _text.text != widget.entry.text ||
          _questionText.text != widget.entry.questionText ||
          [0, 1].any(
            (i) =>
                _values[i].text != (_grade(i)?.value.toString() ?? '') ||
                _gradeComments[i].text != (_grade(i)?.comment ?? '') ||
                _scales[i] != (_grade(i)?.scale ?? widget.defaultScale) ||
                _workTypes[i] !=
                    (_grade(i)?.workType ??
                        (_grade(i) == null ? 'current' : null)),
          ));

  Future<void> _dismiss() async {
    if (!_dirty || await confirmAction(context, context.strings.discardDraft)) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final entry = widget.entry;
    final label = entry.label(s.absence);
    final quick = widget.defaultScale == 5 ? [2, 3, 4, 5] : [60, 75, 90, 100];
    final colors = Theme.of(context).colorScheme;
    return PopScope<JournalEntry>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _dismiss();
      },
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: s.close,
                      icon: const Icon(LucideIcons.x),
                      onPressed: _dismiss,
                    ),
                  ],
                ),
                if (widget.subtitle != null)
                  Text(
                    widget.subtitle!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    widget.defaultScale == 5 ? s.gradeScale5 : s.gradeScale100,
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: colors.primary),
                  ),
                ),
                if (label.isNotEmpty)
                  Text(label, style: Theme.of(context).textTheme.titleLarge),
                if (entry.comment.isNotEmpty) SelectableText(entry.comment),
                for (final grade in entry.grades)
                  if (grade.comment.isNotEmpty)
                    Text('${grade.value}/${grade.scale} · ${grade.comment}'),
                if (entry.question != QuestionStatus.none)
                  Text(
                    [
                      entry.question == QuestionStatus.open
                          ? s.questionOpen
                          : s.questionClosed,
                      if (entry.questionText.isNotEmpty) entry.questionText,
                    ].join(' · '),
                  ),
                if (widget.readOnly)
                  Text(s.entryUnavailable)
                else if (!_expanded) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final number in quick)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                backgroundColor: colors.surfaceContainerHigh,
                              ),
                              onPressed: () => _quickGrade(number),
                              child: Text(
                                '$number',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      widget.palette.mode ==
                                              HighlightMode.text ||
                                          widget.palette.mode ==
                                              HighlightMode.both
                                      ? readableColor(
                                          preferenceColor(
                                            widget.palette.grade(
                                                  number,
                                                  widget.defaultScale,
                                                ) ??
                                                colors.onSurface.toARGB32(),
                                          ),
                                          colors.surfaceContainerHigh,
                                        )
                                      : colors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      for (final (symbol, hint, action)
                          in <(String, String, VoidCallback)>[
                            (
                              '•',
                              s.questionOpen,
                              () => Navigator.pop(
                                context,
                                entry.copyWith(question: QuestionStatus.open),
                              ),
                            ),
                            (s.absence, s.absent, _quickAbsent),
                            (
                              '+',
                              s.plusColor,
                              () => Navigator.pop(
                                context,
                                entry.copyWith(mark: LessonMark.plus, text: ''),
                              ),
                            ),
                            (
                              '−',
                              s.minusColor,
                              () => Navigator.pop(
                                context,
                                entry.copyWith(
                                  mark: LessonMark.minus,
                                  text: '',
                                ),
                              ),
                            ),
                          ])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Tooltip(
                              message: hint,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  backgroundColor: colors.surfaceContainerHigh,
                                ),
                                onPressed: action,
                                child: Text(
                                  symbol,
                                  style: const TextStyle(fontSize: 18),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => setState(() => _expanded = true),
                        child: Text(s.otherEntry),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _expanded = true),
                        child: Text(s.secondGrade),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _expanded = true),
                        child: Text(s.cellComment),
                      ),
                    ],
                  ),
                ] else ...[
                  Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.absent),
                          value: _absent,
                          onChanged: _setAbsent,
                        ),
                        if (!_absent)
                          for (var index = 0; index < 2; index++)
                            _gradeFields(context, index),
                        DropdownButtonFormField<LessonMark>(
                          initialValue: _mark,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: s.qualitativeMark,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: LessonMark.none,
                              child: Text(s.noMark),
                            ),
                            const DropdownMenuItem(
                              value: LessonMark.plus,
                              child: Text('+'),
                            ),
                            const DropdownMenuItem(
                              value: LessonMark.minus,
                              child: Text('−'),
                            ),
                            DropdownMenuItem(
                              value: LessonMark.text,
                              child: Text(s.textMark),
                            ),
                          ],
                          onChanged: (value) => setState(() => _mark = value!),
                        ),
                        const SizedBox(height: 8),
                        if (_mark == LessonMark.text) ...[
                          TextFormField(
                            controller: _text,
                            decoration: InputDecoration(labelText: s.textMark),
                            validator: (value) => (value ?? '').trim().isEmpty
                                ? s.requiredField
                                : null,
                          ),
                          const SizedBox(height: 8),
                        ],
                        DropdownButtonFormField<QuestionStatus>(
                          initialValue: _question,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: s.questionOpen,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: QuestionStatus.none,
                              child: Text(s.noMark),
                            ),
                            DropdownMenuItem(
                              value: QuestionStatus.open,
                              child: Text(s.questionOpen),
                            ),
                            DropdownMenuItem(
                              value: QuestionStatus.closed,
                              child: Text(s.questionClosed),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _question = value!),
                        ),
                        const SizedBox(height: 8),
                        if (_question != QuestionStatus.none) ...[
                          TextFormField(
                            controller: _questionText,
                            decoration: InputDecoration(
                              labelText: s.questionText,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        TextFormField(
                          controller: _comment,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: s.cellComment,
                            suffixIcon: _templatesButton(_comment),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: _dismiss,
                      child: Text(widget.readOnly ? s.close : s.cancel),
                    ),
                    if (!widget.readOnly && !entry.isEmpty)
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, const JournalEntry()),
                        child: Text(s.clearEntry),
                      ),
                    if (!widget.readOnly && _expanded)
                      FilledButton(
                        onPressed: _saveExpanded,
                        child: Text(s.save),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
