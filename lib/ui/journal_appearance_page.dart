// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/models.dart';
import 'components.dart';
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

  void _set({int? width, int? height, int? size, bool? serif}) => setState(() {
    _draft = JournalAppearance(
      cellWidth: width ?? _draft.cellWidth,
      rowHeight: height ?? _draft.rowHeight,
      gradeSize: size ?? _draft.gradeSize,
      serif: serif ?? _draft.serif,
    );
  });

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(s.journalAppearance)),
      body: SafeArea(
        child: PageList(
          children: [
            SectionTitle(s.previewAppearance),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = _draft.cellWidth.toDouble().clamp(
                      0.0,
                      constraints.maxWidth * .64,
                    );
                    return Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.studentName,
                            style: TextStyle(fontFamily: _draft.fontFamily),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: width,
                          constraints: BoxConstraints(
                            minHeight: _draft.rowHeight.toDouble(),
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '4 / 5',
                            style: TextStyle(
                              fontFamily: _draft.fontFamily,
                              color: colors.onPrimaryContainer,
                              fontSize: _draft.gradeSize.toDouble(),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
            _slider(
              s.cellWidth,
              _draft.cellWidth,
              88,
              168,
              (value) => _set(width: value),
            ),
            _slider(
              s.rowHeight,
              _draft.rowHeight,
              48,
              80,
              (value) => _set(height: value),
            ),
            _slider(
              s.gradeSize,
              _draft.gradeSize,
              14,
              24,
              (value) => _set(size: value),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<bool>(
              key: ValueKey(_draft.serif),
              initialValue: _draft.serif,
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
              onChanged: _saving
                  ? null
                  : (value) {
                      if (value != null) _set(serif: value);
                    },
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(s.save),
                ),
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => setState(() {
                          _draft = const JournalAppearance();
                        }),
                  child: Text(s.resetAppearance),
                ),
              ],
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
    ValueChanged<int> update,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$label · $value'),
      Slider(
        value: value.toDouble(),
        min: min.toDouble(),
        max: max.toDouble(),
        divisions: max - min,
        label: '$value',
        semanticFormatterCallback: (number) => '$label ${number.round()}',
        onChanged: _saving ? null : (number) => update(number.round()),
      ),
    ],
  );
}
