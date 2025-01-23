import 'package:flutter/material.dart';
import 'package:calendar_view/calendar_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/welcome_screen.dart';
import 'screens/signup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isFirstTime = prefs.getBool('is_first_time') ?? true;
  String? userId = prefs.getString('user_id');

  runApp(
    CalendarControllerProvider(
      controller: EventController(),
      child: MyApp(isFirstTime: isFirstTime, userId: userId),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isFirstTime;
  final String? userId;

  MyApp({required this.isFirstTime, required this.userId});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
