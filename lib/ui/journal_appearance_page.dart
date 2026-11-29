// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/models.dart';
import 'components.dart';
import 'journal_sample.dart';
import 'journal_view_model.dart';

class JournalAppearancePage extends StatefulWidget {
  const JournalAppearancePage(this.model, {super.key});
  final JournalViewModel model;

  @override
  State<JournalAppearancePage> createState() => _JournalAppearancePageState();
}

class _JournalAppearancePageState extends State<JournalAppearancePage> {
  late JournalAppearance _draft = widget.model.data!.settings.journal;
  bool _saving = false;

  void _set(JournalAppearance appearance) =>
      setState(() => _draft = appearance);

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await widget.model.setJournalAppearance(_draft);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
      showSaveError(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.journalLayout)),
      body: SafeArea(
        child: PageList(
          children: [
            SectionTitle(s.previewAppearance),
            JournalSample(
              appearance: _draft,
              palette: widget.model.data!.settings.personalization.palette,
            ),
            const SizedBox(height: 16),
            SectionTitle(s.density),
            JournalSegments<JournalDensity>(
              options: [
                (JournalDensity.compact, s.densityCompact),
                (JournalDensity.normal, s.densityNormal),
                (JournalDensity.spacious, s.densitySpacious),
              ],
              selected: _draft.density,
              onSelected: (value) => _set(_draft.withDensity(value)),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<bool>(
              key: ValueKey(_draft.serif),
              initialValue: _draft.serif,
              isExpanded: true,
              decoration: InputDecoration(labelText: s.journalFont),
              items: [
                DropdownMenuItem(value: false, child: Text(s.systemFont)),
                DropdownMenuItem(
                  value: true,
                  child: Text(
                    s.serifFont,
                    style: const TextStyle(fontFamily: 'Journal Serif'),
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) _set(_draft.copyWith(serif: value));
              },
            ),
            const SizedBox(height: 14),
            JournalRows(
              children: [
                _slider(
                  s.nameSize,
                  _draft.nameSize,
                  12,
                  22,
                  (v) => _set(_draft.copyWith(nameSize: v)),
                ),
                _slider(
                  s.gradeSize,
                  _draft.gradeSize,
                  14,
                  24,
                  (v) => _set(_draft.copyWith(gradeSize: v)),
                  key: const ValueKey('journal-grade-size'),
                ),
                _slider(
                  s.nameWidth,
                  _draft.nameWidth,
                  96,
                  220,
                  (v) => _set(_draft.copyWith(nameWidth: v)),
                ),
                ExpansionTile(
                  title: Text(s.extraSizes),
                  children: [
                    _slider(
                      s.cellWidth,
                      _draft.cellWidth,
                      88,
                      168,
                      (v) => _set(_draft.copyWith(cellWidth: v)),
                    ),
                    _slider(
                      s.rowHeight,
                      _draft.rowHeight,
                      44,
                      80,
                      (v) => _set(_draft.copyWith(rowHeight: v)),
                    ),
                    _slider(
                      s.dateSize,
                      _draft.dateSize,
                      11,
                      22,
                      (v) => _set(_draft.copyWith(dateSize: v)),
                    ),
                    SwitchListTile(
                      title: Text(s.showWorkTypes),
                      value: _draft.showWorkTypes,
                      onChanged: (v) => _set(_draft.copyWith(showWorkTypes: v)),
                    ),
                    if (_draft.gridLines)
                      _slider(
                        s.lineStrength,
                        _draft.lineStrength,
                        10,
                        100,
                        (v) => _set(_draft.copyWith(lineStrength: v)),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            JournalRows(
              children: [
                SwitchListTile(
                  title: Text(s.gridLines),
                  value: _draft.gridLines,
                  onChanged: (v) => _set(_draft.copyWith(gridLines: v)),
                ),
                SwitchListTile(
                  title: Text(s.highlightSelection),
                  value: _draft.highlightSelection,
                  onChanged: (v) =>
                      _set(_draft.copyWith(highlightSelection: v)),
                ),
                SwitchListTile(
                  title: Text(s.highlightCurrent),
                  value: _draft.highlightCurrent,
                  onChanged: (v) => _set(_draft.copyWith(highlightCurrent: v)),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(20, 4, 20, 10),
        child: Row(
          children: [
            IconButton(
              tooltip: s.resetAppearance,
              onPressed: _saving ? null : () => _set(const JournalAppearance()),
              icon: const Icon(LucideIcons.refreshCcw),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(s.save),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider(
    String label,
    int value,
    int min,
    int max,
    ValueChanged<int> update, {
    Key? key,
  }) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 7, 10, 2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text('$value', style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
        Row(
          children: [
            IconButton(
              tooltip: '− $label',
              icon: const Icon(LucideIcons.minus, size: 16),
              onPressed: value > min ? () => update(value - 1) : null,
            ),
            Expanded(
              child: Slider(
                key: key,
                value: value.toDouble(),
                min: min.toDouble(),
                max: max.toDouble(),
                divisions: max - min,
                label: '$value',
                semanticFormatterCallback: (number) =>
                    '$label ${number.round()}',
                onChanged: (number) => update(number.round()),
              ),
            ),
            IconButton(
              tooltip: '+ $label',
              icon: const Icon(LucideIcons.plus, size: 16),
              onPressed: value < max ? () => update(value + 1) : null,
            ),
          ],
        ),
      ],
    ),
  );
}
