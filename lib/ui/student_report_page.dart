// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';

import '../data/student_report.dart';
import '../data/teaching_models.dart';
import '../l10n/app_localizations_ru.dart';
import '../l10n/app_localizations_tg.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

class StudentReportPage extends StatefulWidget {
  const StudentReportPage(this.model, this.group, this.member, {super.key});
  final JournalViewModel model;
  final int group;
  final JournalMember member;

  @override
  State<StudentReportPage> createState() => _StudentReportPageState();
}

class _StudentReportPageState extends State<StudentReportPage> {
  final _today = dayOnly(schoolNow());
  late DateRange _range = DateRange(shiftDay(_today, -30), _today);
  late final _subjects = widget.model.teaching.subjectsForGroup(widget.group);
  late String _language = widget.model.data!.settings.language;
  final _excluded = <int>{};
  bool _busy = false;

  Future<void> _share(List<TeachingGroup> subjects) async {
    final s = context.strings;
    setState(() => _busy = true);
    try {
      final entries = <StudentReportSubject>[];
      for (final subject in subjects) {
        entries.add(
          StudentReportSubject(
            subject.subjectName,
            await widget.model.teaching.journal(
              groupId: widget.group,
              subjectId: subject.subjectId,
              anchor: _range.end,
              dates: _range,
            ),
            await widget.model.extras.studentTermGrades(
              widget.member.id,
              subject.id,
              _range,
            ),
          ),
        );
      }
      final report = StudentReport(
        widget.member,
        _range,
        entries,
        _language == 'tg' ? AppLocalizationsTg() : AppLocalizationsRu(),
      );
      final pdf = await report.pdf(
        await rootBundle.load('assets/fonts/DejaVuSans.ttf'),
        _today,
      );
      if (!mounted) return;
      await const MethodChannel(
        'teacher_journal/reports',
      ).invokeMethod<void>('share', pdf);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.fileError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.studentReport)),
      body: SafeArea(
        child: FutureBuilder(
          future: _subjects,
          builder: (context, snapshot) {
            final subjects = snapshot.data;
            if (subjects == null)
              return Center(
                child: snapshot.hasError
                    ? Text(s.loadError)
                    : const CircularProgressIndicator(),
              );
            final selected = subjects
                .where((item) => !_excluded.contains(item.id))
                .toList();
            return PageList(
              children: [
                SectionTitle(widget.member.name),
                OutlinedButton.icon(
                  icon: const Icon(LucideIcons.calendar),
                  label: Text(
                    '${fullDate(_range.start)} – ${fullDate(_range.end)}',
                  ),
                  onPressed: _busy
                      ? null
                      : () async {
                          final range = await pickRange(context, _range);
                          if (range != null && mounted)
                            setState(() => _range = range);
                        },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _language,
                  decoration: InputDecoration(labelText: s.reportLanguage),
                  items: const [
                    DropdownMenuItem(value: 'ru', child: Text('Русский')),
                    DropdownMenuItem(value: 'tg', child: Text('Тоҷикӣ')),
                  ],
                  onChanged: _busy
                      ? null
                      : (language) => setState(() => _language = language!),
                ),
                const SizedBox(height: 12),
                for (final subject in subjects)
                  CheckboxListTile(
                    title: Text(subject.subjectName),
                    value: !_excluded.contains(subject.id),
                    onChanged: _busy
                        ? null
                        : (value) => setState(() {
                            if (value == true) {
                              _excluded.remove(subject.id);
                            } else {
                              _excluded.add(subject.id);
                            }
                          }),
                  ),
                if (_busy) const LinearProgressIndicator(),
                FilledButton.icon(
                  onPressed: _busy || selected.isEmpty
                      ? null
                      : () => _share(selected),
                  icon: const Icon(Icons.share_outlined),
                  label: Text(s.shareReport),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
