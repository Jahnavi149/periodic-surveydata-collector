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

  Future<void> fetchPendingSurveys() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');

    if (userId == null) {
      print('User ID not set');
      return;
    }

    final url = Uri.parse('$baseUrl/pending_surveys/?username=$userId'); // Updated URL
    final response = await http.get(url);

    if (response.statusCode == 200) {
      print('Pending Surveys: ${response.body}');
    } else {
      print('Failed to fetch pending surveys');
    }
  }
  @override
  void initState() {
    super.initState();
    fetchPendingSurveys();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Survey App'),
      ),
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
                  padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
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
    );
  }
}
