// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/personalization.dart';
import '../data/teaching_models.dart';
import 'components.dart';
import 'grade_cell_content.dart';

class JournalSample extends StatefulWidget {
  const JournalSample({
    super.key,
    required this.appearance,
    required this.palette,
  });

  final JournalAppearance appearance;
  final ScorePalette palette;

  @override
  State<JournalSample> createState() => _JournalSampleState();
}

class _JournalSampleState extends State<JournalSample> {
  int selectedRow = 2, selectedColumn = -1;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final colors = Theme.of(context).colorScheme;
    final layout = widget.appearance;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final names = Localizations.localeOf(context).languageCode == 'tg'
        ? ['Назарзода Меҳринисо', 'Ҳакимов Фарҳод', 'Ғафурова Шаҳноза']
        : ['Соколова Александра', 'Ким Артём', 'Петрова Мария'];
    final entries = [
      [
        JournalEntry(
          grades: const [Grade(4, 5), Grade(5, 5)],
          comment: s.exampleComment,
        ),
        const JournalEntry(absent: true),
        const JournalEntry(question: QuestionStatus.open),
      ],
      const [
        JournalEntry(grades: [Grade(3, 5)]),
        JournalEntry(grades: [Grade(2, 5)]),
        JournalEntry(grades: [Grade(1, 5)]),
      ],
      const [
        JournalEntry(grades: [Grade(92, 100)], mark: LessonMark.plus),
        JournalEntry(grades: [Grade(45, 100)], mark: LessonMark.minus),
        JournalEntry(mark: LessonMark.text, text: '✓'),
      ],
    ];
    final line = BorderSide(
      color: colors.outline.withValues(alpha: layout.lineStrength / 100),
    );
    var widthFactor = 1.0;
    Widget cell(int row, int col, Widget Function(Color) child) {
      final header = row == 0 || col == 0;
      var surface = header
          ? colors.surfaceContainerHigh
          : colors.surfaceContainerLow;
      if (layout.highlightCurrent && col == 3) {
        surface = Color.alphaBlend(
          colors.primary.withValues(alpha: .12),
          surface,
        );
      }
      if (layout.highlightSelection &&
          (row == selectedRow || col == selectedColumn)) {
        surface = Color.alphaBlend(
          colors.primary.withValues(alpha: .22),
          surface,
        );
      }
      return Container(
        width:
            (col == 0 ? layout.nameWidth : layout.cellWidth) *
            scale *
            widthFactor,
        height:
            (row == 0 ? layout.dateSize * 1.6 + 10 : layout.rowHeight * .76) *
            scale,
        decoration: BoxDecoration(
          border: layout.gridLines ? Border(right: line, bottom: line) : null,
        ),
        child: Material(
          color: surface,
          child: InkWell(
            onTap: header
                ? null
                : () => setState(() {
                    selectedRow = row;
                    selectedColumn = col;
                  }),
            onLongPress: row == 1 && col == 1
                ? () => showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(s.cellComment),
                      content: Text(s.exampleComment),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(s.cancel),
                        ),
                      ],
                    ),
                  )
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Center(child: child(surface)),
            ),
          ),
        ),
      );
    }

    Widget label(String text, int size) => Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: layout.fontFamily,
        fontSize: size.toDouble(),
      ),
    );

    return LayoutBuilder(
      builder: (context, bounds) {
        const defaults = JournalAppearance();
        final baseline = (defaults.nameWidth + 3 * defaults.cellWidth)
            .toDouble();
        widthFactor = (bounds.maxWidth / baseline).clamp(.65, 1.0);
        return Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    cell(0, 0, (_) => label(s.studentName, layout.nameSize)),
                    for (var col = 1; col <= 3; col++)
                      cell(
                        0,
                        col,
                        (_) => label('${11 + col}.09', layout.dateSize),
                      ),
                  ],
                ),
                for (final (index, name) in names.indexed)
                  Row(
                    children: [
                      cell(index + 1, 0, (_) => label(name, layout.nameSize)),
                      for (final (col, entry) in entries[index].indexed)
                        cell(
                          index + 1,
                          col + 1,
                          (surface) => GradeCellContent(
                            entry: entry,
                            palette: widget.palette,
                            appearance: layout,
                            surface: surface,
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
