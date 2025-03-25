import 'package:ema_survey_app/services/notification_service.dart';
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
  int? _availableSurvey; // Stores the currently available survey number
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

  /// Determine which survey is available right now
  Future<void> _updateAvailableSurvey() async {
    DateTime now = DateTime.now();
    int currentHour = now.hour;

    if (currentHour >= 8 && currentHour < 10) {
      _availableSurvey = 1;
    } else if (currentHour >= 12 && currentHour < 14) {
      _availableSurvey = 2;
    } else if (currentHour >= 16 && currentHour < 18) {
      _availableSurvey = 3;
    } else if (currentHour >= 20 && currentHour < 22) {
      _availableSurvey = 4;
    } else {
      _availableSurvey = null;
    }

    if (_availableSurvey != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      bool isUploaded = prefs.getBool('survey_uploaded_$_availableSurvey') ?? false;

      setState(() {
        _isSurveyUploaded = isUploaded; // ✅ Ensure UI updates correctly
      });
    } else {
      setState(() {
        _isSurveyUploaded = false; // ✅ Reset if no survey is available
      });
    }
  }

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

      // ✅ Refresh available survey status after returning from survey screen
      await _updateAvailableSurvey();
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
                    _updateAvailableSurvey(); // Update available survey when date changes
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
                            onTap: _isSurveyUploaded ? null : () => _startSurvey(_availableSurvey!),
                            child: Container(
                              width: 220,
                              height: 60,
                              decoration: BoxDecoration(
                                color: _isSurveyUploaded ? Colors.grey : Colors.blue,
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
                                  Text(
                                    'EMA Survey $_availableSurvey',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (_isSurveyUploaded) // ✅ Add green tick
                                    const Padding(
                                      padding: EdgeInsets.only(left: 8),
                                      child: Icon(Icons.check_circle, color: Colors.green, size: 24),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : const Text(
                          'No survey available at this time.',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),

                  // ✅ Test Notification Button
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      await NotificationService.scheduleSurveyNotification(
                        id: 99,
                        title: "Test Notification",
                        body: "This is a test notification!",
                        hour: DateTime.now().hour,
                        minute: DateTime.now().minute + 1, // ✅ 1 min later
                      );
                      print("📢 Test notification scheduled.");
                    },
                    child: Text("Send Test Notification"),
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