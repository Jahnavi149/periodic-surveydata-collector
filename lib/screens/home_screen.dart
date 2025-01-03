import 'package:flutter/material.dart';
import 'package:calendar_view/calendar_view.dart';
import 'survey_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDate = DateTime.now();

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
