import 'dart:io';
import 'package:ema_survey_app/screens/survey_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:permission_handler/permission_handler.dart';

/// ✅ Global navigator key for handling notification taps
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static const MethodChannel _channel = MethodChannel('notification_channel');

  /// ✅ Initialize Notifications (Call in `main.dart`)
  static Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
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
        _handleNotificationTap(response.payload);
      },
      onDidReceiveBackgroundNotificationResponse: onBackgroundNotificationTap,
    );

    tz.initializeTimeZones();

    // ✅ Ensure exact alarm permissions (Android 12+)
    if (Platform.isAndroid) {
      await requestPermissions();
    }

    // ✅ Request iOS notification permissions
    if (Platform.isIOS) {
      await requestIOSPermissions();
    }
  }

  /// ✅ Request Permissions for Notifications & Exact Alarms (Android 12+)
  static Future<void> requestPermissions() async {
    if (Platform.isAndroid) {
      final bool granted = await AndroidAlarmManager.initialize();

      if (!granted) {
        print("❌ Exact alarm permission denied.");
      } else {
        print("✅ Exact alarm permission granted.");
      }

      // ✅ Request notification permission (Android 13+)
      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }
    }
  }

  /// ✅ Request iOS Notification Permissions
  static Future<void> requestIOSPermissions() async {
    final iosPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    print("✅ iOS Notification Permissions Requested.");
  }

  /// ✅ Handle notification taps (Navigates to SurveyScreen)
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

  /// ✅ Background Notification Tap Handler (Fix for iOS)
  static void onBackgroundNotificationTap(NotificationResponse response) {
    print("🔔 Background notification tapped: ${response.payload}");
    _handleNotificationTap(response.payload);
  }

  /// ✅ Schedules daily survey notifications (8 AM, 12 PM, 4 PM, 8 PM)
  static Future<void> scheduleDailySurveyNotifications() async {
    await scheduleSurveyNotification(
      id: 1, title: "🌞 Good Morning!", body: "Please complete your EMA surveys today. Remember to wear and charge your wristband, mark stress events, and earn up to \$125 after completing your participation in the study.", hour: 8, minute: 0);
    await scheduleSurveyNotification(
      id: 2, title: "🍽️ Afternoon Survey 1", body: "Please complete your midday survey!", hour: 12, minute: 0);
    await scheduleSurveyNotification(
      id: 3, title: "🌆 Afternoon Survey 2", body: "Time for your afternoon survey!", hour: 16, minute: 0);
    await scheduleSurveyNotification(
      id: 4, title: "🌙 End Day Survey", body: "Thanks for participating in the CalmiFy study today! As you end the day, please remember to take the final EMA survey for today and make sure your wristband is charged and ready to go for tomorrow!", hour: 20, minute: 0);
  }

  /// ✅ Helper function to schedule individual notifications
  static Future<void> scheduleSurveyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    final tz.TZDateTime scheduledTime = _nextInstance(hour, minute);

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTime,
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
      matchDateTimeComponents: DateTimeComponents.time,
      payload: id.toString(),
    );

    print("✅ Scheduled notification: $title at ${scheduledTime.toLocal()}");
  }

  /// ✅ Ensure notifications are scheduled in the correct local timezone (Fix for iOS)
  static tz.TZDateTime _nextInstance(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime.from(
      DateTime(now.year, now.month, now.day, hour, minute),
      tz.local,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(Duration(days: 1)); // Move to next day if past time
    }

    print("📅 Next notification scheduled at: ${scheduledDate.toLocal()} (Local Time)");
    return scheduledDate;
  }

  /// ✅ Cancels all notifications
  static Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
    print("🛑 All survey notifications canceled.");
  }

  /// ✅ Reschedule all notifications (Called after reboot)
  static Future<void> rescheduleNotifications() async {
    await scheduleDailySurveyNotifications();
  }
}

/// ✅ Handles platform channel communication (For Reboot Handling)
void main() {
  NotificationService._channel.setMethodCallHandler((call) async {
    if (call.method == "rescheduleNotifications") {
      await NotificationService.rescheduleNotifications();
    }
  });
}