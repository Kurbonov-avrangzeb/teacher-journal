// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/personalization.dart';
import '../data/teaching_models.dart';
import 'components.dart';

Color preferenceColor(int rgb) => Color(0xff000000 | rgb);

Color readableColor(Color ink, Color surface) {
  final light = surface.computeLuminance();
  double contrast(Color color) {
    final value = color.computeLuminance();
    return value > light
        ? (value + .05) / (light + .05)
        : (light + .05) / (value + .05);
  }

  if (contrast(ink) >= 4.5) return ink;
  final endpoint = contrast(Colors.black) > contrast(Colors.white)
      ? Colors.black
      : Colors.white;
  for (var step = 1; step < 10; step++) {
    final candidate = Color.lerp(ink, endpoint, step / 10)!;
    if (contrast(candidate) >= 4.5) return candidate;
  }
  return endpoint;
}

class GradeCellContent extends StatelessWidget {
  const GradeCellContent({
    super.key,
    required this.entry,
    required this.palette,
    required this.appearance,
    required this.surface,
    this.placeholder = '',
  });

  final JournalEntry entry;
  final ScorePalette palette;
  final JournalAppearance appearance;
  final Color surface;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final s = context.strings;
    final neutral = readableColor(colors.onSurface, surface);
    final spans = <TextSpan>[];

    void add(String text, int? rgb, {String separator = ' '}) {
      if (spans.isNotEmpty) spans.add(TextSpan(text: separator));
      final hasFill =
          rgb != null &&
          (palette.mode == HighlightMode.background ||
              palette.mode == HighlightMode.both);
      final hasInk =
          rgb != null &&
          (palette.mode == HighlightMode.text ||
              palette.mode == HighlightMode.both);
      final color = rgb == null ? neutral : preferenceColor(rgb);
      final fill = hasFill
          ? Color.alphaBlend(color.withValues(alpha: .30), surface)
          : surface;
      spans.add(
        TextSpan(
          text: text,
          style: TextStyle(
            color: readableColor(hasInk ? color : neutral, fill),
            backgroundColor: hasFill ? fill : null,
          ),
        ),
      );
    }

    if (entry.absent) add(s.absence, palette.colors['absence']);
    for (final (index, grade) in entry.grades.indexed) {
      add(
        '${grade.value}',
        palette.grade(grade.value, grade.scale),
        separator: index == 0 ? ' ' : ' / ',
      );
    }
    if (entry.question == QuestionStatus.open)
      add('•', palette.colors['question']);
    switch (entry.mark) {
      case LessonMark.plus:
        add('+', palette.colors['plus']);
      case LessonMark.minus:
        add('−', palette.colors['minus']);
      case LessonMark.text:
        add(entry.text, palette.colors['text']);
      case LessonMark.none:
        break;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text.rich(
            TextSpan(text: spans.isEmpty ? placeholder : null, children: spans),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: appearance.gradeSize.toDouble(),
              fontFamily: appearance.fontFamily,
              fontWeight: FontWeight.w600,
              color: neutral,
            ),
          ),
        ),
        if (palette.comments && entry.hasComment)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Icon(
              Icons.sticky_note_2_outlined,
              size: 15,
              color: readableColor(const Color(0xffD7A80A), surface),
              semanticLabel: s.cellComment,
            ),
          ),
      ],
    );
  }
}
