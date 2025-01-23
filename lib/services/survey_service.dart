import 'dart:io';
import 'package:survey_kit/survey_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart' as material;
import 'package:ema_survey_app/screens/home_screen.dart';
import 'package:ema_survey_app/surveys/early_morning_survey.dart' as morning_survey;
import 'package:ema_survey_app/surveys/midday_survey.dart' as midday_survey;
import 'package:ema_survey_app/surveys/end_of_day_survey.dart' as end_of_day_survey;

/// Returns a survey task based on the provided survey number.
Task getSurveyTask(int surveyNumber) {
  List<Step> steps = [];

  // Add an instruction step
  steps.add(
    InstructionStep(
      title: 'Survey $surveyNumber',
      text: 'Please answer the following questions.',
      buttonText: 'Start',
    ),
  );

  // Add questions based on surveyNumber
  if (surveyNumber == 1) {
    var earlyMorningSteps = morning_survey.getEarlyMorningSurveySteps();
    print('Early Morning Survey Steps Count: ${earlyMorningSteps.length}');
    steps.addAll(morning_survey.getEarlyMorningSurveySteps());
  } else if (surveyNumber == 2) {
    steps.addAll(midday_survey.getMiddaySurveySteps());
  } else if (surveyNumber == 3) {
    steps.addAll(midday_survey.getMiddaySurveySteps());
  } else if (surveyNumber == 4) {
    steps.addAll(end_of_day_survey.getEndOfDaySurveySteps());
  }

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

/// Handles the survey result by saving responses and uploading them to the server.
Future<void> handleSurveyResult(
  SurveyResult result,
  int surveyNumber,
  DateTime selectedDate,
  material.BuildContext context,
) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? userId = prefs.getString('user_id') ?? "default_user"; // Get user ID

  // Convert survey result to CSV format
  List<List<String>> csvData = [
    ['Question', 'Answer'],
    ...result.results
        .whereType<QuestionResult>()
        .map((qr) => [qr.id!.id, qr.result.toString()])
        .toList(),
  ];

  // Get directory to save file inside `<user_id>` folder
  Directory appDocDir = await getApplicationDocumentsDirectory();
  String userFolderPath = '${appDocDir.path}/$userId';
  Directory userFolder = Directory(userFolderPath);

  // Create user folder if it doesn't exist
  if (!userFolder.existsSync()) {
    userFolder.createSync(recursive: true);
  }

  // Define the file path and name
  String filePath =
      '$userFolderPath/survey_${surveyNumber}_${selectedDate.toIso8601String()}.csv';

  // Save CSV file
  String csv = const ListToCsvConverter().convert(csvData);
  File file = File(filePath);
  await file.writeAsString(csv);

  print('Survey data saved locally at: $filePath');

  // Navigate back to HomeScreen
  material.Navigator.pushReplacement(context, material.MaterialPageRoute(builder: (context) => HomeScreen()));

  // Check internet connection and upload file if online
  await checkAndUploadPendingFiles(userFolderPath);
}

/// Checks internet connection and uploads pending survey files.
Future<void> checkAndUploadPendingFiles(String userFolderPath) async {
  var connectivityResult = await Connectivity().checkConnectivity();
  if (connectivityResult != ConnectivityResult.none) {
    print('Internet is available. Uploading pending survey files...');
    Directory userFolder = Directory(userFolderPath);

    List<FileSystemEntity> files = userFolder.listSync();
    for (var file in files) {
      if (file is File && file.path.endsWith('.csv')) {
        bool uploaded = await uploadFileToServer(file);
        if (uploaded) {
          file.deleteSync(); // Remove file after successful upload
        }
      }
    }
  } else {
    print('No internet connection. Files will be uploaded later.');
  }
}

/// Uploads the given file to the Django server.
Future<bool> uploadFileToServer(File file) async {
  String url = 'https://your-django-server.com/upload/'; // Replace with actual server URL

  try {
    var request = http.MultipartRequest('POST', Uri.parse(url));
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    var response = await request.send();

    if (response.statusCode == 200) {
      print('File uploaded successfully: ${file.path}');
      return true;
    } else {
      print('File upload failed with status: ${response.statusCode}');
      return false;
    }
  } catch (e) {
    print('Error uploading file: $e');
    return false;
  }
}
