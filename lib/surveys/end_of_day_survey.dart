import 'package:survey_kit/survey_kit.dart';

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