import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:teacher_journal/data/database.dart';
import 'package:teacher_journal/data/journal_repository.dart';
import 'package:teacher_journal/data/lesson_reminders.dart';
import 'package:teacher_journal/data/teaching_repository.dart';
import 'package:teacher_journal/ui/journal_view_model.dart';

class _RecordedReminders extends LessonReminders {
  final refreshes = <(int?, String)>[];

  @override
  Future<void> refresh(
    TeachingRepository repository,
    int? lead,
    String language,
  ) async {
    refreshes.add((lead, language));
  }
}

void main() {
  test(
    'replans in the foreground only when background scheduling fails',
    () async {
      sqfliteFfiInit();
      final db = await openJournalDatabase(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(db.close);
      final repository = JournalRepository(db);
      await repository.setSetting('language', 'tg');
      await repository.setSetting('reminder_minutes', '15');
      final reminders = _RecordedReminders();
      var workAvailable = false;
      var requests = 0;
      final model = JournalViewModel(
        openRepository: () async => repository,
        reminders: reminders,
        scheduleReminderRefresh: () async {
          requests++;
          if (!workAvailable) throw StateError('WorkManager is unavailable');
        },
      );
      addTearDown(model.dispose);
      await model.load();
      await model.refreshReminders();
      expect(reminders.refreshes, [(15, 'tg')]);

      workAvailable = true;
      await model.refreshReminders();
      expect(requests, 2);
      expect(reminders.refreshes, [(15, 'tg')]);
    },
  );
}
