import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/models.dart';
import 'cycle_engine.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const int _idPeriod = 1001;
  static const int _idFertile = 1002;
  static const int _idBbt = 1003;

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
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _idPeriod);
      await _plugin.cancel(id: _idFertile);
      await _plugin.cancel(id: _idBbt);

      if (profile.mode == AppMode.pregnancy) {
        return;
      }

      const androidDetails = AndroidNotificationDetails(
        'luna_reminders',
        'Luna Reminders',
        channelDescription: 'Private offline cycle, fertile window, and BBT reminders',
        importance: Importance.high,
        priority: Priority.high,
      );
      const details = NotificationDetails(android: androidDetails);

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
            title: 'Luna · Period reminder',
            body:
                'Your period is estimated to start in ${profile.reminderPeriodDaysBefore} days.',
            scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
            notificationDetails: details,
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
            title: 'Luna · Fertile window',
            body: 'Your estimated fertile window begins today.',
            scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
            notificationDetails: details,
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
          title: 'Luna · Morning BBT check',
          body: 'Log your basal body temperature before getting out of bed.',
          scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (_) {
      // Never crash if exact alarms or notifications are denied on device.
    }
  }
}
