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
  List<ImportedStudent>? _preview;
  final _skipped = <int>{};
  final _approved = <int>{};
  bool _busy = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _show(List<ImportedStudent> rows) => setState(() {
    _preview = rows;
    _approved.clear();
    _skipped.clear();
  });

  void _check() {
    try {
      _show(RosterImport.text(_input.text));
    } on FormatException {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.strings.importTooLarge)));
    }
  }

  Future<void> _excel() async {
    setState(() => _busy = true);
    try {
      final bytes = await _documents.open(type: spreadsheetMime);
      if (bytes == null || !mounted) return;
      final students = await compute(RosterImport.spreadsheet, bytes);
      if (mounted) {
        _input.clear();
        _show(students);
      }
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.strings.fileError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(int index, ImportedStudent student) async {
    final s = context.strings;
    final parts = [student.last, student.first, student.middle];
    final result = await showDialog<ImportedStudent>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${s.importLine} ${student.line}'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, label) in [
              s.lastName,
              s.firstName,
              s.middleName,
            ].indexed)
              TextFormField(
                initialValue: parts[i],
                decoration: InputDecoration(labelText: label),
                onChanged: (value) => parts[i] = value.trim(),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              ImportedStudent(parts[0], parts[1], parts[2], student.line),
            ),
            child: Text(s.save),
          ),
        ],
      ),
    );
    if (result != null && mounted)
      setState(() {
        _preview![index] = result;
        _approved.remove(index);
        _skipped.remove(index);
      });
  }

  Future<void> _apply(List<ImportedStudent> students, int skipped) async {
    setState(() => _busy = true);
    final saved = await widget.model.importStudents(widget.group, students);
    if (!mounted) return;
    if (saved) {
      final s = context.strings;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${s.importAdded}: ${students.length} · ${s.importSkipped}: $skipped',
          ),
        ),
      );
      Navigator.pop(context);
    } else {
      setState(() => _busy = false);
      showSaveError(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final preview = _preview;
    final names = {
      for (final item in widget.model.data!.rosters[widget.group]!.students)
        if (!item.left && !item.archived)
          ImportedStudent.identity(
            item.lastName,
            item.firstName,
            item.middleName,
          ),
    };
    final valid = <ImportedStudent>[];
    final rows = <Widget>[];
    for (final (index, student) in (preview ?? <ImportedStudent>[]).indexed) {
      final skipped = _skipped.contains(index);
      final invalid =
          student.last.trim().isEmpty || student.first.trim().isEmpty;
      final duplicate = !skipped && !invalid && !names.add(student.key);
      final allowed = _approved.contains(index);
      if (!skipped && !invalid && (!duplicate || allowed)) {
        valid.add(
          ImportedStudent(
            student.last,
            student.first,
            student.middle,
            student.line,
            allowed,
          ),
        );
      }
      rows.add(
        ListTile(
          title: Text(student.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${s.importLine} ${student.line}'),
              Text(
                skipped
                    ? s.importSkipped
                    : invalid
                    ? s.invalidStudent
                    : duplicate && !allowed
                    ? s.duplicateStudent
                    : s.importReady,
              ),
            ],
          ),
          onTap: _busy ? null : () => _edit(index, student),
          trailing: PopupMenuButton<String>(
            enabled: !_busy,
            onSelected: (action) {
              if (action == 'edit') {
                _edit(index, student);
              } else {
                setState(() {
                  if (action == 'allow') _approved.add(index);
                  if (action == 'skip') {
                    if (!_skipped.remove(index)) _skipped.add(index);
                  }
                });
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text(s.importEditRow)),
              PopupMenuItem(
                value: 'skip',
                child: Text(skipped ? s.restoreArchive : s.importSkipRow),
              ),
              if (duplicate && !allowed)
                PopupMenuItem(
                  value: 'allow',
                  child: Text(s.importAddDuplicate),
                ),
            ],
          ),
        ),
      );
    }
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
              FilledButton(
                onPressed: _busy || valid.isEmpty
                    ? null
                    : () => _apply(valid, preview.length - valid.length),
                child: Text(s.importStudents),
              ),
              ...rows,
            ],
          ],
        ),
      ),
    );
  }
}
