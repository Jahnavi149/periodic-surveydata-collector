import 'dart:io';
import 'package:survey_kit/survey_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;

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
    steps.addAll(getEarlyMorningSurveySteps());
  } else if (surveyNumber == 2) {
    steps.addAll(getMiddaySurveySteps());
  } else if (surveyNumber == 3) {
    steps.addAll(getEndOfDaySurveySteps());
  } else if (surveyNumber == 4) {
    steps.addAll(getCustomSurveySteps());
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

/// Returns the list of steps for the Early Morning Survey.
List<Step> getEarlyMorningSurveySteps() {
  return [
    QuestionStep(
      title: 'How long do you think it took you to fall asleep last night?',
      answerFormat: SingleChoiceAnswerFormat(
        textChoices: [
          TextChoice(text: 'Just a few minutes', value: 'few_minutes'),
          TextChoice(text: 'A half hour', value: 'half_hour'),
          TextChoice(text: 'An hour', value: 'hour'),
          TextChoice(text: 'An hour and a half', value: 'hour_and_half'),
          TextChoice(text: 'Two or more hours', value: 'two_or_more_hours'),
        ],
      ),
    ),
    QuestionStep(
      title: 'Did you wake up during the night?',
      answerFormat: SingleChoiceAnswerFormat(
        textChoices: [
          TextChoice(text: 'No', value: 'no'),
          TextChoice(text: 'Yes, once', value: 'yes_once'),
          TextChoice(text: 'Yes, 2 or 3 times', value: 'yes_2_3_times'),
          TextChoice(text: 'Yes, 4 or more times', value: 'yes_4_or_more_times'),
        ],
      ),
    ),
    // Add more questions as needed
  ];
}

/// Returns the list of steps for the Midday Survey.
List<Step> getMiddaySurveySteps() {
  return [
    QuestionStep(
      title: 'Since last data entry, the idea of using alcohol has intruded upon my thoughts.',
      answerFormat: SingleChoiceAnswerFormat(
        textChoices: [
          TextChoice(text: 'Strongly disagree', value: 'strongly_disagree'),
          TextChoice(text: 'Somewhat disagree', value: 'somewhat_disagree'),
          TextChoice(text: 'Neither disagree nor agree', value: 'neutral'),
          TextChoice(text: 'Somewhat agree', value: 'somewhat_agree'),
          TextChoice(text: 'Strongly agree', value: 'strongly_agree'),
        ],
      ),
    ),
    // Add more questions as needed
  ];
}

/// Returns the list of steps for the End of Day Survey.
List<Step> getEndOfDaySurveySteps() {
  return [
    QuestionStep(
      title: 'Since last data entry, the idea of using alcohol has intruded upon my thoughts.',
      answerFormat: SingleChoiceAnswerFormat(
        textChoices: [
          TextChoice(text: 'Strongly disagree', value: 'strongly_disagree'),
          TextChoice(text: 'Somewhat disagree', value: 'somewhat_disagree'),
          TextChoice(text: 'Neither disagree nor agree', value: 'neutral'),
          TextChoice(text: 'Somewhat agree', value: 'somewhat_agree'),
          TextChoice(text: 'Strongly agree', value: 'strongly_agree'),
        ],
      ),
    ),
    // Add more questions as needed
  ];
}

/// Returns the list of steps for a custom survey.
List<Step> getCustomSurveySteps() {
  return [
    QuestionStep(
      title: 'Custom survey question?',
      answerFormat: SingleChoiceAnswerFormat(
        textChoices: [
          TextChoice(text: 'Option 1', value: 'option_1'),
          TextChoice(text: 'Option 2', value: 'option_2'),
        ],
      ),
    ),
    // Add more questions as needed
  ];
}
