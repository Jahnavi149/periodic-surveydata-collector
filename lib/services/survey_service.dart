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
    var earlyMorningSteps = getEarlyMorningSurveySteps();
    print('Early Morning Survey Steps Count: ${earlyMorningSteps.length}');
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
    QuestionStep(
      title: 'How would you evaluate your sleep last night?',
      answerFormat: SingleChoiceAnswerFormat(
        textChoices: [
          TextChoice(text: 'Extremely light', value: 'extremely_light'),
          TextChoice(text: 'Very light', value: 'very_light'),
          TextChoice(text: 'Light', value: 'light'),
          TextChoice(text: 'Average', value: 'average'),
          TextChoice(text: 'Deep', value: 'deep'),
          TextChoice(text: 'Very deep', value: 'very_deep'),
          TextChoice(text: 'Extremely deep', value: 'extremely_deep'),
        ],
      ),
    ),
    QuestionStep(
      title: 'Since waking, the idea of using alcohol has intruded upon my thoughts.',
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
    QuestionStep(
      title: 'Since waking, I have missed the feeling alcohol can give me.',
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
    QuestionStep(
      title: 'Since waking, I have thought about how satisfying alcohol can be.',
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
    QuestionStep(
      title: 'Since waking, how FREQUENT are your alcohol CRAVINGS? (0 = No Cravings, 10 = Very Frequent)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Since waking, how INTENSE are your alcohol CRAVINGS? (0 = No Cravings, 10 = Very Intense)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Last night I had a dream about alcohol.',
      answerFormat: SingleChoiceAnswerFormat(
        textChoices: [
          TextChoice(text: 'Not that I remember', value: 'not_remember'),
          TextChoice(text: 'Yes, perhaps one dream', value: 'one_dream'),
          TextChoice(text: 'Yes, more than one', value: 'more_than_one'),
        ],
      ),
    ),
    QuestionStep(
      title: 'Since waking, have you felt ANGRY? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Since waking, have you felt ENTHUSIASTIC? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Since waking, have you felt NERVOUS? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Since waking, have you felt GUILTY? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Since waking, have you felt SAD? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Since waking, have you felt CALM? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Since waking, have you felt HAPPY? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Since waking, have you felt TIRED? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Since waking, have you felt any physical discomfort? (0 = None, 10 = Very Intense)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Since waking, have you felt any physical pain? (0 = None, 10 = Very Intense)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Right now, do you feel that you can cope with things? (0 = Not at All, 10 = Very Much)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      title: 'Right now, do you feel that you’re on top of things? (0 = Not at All, 10 = Very Much)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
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
