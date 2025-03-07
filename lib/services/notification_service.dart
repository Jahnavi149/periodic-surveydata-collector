import 'package:ema_survey_app/screens/survey_screen.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';

// Global navigator key for navigation from notifications
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // ✅ Handle foreground notification tap (Android & iOS)
        _handleNotificationTap(response.payload);
      },
      onDidReceiveBackgroundNotificationResponse: onBackgroundNotificationTap, // ✅ Use top-level function
    );

    tz.initializeTimeZones();
  }

  /// ✅ Top-Level Background Notification Handler (Fix for iOS background notifications)
  static void onBackgroundNotificationTap(NotificationResponse response) {
    print("🔔 Background notification tapped: ${response.payload}");
    _handleNotificationTap(response.payload);
  }

  /// ✅ Handles notification tap (Navigates to SurveyScreen)
  static void _handleNotificationTap(String? payload) {
    if (payload != null && payload.isNotEmpty) {
      int surveyId = int.tryParse(payload) ?? 1;
      print("📢 Navigating to SurveyScreen with survey ID: $surveyId");

      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => SurveyScreen(
            surveyNumber: surveyId,
            selectedDate: DateTime.now(),
          ),
        ),
      );
    } else {
      print("⚠️ No payload found in the notification!");
    }
  }

  /// ✅ Request iOS permissions (Call this in `main.dart`)
  static Future<void> requestIOSPermissions() async {
    final iosPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  /// ✅ Schedules survey notifications at 8 AM, 12 PM, 4 PM, and 8 PM daily
  static Future<void> scheduleDailySurveyNotifications() async {
    await scheduleSurveyNotification(
        id: 1, title: "🌞 Good Morning!", body: "⏰ Time for your morning survey!", hour: 8, minute: 0);
    await scheduleSurveyNotification(
        id: 2, title: "🍽️ Midday Survey", body: "Please complete your midday survey!", hour: 12, minute: 0);
    await scheduleSurveyNotification(
        id: 3, title: "🌆 Afternoon Survey", body: "Time for your afternoon survey!", hour: 16, minute: 0);
    await scheduleSurveyNotification(
        id: 4, title: "🌙 End Day Survey", body: "Please take a moment to complete your end of the day survey!", hour: 20, minute: 0);
  }

  /// ✅ Helper function to schedule individual survey notification
  static Future<void> scheduleSurveyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstance(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'survey_channel',
          'Survey Reminders',
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // ✅ Ensures daily repetition
      payload: id.toString(), // ✅ Stores survey ID for navigation
    );
    print("✅ Scheduled notification: $title at $hour:$minute");
  }

  static tz.TZDateTime _nextInstance(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);

    // ✅ Ensure notifications are scheduled in the correct local time
    tz.TZDateTime scheduledDate =
        tz.TZDateTime.from(DateTime(now.year, now.month, now.day, hour, minute), tz.local);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(Duration(days: 1)); // Move to next day if past time
    }

    print("📅 Next notification scheduled at: $scheduledDate (Local Time)");
    return scheduledDate;
  }

  /// ✅ Cancels all scheduled notifications
  static Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
    print("🛑 All survey notifications canceled.");
  }
}