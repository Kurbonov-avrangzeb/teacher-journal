// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'components.dart';
import 'journal_view_model.dart';

class ReminderSettings extends StatefulWidget {
  const ReminderSettings(this.model, {super.key});
  final JournalViewModel model;

  @override
  State<ReminderSettings> createState() => _ReminderSettingsState();
}

class _ReminderSettingsState extends State<ReminderSettings> {
  late Future<bool>? _allowed = widget.model.reminders?.allowed();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          setState(() => _allowed = widget.model.reminders?.allowed()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final model = widget.model;
    final selected = model.data!.settings.reminderMinutes;
    final options = {5, 10, 15, 30, 60, ?selected}.toList()..sort();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(s.reminders),
            DropdownButtonFormField<int>(
              key: ValueKey(selected),
              initialValue: selected ?? 0,
              isExpanded: true,
              decoration: InputDecoration(labelText: s.reminderMinutes),
              items: [
                DropdownMenuItem(value: 0, child: Text(s.reminderOff)),
                for (final minutes in options)
                  DropdownMenuItem(value: minutes, child: Text('$minutes')),
              ],
              onChanged: model.busy
                  ? null
                  : (minutes) async {
                      if (minutes == null) return;
                      final saved = await model.setReminder(
                        minutes == 0 ? null : minutes,
                      );
                      if (!context.mounted) return;
                      if (!saved) showSaveError(context);
                      setState(() => _allowed = model.reminders?.allowed());
                    },
            ),
            const SizedBox(height: 8),
            Text(s.reminderIntro),
            if (selected != null && _allowed != null)
              FutureBuilder<bool>(
                future: _allowed,
                builder: (context, snapshot) => snapshot.data == false
                    ? Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.reminderPermission),
                            TextButton(
                              onPressed: () async {
                                try {
                                  await model.reminders!.openSystemSettings();
                                } catch (_) {
                                  if (context.mounted) showSaveError(context);
                                }
                              },
                              child: Text(s.settings),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }
}
