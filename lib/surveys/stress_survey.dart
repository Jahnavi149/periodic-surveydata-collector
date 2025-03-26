import 'package:survey_kit/survey_kit.dart' as survey_kit;
import 'package:ema_survey_app/surveys/emotion_selection_step.dart';

List<survey_kit.Step> getStressSurveySteps(
    survey_kit.SurveyController surveyController) {
  return [
    survey_kit.QuestionStep(
      stepIdentifier: survey_kit.StepIdentifier(id: 'stress_question'),
      title:
          'Since the last survey, have you experienced a time when you felt more stressed, overwhelmed, or anxious than usual?',
      answerFormat: survey_kit.SingleChoiceAnswerFormat(
        textChoices: [
          survey_kit.TextChoice(text: 'Yes', value: 'yes'),
          survey_kit.TextChoice(text: 'No', value: 'no'),
        ],
      ),
    ),
    survey_kit.QuestionStep(
      stepIdentifier: survey_kit.StepIdentifier(id: 'stress_time'),
      title: 'Approximately what time did this occur?',
      answerFormat: survey_kit.TimeAnswerFormat(),
    ),
    survey_kit.QuestionStep(
      stepIdentifier: survey_kit.StepIdentifier(id: 'marker_button'),
      title: 'Did you press the marker button on the wristband at that time?',
      answerFormat: survey_kit.SingleChoiceAnswerFormat(
        textChoices: [
          survey_kit.TextChoice(text: 'Yes', value: 'yes'),
          survey_kit.TextChoice(text: 'No', value: 'no'),
        ],
      ),
    ),
    EmotionSelectionStep(
      stepIdentifier: survey_kit.StepIdentifier(id: 'emotion_selection'),
      surveyController: surveyController,
    ),
    survey_kit.QuestionStep(
      stepIdentifier: survey_kit.StepIdentifier(id: 'stress_reason'),
      title:
          'Which of the following is the primary reason you were feeling stressed, overwhelmed, or anxious?',
      answerFormat: survey_kit.SingleChoiceAnswerFormat(
        textChoices: [
          survey_kit.TextChoice(
              text: 'You had a conflict with someone', value: 'conflict'),
          survey_kit.TextChoice(
              text: 'You had too much to do', value: 'too_much_to_do'),
          survey_kit.TextChoice(
              text: 'You had problems with money', value: 'money_problems'),
          survey_kit.TextChoice(
              text: 'Your surroundings were unsafe or threatening',
              value: 'unsafe_surroundings'),
          survey_kit.TextChoice(
              text: 'You were inconvenienced', value: 'inconvenienced'),
          survey_kit.TextChoice(
              text: 'You had an injury or health problem',
              value: 'health_problem'),
          survey_kit.TextChoice(
              text: 'You had a legal problem', value: 'legal_problem'),
          survey_kit.TextChoice(
              text: 'You just started thinking about a stressful thing',
              value: 'thinking_about_stress'),
          survey_kit.TextChoice(text: 'Other', value: 'other'),
        ],
      ),
    ),
    survey_kit.QuestionStep(
      stepIdentifier: survey_kit.StepIdentifier(id: 'music_listening'),
      title: 'Were you listening to music at that time?',
      answerFormat: survey_kit.SingleChoiceAnswerFormat(
        textChoices: [
          survey_kit.TextChoice(text: 'Yes', value: 'yes'),
          survey_kit.TextChoice(text: 'No', value: 'no'),
          survey_kit.TextChoice(
              text: "I can't remember", value: 'cant_remember'),
        ],
      ),
    ),
    survey_kit.QuestionStep(
      stepIdentifier: survey_kit.StepIdentifier(id: 'music_effect'),
      title:
          'How much did the music help you? (0 = Not at all, 10 = Very much)',
      answerFormat: survey_kit.ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
    survey_kit.QuestionStep(
      stepIdentifier: survey_kit.StepIdentifier(id: 'stress_coping'), //
      title: 'Did you use anything else to deal with this stress?',
      answerFormat: survey_kit.SingleChoiceAnswerFormat(
        textChoices: [
          survey_kit.TextChoice(text: 'Yes', value: 'yes'),
          survey_kit.TextChoice(text: 'No', value: 'no'),
        ],
      ),
    ),
    survey_kit.QuestionStep(
      stepIdentifier: survey_kit.StepIdentifier(id: 'coping_details'), //
      title: 'What else did you do to deal with this stress?',
      answerFormat: survey_kit.TextAnswerFormat(),
    ),
    survey_kit.QuestionStep(
      stepIdentifier: survey_kit.StepIdentifier(id: 'stress_resolution'),
      title:
          'How well can you deal with the problem now? (0 = Not at all, 10 = Very much)',
      answerFormat: survey_kit.ScaleAnswerFormat(
        maximumValue: 10,
        minimumValue: 0,
        defaultValue: 5,
        step: 1,
      ),
    ),
  ];
}
