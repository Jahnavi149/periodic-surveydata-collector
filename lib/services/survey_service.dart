import 'dart:io';
import 'package:survey_kit/survey_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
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
) async {
  // Convert survey result to CSV format
  List<List<String>> csvData = [
    ['Question', 'Answer'],
    ...result.results
        .whereType<QuestionResult>()
        .map((qr) => [qr.id!.id, qr.result.toString()])
        .toList(),
  ];

  // Get the directory to save the file
  Directory appDocDir = await getApplicationDocumentsDirectory();
  String appDocPath = appDocDir.path;

  // Define the file path and name
  String filePath =
      '$appDocPath/survey_${surveyNumber}_${selectedDate.toIso8601String()}.csv';

  // Save CSV file
  String csv = const ListToCsvConverter().convert(csvData);
  File file = File(filePath);
  await file.writeAsString(csv);

  // Upload the file to the server
  await uploadFileToServer(file);
}

/// Uploads the given file to the Django server.
Future<void> uploadFileToServer(File file) async {
  String url = 'https://your-django-server.com/upload/'; // Replace with your server URL

  var request = http.MultipartRequest('POST', Uri.parse(url));
  request.files.add(await http.MultipartFile.fromPath('file', file.path));

  var response = await request.send();

  if (response.statusCode == 200) {
    print('File uploaded successfully');
  } else {
    print('File upload failed with status: ${response.statusCode}');
  }
}