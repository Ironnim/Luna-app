import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/models.dart';
import 'cycle_engine.dart';

class LunaReminderStrings {
  const LunaReminderStrings({
    required this.periodTitle,
    required this.periodBody,
    required this.restockTitle,
    required this.restockBody,
    required this.fertileTitle,
    required this.fertileBody,
    required this.bbtTitle,
    required this.bbtBody,
  });

  final String periodTitle;
  final String periodBody;
  final String restockTitle;
  final String restockBody;
  final String fertileTitle;
  final String fertileBody;
  final String bbtTitle;
  final String bbtBody;

  factory LunaReminderStrings.english(int daysBefore) => LunaReminderStrings(
    periodTitle: 'Rosava · Period reminder',
    periodBody: 'Your period is estimated to start in $daysBefore days.',
    restockTitle: 'Rosava · Restock your bag',
    restockBody: 'Period likely in 2 days — keep supplies handy.',
    fertileTitle: 'Rosava · Fertile window',
    fertileBody: 'Your estimated fertile window begins today.',
    bbtTitle: 'Rosava · Morning BBT check',
    bbtBody: 'Log your basal body temperature before getting out of bed.',
  );
}

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const int _idPeriod = 1001;
  static const int _idFertile = 1002;
  static const int _idBbt = 1003;
  static const int _idProductTimer = 1004;
  static const int _idRestock = 1005;

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'luna_reminders',
    'Rosava Reminders',
    channelDescription:
        'Private offline cycle, fertile window, supply, and BBT reminders',
    importance: Importance.high,
    priority: Priority.high,
  );
  static const NotificationDetails _details =
      NotificationDetails(android: _androidDetails);

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Safe no-op in headless/test environments.
    }
  }

  Future<void> requestPermissions() async {
    if (!_initialized) await init();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    } catch (_) {}
  }

  Future<void> rescheduleReminders({
    required UserProfile profile,
    required CyclePrediction prediction,
    LunaReminderStrings? strings,
  }) async {
    if (!_initialized) return;
    final copy = strings ??
        LunaReminderStrings.english(profile.reminderPeriodDaysBefore);
    try {
      await _plugin.cancel(id: _idPeriod);
      await _plugin.cancel(id: _idFertile);
      await _plugin.cancel(id: _idBbt);
      await _plugin.cancel(id: _idRestock);

      if (profile.mode == AppMode.pregnancy) {
        return;
      }

      final now = DateTime.now();

      if (profile.reminderPeriodEnabled) {
        final target = addDays(
          prediction.predictedNextPeriodStart,
          -profile.reminderPeriodDaysBefore,
        );
        final scheduled = DateTime(target.year, target.month, target.day, 9, 0);
        if (scheduled.isAfter(now)) {
          await _plugin.zonedSchedule(
            id: _idPeriod,
            title: copy.periodTitle,
            body: copy.periodBody,
            scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }

      if (profile.reminderRestockEnabled) {
        final target = addDays(prediction.predictedNextPeriodStart, -2);
        final scheduled =
            DateTime(target.year, target.month, target.day, 10, 0);
        if (scheduled.isAfter(now)) {
          await _plugin.zonedSchedule(
            id: _idRestock,
            title: copy.restockTitle,
            body: copy.restockBody,
            scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }

      if (profile.reminderFertileEnabled) {
        final target = prediction.fertileStart;
        final scheduled = DateTime(target.year, target.month, target.day, 9, 0);
        if (scheduled.isAfter(now)) {
          await _plugin.zonedSchedule(
            id: _idFertile,
            title: copy.fertileTitle,
            body: copy.fertileBody,
            scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }

      if (profile.reminderBbtEnabled) {
        var scheduled = DateTime(
          now.year,
          now.month,
          now.day,
          profile.reminderBbtHour,
          profile.reminderBbtMinute,
        );
        if (!scheduled.isAfter(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }
        await _plugin.zonedSchedule(
          id: _idBbt,
          title: copy.bbtTitle,
          body: copy.bbtBody,
          scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (_) {
      // Never crash if exact alarms or notifications are denied on device.
    }
  }

  Future<void> scheduleProductTimer({
    required DateTime triggerAt,
    required String title,
    required String body,
  }) async {
    if (!_initialized) await init();
    try {
      await _plugin.cancel(id: _idProductTimer);
      await _plugin.zonedSchedule(
        id: _idProductTimer,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(triggerAt, tz.local),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {}
  }

  Future<void> cancelProductTimer() async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _idProductTimer);
    } catch (_) {}
  }
}
