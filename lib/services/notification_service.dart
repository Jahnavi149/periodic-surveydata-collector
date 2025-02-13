import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,  // <-- Include iOS settings here
    );

    await _notificationsPlugin.initialize(settings);
    tz.initializeTimeZones();
  }

  /// Schedule a repeating notification
  static Future<void> scheduleSurveyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    for (int i = 0; i < 30; i++) {
      await _notificationsPlugin.zonedSchedule(
        id + i, // Unique ID for each notification
        title,
        body,
        _nextInstance(hour, minute, i * 60), // Repeat every minute for 5 mins
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'survey_channel',
            'Survey Reminders',
            importance: Importance.high,
            priority: Priority.high,
            enableVibration: true,
          ),
        ),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // ✅ Required
      );
    }
  }

  /// Get the next scheduled time
  static tz.TZDateTime _nextInstance(int hour, int minute, int secondsOffset) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute)
            .add(Duration(seconds: secondsOffset));

    return scheduledDate.isBefore(now) ? scheduledDate.add(Duration(days: 1)) : scheduledDate;
  }

  /// Cancels notifications when survey is completed
  static Future<void> cancelSurveyNotifications(int id) async {
    for (int i = 0; i < 5; i++) {
      await _notificationsPlugin.cancel(id + i);
    }
    print("Cancelled notifications for survey ID: $id");
  }
}