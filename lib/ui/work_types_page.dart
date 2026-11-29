// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/database.dart';
import 'components.dart';
import 'journal_view_model.dart';

String workTypeLabel(BuildContext context, String id) {
  final s = context.strings;
  return switch (id) {
    'oral' => s.workOral,
    'independent' => s.workIndependent,
    'test' => s.workTest,
    'dictation' => s.workDictation,
    'report' => s.workReport,
    _ => s.workCurrent,
  };
}

IconData workTypeIcon(String id) => switch (id) {
  'oral' => LucideIcons.mic,
  'independent' => LucideIcons.pencil,
  'test' => LucideIcons.fileCheck,
  'dictation' => LucideIcons.ear,
  'report' => LucideIcons.fileText,
  _ => LucideIcons.bookmark,
};

class WorkTypesPage extends StatefulWidget {
  const WorkTypesPage(this.model, {super.key});
  final JournalViewModel model;

  @override
  State<WorkTypesPage> createState() => _WorkTypesPageState();
}

class _WorkTypesPageState extends State<WorkTypesPage> {
  late final _initial = widget.model.extras.workWeights();
  Map<String, int>? _draft;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.workTypes)),
      body: SafeArea(
        child: FutureBuilder(
          future: _initial,
          builder: (context, snapshot) {
            final values = _draft ?? snapshot.data;
            if (values == null)
              return Center(
                child: snapshot.hasError
                    ? Text(s.loadError)
                    : const CircularProgressIndicator(),
              );
            final currentWeight = values['current'] ?? 1;
            final testWeight = values['test'] ?? 1;
            final example =
                (4 * currentWeight + 5 * testWeight) /
                (currentWeight + testWeight);
            return PageList(
              children: [
                Text(
                  s.settingsWorkTypesHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                JournalRows(
                  children: [
                    for (final id in defaultWorkTypes)
                      ListTile(
                        leading: Icon(workTypeIcon(id)),
                        title: Text(workTypeLabel(context, id)),
                        trailing: SizedBox(
                          width: 72,
                          child: DropdownButtonFormField<int>(
                            key: ValueKey((id, values[id])),
                            initialValue: values[id] ?? 1,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                            ),
                            items: [
                              for (var weight = 1; weight <= 5; weight++)
                                DropdownMenuItem(
                                  value: weight,
                                  child: Text(
                                    '$weight',
                                    semanticsLabel: '${s.workWeight} $weight',
                                  ),
                                ),
                            ],
                            onChanged: _saving
                                ? null
                                : (value) => setState(
                                    () => _draft = {...values, id: value!},
                                  ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Card(
                  child: ListTile(
                    leading: const Icon(LucideIcons.calculator),
                    title: Text(s.workWeightExample),
                    subtitle: Text(
                      '4 × $currentWeight + 5 × $testWeight · ${s.workWeightSummary(example.toStringAsFixed(2))}',
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 5, 16, 10),
        child: Row(
          children: [
            IconButton(
              tooltip: s.resetAppearance,
              onPressed: _saving
                  ? null
                  : () => setState(
                      () => _draft = {for (final id in defaultWorkTypes) id: 1},
                    ),
              icon: const Icon(LucideIcons.refreshCcw),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: _saving || _draft == null
                    ? null
                    : () async {
                        setState(() => _saving = true);
                        final ok = await widget.model.updateExtras(
                          (db) => db.saveWorkWeights(_draft!),
                        );
                        if (!mounted) return;
                        if (ok) {
                          Navigator.pop(context);
                        } else {
                          setState(() => _saving = false);
                          showSaveError(context);
                        }
                      },
                child: Text(s.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
