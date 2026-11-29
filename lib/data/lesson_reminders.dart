import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

import 'package:flutter/services.dart';

import '../l10n/app_localizations_ru.dart';
import '../l10n/app_localizations_tg.dart';
import 'teaching_models.dart';
import 'teaching_repository.dart';

class ReminderPlan {
  const ReminderPlan(this.lesson, this.alertAt);

  final Lesson lesson;
  final DateTime alertAt;

  static List<ReminderPlan> fromLessons(
    List<Lesson> lessons,
    DateTime now,
    int lead,
  ) {
    final calendarNow = DateTime.utc(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
      now.second,
    );
    final result = <ReminderPlan>[];
    for (final lesson in lessons) {
      if (lesson.status != LessonStatus.planned ||
          lesson.canceled ||
          lesson.archived ||
          lesson.groups.every((group) => group.isDemo))
        continue;
      final time = DateTime.utc(
        lesson.date.year,
        lesson.date.month,
        lesson.date.day,
      ).add(Duration(minutes: lesson.time.start - lead));
      if (time.isAfter(calendarNow)) result.add(ReminderPlan(lesson, time));
    }
    result.sort((a, b) => a.alertAt.compareTo(b.alertAt));
    return result.take(400).toList();
  }
}

class LessonReminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final tz.Location _schoolZone;
  bool _ready = false;
  Future<void> _pending = Future.value();
  int _revision = 0;

  Future<String?> initialize(
    void Function(String payload) open, {
    bool readLaunch = true,
  }) async {
    zones.initializeTimeZones();
    _schoolZone = tz.getLocation('Asia/Dushanbe');
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('journal_notification'),
      ),
      onDidReceiveNotificationResponse: (result) {
        if (result.payload case final String payload) open(payload);
      },
    );
    _ready = true;
    if (!readLaunch) return null;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    return launch?.didNotificationLaunchApp == true
        ? launch?.notificationResponse?.payload
        : null;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> openSystemSettings() => const MethodChannel(
    'teacher_journal/settings',
  ).invokeMethod<void>('notifications');

  Future<bool> allowed() async =>
      await _android?.areNotificationsEnabled() ?? false;

  Future<void> requestPermission() async {
    await _android?.requestNotificationsPermission();
  }

  Future<void> refresh(
    TeachingRepository repository,
    int? lead,
    String language,
  ) {
    final revision = ++_revision;
    _pending = _pending.then(
      (_) => _refresh(repository, lead, language, revision),
      onError: (Object _, StackTrace __) =>
          _refresh(repository, lead, language, revision),
    );
    return _pending;
  }

  Future<void> _refresh(
    TeachingRepository repository,
    int? lead,
    String language,
    int revision,
  ) async {
    if (!_ready || revision != _revision) return;
    if (lead == null || !await allowed()) {
      await _plugin.cancelAllPendingNotifications();
      return;
    }
    final now = schoolNow();
    final lessons = await repository.lessons(
      DateRange(dayOnly(now), shiftDay(now, 27)),
    );
    final plan = ReminderPlan.fromLessons(lessons, now, lead);
    if (revision != _revision) return;
    final previous = await _plugin.pendingNotificationRequests();
    final strings = language == 'tg'
        ? AppLocalizationsTg()
        : AppLocalizationsRu();
    var scheduled = 0;
    for (final reminder in plan) {
      if (revision != _revision) return;
      final lesson = reminder.lesson;
      final date = reminder.alertAt;
      final timestamp = tz.TZDateTime(
        _schoolZone,
        date.year,
        date.month,
        date.day,
        date.hour,
        date.minute,
      );
      if (!timestamp.isAfter(tz.TZDateTime.now(_schoolZone))) continue;
      await _plugin.zonedSchedule(
        id: ++scheduled,
        title: lesson.subjects,
        body: [
          '${minuteLabel(lesson.time.start)} · ${lesson.groupNames}',
          if (lesson.room.isNotEmpty) '${strings.room}: ${lesson.room}',
        ].join(' · '),
        scheduledDate: timestamp,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'lesson_reminders_$language',
            strings.reminders,
            icon: 'journal_notification',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: jsonEncode({
          'lesson': lesson.id,
          'date': dateKey(lesson.date),
          'groups': [
            for (final group in lesson.groups)
              {'group': group.groupId, 'subject': group.subjectId},
          ],
        }),
      );
    }
    if (revision != _revision) return;
    for (final old in previous) {
      if (old.id > scheduled) await _plugin.cancel(id: old.id);
    }
  }
}
