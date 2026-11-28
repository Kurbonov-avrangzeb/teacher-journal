// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/record_management.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

Future<void> manageCatalogRecord(
  BuildContext context,
  JournalViewModel model,
  CatalogRecord kind,
  int id,
  String name, {
  bool archived = false,
  int? currentGroup,
}) async {
  bool history;
  try {
    history = !archived && await model.management.hasHistory(kind, id);
  } catch (_) {
    if (context.mounted) showSaveError(context);
    return;
  }
  if (!context.mounted) return;
  final s = context.strings;
  final details = switch (kind) {
    CatalogRecord.group => s.deleteGroupDetails,
    CatalogRecord.student => s.deleteStudentDetails,
    CatalogRecord.subject => s.deleteSubjectDetails,
  };
  final action = await showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(name),
      children: [
        if (history)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text(s.historyArchiveHint),
          ),
        if (currentGroup != null)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'detach'),
            child: Text(s.removeStudentFromGroup),
          ),
        if (!archived)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'archive'),
            child: Text(s.archiveRecord),
          ),
        if (archived)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'restore'),
            child: Text(s.restoreArchive),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, 'delete'),
          child: Text(
            s.deleteForever,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
      ],
    ),
  );
  if (action == null || !context.mounted) return;
  if (action == 'delete' || action == 'detach') {
    final message = action == 'detach' ? s.removeStudentDetails : details;
    if (!await confirmAction(context, message) || !context.mounted) return;
  }
  final success = await model.updateRecords(
    (records) => switch (action) {
      'archive' => records.archive(kind, id),
      'restore' => records.restore(kind, id),
      'detach' => records.removeFromGroup(currentGroup!, id),
      _ => records.delete(kind, id),
    },
  );
  if (!success && context.mounted) showSaveError(context);
}
