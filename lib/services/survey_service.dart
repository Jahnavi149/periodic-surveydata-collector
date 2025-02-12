import 'dart:convert';
import 'package:survey_kit/survey_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart' as material;
import 'package:ema_survey_app/screens/home_screen.dart';
import 'package:ema_survey_app/surveys/early_morning_survey.dart'
    as morning_survey;
import 'package:ema_survey_app/surveys/midday_survey.dart' as midday_survey;
import 'package:ema_survey_app/surveys/end_of_day_survey.dart'
    as end_of_day_survey;
import 'package:ema_survey_app/config/api_config.dart'; // Import baseUrl
import 'package:ema_survey_app/surveys/stress_survey.dart' as stress_survey;
import 'package:ema_survey_app/services/notification_service.dart';

/// Returns a survey task based on the provided survey number.
Task getSurveyTask(int surveyNumber) {
  List<Step> steps = [
    InstructionStep(
      title: 'Survey $surveyNumber',
      text: 'Please answer the following questions.',
      buttonText: 'Start',
    ),
  ];

  // Add questions based on surveyNumber
  if (surveyNumber == 1) {
    steps.addAll(morning_survey.getEarlyMorningSurveySteps());
  } else if (surveyNumber == 2 || surveyNumber == 3) {
    steps.addAll(midday_survey.getMiddaySurveySteps());
  } else if (surveyNumber == 4) {
    steps.addAll(end_of_day_survey.getEndOfDaySurveySteps());
  }

  steps.add(
    CompletionStep(
      stepIdentifier: StepIdentifier(id: 'completion_step'),
      title: 'Survey Completed',
      text: 'Thank you for your participation!',
      buttonText: 'Finish',
    ),
  );

  return OrderedTask(id: TaskIdentifier(), steps: steps);
}

Task getStressSurveyTask(SurveyController surveyController) {
  List<Step> steps = [];

  // Add an instruction step
  steps.add(
    InstructionStep(
      title: 'Stress Survey',
      text: 'Please answer the following questions about stress.',
      buttonText: 'Start',
    ),
  );

  // Add Stress Survey Questions
  steps.addAll(stress_survey.getStressSurveySteps(surveyController));

  // Add a completion step
  steps.add(
    CompletionStep(
      stepIdentifier: StepIdentifier(id: 'completion_step'),
      title: 'Survey Completed',
      text: 'Thank you for your participation!',
      buttonText: 'Finish',
    ),
  );

  return OrderedTask(id: TaskIdentifier(), steps: steps);
}

/// Extracts an answer from a QuestionResult.
String _extractAnswer(dynamic result) {
  if (result == null) return "No Response";

  if (result is List) {
    return result
        .map(
            (choice) => choice is TextChoice ? choice.value : choice.toString())
        .join(", ");
  } else if (result is TextChoice) {
    return result.value;
  } else {
    return result.toString();
  }
}

/// Handles the survey result by saving responses and uploading them to the server.
Future<void> handleSurveyResult(
  SurveyResult result,
  int surveyNumber,
  DateTime selectedDate,
  material.BuildContext context,
) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? userId = prefs.getString('user_id') ?? "default_user";

  // Determine survey time
  final surveyTimes = {
    1: "early_morning",
    2: "midday_1",
    3: "midday_2",
    4: "end_of_day"
  };
  String surveyTime = surveyTimes[surveyNumber] ?? "unknown";

  // Cancel notifications when survey is completed
  await NotificationService.cancelSurveyNotifications(surveyNumber);

  print(
      "Survey completed: $surveyTime with ${result.results.length} responses.");

  // Process responses and filter out non-survey related entries
  List<Map<String, String>> responses = [];

  for (var step in result.results.whereType<StepResult>()) {
    if (step.results.isEmpty) continue; // Skip empty responses

    for (var res in step.results) {
      final questionId = res.id?.id ?? "Unknown Question";
      final answer = _extractAnswer(res.result);

      // ✅ Filter out:
      // - First step (UUID-like ID)
      // - Last step (completion step)
      if (questionId.length > 20 || questionId == "completion_step") {
        print("⚠️ Skipping non-survey question: $questionId");
        continue;
      }

      responses.add({"question": questionId, "answer": answer});
    }
  }

  // Convert responses to JSON string
  String formattedResponse = jsonEncode(responses);
  print("📢 Final Survey Response JSON: $formattedResponse");

  // Send to server
  bool uploadSuccess = await sendSurveyResponse(
      userId, selectedDate.toIso8601String(), surveyTime, formattedResponse);

  if (!uploadSuccess) {
    print("Upload failed. Retrying later.");
    await saveSurveyLocally(
        userId, surveyNumber, selectedDate, formattedResponse);
  }

  // Navigate back to HomeScreen
  // material.Navigator.pushReplacement(
  //   context,
  //   material.MaterialPageRoute(builder: (context) => HomeScreen()),
  // );
}

/// Sends the survey response to the server.
Future<bool> sendSurveyResponse(
    String username, String date, String time, String response) async {
  final url = Uri.parse('$baseUrl/send_survey_response/');

  try {
    var res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json', // Ensure backend knows it's JSON
      },
      body: jsonEncode({
        'username': username,
        'survey_date': date,
        'survey_time': time,
        'response': response, // Already formatted JSON string
      }),
    );

    if (res.statusCode == 200) {
      print('✅ Survey response submitted successfully.');
      return true;
    } else {
      print('❌ Failed to submit survey response: ${res.body}');
      return false;
    }
  } catch (e) {
    print('❌ Error submitting response: $e');
    return false;
  }
}

/// Saves survey response locally if the internet is unavailable.
Future<void> saveSurveyLocally(String userId, int surveyNumber,
    DateTime selectedDate, String response) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('pending_survey_$surveyNumber', response);
  print('📌 Survey data saved locally for retry.');
}

/// Checks for pending survey responses and uploads them.
Future<void> checkAndUploadPendingFiles() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  for (int i = 1; i <= 4; i++) {
    String? response = prefs.getString('pending_survey_$i');
    if (response != null) {
      bool uploaded = await sendSurveyResponse("1234", "", "", response);
      if (uploaded) prefs.remove('pending_survey_$i');
    }
  }
}
