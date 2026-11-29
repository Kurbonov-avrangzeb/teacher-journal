import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/app_localizations.dart';
import 'student_summary.dart';
import 'teaching_models.dart';

class StudentReportSubject {
  const StudentReportSubject(this.name, this.sheet, this.termGrades);

  final String name;
  final JournalSheet sheet;
  final List<(String, Grade)> termGrades;
}

class StudentReport {
  const StudentReport(this.member, this.range, this.subjects, this.strings);
  final JournalMember member;
  final DateRange range;
  final List<StudentReportSubject> subjects;
  final AppLocalizations strings;

  List<String> lines(DateTime today) {
    final s = strings;
    return [
      member.name,
      '${dateKey(range.start)} — ${dateKey(range.end)}',
      for (final subject in subjects) ...[
        '',
        subject.name,
        '${s.missed}: ${StudentSummary.fromSheet(subject.sheet, member, today).missed}',
        for (final entry in StudentSummary.fromSheet(
          subject.sheet,
          member,
          today,
        ).averages.entries)
          '${s.averageGrade} (${entry.key}): ${entry.value.toStringAsFixed(2)}',
        for (final lesson in subject.sheet.lessons)
          if (lesson.status == LessonStatus.held &&
              !lesson.canceled &&
              !lesson.date.isAfter(dayOnly(today)) &&
              member.includes(lesson.date))
            if (subject.sheet.entries[(lesson.id, member.id)] case final entry?)
              [
                dateKey(lesson.date),
                entry.label(s.absence),
                if (entry.comment.isNotEmpty) entry.comment,
                if (entry.questionText.isNotEmpty) entry.questionText,
                for (final grade in entry.grades)
                  if (grade.comment.isNotEmpty) grade.comment,
              ].where((value) => value.isNotEmpty).join(' · '),
        for (final (period, grade) in subject.termGrades)
          '${s.termGrade} · $period: ${grade.value} / ${grade.scale}',
      ],
    ];
  }

  Future<Uint8List> pdf(ByteData fontBytes, DateTime today) async {
    final font = pw.Font.ttf(fontBytes);
    final file = pw.Document();
    final linesToRender = lines(today);
    file.addPage(
      pw.MultiPage(
        maxPages: 500,
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font, bold: font),
        build: (_) => [
          pw.Text(strings.studentReport, style: pw.TextStyle(fontSize: 17)),
          for (final line in linesToRender)
            if (line.isEmpty)
              pw.SizedBox(height: 10)
            else
              pw.Text(line, style: pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
    return file.save();
  }
}
