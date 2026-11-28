import 'dart:typed_data';

import 'package:excel_community/excel_community.dart';

class ImportedStudent {
  const ImportedStudent(this.last, this.first, [this.middle = '']);

  final String last;
  final String first;
  final String middle;

  String get key => identity(last, first, middle);
  String get name =>
      [last, first, middle].where((field) => field.isNotEmpty).join(' ');

  static String identity(String last, String first, String middle) =>
      [last, first, middle]
          .map(
            (part) => part.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase(),
          )
          .join('|');
}

class RosterImport {
  static List<ImportedStudent> text(String source) => _rows([
    for (final line in source.split(RegExp(r'\r?\n')))
      if (line.trim().isNotEmpty) line.split('\t').take(3).map(_clean).toList(),
  ]);

  static List<ImportedStudent> spreadsheet(Uint8List bytes) {
    if (bytes.length > 8 * 1024 * 1024)
      throw const FormatException('Workbook too large');
    final workbook = Excel.decodeBytes(bytes);
    final sheet = workbook.tables.values.firstWhere(
      (candidate) =>
          candidate.rows.any((row) => row.any((cell) => cell?.value != null)),
      orElse: () => throw const FormatException('Empty workbook'),
    );
    return _rows([
      for (final row in sheet.rows)
        if (row.any((cell) => cell?.value != null))
          [
            for (final cell in row.take(3))
              _clean(cell?.value?.toString() ?? ''),
          ],
    ]);
  }

  static List<ImportedStudent> _rows(List<List<String>> rows) {
    final students = <ImportedStudent>[];
    if (rows.length > 1000) throw const FormatException('Roster too large');
    for (final row in rows) {
      final firstCell = row.first.toLowerCase();
      if (const ['фио', 'фамилия', 'ному насаб', 'насаб'].contains(firstCell))
        continue;
      if (row.length == 1 || row.skip(1).every((cell) => cell.isEmpty)) {
        final words = row.first.split(' ');
        students.add(
          ImportedStudent(
            words.first,
            words.elementAtOrNull(1) ?? '',
            words.skip(2).join(' '),
          ),
        );
      } else {
        students.add(
          ImportedStudent(row[0], row[1], row.elementAtOrNull(2) ?? ''),
        );
      }
    }
    return students;
  }

  static String _clean(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');
}
