import 'dart:typed_data';

import 'package:excel_community/excel_community.dart';

class ImportedStudent {
  const ImportedStudent(
    this.last,
    this.first, [
    this.middle = '',
    this.line = 0,
    this.allowDuplicate = false,
  ]);

  final int line;
  final bool allowDuplicate;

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
      line.split('\t').map(_clean).toList(),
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
        [for (final cell in row) _clean(cell?.value?.toString() ?? '')],
    ]);
  }

  static const _lastHeaders = ['фамилия', 'насаб', 'фамилияи хонанда'];
  static const _firstHeaders = ['имя', 'ном', 'номи хонанда'];
  static const _middleHeaders = ['отчество', 'номи падар', 'номи падарӣ'];
  static const _fullHeaders = [
    'фио',
    'ф.и.о.',
    'ному насаб',
    'фамилия имя отчество',
    'насабу ном',
  ];

  static List<ImportedStudent> _rows(List<List<String>> rows) {
    final students = <ImportedStudent>[];
    if (rows.length > 1000) throw const FormatException('Roster too large');
    int? last, first, middle, full;
    for (final (index, raw) in rows.indexed) {
      if (raw.every((cell) => cell.isEmpty)) continue;
      final labels = raw.map((value) => value.toLowerCase()).toList();
      int? column(List<String> aliases) {
        final found = labels.indexWhere(aliases.contains);
        return found < 0 ? null : found;
      }

      if (students.isEmpty) {
        final headerFull = column(_fullHeaders);
        final headerLast = column(_lastHeaders);
        if (headerFull != null || headerLast != null) {
          full = headerFull;
          last = headerLast;
          first = column(_firstHeaders);
          middle = column(_middleHeaders);
          continue;
        }
      }
      final number = RegExp(r'^\d+[.)]?$');
      final row = raw.length > 1 && number.hasMatch(raw.first)
          ? raw.sublist(1)
          : [...raw];
      row[0] = row[0].replaceFirst(RegExp(r'^\d+[.)]\s*'), '');
      String cell(List<String> values, int? position) =>
          position == null ? '' : values.elementAtOrNull(position) ?? '';
      if (last != null && first != null) {
        students.add(
          ImportedStudent(
            cell(raw, last),
            cell(raw, first),
            cell(raw, middle),
            index + 1,
          ),
        );
      } else if (full != null || row.skip(1).every((cell) => cell.isEmpty)) {
        final words = (full == null ? row.first : cell(raw, full)).split(' ');
        students.add(
          ImportedStudent(
            words.first,
            words.elementAtOrNull(1) ?? '',
            words.skip(2).join(' '),
            index + 1,
          ),
        );
      } else {
        students.add(
          ImportedStudent(
            row[0],
            row[1],
            row.elementAtOrNull(2) ?? '',
            index + 1,
          ),
        );
      }
    }
    return students;
  }

  static String _clean(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');
}
