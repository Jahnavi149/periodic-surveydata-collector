import 'package:ema_survey_app/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:calendar_view/calendar_view.dart';
import 'survey_screen.dart';
import 'package:ema_survey_app/config/api_config.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/*
This is responsible for the Home Screen of the app.
It displays the calendar view and handles survey availability and interactions.
It also manages the survey upload status and updates the UI accordingly.
*/

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDate = DateTime.now();
  int? _availableSurvey;
  bool _isSurveyUploaded = false;

  @override
  void initState() {
    super.initState();
    NotificationService.requestIOSPermissions();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      await fetchPendingSurveys();
      await _updateAvailableSurvey();
    } catch (e) {
      print('Error initializing app: $e');
    }
  }


  /// Fetch pending surveys from the server. Currently not functional.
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

  /*
  This function checks the current time and sets the available survey based on the time slots.
  */

  Future<void> _updateAvailableSurvey() async {
    DateTime now = DateTime.now(); // Get the current date and time in the local timezone.
    int currentHour = now.hour;

    if (currentHour >= 8 && currentHour < 10) {
      _availableSurvey = 1; // Morning Survey

    } else if (currentHour >= 12 && currentHour < 14) {
      _availableSurvey = 2; // Afternoon Survey 1

    } else if (currentHour >= 16 && currentHour < 18) {
      _availableSurvey = 3; // Afternoon Survey 2

    } else if (currentHour >= 20 && currentHour < 22) {
      _availableSurvey = 4; // Evening Survey

    } else {
      _availableSurvey = null;
    }

    // Check if the survey for today has been uploaded. If completed, set _isSurveyUploaded to true.
    if (_availableSurvey != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance(); // reading shared preferences from the local storage.

      // Check if the survey for today has been uploaded. todayKey is a unique key for the survey based on the date.
      String todayKey = 'survey_uploaded_${_availableSurvey}_${DateTime.now().toIso8601String().substring(0, 10)}';
      bool isUploaded = prefs.getBool(todayKey) ?? false;

      setState(() {
        _isSurveyUploaded = isUploaded;
      });
    } else {
      setState(() {
        _isSurveyUploaded = false;
      });
    }
  }


  /*
  This function starts the survey based on the selected survey number.
  It checks if the survey is available and if it has not been uploaded yet.
  If the survey is available, it navigates to the SurveyScreen with the selected date.
  */

/* MaterialPageRoute is used to navigate to the Survey screen here */

  void _startSurvey(int surveyNumber) async {
    if (_availableSurvey == surveyNumber && !_isSurveyUploaded) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SurveyScreen(
            surveyNumber: surveyNumber,
            selectedDate: _selectedDate,
          ),
        ),
      );

      await _updateAvailableSurvey(); // Update the available survey after returning from the SurveyScreen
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
                    _updateAvailableSurvey();
                  });
                },
              ),
            ),
            Expanded(
              flex: 1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _availableSurvey != null
                      ? Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: GestureDetector(
                            onTap: _isSurveyUploaded ? null : () => _startSurvey(_availableSurvey!), // Start the survey if available and not uploaded. Need to clarify why the ! symbol is used here. It is for catching errors.
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24.0),
                              child: IntrinsicWidth(
                                child: Container(
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: _isSurveyUploaded ? Colors.grey : Colors.blue, // Change color if survey is uploaded.
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 12.0),
                                          child: Text(
                                            _availableSurvey == 1
                                                ? 'Morning Survey'
                                                : _availableSurvey == 2
                                                    ? 'Afternoon Survey 1'
                                                    : _availableSurvey == 3
                                                        ? 'Afternoon Survey 2'
                                                        : 'Evening Survey', // labels of the survey buttons
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (_isSurveyUploaded)
                                        const Padding(
                                          padding: EdgeInsets.only(left: 8),
                                          child: Icon(Icons.check_circle, color: Colors.green, size: 24), // Checkmark icon if survey is uploaded
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      : const Text( // No survey available message when _availableSurvey is null.
                          'No survey available at this time.',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}