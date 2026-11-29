import 'package:workmanager/workmanager.dart';

import 'database.dart';
import 'journal_repository.dart';
import 'lesson_reminders.dart';

const _dailyTask = 'teacher-journal.reminders.daily';
const _refreshTask = 'teacher-journal.reminders.refresh';

Future<void> initializeReminderWork() async {
  final work = Workmanager();
  await work.initialize(reminderWorker);
  await work.registerPeriodicTask(
    _dailyTask,
    _dailyTask,
    frequency: const Duration(days: 1),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );
}

Future<void> queueReminderRefresh() => Workmanager().registerOneOffTask(
  _refreshTask,
  _refreshTask,
  existingWorkPolicy: ExistingWorkPolicy.update,
);

@pragma('vm:entry-point')
void reminderWorker() {
  Workmanager().executeTask((task, _) async {
    try {
      if (task == _dailyTask) {
        await queueReminderRefresh();
        return true;
      }
      if (task != _refreshTask) return true;
      final database = await openJournalDatabase();
      final repository = JournalRepository(database);
      final settings = await repository.readNotificationSettings();
      final reminders = LessonReminders();
      await reminders.initialize((_) {}, readLaunch: false);
      await reminders.refresh(repository.teaching, settings.$1, settings.$2);
      return true;
    } catch (_) {
      return false;
    }
  });
}
