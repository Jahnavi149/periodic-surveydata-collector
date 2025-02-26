import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calendar_view/calendar_view.dart';
import 'screens/welcome_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/survey_screen.dart'; // Import SurveyScreen

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
      title: 'Ema Survey App',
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