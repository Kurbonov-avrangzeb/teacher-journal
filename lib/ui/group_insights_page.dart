// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/group_summary.dart';
import '../data/journal_extras.dart';
import '../data/teaching_models.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

class GroupInsightsPage extends StatefulWidget {
  const GroupInsightsPage({
    super.key,
    required this.model,
    required this.group,
    required this.name,
    this.termGrades = false,
    this.subject,
    this.member,
    this.anchor,
  });

  final JournalViewModel model;
  final int group;
  final String name;
  final bool termGrades;
  final int? subject;
  final int? member;
  final DateTime? anchor;

  @override
  State<GroupInsightsPage> createState() => _GroupInsightsPageState();
}

class _GroupInsightsPageState extends State<GroupInsightsPage> {
  late DateTime _anchor = dayOnly(widget.anchor ?? schoolNow());
  late int? _subject = widget.subject;
  int? _period;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final model = widget.model;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.termGrades ? s.termGrades : s.groupStatistics),
      ),
      body: SafeArea(
        child: TeachingContent<(CalendarConfig, List<TeachingGroup>)>(
          model: model,
          query: dateKey(_anchor),
          load: () async => (
            await model.teaching.calendar(_anchor),
            await model.teaching.subjectsForGroup(widget.group),
          ),
          builder: (context, result) {
            final (calendar, subjects) = result;
            final subject =
                subjects
                    .where((item) => item.subjectId == _subject)
                    .firstOrNull ??
                (widget.termGrades ? subjects.firstOrNull : null);
            final period =
                calendar.periods
                    .where((item) => item.id == _period)
                    .firstOrNull ??
                (widget.termGrades ? calendar.periods.firstOrNull : null);
            return PageList(
              children: [
                SectionTitle(widget.name),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(
                      '${s.chooseYear} · ${calendar.year.start.year}/${calendar.year.end.year}',
                    ),
                    onPressed: () async {
                      final choice = await pickDay(context, _anchor);
                      if (choice != null && mounted)
                        setState(() {
                          _anchor = choice;
                          _period = null;
                        });
                    },
                  ),
                ),
                const SizedBox(height: 10),
                if (subjects.isNotEmpty)
                  DropdownButtonFormField<int>(
                    key: ValueKey(('subject', subject?.subjectId)),
                    initialValue:
                        subject?.subjectId ?? (widget.termGrades ? null : 0),
                    isExpanded: true,
                    decoration: InputDecoration(labelText: s.subjects),
                    items: [
                      if (!widget.termGrades)
                        DropdownMenuItem(value: 0, child: Text(s.allSubjects)),
                      for (final item in subjects)
                        DropdownMenuItem(
                          value: item.subjectId,
                          child: Text(
                            item.subjectName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() => _subject = value),
                  ),
                const SizedBox(height: 10),
                if (calendar.periods.isNotEmpty)
                  DropdownButtonFormField<int>(
                    key: ValueKey(('period', period?.id)),
                    initialValue: period?.id ?? (widget.termGrades ? null : 0),
                    isExpanded: true,
                    decoration: InputDecoration(labelText: s.selectPeriod),
                    items: [
                      if (!widget.termGrades)
                        DropdownMenuItem(
                          value: 0,
                          child: Text(s.yearStatistics),
                        ),
                      for (final item in calendar.periods)
                        DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            item.title,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() => _period = value),
                  ),
                const SizedBox(height: 16),
                if (!widget.termGrades)
                  _Statistics(
                    model: model,
                    group: widget.group,
                    subject: subject?.subjectId,
                    anchor: _anchor,
                    range: period?.range ?? calendar.year,
                  )
                else if (period == null)
                  EmptyCard(
                    icon: Icons.event_outlined,
                    title: s.noPeriods,
                    description: s.termGradesHint,
                  )
                else if (subject == null)
                  EmptyCard(icon: Icons.menu_book_outlined, title: s.noAssigned)
                else
                  _TermRoster(
                    key: ValueKey((subject.id, period.id, widget.member)),
                    model: model,
                    subject: subject,
                    period: period,
                    member: widget.member,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Statistics extends StatelessWidget {
  const _Statistics({
    required this.model,
    required this.group,
    required this.subject,
    required this.anchor,
    required this.range,
  });
  final JournalViewModel model;
  final int group;
  final int? subject;
  final DateTime anchor;
  final DateRange range;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return TeachingContent<GroupSummary>(
      model: model,
      query: (group, subject, dateKey(range.start), dateKey(range.end)),
      load: () async => GroupSummary.fromSheet(
        await model.teaching.journal(
          groupId: group,
          subjectId: subject,
          anchor: anchor,
          dates: range,
          limit: null,
        ),
        schoolNow(),
      ),
      builder: (context, summary) => Column(
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_available_outlined),
              title: Text(s.conductedLessons),
              trailing: Text('${summary.lessons}'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.how_to_reg_outlined),
              title: Text(s.attendance),
              subtitle: Text(
                '${s.visitCount}: ${summary.visits} / ${summary.possibleVisits}\n${s.missed}: ${summary.missed}',
              ),
              trailing: Text(
                summary.possibleVisits == 0
                    ? '—'
                    : '${(100 * summary.visits / summary.possibleVisits).toStringAsFixed(0)}%',
              ),
            ),
          ),
          for (final entry in summary.scales.entries) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.insights_outlined),
                title: Text(
                  '${s.averageGrade} · ${entry.key == 5 ? s.gradeScale5 : s.gradeScale100}',
                ),
                subtitle: Text('${s.gradedMarks}: ${entry.value.count}'),
                trailing: Text(entry.value.mean.toStringAsFixed(2)),
              ),
            ),
          ],
          if (summary.scales.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(s.noGrades),
            ),
        ],
      ),
    );
  }
}

class _TermRoster extends StatelessWidget {
  const _TermRoster({
    super.key,
    required this.model,
    required this.subject,
    required this.period,
    this.member,
  });

  final JournalViewModel model;
  final TeachingGroup subject;
  final AcademicPeriod period;
  final int? member;

  @override
  Widget build(BuildContext context) => TeachingContent<List<TermGradeRow>>(
    model: model,
    query: (period.id, subject.id, member),
    load: () async => (await model.extras.termRoster(
      period.id,
      subject.id,
    )).where((row) => member == null || row.member == member).toList(),
    builder: (context, rows) {
      final s = context.strings;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rows.isEmpty)
            EmptyCard(icon: Icons.people_outline, title: s.noStudents),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Card(
                child: ListTile(
                  title: Text(row.name),
                  subtitle: Text(
                    row.grade == null
                        ? s.noTermGrade
                        : '${row.grade!.value} / ${row.grade!.scale}',
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _edit(context, row),
                ),
              ),
            ),
        ],
      );
    },
  );

  Future<void> _edit(BuildContext context, TermGradeRow row) async {
    final changed = await showDialog<({Grade? grade})>(
      context: context,
      builder: (_) => _TermGradeDialog(row: row, scale: subject.scale),
    );
    if (changed == null || !context.mounted) return;
    final ok = await model.updateExtras(
      (db) => db.setTermGrade(period.id, subject.id, row.member, changed.grade),
    );
    if (!ok && context.mounted) showSaveError(context);
  }
}

class _TermGradeDialog extends StatefulWidget {
  const _TermGradeDialog({required this.row, required this.scale});
  final TermGradeRow row;
  final int scale;

  @override
  State<_TermGradeDialog> createState() => _TermGradeDialogState();
}

class _TermGradeDialogState extends State<_TermGradeDialog> {
  late int _scale = widget.row.grade?.scale ?? widget.scale;
  late final _input = TextEditingController(
    text: widget.row.grade?.value.toString() ?? '',
  );
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      scrollable: true,
      title: Text('${s.termGrade} · ${widget.row.name}'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _scale,
              isExpanded: true,
              decoration: InputDecoration(labelText: s.gradingScale),
              items: [
                DropdownMenuItem(value: 5, child: Text(s.gradeScale5)),
                DropdownMenuItem(value: 100, child: Text(s.gradeScale100)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _scale = value);
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _input,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: s.grade),
              validator: (text) {
                final value = int.tryParse(text ?? '');
                return value != null &&
                        value >= (_scale == 5 ? 1 : 0) &&
                        value <= _scale
                    ? null
                    : s.invalidNumber;
              },
            ),
          ],
        ),
      ),
      actions: [
        if (widget.row.grade != null)
          TextButton(
            onPressed: () => Navigator.pop(context, (grade: null)),
            child: Text(s.remove),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.pop(context, (
                grade: Grade(int.parse(_input.text), _scale),
              ));
            }
          },
          child: Text(s.save),
        ),
      ],
    );
  }
}
