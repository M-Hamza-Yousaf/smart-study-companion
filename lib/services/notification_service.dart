
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings();

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings: settings,
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();

    _initialized = true;
  }

  Future<void> scheduleTaskReminder({
    required int id,
    required String title,
    required DateTime scheduledDate,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    if (!scheduledDate.isAfter(DateTime.now())) {
      throw Exception('Reminder time must be in the future.');
    }

    final notificationDate = tz.TZDateTime.from(
      scheduledDate,
      tz.local,
    );

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'study_task_reminders',
        'Study Task Reminders',
        channelDescription: 'Reminders for study planner tasks',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id: id,
      title: 'Study Reminder',
      body: title,
      scheduledDate: notificationDate,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelReminder(int id) async {
    await _plugin.cancel(id: id);
  }

  Future<void> cancelAllReminders() async {
    await _plugin.cancelAll();
  }

  Future<void> showTestNotification() async {
    if (!_initialized) {
      await initialize();
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'study_task_reminders',
        'Study Task Reminders',
        channelDescription: 'Reminders for study planner tasks',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _plugin.show(
      id: 999999,
      title: 'Study Companion',
      body: 'Notifications are working!',
      notificationDetails: details,
    );
  }
}
