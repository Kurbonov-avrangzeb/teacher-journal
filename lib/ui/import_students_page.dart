// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../data/journal_documents.dart';
import '../data/roster_import.dart';
import 'components.dart';
import 'journal_view_model.dart';

const spreadsheetMime =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

class ImportStudentsPage extends StatefulWidget {
  const ImportStudentsPage(this.model, this.group, {super.key});
  final JournalViewModel model;
  final int group;

  @override
  State<ImportStudentsPage> createState() => _ImportStudentsPageState();
}

class _ImportStudentsPageState extends State<ImportStudentsPage> {
  final _input = TextEditingController();
  final _documents = const JournalDocuments();
  List<(ImportedStudent, String?)>? _preview;
  bool _busy = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _check() {
    final s = context.strings;
    final roster = widget.model.data!.rosters[widget.group]!;
    final names = {
      for (final item in roster.students)
        if (!item.left && !item.archived)
          ImportedStudent.identity(
            item.lastName,
            item.firstName,
            item.middleName,
          ),
    };
    try {
      final rows = RosterImport.text(_input.text);
      setState(
        () => _preview = [
          for (final student in rows)
            (
              student,
              student.last.isEmpty || student.first.isEmpty
                  ? s.invalidStudent
                  : !names.add(student.key)
                  ? s.duplicateStudent
                  : null,
            ),
        ],
      );
    } on FormatException {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.importTooLarge)));
    }
  }

  Future<void> _excel() async {
    setState(() => _busy = true);
    try {
      final bytes = await _documents.open(type: spreadsheetMime);
      if (bytes == null || !mounted) return;
      final students = await compute(RosterImport.spreadsheet, bytes);
      if (!mounted) return;
      _input.text = students
          .map((item) => [item.last, item.first, item.middle].join('\t'))
          .join('\n');
      _check();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.strings.fileError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _apply(List<ImportedStudent> students) async {
    setState(() => _busy = true);
    final saved = await widget.model.importStudents(widget.group, students);
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
    } else {
      setState(() => _busy = false);
      showSaveError(context);
      _check();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final preview = _preview;
    final valid = [
      for (final (student, error) in preview ?? <(ImportedStudent, String?)>[])
        if (error == null) student,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(s.importStudents)),
      body: SafeArea(
        child: PageList(
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : _excel,
              icon: const Icon(Icons.file_open_outlined),
              label: Text(s.openExcel),
            ),
            const SizedBox(height: 8),
            Text(s.importInput),
            const SizedBox(height: 8),
            TextField(
              controller: _input,
              minLines: 4,
              maxLines: 9,
              enabled: !_busy,
              onChanged: (_) {
                if (_preview != null) setState(() => _preview = null);
              },
              decoration: InputDecoration(labelText: s.students),
            ),
            TextButton(
              onPressed: _busy ? null : _check,
              child: Text(s.previewImport),
            ),
            if (preview != null) ...[
              Text('${s.importReady}: ${valid.length} / ${preview.length}'),
              Text(s.importVerifyHint),
              FilledButton(
                onPressed: _busy || valid.isEmpty ? null : () => _apply(valid),
                child: Text(s.importStudents),
              ),
              for (final (student, error) in preview)
                ListTile(
                  title: Text(student.name),
                  subtitle: error == null ? null : Text(error),
                  leading: Icon(
                    error == null
                        ? Icons.check_circle_outline
                        : Icons.info_outline,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
