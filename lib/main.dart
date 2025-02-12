import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calendar_view/calendar_view.dart';
import 'services/notification_service.dart';
import 'screens/welcome_screen.dart';
import 'screens/signup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init(); // Initialize Notifications

  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isFirstTime = prefs.getBool('is_first_time') ?? true;
  String? userId = prefs.getString('user_id');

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

  const MyApp({required this.isFirstTime, required this.userId, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Hide debug banner
      title: 'Survey App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: isFirstTime
          ? SignUpScreen()
          : WelcomeScreen(userId: userId ?? 'User'),
    );
  }
}