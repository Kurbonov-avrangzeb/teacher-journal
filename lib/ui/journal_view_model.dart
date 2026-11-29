import 'package:flutter/foundation.dart';

import '../data/database.dart';
import '../data/journal_repository.dart';
import '../data/models.dart';
import '../data/personalization.dart';
import '../data/lesson_reminders.dart';
import '../data/journal_backup.dart';
import '../data/journal_extras.dart';
import '../data/record_management.dart';
import '../data/roster_import.dart';
import '../data/teaching_repository.dart';

class JournalViewModel extends ChangeNotifier {
  JournalViewModel({
    Future<JournalRepository> Function()? openRepository,
    this.reminders,
    this.scheduleReminderRefresh,
    this.applyLauncherIcon,
  }) : _openRepository = openRepository ?? _openLocalRepository;

  final Future<JournalRepository> Function() _openRepository;
  final LessonReminders? reminders;
  final Future<void> Function()? scheduleReminderRefresh;
  final Future<void> Function(LauncherIcon)? applyLauncherIcon;
  LauncherIcon? _appliedIcon;
  bool launcherIconError = false;
  JournalRepository? _repository;
  JournalData? _data;
  bool _loadFailed = false;
  bool _busy = false;
  int _teachingRevision = 0;

  JournalData? get data => _data;
  JournalExtras get extras => _repository!.extras;
  Future<bool> updateExtras(Future<void> Function(JournalExtras) action) =>
      _change((repository) => action(repository.extras));

  Future<bool> setJournalAppearance(JournalAppearance value) =>
      _change((repository) => repository.saveJournalAppearance(value));

  Future<bool> savePersonalization(
    Personalization value, {
    JournalTheme? mode,
  }) => _change((db) => db.savePersonalization(value, mode: mode));

  Future<bool> resetPersonalization() =>
      _change((db) => db.resetPersonalization());

  Future<void> _syncLauncherIcon() async {
    final apply = applyLauncherIcon;
    final icon = _data?.settings.personalization.icon;
    if (apply == null || icon == null || icon == _appliedIcon) return;
    try {
      await apply(icon);
      _appliedIcon = icon;
      launcherIconError = false;
    } catch (error) {
      _appliedIcon = null;
      launcherIconError = true;
      debugPrint('Could not update the Android launcher icon: $error');
    }
  }

  JournalBackup get backup => _repository!.backup;
  Future<bool> restoreBackup(BackupContents contents) =>
      _change((repository) => repository.backup.restore(contents));

  RecordManagement get management => _repository!.management;
  Future<bool> updateRecords(Future<void> Function(RecordManagement) action) =>
      _change((repository) => action(repository.management));

  TeachingRepository get teaching => _repository!.teaching;
  bool get loadFailed => _loadFailed;
  bool get busy => _busy;
  int get teachingRevision => _teachingRevision;

  static Future<JournalRepository> _openLocalRepository() async =>
      JournalRepository(await openJournalDatabase());

  Future<void> load() async {
    if (_busy) return;
    _busy = true;
    _loadFailed = false;
    notifyListeners();
    try {
      _repository ??= await _openRepository();
      _data = await _repository!.read();
      await _syncLauncherIcon();
    } catch (error) {
      debugPrint('Could not open journal (${error.runtimeType})');
      _loadFailed = true;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> _change(
    Future<void> Function(JournalRepository) operation,
  ) async {
    final repository = _repository;
    if (repository == null || _busy) return false;
    _busy = true;
    notifyListeners();
    try {
      await operation(repository);
      _data = await repository.read();
      await _syncLauncherIcon();
      _teachingRevision++;
      refreshReminders();
      return true;
    } catch (error) {
      debugPrint('Could not update journal (${error.runtimeType})');
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<bool> saveGroup(String name, {int? id}) =>
      _change((db) => db.saveGroup(name: name, id: id));

  Future<bool> saveSubject(String name, {int? id, int? groupId}) =>
      _change((db) => db.saveSubject(name: name, id: id, groupId: groupId));

  Future<bool> saveStudent(int? groupId, List<String> values, {int? id}) =>
      _change(
        (db) => db.saveStudent(
          groupId: groupId,
          id: id,
          lastName: values[0],
          firstName: values[1],
          middleName: values[2],
          note: values[3],
        ),
      );

  Future<bool> importStudents(int group, List<ImportedStudent> students) =>
      _change((repository) => repository.importStudents(group, students));

  Future<bool> setSubjects(int groupId, Set<int> subjectIds) =>
      _change((db) => db.setSubjects(groupId, subjectIds));

  Future<bool> setLanguage(String language) =>
      _change((db) => db.setSetting('language', language));

  Future<void> refreshReminders() async {
    final service = reminders;
    final settings = _data?.settings;
    if (service == null || settings == null) return;
    final schedule = scheduleReminderRefresh;
    if (schedule != null) {
      try {
        await schedule();
        return;
      } catch (error) {
        debugPrint('Could not enqueue background reminders: $error');
      }
    }
    try {
      final latest = _data!.settings;
      await service.refresh(teaching, latest.reminderMinutes, latest.language);
    } catch (error) {
      debugPrint('Could not update reminders: $error');
    }
  }

  Future<bool> setReminder(int? minutes) async {
    if (minutes != null) {
      try {
        await reminders?.requestPermission();
      } catch (error) {
        debugPrint('Could not request notifications: $error');
      }
    }
    return _change(
      (db) => db.setSetting('reminder_minutes', minutes?.toString() ?? ''),
    );
  }

  Future<bool> setFavoriteGroup(int id, bool favorite) => _change(
    (db) => db.setSetting('favorite_group_$id', favorite ? '1' : '0'),
  );

  Future<bool> setTheme(JournalTheme theme) =>
      _change((db) => db.setSetting('theme', theme.name));

  Future<bool> updateTeaching(
    Future<void> Function(TeachingRepository) action,
  ) => _change((repository) => action(repository.teaching));

  Future<bool> addDemo() => _change((db) => db.addDemo());
}
