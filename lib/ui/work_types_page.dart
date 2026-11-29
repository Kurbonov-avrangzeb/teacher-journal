// ignore: deprecated_member_use
import 'package:flutter/material.dart';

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
  'oral' => Icons.record_voice_over_outlined,
  'independent' => Icons.edit_outlined,
  'test' => Icons.fact_check_outlined,
  'dictation' => Icons.hearing,
  'report' => Icons.article_outlined,
  _ => Icons.bookmark_outline,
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
            return PageList(
              children: [
                for (final id in defaultWorkTypes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<int>(
                      initialValue: values[id] ?? 1,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: workTypeLabel(context, id),
                        prefixIcon: Icon(workTypeIcon(id)),
                      ),
                      items: [
                        for (var weight = 1; weight <= 5; weight++)
                          DropdownMenuItem(
                            value: weight,
                            child: Text('${s.workWeight} · $weight'),
                          ),
                      ],
                      onChanged: _saving
                          ? null
                          : (value) => setState(
                              () => _draft = {...values, id: value!},
                            ),
                    ),
                  ),
                FilledButton(
                  onPressed: _saving || _draft == null
                      ? null
                      : () async {
                          setState(() => _saving = true);
                          final ok = await widget.model.updateExtras(
                            (db) => db.saveWorkWeights(values),
                          );
                          if (!context.mounted) return;
                          if (ok) {
                            Navigator.pop(context);
                          } else {
                            setState(() => _saving = false);
                            showSaveError(context);
                          }
                        },
                  child: Text(s.save),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
