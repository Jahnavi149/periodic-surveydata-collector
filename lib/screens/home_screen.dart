import 'package:flutter/material.dart';
import 'package:calendar_view/calendar_view.dart';
import 'survey_screen.dart';
import 'package:ema_survey_app/config/api_config.dart'; // Import baseUrl
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      await fetchPendingSurveys();
      await _scheduleSurveyNotifications();
    } catch (e) {
      print('Error initializing app: $e');
    }
  }

  /// Fetch pending surveys
  Future<void> fetchPendingSurveys() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('user_id');

      if (userId == null) {
        print('User ID not set');
        return;
      }

      final url = Uri.parse('$baseUrl/pending_surveys/?username=$userId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        print('Pending Surveys: ${response.body}');
      } else {
        print('Failed to fetch pending surveys');
      }
    } catch (e) {
      print('Error fetching surveys: $e');
    }
  }

  /// Schedule survey notifications safely
  Future<void> _scheduleSurveyNotifications() async {
    try {
      await NotificationService.scheduleSurveyNotification(
        id: 1,
        title: "Survey Reminder",
        body: "Please complete your Early Morning Survey",
        hour: 9,
        minute: 0,
      );

      await NotificationService.scheduleSurveyNotification(
        id: 2,
        title: "Survey Reminder",
        body: "Please complete your Midday Survey 1",
        hour: 11,
        minute: 30,
      );

      await NotificationService.scheduleSurveyNotification(
        id: 3,
        title: "Survey Reminder",
        body: "Please complete your Midday Survey 2",
        hour: 16,
        minute: 30,
      );

      await NotificationService.scheduleSurveyNotification(
        id: 4,
        title: "Survey Reminder",
        body: "Please complete your End of Day Survey",
        hour: 20,
        minute: 0,
      );
    } catch (e) {
      print('Error scheduling notifications: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return CalendarControllerProvider(
      controller: EventController(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Survey App')),
        body: Column(
          children: [
            Expanded(
              flex: 2,
              child: MonthView(
                onCellTap: (events, date) {
                  setState(() {
                    _selectedDate = date;
                  });
                },
              ),
            ),
            Expanded(
              flex: 1,
              child: ListView.builder(
                itemCount: 4,
                itemBuilder: (context, index) {
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SurveyScreen(
                              surveyNumber: index + 1,
                              selectedDate: _selectedDate,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        'EMA Survey ${index + 1} - ${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}',
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}