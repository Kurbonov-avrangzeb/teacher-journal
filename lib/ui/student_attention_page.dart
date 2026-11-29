// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/student_attention.dart';
import '../data/teaching_models.dart';
import 'components.dart';
import 'journal_page.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

class StudentAttentionPage extends StatefulWidget {
  const StudentAttentionPage(this.model, this.group, this.name, {super.key});
  final JournalViewModel model;
  final int group;
  final String name;

  @override
  State<StudentAttentionPage> createState() => _StudentAttentionPageState();
}

class _StudentAttentionPageState extends State<StudentAttentionPage> {
  final _today = dayOnly(schoolNow());
  late DateRange _range = DateRange(shiftDay(_today, -13), _today);
  final _enabled = {for (final rule in AttentionRule.values) rule: true};
  int _drop = 5, _absences = 3, _questions = 5;

  Future<JournalSheet> _load() {
    final from = shiftDay(_today, -365);
    final start = _range.start.isBefore(from) ? _range.start : from;
    return widget.model.teaching.journal(
      groupId: widget.group,
      anchor: _today,
      dates: DateRange(start, _today),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final labels = {
      AttentionRule.drop: s.attentionDrop,
      AttentionRule.absences: s.attentionAbsences,
      AttentionRule.questions: s.attentionQuestions,
      AttentionRule.noGrades: s.attentionNoGrades,
    };
    return Scaffold(
      appBar: AppBar(title: Text(s.attention)),
      body: SafeArea(
        child: TeachingContent<JournalSheet>(
          model: widget.model,
          query: _range.start,
          load: _load,
          builder: (context, sheet) {
            final matches = studentAttention(
              sheet,
              _today,
              _range,
              _enabled,
              dropTenths: _drop,
              absenceCount: _absences,
              questionCount: _questions,
            );
            return PageList(
              children: [
                SectionTitle(widget.name),
                OutlinedButton.icon(
                  icon: const Icon(LucideIcons.calendar),
                  label: Text(
                    '${fullDate(_range.start)} – ${fullDate(_range.end)}',
                  ),
                  onPressed: () async {
                    final range = await pickRange(context, _range);
                    if (range != null && mounted)
                      setState(() => _range = range);
                  },
                ),
                for (final rule in AttentionRule.values)
                  SwitchListTile(
                    title: Text(labels[rule]!),
                    value: _enabled[rule]!,
                    onChanged: (value) =>
                        setState(() => _enabled[rule] = value),
                  ),
                if (_enabled[AttentionRule.drop]!)
                  _slider(
                    s.attentionDrop,
                    _drop,
                    50,
                    '${_drop / 10}',
                    (v) => _drop = v,
                  ),
                if (_enabled[AttentionRule.absences]!)
                  _slider(
                    s.attentionAbsences,
                    _absences,
                    20,
                    '$_absences',
                    (v) => _absences = v,
                  ),
                if (_enabled[AttentionRule.questions]!)
                  _slider(
                    s.attentionQuestions,
                    _questions,
                    30,
                    '$_questions',
                    (v) => _questions = v,
                  ),
                const SizedBox(height: 12),
                if (matches.isEmpty) Text(s.attentionClear),
                for (final member in sheet.members.where(
                  (item) => matches.containsKey(item.id),
                ))
                  Card(
                    child: ListTile(
                      title: Text(member.name),
                      subtitle: Text(
                        matches[member.id]!
                            .map((rule) => labels[rule])
                            .join(' · '),
                      ),
                      trailing: const Icon(LucideIcons.chevronRight),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<Lesson>(
                          builder: (_) => StudentCardPage(
                            model: widget.model,
                            member: member,
                            groupId: widget.group,
                            groupName: widget.name,
                            anchor: _today,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _slider(
    String label,
    int value,
    int max,
    String formatted,
    void Function(int) update,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$label · $formatted'),
      Slider(
        min: 1,
        max: max.toDouble(),
        divisions: max - 1,
        value: value.toDouble(),
        label: formatted,
        onChanged: (value) => setState(() => update(value.round())),
      ),
    ],
  );
}
