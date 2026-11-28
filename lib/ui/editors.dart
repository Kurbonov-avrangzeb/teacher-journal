// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/models.dart';
import 'components.dart';
import 'journal_view_model.dart';

typedef EditField = ({String label, String initial, bool required, int lines});

Future<void> editGroup(
  BuildContext context,
  JournalViewModel model, [
  JournalGroup? group,
]) {
  final s = context.strings;
  return _edit(context, group == null ? s.newGroup : s.editGroup, [
    (label: s.groupName, initial: group?.name ?? '', required: true, lines: 1),
  ], (values) => model.saveGroup(values.single, id: group?.id));
}

Future<void> editSubject(
  BuildContext context,
  JournalViewModel model, {
  Subject? subject,
  int? groupId,
}) {
  final s = context.strings;
  return _edit(
    context,
    subject == null ? s.newSubject : s.editSubject,
    [
      (
        label: s.subjectName,
        initial: subject?.name ?? '',
        required: true,
        lines: 1,
      ),
    ],
    (values) =>
        model.saveSubject(values.single, id: subject?.id, groupId: groupId),
  );
}

Future<void> editStudent(
  BuildContext context,
  JournalViewModel model,
  int? groupId, [
  Student? student,
]) {
  final s = context.strings;
  return _edit(context, student == null ? s.newStudent : s.editStudent, [
    (
      label: s.lastName,
      initial: student?.lastName ?? '',
      required: true,
      lines: 1,
    ),
    (
      label: s.firstName,
      initial: student?.firstName ?? '',
      required: true,
      lines: 1,
    ),
    (
      label: s.middleName,
      initial: student?.middleName ?? '',
      required: false,
      lines: 1,
    ),
    (label: s.note, initial: student?.note ?? '', required: false, lines: 3),
  ], (values) => model.saveStudent(groupId, values, id: student?.id));
}

Future<void> _edit(
  BuildContext context,
  String title,
  List<EditField> fields,
  Future<bool> Function(List<String>) save,
) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (context) => _Editor(title: title, fields: fields, save: save),
);

class _Editor extends StatefulWidget {
  const _Editor({
    required this.title,
    required this.fields,
    required this.save,
  });

  final String title;
  final List<EditField> fields;
  final Future<bool> Function(List<String>) save;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  final _form = GlobalKey<FormState>();
  late final _controllers = [
    for (final field in widget.fields)
      TextEditingController(text: field.initial),
  ];
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    for (final item in _controllers) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = await widget.save([
      for (final item in _controllers) item.text,
    ]);
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(widget.title),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, field) in widget.fields.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _controllers[index],
                    enabled: !_saving,
                    textCapitalization: field.lines == 1
                        ? TextCapitalization.words
                        : TextCapitalization.sentences,
                    maxLines: field.lines,
                    decoration: InputDecoration(
                      labelText: field.label,
                      helperText: field.required ? null : s.optional,
                    ),
                    validator: (value) =>
                        field.required && (value ?? '').trim().isEmpty
                        ? s.requiredField
                        : null,
                  ),
                ),
              if (_failed)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    s.saveError,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: Text(s.save),
          ),
        ],
      ),
    );
  }
}
