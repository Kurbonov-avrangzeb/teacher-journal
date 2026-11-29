import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';
import '../data/personalization.dart';
import 'components.dart';
import 'grade_cell_content.dart';
import 'journal_appearance_page.dart';
import 'journal_sample.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';
import 'theme.dart';

class PersonalizationPage extends StatelessWidget {
  const PersonalizationPage(this.model, {super.key});
  final JournalViewModel model;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final s = context.strings;
      final settings = model.data!.settings;
      return Scaffold(
        appBar: AppBar(title: Text(s.personalization)),
        body: SafeArea(
          child: PageList(
            children: [
              SectionTitle(s.themeModeLabel),
              Wrap(
                spacing: 7,
                children: [
                  for (final (mode, label) in [
                    (JournalTheme.light, s.lightTheme),
                    (JournalTheme.dark, s.darkTheme),
                    (JournalTheme.system, s.systemTheme),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: mode == settings.theme,
                      showCheckmark: false,
                      onSelected: model.busy
                          ? null
                          : (_) async {
                              if (!await model.setTheme(mode) &&
                                  context.mounted)
                                showSaveError(context);
                            },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SectionTitle(s.theme),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      MediaQuery.textScalerOf(context).scale(14) > 20 ? 2 : 3;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 8) / columns;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (preset, label) in [
                        (JournalPreset.classic, s.presetClassic),
                        (JournalPreset.paper, s.presetPaper),
                        (JournalPreset.ocean, s.presetOcean),
                        (JournalPreset.forest, s.presetForest),
                        (JournalPreset.lavender, s.presetLavender),
                        (JournalPreset.graphite, s.presetGraphite),
                      ])
                        SizedBox(
                          width: width,
                          child: _ThemeTile(
                            preset: preset,
                            label: label,
                            selected: preset == settings.personalization.preset,
                            apply: model.busy
                                ? null
                                : () async {
                                    if (!await model.savePersonalization(
                                          settings.personalization.copyWith(
                                            preset: preset,
                                          ),
                                        ) &&
                                        context.mounted) {
                                      showSaveError(context);
                                    }
                                  },
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    for (final (icon, label, page) in [
                      (
                        Icons.palette_outlined,
                        s.gradeColors,
                        _PalettePage(model),
                      ),
                      (Icons.contrast, s.personalThemes, _ThemesPage(model)),
                      (Icons.style_outlined, s.branding, _BrandingPage(model)),
                      (
                        Icons.table_rows_outlined,
                        s.journalLayout,
                        JournalAppearancePage(model),
                      ),
                    ])
                      ListTile(
                        leading: Icon(icon),
                        title: Text(label),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(builder: (_) => page),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionTitle(s.previewAppearance),
              JournalSample(
                appearance: settings.journal,
                palette: settings.personalization.palette,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: model.busy
                    ? null
                    : () async {
                        if (!await confirmAction(
                              context,
                              s.confirmPersonalizationReset,
                            ) ||
                            !context.mounted)
                          return;
                        final changedIcon =
                            settings.personalization.icon !=
                            LauncherIcon.journal;
                        final ok = await model.resetPersonalization();
                        if (!context.mounted) return;
                        if (!ok) {
                          showSaveError(context);
                        } else if (changedIcon || model.launcherIconError) {
                          _launcherMessage(context, model);
                        }
                      },
                child: Text(s.resetPersonalization),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.preset,
    required this.label,
    required this.selected,
    required this.apply,
  });
  final JournalPreset preset;
  final String label;
  final bool selected;
  final VoidCallback? apply;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = journalTheme(
      theme.brightness,
      Personalization(preset: preset),
    ).colorScheme;
    return Semantics(
      selected: selected,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
          side: BorderSide(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: apply,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: preview.surface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 37,
                        height: 6,
                        decoration: BoxDecoration(
                          color: preview.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          for (final color in [
                            preview.primaryContainer,
                            preview.surfaceContainerHighest,
                            preview.secondaryContainer,
                          ])
                            Expanded(
                              child: Container(
                                height: 9,
                                margin: const EdgeInsets.only(right: 3),
                                color: color,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: theme.textTheme.labelMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

void _launcherMessage(BuildContext context, JournalViewModel model) {
  if (!_android) return;
  final s = context.strings;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        model.launcherIconError ? s.launcherFailure : s.launcherDelay,
      ),
    ),
  );
}

Future<void> _save(
  BuildContext context,
  JournalViewModel model,
  Personalization value, {
  JournalTheme? mode,
}) async {
  final changedIcon = value.icon != model.data!.settings.personalization.icon;
  final ok = await model.savePersonalization(value, mode: mode);
  if (!context.mounted) return;
  if (!ok) {
    showSaveError(context);
    return;
  }
  if (changedIcon || model.launcherIconError) _launcherMessage(context, model);
  Navigator.pop(context);
}

class _PreferencePage extends StatelessWidget {
  const _PreferencePage({
    required this.title,
    required this.children,
    required this.onSave,
  });

  final String title;
  final List<Widget> children;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
    body: SafeArea(child: PageList(children: children)),
    bottomNavigationBar: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      child: FilledButton(onPressed: onSave, child: Text(context.strings.save)),
    ),
  );
}

class _ColorButton extends StatelessWidget {
  const _ColorButton({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final code = '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
    return OutlinedButton(
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(9)),
      onPressed: () async {
        final selected = await showDialog<int>(
          context: context,
          builder: (_) => _ColorDialog(value),
        );
        if (context.mounted && selected != null) onChanged(selected);
      },
      child: Tooltip(
        message: code,
        child: Semantics(
          label: context.strings.chooseColor,
          child: _Swatch(value: value),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.value});
  final int value;

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      color: preferenceColor(value),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: Theme.of(context).colorScheme.outline),
    ),
  );
}

class _ColorDialog extends StatefulWidget {
  const _ColorDialog(this.initial);
  final int initial;

  @override
  State<_ColorDialog> createState() => _ColorDialogState();
}

class _ColorDialogState extends State<_ColorDialog> {
  late final _text = TextEditingController(text: _format(widget.initial));
  String _format(int value) =>
      '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final hex = _text.text.trim().replaceFirst(RegExp('^#'), '');
    final value = RegExp(r'^[a-fA-F0-9]{6}$').hasMatch(hex)
        ? int.parse(hex, radix: 16)
        : null;
    return AlertDialog(
      title: Text(s.chooseColor),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            children: [
              for (final color in {
                widget.initial,
                ...ScorePalette.defaultColors.values,
                0x222222,
                0xffffff,
              })
                IconButton(
                  tooltip: _format(color),
                  onPressed: () => setState(() => _text.text = _format(color)),
                  icon: _Swatch(value: color),
                ),
            ],
          ),
          TextField(
            controller: _text,
            maxLength: 7,
            decoration: InputDecoration(
              labelText: s.hexColor,
              errorText: value == null ? s.invalidHex : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (value != null) _Swatch(value: value),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: value == null ? null : () => Navigator.pop(context, value),
          child: Text(s.save),
        ),
      ],
    );
  }
}

class _PalettePage extends StatefulWidget {
  const _PalettePage(this.model);
  final JournalViewModel model;

  @override
  State<_PalettePage> createState() => _PalettePageState();
}

class _PalettePageState extends State<_PalettePage> {
  late ScorePalette _draft =
      widget.model.data!.settings.personalization.palette;
  late List<Key> _bandKeys = [for (final _ in _draft.bands) UniqueKey()];
  bool _saving = false;
  bool _hundred = false;
  late HighlightMode _lastMode = _draft.mode == HighlightMode.off
      ? HighlightMode.text
      : _draft.mode;

  void _updateBand(int index, ScoreBand band) {
    final bands = [..._draft.bands]..[index] = band;
    setState(() => _draft = _draft.copyWith(bands: bands));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final error = switch (ScorePalette.validate(_draft.bands)) {
      ScoreRangeError.bounds => s.rangeBounds,
      ScoreRangeError.gap => s.rangeGap,
      ScoreRangeError.overlap => s.rangeOverlap,
      null => null,
    };
    final marks = {
      'absence': '${s.absenceColor} (${s.absence})',
      'question': s.questionColor,
      'plus': s.plusColor,
      'minus': s.minusColor,
      'text': s.textColorMark,
    };
    return _PreferencePage(
      title: s.gradeColors,
      onSave: error != null || _saving
          ? null
          : () async {
              setState(() => _saving = true);
              await _save(
                context,
                widget.model,
                widget.model.data!.settings.personalization.copyWith(
                  palette: _draft,
                ),
              );
              if (mounted) setState(() => _saving = false);
            },
      children: [
        Card(
          child: SwitchListTile(
            title: Text(s.highlightMode),
            value: _draft.mode != HighlightMode.off,
            onChanged: (enabled) {
              if (!enabled) _lastMode = _draft.mode;
              setState(
                () => _draft = _draft.copyWith(
                  mode: enabled ? _lastMode : HighlightMode.off,
                ),
              );
            },
          ),
        ),
        if (_draft.mode != HighlightMode.off)
          Wrap(
            spacing: 6,
            children: [
              for (final (mode, label) in [
                (HighlightMode.text, s.inkHighlight),
                (HighlightMode.background, s.fillHighlight),
                (HighlightMode.both, s.bothHighlight),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _draft.mode == mode,
                  showCheckmark: false,
                  onSelected: (_) =>
                      setState(() => _draft = _draft.copyWith(mode: mode)),
                ),
            ],
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            ChoiceChip(
              label: Text(s.gradeScale5),
              selected: !_hundred,
              showCheckmark: false,
              onSelected: (_) => setState(() => _hundred = false),
            ),
            ChoiceChip(
              label: Text(s.gradeScale100),
              selected: _hundred,
              showCheckmark: false,
              onSelected: (_) => setState(() => _hundred = true),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (!_hundred)
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var grade = 5; grade >= 1; grade--) ...[
                  if (grade != 5) const Divider(height: 1),
                  _markRow('$grade', '$grade'),
                ],
              ],
            ),
          ),
        if (_hundred) ...[
          SectionTitle(s.hundredPointColors),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          for (final (index, band) in _draft.bands.indexed)
            Padding(
              key: _bandKeys[index],
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _rangeField(
                      s.bandStart,
                      band.low,
                      (value) => _updateBand(index, band.copyWith(low: value)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _rangeField(
                      s.bandEnd,
                      band.high,
                      (value) => _updateBand(index, band.copyWith(high: value)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  _ColorButton(
                    value: band.color,
                    onChanged: (color) =>
                        _updateBand(index, band.copyWith(color: color)),
                  ),
                  IconButton(
                    tooltip: s.removeBand,
                    onPressed: () => setState(() {
                      _bandKeys.removeAt(index);
                      _draft = _draft.copyWith(
                        bands: [..._draft.bands]..removeAt(index),
                      );
                    }),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                ],
              ),
            ),
          TextButton.icon(
            onPressed: _draft.bands.length >= 101
                ? null
                : () => setState(() {
                    _bandKeys.add(UniqueKey());
                    _draft = _draft.copyWith(
                      bands: [
                        ..._draft.bands,
                        const ScoreBand(-1, -1, 0x6B7280),
                      ],
                    );
                  }),
            icon: const Icon(Icons.add),
            label: Text(s.addBand),
          ),
        ],
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, item) in marks.entries.indexed) ...[
                if (index != 0) const Divider(height: 1),
                _markRow(item.key, item.value),
              ],
            ],
          ),
        ),
        SwitchListTile(
          title: Text(s.commentIndicators),
          value: _draft.comments,
          onChanged: (value) =>
              setState(() => _draft = _draft.copyWith(comments: value)),
        ),
        const SizedBox(height: 12),
        SectionTitle(s.previewAppearance),
        JournalSample(
          appearance: widget.model.data!.settings.journal,
          palette: _draft,
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => setState(() {
            _draft = const ScorePalette();
            _bandKeys = [for (final _ in _draft.bands) UniqueKey()];
          }),
          child: Text(s.resetPalette),
        ),
      ],
    );
  }

  Widget _markRow(String key, String label) {
    final color = _draft.colors[key]!;
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      title: Text(
        label,
        style: int.tryParse(key) == null
            ? null
            : TextStyle(
                fontWeight: FontWeight.w700,
                color: readableColor(
                  preferenceColor(color),
                  scheme.surfaceContainerLowest,
                ),
              ),
      ),
      trailing: _ColorButton(
        key: ValueKey('palette-$key'),
        value: color,
        onChanged: (value) => setState(() {
          _draft = _draft.copyWith(colors: {..._draft.colors, key: value});
        }),
      ),
    );
  }

  Widget _rangeField(String label, int number, ValueChanged<int> update) =>
      TextFormField(
        initialValue: number < 0 ? '' : '$number',
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 14,
          ),
        ),
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        onChanged: (value) => update(int.tryParse(value) ?? -1),
      );
}

class _ThemesPage extends StatefulWidget {
  const _ThemesPage(this.model);
  final JournalViewModel model;

  @override
  State<_ThemesPage> createState() => _ThemesPageState();
}

class _ThemesPageState extends State<_ThemesPage> {
  late Personalization _draft = widget.model.data!.settings.personalization;
  late JournalTheme _mode = widget.model.data!.settings.theme;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final brightness = switch (_mode) {
      JournalTheme.system => MediaQuery.platformBrightnessOf(context),
      JournalTheme.dark => Brightness.dark,
      JournalTheme.light => Brightness.light,
    };
    final preview = journalTheme(brightness, _draft);
    return _PreferencePage(
      title: s.personalThemes,
      onSave: _saving
          ? null
          : () async {
              setState(() => _saving = true);
              await _save(context, widget.model, _draft, mode: _mode);
              if (mounted) setState(() => _saving = false);
            },
      children: [
        SectionTitle(s.previewAppearance),
        Theme(
          data: preview,
          child: Material(
            color: preview.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: JournalSample(
                appearance: widget.model.data!.settings.journal,
                palette: _draft.palette,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<JournalPreset>(
          key: ValueKey(_draft.preset),
          initialValue: _draft.preset,
          isExpanded: true,
          decoration: InputDecoration(labelText: s.theme),
          items: [
            for (final (preset, label) in [
              (JournalPreset.classic, s.presetClassic),
              (JournalPreset.paper, s.presetPaper),
              (JournalPreset.ocean, s.presetOcean),
              (JournalPreset.forest, s.presetForest),
              (JournalPreset.lavender, s.presetLavender),
              (JournalPreset.graphite, s.presetGraphite),
            ])
              DropdownMenuItem(
                value: preset,
                child: Row(
                  children: [
                    _Swatch(value: preset.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: (value) {
            if (value != null)
              setState(() => _draft = _draft.copyWith(preset: value));
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<JournalTheme>(
          key: ValueKey(_mode),
          initialValue: _mode,
          isExpanded: true,
          decoration: InputDecoration(labelText: s.themeModeLabel),
          items: [
            DropdownMenuItem(
              value: JournalTheme.system,
              child: Text(s.systemTheme),
            ),
            DropdownMenuItem(
              value: JournalTheme.light,
              child: Text(s.lightTheme),
            ),
            DropdownMenuItem(
              value: JournalTheme.dark,
              child: Text(s.darkTheme),
            ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _mode = value);
          },
        ),
        ListTile(
          title: Text(s.accentColor),
          subtitle: _draft.accent == null ? Text(s.defaultAccent) : null,
          trailing: _ColorButton(
            value: _draft.accent ?? _draft.preset.accent,
            onChanged: (value) =>
                setState(() => _draft = _draft.copyWith(accent: value)),
          ),
        ),
        if (_draft.accent != null)
          TextButton(
            onPressed: () =>
                setState(() => _draft = _draft.copyWith(clearAccent: true)),
            child: Text(s.defaultAccent),
          ),
        OutlinedButton(
          onPressed: () => setState(() {
            _draft = _draft.copyWith(
              preset: JournalPreset.classic,
              clearAccent: true,
            );
            _mode = JournalTheme.system;
          }),
          child: Text(s.resetTheme),
        ),
      ],
    );
  }
}

class _BrandingPage extends StatefulWidget {
  const _BrandingPage(this.model);
  final JournalViewModel model;

  @override
  State<_BrandingPage> createState() => _BrandingPageState();
}

class _BrandingPageState extends State<_BrandingPage> {
  late final TextEditingController _title = TextEditingController(
    text: widget.model.data!.settings.personalization.title,
  );
  late LauncherIcon _icon = widget.model.data!.settings.personalization.icon;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Widget _image(LauncherIcon icon, double size) => Image.asset(
    'assets/launcher/${icon.name}.png',
    width: size,
    height: size,
  );

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);
    final title = _title.text.trim();
    final error = title.isEmpty
        ? s.titleRequired
        : title.runes.length > Personalization.maxTitleLength
        ? s.titleTooLong
        : null;
    final labels = {
      LauncherIcon.journal: s.iconJournal,
      LauncherIcon.book: s.iconBook,
      LauncherIcon.calendar: s.iconCalendar,
      LauncherIcon.cap: s.iconCap,
      LauncherIcon.initials: s.iconInitials,
      LauncherIcon.minimal: s.iconMinimal,
    };
    final current = widget.model.data!.settings.personalization.icon;
    return _PreferencePage(
      title: s.branding,
      onSave: error != null || _saving
          ? null
          : () async {
              setState(() => _saving = true);
              final latest = widget.model.data!.settings.personalization;
              await _save(
                context,
                widget.model,
                latest.copyWith(title: title, icon: _icon),
              );
              if (mounted) setState(() => _saving = false);
            },
      children: [
        SectionTitle(s.previewAppearance),
        Card(
          child: ListTile(
            leading: _image(_icon, 52),
            title: Text(
              title.isEmpty ? Personalization.standardTitle : title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge,
            ),
            subtitle: Text(labels[_icon]!),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _title,
          maxLength: Personalization.maxTitleLength,
          decoration: InputDecoration(
            labelText: s.insideTitle,
            errorText: error,
          ),
          onChanged: (_) => setState(() {}),
        ),
        TextButton(
          onPressed: () =>
              setState(() => _title.text = Personalization.standardTitle),
          child: Text(s.resetTitle),
        ),
        Text(s.launcherLabelInfo),
        const SizedBox(height: 18),
        SectionTitle(s.launcherIconLabel),
        Text(_android ? s.launcherDelay : s.launcherAndroidOnly),
        const SizedBox(height: 8),
        RadioGroup<LauncherIcon>(
          groupValue: _icon,
          onChanged: (value) {
            if (value != null) setState(() => _icon = value);
          },
          child: Card(
            child: Column(
              children: [
                for (final item in labels.entries)
                  RadioListTile(
                    value: item.key,
                    enabled: _android,
                    title: Text(item.value),
                    subtitle: item.key == current ? Text(s.chosenIcon) : null,
                    secondary: _image(item.key, 44),
                  ),
              ],
            ),
          ),
        ),
        if (_android)
          TextButton(
            onPressed: () => setState(() => _icon = LauncherIcon.journal),
            child: Text(s.resetIcon),
          ),
        OutlinedButton(
          onPressed: () => setState(() {
            _title.text = Personalization.standardTitle;
            _icon = LauncherIcon.journal;
          }),
          child: Text(s.resetBranding),
        ),
      ],
    );
  }
}
