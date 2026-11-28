import 'package:flutter/foundation.dart';

import '../data/database.dart';
import '../data/journal_repository.dart';
import '../data/models.dart';

class JournalViewModel extends ChangeNotifier {
  JournalViewModel({Future<JournalRepository> Function()? openRepository})
    : _openRepository = openRepository ?? _openLocalRepository;

  final Future<JournalRepository> Function() _openRepository;
  JournalRepository? _repository;
  JournalData? _data;
  bool _loadFailed = false;
  bool _busy = false;

  JournalData? get data => _data;
  bool get loadFailed => _loadFailed;
  bool get busy => _busy;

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
    } catch (error, stack) {
      debugPrint('Could not open journal: $error\n$stack');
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
      return true;
    } catch (error, stack) {
      debugPrint('Could not update journal: $error\n$stack');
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

  Future<bool> saveStudent(int groupId, List<String> values, {int? id}) =>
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

  Future<bool> setSubjects(int groupId, Set<int> subjectIds) =>
      _change((db) => db.setSubjects(groupId, subjectIds));

  Future<bool> setLanguage(String language) =>
      _change((db) => db.setSetting('language', language));

  Future<bool> setTheme(JournalTheme theme) =>
      _change((db) => db.setSetting('theme', theme.name));

  Future<bool> addDemo() => _change((db) => db.addDemo());
}
