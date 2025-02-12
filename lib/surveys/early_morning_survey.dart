import 'package:survey_kit/survey_kit.dart';

/// Returns the list of steps for the Early Morning Survey.
List<Step> getEarlyMorningSurveySteps() {
  return [
    QuestionStep(
      stepIdentifier: StepIdentifier(id: "sleep_time"),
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
      stepIdentifier: StepIdentifier(id: "wake_ups"),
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
      stepIdentifier: StepIdentifier(id: "sleep_quality"),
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
      stepIdentifier: StepIdentifier(id: "alcohol_intrusion"),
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
      stepIdentifier: StepIdentifier(id: "missed_alcohol"),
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
      stepIdentifier: StepIdentifier(id: "alcohol_satisfaction"),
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
      stepIdentifier: StepIdentifier(id: "craving_frequency"),
      title: 'Since waking, how FREQUENT are your alcohol CRAVINGS? (0 = No Cravings, 10 = Very Frequent)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: "craving_intensity"),
      title: 'Since waking, how INTENSE are your alcohol CRAVINGS? (0 = No Cravings, 10 = Very Intense)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: "alcohol_dreams"),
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
      stepIdentifier: StepIdentifier(id: "feeling_angry"),
      title: 'Since waking, have you felt ANGRY? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: "feeling_enthusiastic"),
      title: 'Since waking, have you felt ENTHUSIASTIC? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: "feeling_nervous"),
      title: 'Since waking, have you felt NERVOUS? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: "feeling_guilty"),
      title: 'Since waking, have you felt GUILTY? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: "feeling_sad"),
      title: 'Since waking, have you felt SAD? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: "feeling_calm"),
      title: 'Since waking, have you felt CALM? (0 = Not at All, 10 = Very)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: "physical_discomfort"),
      title: 'Since waking, have you felt any physical discomfort? (0 = None, 10 = Very Intense)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    QuestionStep(
      stepIdentifier: StepIdentifier(id: "physical_pain"),
      title: 'Since waking, have you felt any physical pain? (0 = None, 10 = Very Intense)',
      answerFormat: ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
  ];
}