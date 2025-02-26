import 'package:flutter/material.dart';
import 'package:calendar_view/calendar_view.dart';
import 'survey_screen.dart';
import 'package:ema_survey_app/config/api_config.dart'; // Import baseUrl
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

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

  bool _isSurveyAvailable(int surveyNumber) {
    DateTime now = DateTime.now();
    int currentHour = now.hour;

    switch (surveyNumber) {
      case 1:
        return currentHour >= 8 && currentHour < 10;
      case 2:
        return currentHour >= 12 && currentHour < 14;
      case 3:
        return currentHour >= 16 && currentHour < 18;
      case 4:
        return currentHour >= 20 && currentHour < 22;
      default:
        return false;
    }
  }

  void _startSurvey(int surveyNumber) {
    if (_isSurveyAvailable(surveyNumber)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SurveyScreen(
            surveyNumber: surveyNumber,
            selectedDate: _selectedDate,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Survey is only available during its designated time slot!",
          ),
          backgroundColor: Colors.red,
        ),
      );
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
                      onPressed: () => _startSurvey(index + 1),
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