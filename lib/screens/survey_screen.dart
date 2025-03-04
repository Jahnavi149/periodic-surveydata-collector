import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:survey_kit/survey_kit.dart';
import '../services/survey_service.dart' as survey_service;

class SurveyScreen extends StatefulWidget {
  final int surveyNumber;
  final DateTime selectedDate;

  SurveyScreen({
    required this.surveyNumber,
    required this.selectedDate,
  });

  @override
  _SurveyScreenState createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  final SurveyController surveyController = SurveyController();
  bool isMainSurveyCompleted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        key: ValueKey(isMainSurveyCompleted), // Forces UI rebuild
        child: SurveyKit(
          onResult: (SurveyResult result) async {
            if (!isMainSurveyCompleted) {
              print(
                  "SurveyKit !isMainSurveyCompleted returned ${result.results.length} results");
              for (var r in result.results) {
                print("Result: ${r.runtimeType} - ${r}");
              }
              await survey_service.handleSurveyResult(
                  result, widget.surveyNumber, widget.selectedDate, context);
              Future.delayed(Duration(milliseconds: 500), () {
                setState(() {
                  isMainSurveyCompleted = true;
                });
              });
            } else {
              print("SurveyKit returned ${result.results.length} results");
              for (var r in result.results) {
                print("Result: ${r.runtimeType} - ${r}");
              }
              await survey_service.handleSurveyResult(
                  result, widget.surveyNumber, widget.selectedDate, context);
              Navigator.pop(context);
            }
          },
          task: isMainSurveyCompleted
              ? survey_service
                  .getStressSurveyTask(surveyController) // Start stress survey
              : survey_service
                  .getSurveyTask(widget.surveyNumber), // Start main survey
          surveyController: surveyController,
          themeData: Theme.of(context).copyWith(
            // textTheme: Theme.of(context).textTheme.apply(
            //       fontSizeFactor: 0.8, // Adjust to your liking
            //       bodyColor: Colors.black,
            //       displayColor: Colors.black,
            //     ),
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
      ),
    );
  }
}
