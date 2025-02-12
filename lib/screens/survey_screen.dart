import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:survey_kit/survey_kit.dart';
import '../services/survey_service.dart' as survey_service; 

class SurveyScreen extends StatelessWidget {
  final int surveyNumber;
  final DateTime selectedDate;

  SurveyScreen({
    required this.surveyNumber,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SurveyKit(
        onResult: (SurveyResult result) async {
          print("SurveyKit returned ${result.results.length} results");
          for (var r in result.results) {
            print("Result: ${r.runtimeType} - ${r}");
          }
          await survey_service.handleSurveyResult(result, surveyNumber, selectedDate, context);
          Navigator.pop(context);
        },
        task: survey_service.getSurveyTask(surveyNumber),
        themeData: Theme.of(context).copyWith(
          primaryColor: Colors.cyan,
          appBarTheme: AppBarTheme(
            color: Colors.white,
            iconTheme: IconThemeData(
              color: Colors.cyan,
            ),
            titleTextStyle: TextStyle(
              color: Colors.cyan,
            ),
          ),
          iconTheme: IconThemeData(
            color: Colors.cyan,
          ),
          textSelectionTheme: TextSelectionThemeData(
            cursorColor: Colors.cyan,
            selectionColor: Colors.cyan,
            selectionHandleColor: Colors.cyan,
          ),
          cupertinoOverrideTheme: CupertinoThemeData(
            primaryColor: Colors.cyan,
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: ButtonStyle(
              foregroundColor: MaterialStateProperty.all(Colors.cyan),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: ButtonStyle(
              foregroundColor: MaterialStateProperty.all(Colors.cyan),
            ),
          ),
          colorScheme: ColorScheme.fromSwatch().copyWith(
            primary: Colors.blue,
            onPrimary: Colors.white,
            secondary: Colors.green,
            onSecondary: Colors.white,
            error: Colors.red,
            onError: Colors.white,
            background: Colors.grey[50]!,
            onBackground: Colors.black,
            surface: Colors.white,
            onSurface: Colors.black,
          ),
        ),
      ),
    );
  }
}
