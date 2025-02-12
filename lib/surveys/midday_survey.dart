import 'package:survey_kit/survey_kit.dart';

/// Returns the list of steps for the Midday Survey.
List<Step> getMiddaySurveySteps() {
  return [
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'alcintrude'),
      title:
          'Since last data entry, the idea of using alcohol has intruded upon my thoughts.',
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
      stepIdentifier: StepIdentifier(id: 'missedalc'),
      title:
          'Since last data entry, I have missed the feeling alcohol can give me.',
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
      stepIdentifier: StepIdentifier(id: 'alcsatisfy'),
      title:
          'Since last data entry, I have thought about how satisfying alcohol can be.',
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
      stepIdentifier: StepIdentifier(id: 'alccravefreq'),
      title:
          'Since last data entry, how FREQUENT are your alcohol CRAVINGS? (0 = No Cravings, 10 = Very Frequent)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'alccraveinten'),
      title:
          'Since last data entry, how INTENSE are your alcohol CRAVINGS? (0 = No Cravings, 10 = Very Intense)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'angry'),
      title: 'Since waking, have you felt ANGRY? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'enthusiastic'),
      title:
          'Since waking, have you felt ENTHUSIASTIC? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'nervous'),
      title: 'Since waking, have you felt NERVOUS? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'guilty'),
      title: 'Since waking, have you felt GUILTY? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'sad'),
      title: 'Since waking, have you felt SAD? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'happy'),
      title: 'Since waking, have you felt HAPPY? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'tired'),
      title: 'Since waking, have you felt TIRED? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'feel_discomf'),
      title:
          'Since last data entry, have you felt any physical discomfort? (0 = None, 10 = Very Intense)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'feel_pain'),
      title:
          'Since last data entry, have you felt any physical pain? (0 = None, 10 = Very Intense)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'stress_cope'),
      title:
          'Right now, do you feel that you can cope with things? (0 = Not at All, 10 = Very Much)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: 'stress_on_top'),
      title:
          'Right now, do you feel that you’re on top of things? (0 = Not at All, 10 = Very Much)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
  ];
}
