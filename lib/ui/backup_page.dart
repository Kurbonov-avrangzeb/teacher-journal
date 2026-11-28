// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/journal_backup.dart';
import '../data/journal_documents.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

class BackupPage extends StatefulWidget {
  const BackupPage(this.model, {super.key});
  final JournalViewModel model;

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final _documents = const JournalDocuments();
  bool _working = false;
  late Future<(DateTime?, bool)> _metadata = _load();

  Future<(DateTime?, bool)> _load() async => (
    await widget.model.backup.lastBackup(),
    await widget.model.backup.hasRecovery(),
  );

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() action) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      await action();
    } catch (_) {
      if (mounted) _message(context.strings.fileError);
    } finally {
      if (mounted)
        setState(() {
          _working = false;
          _metadata = _load();
        });
    }
  }

  Future<void> _save({bool safety = false}) => _run(() async {
    final bytes = safety
        ? await widget.model.backup.recovery()
        : await widget.model.backup.create();
    if (bytes == null || !mounted) return;
    final name = safety
        ? 'before-restore.teacherjournal'
        : 'journal-${fullDate(DateTime.now())}.teacherjournal';
    if (await _documents.save(name, 'application/octet-stream', bytes) &&
        mounted) {
      if (!safety) await widget.model.backup.recordBackup();
      if (mounted) _message(context.strings.fileSaved);
    }
  });

  Future<void> _restore() => _run(() async {
    final bytes = await _documents.open();
    if (bytes == null || !mounted) return;
    final s = context.strings;
    final backup = widget.model.backup;
    final info = await backup
        .inspect(bytes)
        .then<BackupContents?>((value) => value, onError: (Object _) => null);
    if (!mounted) return;
    if (info == null) {
      _message(s.invalidBackup);
      return;
    }
    final details = [
      s.restoreWarning,
      fullDate(info.createdAt.toLocal()),
      '${s.groups}: ${info.groups} · ${s.students}: ${info.students}',
      '${s.lessonRecords}: ${info.lessons} · ${s.gradeRecords}: ${info.grades}',
    ].join('\n\n');
    if (!await confirmAction(context, details) || !mounted) return;
    final previousIcon = widget.model.data!.settings.personalization.icon;
    final ok = await widget.model.restoreBackup(info);
    if (!mounted) return;
    final model = widget.model;
    final message = [
      ok ? s.restoreDone : s.restoreFailed,
      if (ok && model.launcherIconError)
        s.launcherFailure
      else if (ok &&
          previousIcon != model.data!.settings.personalization.icon &&
          Theme.of(context).platform == TargetPlatform.android)
        s.launcherDelay,
    ].join(' ');
    _message(message);
  });

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.backup)),
      body: SafeArea(
        child: PageList(
          children: [
            Text(s.backupInfo),
            const SizedBox(height: 12),
            if (_working) const LinearProgressIndicator(),
            FilledButton.icon(
              onPressed: _working ? null : () => _save(),
              icon: const Icon(Icons.save_outlined),
              label: Text(s.makeBackup),
            ),
            OutlinedButton.icon(
              onPressed: _working ? null : _restore,
              icon: const Icon(Icons.restore),
              label: Text(s.restoreBackup),
            ),
            FutureBuilder<(DateTime?, bool)>(
              future: _metadata,
              builder: (context, snapshot) {
                final (date, hasRecovery) = snapshot.data ?? (null, false);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      date == null
                          ? s.noBackup
                          : '${s.lastBackup}: ${fullDate(date.toLocal())}',
                    ),
                    if (hasRecovery)
                      OutlinedButton(
                        onPressed: _working ? null : () => _save(safety: true),
                        child: Text(s.saveRecovery),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
