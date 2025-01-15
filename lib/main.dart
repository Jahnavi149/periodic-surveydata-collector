import 'package:flutter/material.dart';
import 'package:calendar_view/calendar_view.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(
    CalendarControllerProvider(
      controller: EventController(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Survey App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: HomeScreen(),
    );
  }
}
