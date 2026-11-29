import 'dart:convert';

enum HighlightMode { text, background, both, off }

enum JournalPreset {
  classic(0x286BC1, 0xF4F7FB, 0x111821),
  paper(0x896136, 0xFAF2E3, 0x211A14),
  ocean(0x00658F, 0xEFF8FD, 0x101C26),
  forest(0x376744, 0xF3F8EF, 0x151E17),
  lavender(0x72549A, 0xF8F3FD, 0x201829),
  graphite(0x5B606A, 0xF1F2F4, 0x131518);

  const JournalPreset(this.accent, this.lightSurface, this.darkSurface);
  final int accent;
  final int lightSurface;
  final int darkSurface;
}

enum LauncherIcon { journal, book, calendar, cap, initials, minimal }

enum ScoreRangeError { bounds, gap, overlap }

class ScoreBand {
  const ScoreBand(this.low, this.high, this.color);
  final int low;
  final int high;
  final int color;

  ScoreBand copyWith({int? low, int? high, int? color}) =>
      ScoreBand(low ?? this.low, high ?? this.high, color ?? this.color);
}

class ScorePalette {
  const ScorePalette({
    this.colors = defaultColors,
    this.bands = defaultBands,
    this.mode = HighlightMode.text,
    this.comments = true,
  });

  static const defaultColors = <String, int>{
    '1': 0xC23A40,
    '2': 0xC23A40,
    '3': 0xBE601D,
    '4': 0x2468B4,
    '5': 0x258452,
    'absence': 0x6B7280,
    'question': 0x8452B1,
    'plus': 0x258452,
    'minus': 0xBE601D,
    'text': 0x377D83,
  };

  static const defaultBands = [
    ScoreBand(0, 49, 0xC23A40),
    ScoreBand(50, 69, 0xBE601D),
    ScoreBand(70, 89, 0x2468B4),
    ScoreBand(90, 100, 0x258452),
  ];

  final Map<String, int> colors;
  final List<ScoreBand> bands;
  final HighlightMode mode;
  final bool comments;

  int? grade(int value, int scale) => scale == 5
      ? colors['$value']
      : bands
            .where((item) => value >= item.low && value <= item.high)
            .firstOrNull
            ?.color;

  static ScoreRangeError? validate(List<ScoreBand> bands) {
    if (bands.any(
      (item) => item.low < 0 || item.high > 100 || item.low > item.high,
    )) {
      return ScoreRangeError.bounds;
    }
    final ordered = [...bands]..sort((a, b) => a.low.compareTo(b.low));
    var expected = 0;
    for (final band in ordered) {
      if (band.low < expected) return ScoreRangeError.overlap;
      if (band.low > expected) return ScoreRangeError.gap;
      expected = band.high + 1;
    }
    return expected == 101 ? null : ScoreRangeError.gap;
  }

  ScorePalette copyWith({
    Map<String, int>? colors,
    List<ScoreBand>? bands,
    HighlightMode? mode,
    bool? comments,
  }) => ScorePalette(
    colors: colors == null ? this.colors : Map.unmodifiable(colors),
    bands: bands == null ? this.bands : List.unmodifiable(bands),
    mode: mode ?? this.mode,
    comments: comments ?? this.comments,
  );
}

class Personalization {
  const Personalization({
    this.palette = const ScorePalette(),
    this.preset = JournalPreset.classic,
    this.accent,
    this.title = standardTitle,
    this.icon = LauncherIcon.journal,
  });

  static const standardTitle = 'Журнал ЛКТС';
  static const _previousDefaultTitle = 'Teacher Journal';
  static const maxTitleLength = 40;

  final ScorePalette palette;
  final JournalPreset preset;
  final int? accent;
  final String title;
  final LauncherIcon icon;

  Personalization copyWith({
    ScorePalette? palette,
    JournalPreset? preset,
    int? accent,
    bool clearAccent = false,
    String? title,
    LauncherIcon? icon,
  }) => Personalization(
    palette: palette ?? this.palette,
    preset: preset ?? this.preset,
    accent: clearAccent ? null : accent ?? this.accent,
    title: title ?? this.title,
    icon: icon ?? this.icon,
  );

  static Personalization decode(String? source) {
    if (source == null) return const Personalization();
    try {
      final data = jsonDecode(source) as Map<String, dynamic>;
      final rawColors = data['colors'] as Map<String, dynamic>? ?? {};
      final bands = [
        for (final row in data['bands'] as List<dynamic>? ?? [])
          ScoreBand(row[0] as int, row[1] as int, _color(row[2]) ?? 0x6B7280),
      ];
      final title = (data['title'] as String? ?? '').trim();
      return Personalization(
        palette: ScorePalette(
          colors: Map.unmodifiable({
            for (final item in ScorePalette.defaultColors.entries)
              item.key: _color(rawColors[item.key]) ?? item.value,
          }),
          bands: ScorePalette.validate(bands) == null
              ? List.unmodifiable(bands)
              : ScorePalette.defaultBands,
          mode:
              HighlightMode.values
                  .where((item) => item.name == data['mode'])
                  .firstOrNull ??
              HighlightMode.text,
          comments: data['comments'] != false,
        ),
        preset:
            JournalPreset.values
                .where((item) => item.name == data['preset'])
                .firstOrNull ??
            JournalPreset.classic,
        accent: _color(data['accent']),
        title:
            title.isNotEmpty &&
                title != _previousDefaultTitle &&
                title.runes.length <= maxTitleLength
            ? title
            : standardTitle,
        icon:
            LauncherIcon.values
                .where((item) => item.name == data['icon'])
                .firstOrNull ??
            LauncherIcon.journal,
      );
    } catch (_) {
      return const Personalization();
    }
  }

  static int? _color(Object? value) =>
      value is int && value >= 0 && value <= 0xffffff ? value : null;

  String encode() {
    if (title.trim().isEmpty ||
        title.runes.length > maxTitleLength ||
        ScorePalette.validate(palette.bands) != null) {
      throw const FormatException('Invalid personalization');
    }
    return jsonEncode({
      'colors': palette.colors,
      'bands': [
        for (final band in palette.bands) [band.low, band.high, band.color],
      ],
      'mode': palette.mode.name,
      'comments': palette.comments,
      'preset': preset.name,
      'accent': accent,
      'title': title.trim(),
      'icon': icon.name,
    });
  }
}
