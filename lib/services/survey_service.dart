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
import 'package:ema_survey_app/config/api_config.dart'; // Import baseUrl
import 'package:ema_survey_app/services/notification_service.dart';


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

Future<bool> sendSurveyResponse(
  String username, String date, String time, String response) async {
  
  final url = Uri.parse('$baseUrl/send_survey_response/'); // Updated URL
  
  try {
    var res = await http.post(
      url,
      body: {
        'username': username,
        'survey_date': date,
        'survey_time': time,
        'response': response,
      },
    );

    if (res.statusCode == 200) {
      print('Survey response submitted');
      return true;
    } else {
      print('Failed to submit response: ${res.body}');
      return false;
    }
  } catch (e) {
    print('Error submitting response: $e');
    return false;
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
  String? userId = prefs.getString('user_id') ?? "default_user"; // Get user ID

  // Determine survey time based on `surveyNumber`
  String surveyTime;
  int notificationId;
  if (surveyNumber == 1) {
    surveyTime = "early_morning";
    notificationId = 1;
  } else if (surveyNumber == 2) {
    surveyTime = "midday_1";
    notificationId = 2;
  } else if (surveyNumber == 3) {
    surveyTime = "midday_2";
    notificationId = 3;
  } else if (surveyNumber == 4) {
    surveyTime = "end_of_day";
    notificationId = 4;
  } else {
    surveyTime = "unknown"; // Fallback in case of an invalid survey number
    notificationId = 0;
  }

  // Cancel notifications when the survey is completed
  if (notificationId != 0) {
    await NotificationService.cancelSurveyNotifications(notificationId);
  }
  print('Survey completed: $surveyTime');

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

  // Send to server with correct survey time
  for (var row in csvData) {
    await sendSurveyResponse(userId, selectedDate.toIso8601String(), surveyTime, row[1]);
  }

  // Navigate back to HomeScreen
  material.Navigator.pushReplacement(
      context, material.MaterialPageRoute(builder: (context) => HomeScreen()));

  // Check internet connection and upload file if online
  await checkAndUploadPendingFiles();
}

Future<void> checkAndUploadPendingFiles() async {
  var connectivityResult = await Connectivity().checkConnectivity();
  if (connectivityResult != ConnectivityResult.none) {
    print('Internet is available. Uploading pending survey files...');
    
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    if (userId == null) return;

    Directory appDocDir = await getApplicationDocumentsDirectory();
    String userFolderPath = '${appDocDir.path}/$userId';
    Directory userFolder = Directory(userFolderPath);

    if (!userFolder.existsSync()) return;

    List<FileSystemEntity> files = userFolder.listSync();
    for (var file in files) {
      if (file is File && file.path.endsWith('.csv')) {
        List<List<dynamic>> csvData =
            const CsvToListConverter().convert(await file.readAsString());

        for (var row in csvData.skip(1)) {
          bool uploaded = await sendSurveyResponse(
            userId, row[0].toString(), row[1].toString(), row[2].toString());
          
          if (uploaded) file.deleteSync();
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

Future<void> registerUser(String username) async {
  String url = 'http://music.ghasemzadeh.com:7000/r61/register_user/';

  final response = await http.post(
    Uri.parse(url),
    body: {'username': username},
  );

  if (response.statusCode == 200) {
    print('User registered successfully');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('user_id', username);
  } else {
    print('Error: ${response.body}');
  }
}