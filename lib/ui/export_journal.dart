// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/journal_documents.dart';
import '../data/journal_export.dart';
import '../data/teaching_models.dart';
import 'components.dart';
import 'import_students_page.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

Future<void> exportJournal(
  BuildContext context,
  JournalViewModel model, {
  required int group,
  required String groupName,
  required int? subject,
  required DateTime anchor,
  DateRange? currentRange,
}) async {
  try {
    final range = currentRange ?? (await model.teaching.calendar(anchor)).year;
    if (!context.mounted) return;
    final dates = await pickRange(context, range);
    if (dates == null || !context.mounted) return;
    final s = context.strings;
    final format = await showDialog<bool>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(s.exportFormat),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.exportExcel),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.exportPdf),
          ),
        ],
      ),
    );
    if (format == null || !context.mounted) return;
    final sheet = await model.teaching.journal(
      groupId: group,
      subjectId: subject,
      anchor: anchor,
      limit: null,
      dates: dates,
    );
    if (!context.mounted) return;
    final subjectName = sheet.subjects
        .where((item) => item.subjectId == subject)
        .firstOrNull
        ?.subjectName;
    final report = JournalExport(
      sheet,
      '$groupName · ${subjectName ?? s.allSubjects} · ${fullDate(dates.start)} — ${fullDate(dates.end)}',
      s.studentName,
      s.absence,
      (lesson) => statusLabel(context, lesson),
    );
    final bytes = format
        ? await report.pdf(await rootBundle.load('assets/fonts/DejaVuSans.ttf'))
        : report.workbook();
    if (!context.mounted) return;
    final saved = await const JournalDocuments().save(
      'journal-${dateKey(dates.start)}.${format ? 'pdf' : 'xlsx'}',
      format ? 'application/pdf' : spreadsheetMime,
      bytes,
    );
    if (saved && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.fileSaved)));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.strings.fileError)));
    }
  }
}
