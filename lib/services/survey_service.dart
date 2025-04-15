import 'dart:convert';
import 'package:survey_kit/survey_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart' as material;
import 'package:ema_survey_app/surveys/early_morning_survey.dart'
    as morning_survey;
import 'package:ema_survey_app/surveys/midday_survey.dart' as midday_survey;
import 'package:ema_survey_app/surveys/end_of_day_survey.dart'
    as end_of_day_survey;
import 'package:ema_survey_app/config/api_config.dart'; // Import baseUrl
import 'package:ema_survey_app/surveys/stress_survey.dart' as stress_survey;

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

  // Create a NavigableOrderedTask
  var task = NavigableTask(id: TaskIdentifier(), steps: steps);

  // Ensure we have the correct step identifiers
  StepIdentifier tsMeetId = StepIdentifier(id: 'TSmeet');
  StepIdentifier tsTypeId = StepIdentifier(id: 'TStype');
  StepIdentifier tsUsefulId = StepIdentifier(id: 'TS_useful');
  StepIdentifier dayMeaningfulId = StepIdentifier(id: 'Day_meaningful');

  // Navigation rule: If user selects "No" for 'TSmeet', skip to 'Day_meaningful'
  task.addNavigationRule(
    forTriggerStepIdentifier: tsMeetId,
    navigationRule: ConditionalNavigationRule(
      resultToStepIdentifierMapper: (input) {
        if (input == 'no') {
          return dayMeaningfulId; // Skip all other questions and go to 'Day_meaningful'
        }
        return null; // Continue normally
      },
    ),
  );

  task.addNavigationRule(
    forTriggerStepIdentifier: tsTypeId,
    navigationRule: ConditionalNavigationRule(
      resultToStepIdentifierMapper: (input) {
        if (input == 'AA' || input == 'NA') {
          return tsUsefulId; // Skip all other questions and go to 'Day_meaningful'
        }
        return null; // Continue normally
      },
    ),
  );

  return task;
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

  // Create a NavigableOrderedTask
  var task = NavigableTask(id: TaskIdentifier(), steps: steps);

  // Ensure we have the correct step identifiers
  StepIdentifier stressQuestionId = StepIdentifier(id: 'stress_question');
  StepIdentifier musicListeningId = StepIdentifier(id: 'music_listening');
  StepIdentifier stressCopingId = StepIdentifier(id: 'stress_coping');
  StepIdentifier completionId = StepIdentifier(id: 'completion_step');
  StepIdentifier stressResolution = StepIdentifier(id: 'stress_resolution');

  // Navigation rule: If user selects "No" for 'stress_question', skip to completion
  task.addNavigationRule(
    forTriggerStepIdentifier: stressQuestionId,
    navigationRule: ConditionalNavigationRule(
      resultToStepIdentifierMapper: (input) {
        if (input == 'no') {
          return completionId; // Skip all other questions and go to completion
        }
        return null; // Continue normally
      },
    ),
  );

  // Navigation rule: If user selects "No" for 'music_listening', skip 'music_effect'
  task.addNavigationRule(
    forTriggerStepIdentifier: musicListeningId,
    navigationRule: ConditionalNavigationRule(
      resultToStepIdentifierMapper: (input) {
        if (input == 'no') {
          return stressCopingId; // Skip 'music_effect' and go to next relevant step
        }
        return null; // Continue to 'music_effect' if "Yes" or "I can't remember"
      },
    ),
  );

  // Navigation rule: If user selects "No" for 'stress_coping', skip 'coping_details'
  task.addNavigationRule(
    forTriggerStepIdentifier: stressCopingId,
    navigationRule: ConditionalNavigationRule(
      resultToStepIdentifierMapper: (input) {
        if (input == 'no') {
          return stressResolution; // Skip 'coping_details' and go to next relevant step
        }
        return null; // Continue to 'coping_details' if "Yes"
      },
    ),
  );

  return task;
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

  print(
      "Survey completed: $surveyTime with ${result.results.length} responses.");


  // Now the surveys are completed and the results are in hand.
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

      responses.add({"question": questionId, "answer": answer}); // Question answer pairs are added to the responses list. for making a JSON array.
    }
  }

  // Convert responses to JSON string
  String formattedResponse = jsonEncode(responses);
  print("📢 Final Survey Response JSON: $formattedResponse");

  // Send to server
  bool uploadSuccess = await sendSurveyResponse(
      userId, selectedDate.toIso8601String(), surveyNumber, surveyTime, formattedResponse);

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
    String username, String date, int surveyNumber, String time, String response) async {
  final url = Uri.parse('$baseUrl/send_survey_response/');

  try {
    var res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'survey_date': date,
        'survey_time': time,
        'response': response,
      }),
    );

    if (res.statusCode == 200) {
      print('✅ Survey response submitted successfully.');

      // ✅ Store successful upload in SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      // Mark survey as uploaded for today's date
      String todayKey = 'survey_uploaded_${surveyNumber}_${DateTime.now().toIso8601String().substring(0, 10)}';
      await prefs.setBool(todayKey, true);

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
/// Checks for pending survey responses and uploads them if the internet is available.
Future<void> checkAndUploadPendingFiles() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? userId = prefs.getString('user_id');

  if (userId == null) {
    print("⚠️ User ID not found. Cannot upload pending surveys.");
    return;
  }

  for (int i = 1; i <= 4; i++) {
    // ✅ Check if already uploaded
    bool isUploaded = prefs.getBool('survey_uploaded_$i') ?? false; // why two question marks? By default it is False. Otherwise, gets the value from shared preferences..
    if (isUploaded) {
      print("✅ Survey $i already uploaded. Skipping...");
      continue;
    }

    // Retrieve pending survey response
    String? response = prefs.getString('pending_survey_$i');
    if (response != null) {
      print("📤 Uploading pending survey $i...");

      // Extracting survey date and time if stored (assuming it was saved earlier)
      String? surveyDate = prefs.getString('pending_survey_date_$i') ?? "";
      String? surveyTime = prefs.getString('pending_survey_time_$i') ?? "";

      bool uploaded = await sendSurveyResponse(userId, surveyDate, i, surveyTime, response);
      
      if (uploaded) {
        print("✅ Survey $i uploaded successfully. Removing from local storage.");
        prefs.remove('pending_survey_$i'); // ✅ Delete pending response
        prefs.remove('pending_survey_date_$i'); // ✅ Remove stored date
        prefs.remove('pending_survey_time_$i'); // ✅ Remove stored time
        prefs.setBool('survey_uploaded_$i', true); // ✅ Mark as uploaded
      } else {
        print("❌ Failed to upload Survey $i. Will retry later.");
      }
    }
  }
}