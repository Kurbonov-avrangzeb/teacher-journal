// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'components.dart';
import 'journal_view_model.dart';

List<String> commentTemplates(BuildContext context, JournalViewModel model) {
  final s = context.strings;
  return model.data!.settings.commentTemplates ??
      [s.templateStarterOne, s.templateStarterTwo, s.templateStarterThree];
}

class CommentTemplatesPage extends StatefulWidget {
  const CommentTemplatesPage(this.model, {super.key});
  final JournalViewModel model;

  @override
  State<CommentTemplatesPage> createState() => _CommentTemplatesPageState();
}

class _CommentTemplatesPageState extends State<CommentTemplatesPage> {
  List<String>? _draft;
  bool _busy = false;

  Future<void> _edit(List<String> templates, [int? index]) async {
    final edited = await showDialog<String>(
      context: context,
      builder: (_) => _TemplateDialog(index == null ? '' : templates[index]),
    );
    if (edited == null || !mounted) return;
    final updated = [...templates];
    if (index == null) {
      updated.add(edited);
    } else {
      updated[index] = edited;
    }
    setState(() => _draft = updated);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final draft = _draft ?? commentTemplates(context, widget.model);
    return Scaffold(
      appBar: AppBar(title: Text(s.commentTemplates)),
      body: SafeArea(
        child: PageList(
          children: [
            OutlinedButton.icon(
              onPressed: _busy || draft.length >= 30
                  ? null
                  : () => _edit(draft),
              icon: const Icon(LucideIcons.plus),
              label: Text(s.templateNew),
            ),
            if (draft.length >= 30) Text(s.templateLimit),
            for (final (index, text) in draft.indexed)
              Card(
                child: ListTile(
                  title: Text(text),
                  onTap: _busy ? null : () => _edit(draft, index),
                  trailing: PopupMenuButton<int>(
                    enabled: !_busy,
                    onSelected: (action) => setState(() {
                      final updated = [...draft]..removeAt(index);
                      if (action != 0) updated.insert(index + action, text);
                      _draft = updated;
                    }),
                    itemBuilder: (_) => [
                      if (index > 0)
                        PopupMenuItem(value: -1, child: Text(s.moveUp)),
                      if (index < draft.length - 1)
                        PopupMenuItem(value: 1, child: Text(s.moveDown)),
                      PopupMenuItem(value: 0, child: Text(s.deleteForever)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _busy || _draft == null
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      final ok = await widget.model.saveCommentTemplates(draft);
                      if (!context.mounted) return;
                      if (ok) {
                        Navigator.pop(context);
                      } else {
                        setState(() => _busy = false);
                        showSaveError(context);
                      }
                    },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateDialog extends StatefulWidget {
  const _TemplateDialog(this.initial);
  final String initial;

  @override
  State<_TemplateDialog> createState() => _TemplateDialogState();
}

class _TemplateDialogState extends State<_TemplateDialog> {
  late String _text = widget.initial;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      title: Text(s.templateText),
      content: TextFormField(
        initialValue: widget.initial,
        autofocus: true,
        maxLength: 300,
        minLines: 1,
        maxLines: 4,
        onChanged: (value) => setState(() => _text = value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, _text.trim()),
          child: Text(s.save),
        ),
      ],
    );
  }
}

Future<void> insertCommentTemplate(
  BuildContext context,
  TextEditingController controller,
  List<String> templates,
) async {
  final chosen = await showDialog<String>(
    context: context,
    builder: (_) => SimpleDialog(
      title: Text(context.strings.commentTemplates),
      children: [
        for (final template in templates)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, template),
            child: Text(template),
          ),
      ],
    ),
  );
  if (chosen == null || !context.mounted) return;
  final text = controller.text;
  final cursor = controller.selection.isValid
      ? controller.selection.extentOffset
      : text.length;
  final start = text.substring(0, cursor);
  final end = text.substring(cursor);
  final insert = [
    if (start.isNotEmpty && !RegExp(r'\s$').hasMatch(start)) ' ',
    chosen,
    if (end.isNotEmpty && !RegExp(r'^\s').hasMatch(end)) ' ',
  ].join();
  controller.value = TextEditingValue(
    text: '$start$insert$end',
    selection: TextSelection.collapsed(offset: cursor + insert.length),
  );
}
