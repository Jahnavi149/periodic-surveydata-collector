import 'dart:io'; // ✅ Import for platform detection
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:ema_survey_app/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calendar_view/calendar_view.dart';
import 'screens/welcome_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/survey_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isFirstTime = prefs.getBool('is_first_time') ?? true;
  String? userId = prefs.getString('user_id');

  if (await Permission.notification.isDenied) {
    await Permission.notification.request();
  }

  // ✅ Check if the platform is Android before initializing alarms
  if (Platform.isAndroid) {
    await AndroidAlarmManager.initialize();
  }
  await NotificationService.init();
  await NotificationService.requestPermissions();
  await NotificationService.requestIOSPermissions();
  await NotificationService.scheduleDailySurveyNotifications();

  runApp(
    CalendarControllerProvider(
      controller: EventController(), // Ensure it is passed properly
      child: MyApp(isFirstTime: isFirstTime, userId: userId),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isFirstTime;
  final String? userId;

  const MyApp({required this.isFirstTime, required this.userId, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false, // Hide debug banner
      title: 'CalmiFy - Stress User Study',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: isFirstTime
          ? SignUpScreen()
          : WelcomeScreen(userId: userId ?? 'User'),

      // ✅ Add onGenerateRoute for deep linking
      onGenerateRoute: (settings) {
        Uri uri = Uri.parse(settings.name ?? "");
        if (uri.path == "/survey") {
          String? surveyId = uri.queryParameters["id"];
          return MaterialPageRoute(
            builder: (context) => SurveyScreen(
              surveyNumber: int.parse(surveyId ?? "1"),
              selectedDate: DateTime.now(),
            ),
          );
        }
        return null;
      },
    );
  }
}
