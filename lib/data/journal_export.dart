import 'dart:typed_data';

import 'package:excel_community/excel_community.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'teaching_models.dart';

class JournalExport {
  const JournalExport(
    this.sheet,
    this.title,
    this.studentName,
    this.absence,
    this.status,
  );

  final JournalSheet sheet;
  final String title;
  final String studentName;
  final String absence;
  final String Function(Lesson) status;

  String _header(Lesson lesson) => [
    '${dateKey(lesson.date)} №${lesson.time.number}',
    lesson.subjects,
    if (lesson.details.topic.isNotEmpty) lesson.details.topic,
    status(lesson),
  ].join('\n');

  String _value(JournalMember member, Lesson lesson, {required bool notes}) {
    final entry = sheet.entries[(lesson.id, member.id)];
    if (entry == null) return member.includes(lesson.date) ? '' : '—';
    return [
      entry.label(absence),
      if (notes && entry.comment.isNotEmpty) entry.comment,
      if (notes && entry.questionText.isNotEmpty) '• ${entry.questionText}',
      if (notes)
        for (final grade in entry.grades)
          '${grade.value}/${grade.scale}${grade.comment.isEmpty ? '' : ': ${grade.comment}'}',
    ].where((item) => item.isNotEmpty).join('\n');
  }

  Uint8List workbook() {
    final book = Excel.createExcel();
    final name = book.getDefaultSheet()!;
    final page = book[name];
    void add(List<String> values) =>
        page.appendRow(values.map((value) => TextCellValue(value)).toList());
    // Excel permits 16,384 columns. Keep the name column for every section.
    for (
      var offset = 0;
      offset < sheet.lessons.length || offset == 0;
      offset += 1000
    ) {
      final lessons = sheet.lessons.skip(offset).take(1000).toList();
      add([title]);
      add([studentName, ...lessons.map(_header)]);
      for (final student in sheet.members) {
        add([
          student.name,
          for (final item in lessons) _value(student, item, notes: true),
        ]);
      }
    }
    return Uint8List.fromList(book.encode()!);
  }

  Future<Uint8List> pdf(ByteData fontBytes) async {
    final font = pw.Font.ttf(fontBytes);
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: font, bold: font),
    );
    for (
      var offset = 0;
      offset < sheet.lessons.length || offset == 0;
      offset += 7
    ) {
      final lessons = sheet.lessons.skip(offset).take(7).toList();
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape,
          maxPages: 250,
          margin: const pw.EdgeInsets.all(26),
          header: (_) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 12),
            child: pw.Text(title, style: const pw.TextStyle(fontSize: 14)),
          ),
          build: (_) => [
            pw.TableHelper.fromTextArray(
              headers: [studentName, ...lessons.map(_header)],
              data: [
                for (final student in sheet.members)
                  [
                    student.name,
                    for (final item in lessons)
                      _value(student, item, notes: false),
                  ],
              ],
              columnWidths: {0: const pw.FixedColumnWidth(140)},
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
              ),
              headerStyle: const pw.TextStyle(fontSize: 8),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellPadding: const pw.EdgeInsets.all(4),
            ),
          ],
        ),
      );
    }
    return doc.save();
  }
}
