// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';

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
  bool _encrypted = false;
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
    } on BackupTooLarge catch (error) {
      if (mounted) _message(_sizeMessage(error));
    } on PlatformException catch (error) {
      if (!mounted) return;
      final size = error.details;
      _message(
        error.code == 'document_too_large' && size is int
            ? _sizeMessage(BackupTooLarge(size))
            : context.strings.fileError,
      );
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

  String _sizeMessage(BackupTooLarge error) =>
      '${context.strings.backupSizeExceeded} (${(error.bytes / 1048576).toStringAsFixed(1)} MiB)';

  Future<String?> _password({required bool creating}) => showDialog<String>(
    context: context,
    builder: (_) => _BackupPasswordDialog(creating: creating),
  );

  Future<void> _save({bool safety = false, bool encrypted = false}) =>
      _run(() async {
        final password = encrypted ? await _password(creating: true) : null;
        if (!mounted || (encrypted && password == null)) return;
        final backup = widget.model.backup;
        final Uint8List? bytes;
        if (safety) {
          bytes = await backup.recovery();
        } else {
          Uint8List result;
          try {
            result = await backup.create(password: password);
          } on BackupTooLarge catch (error) {
            if (!mounted) return;
            final s = context.strings;
            final omit = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                content: Text(_sizeMessage(error)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(s.cancel),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(s.backupWithoutPhotos),
                  ),
                ],
              ),
            );
            if (omit != true || !mounted) return;
            result = await backup.create(password: password, withPhotos: false);
          }
          bytes = result;
        }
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
    BackupContents info;
    try {
      info = await backup.inspect(bytes);
    } on BackupPasswordRequired {
      if (!mounted) return;
      final password = await _password(creating: false);
      if (password == null || !mounted) return;
      try {
        info = await backup.inspect(bytes, password: password);
      } on BackupWrongPassword {
        if (mounted) _message(s.backupWrongPassword);
        return;
      }
    } on BackupTooLarge {
      rethrow;
    } catch (_) {
      if (mounted) _message(s.invalidBackup);
      return;
    }
    if (!mounted) return;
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
            FutureBuilder<(DateTime?, bool)>(
              future: _metadata,
              builder: (context, snapshot) {
                final (date, hasRecovery) = snapshot.data ?? (null, false);
                final local = date?.toLocal();
                return JournalRows(
                  children: [
                    ListTile(
                      leading: Icon(
                        date == null
                            ? LucideIcons.cloudUpload
                            : LucideIcons.cloudCheck,
                      ),
                      title: Text(date == null ? s.noBackup : s.lastBackup),
                      subtitle: local == null
                          ? null
                          : Text(
                              '${fullDate(local)} · ${TimeOfDay.fromDateTime(local).format(context)}',
                            ),
                    ),
                    if (hasRecovery)
                      ListTile(
                        leading: const Icon(LucideIcons.download),
                        title: Text(s.saveRecovery),
                        trailing: const Icon(LucideIcons.chevronRight),
                        onTap: _working ? null : () => _save(safety: true),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            if (_working) const LinearProgressIndicator(),
            FilledButton.icon(
              onPressed: _working ? null : () => _save(encrypted: _encrypted),
              icon: const Icon(LucideIcons.cloudUpload),
              label: Text(s.makeBackup),
            ),
            const SizedBox(height: 8),
            JournalRows(
              children: [
                SwitchListTile(
                  secondary: const Icon(LucideIcons.lockKeyhole),
                  title: Text(s.backupEncrypted),
                  value: _encrypted,
                  onChanged: _working
                      ? null
                      : (value) => setState(() => _encrypted = value),
                ),
                ExpansionTile(
                  leading: const Icon(LucideIcons.info),
                  title: Text(s.backupContains),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                      child: Text(s.backupInfo),
                    ),
                  ],
                ),
                ListTile(
                  leading: const Icon(LucideIcons.folderOpen),
                  title: Text(s.restoreBackup),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: _working ? null : _restore,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BackupPasswordDialog extends StatefulWidget {
  const _BackupPasswordDialog({required this.creating});
  final bool creating;

  @override
  State<_BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<_BackupPasswordDialog> {
  String _password = '';
  String _repeated = '';

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final valid =
        _password.trim().isNotEmpty &&
        (!widget.creating || _password == _repeated);
    return AlertDialog(
      title: Text(s.backupPassword),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.creating) ...[
            Text(s.backupPasswordHint),
            const SizedBox(height: 12),
          ],
          TextField(
            autofocus: true,
            obscureText: true,
            decoration: InputDecoration(labelText: s.backupPassword),
            onChanged: (value) => setState(() => _password = value),
          ),
          if (widget.creating) ...[
            const SizedBox(height: 8),
            TextField(
              obscureText: true,
              decoration: InputDecoration(labelText: s.backupPasswordAgain),
              onChanged: (value) => setState(() => _repeated = value),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: valid ? () => Navigator.pop(context, _password) : null,
          child: Text(s.confirm),
        ),
      ],
    );
  }
}
