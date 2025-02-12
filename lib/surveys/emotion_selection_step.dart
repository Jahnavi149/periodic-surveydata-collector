import 'package:flutter/material.dart' as flutter;
import 'package:survey_kit/survey_kit.dart' as survey_kit;

class EmotionSelectionStep extends survey_kit.Step {
  final survey_kit.SurveyController surveyController;

  EmotionSelectionStep({
    required survey_kit.StepIdentifier stepIdentifier,
    required this.surveyController,
  }) : super(stepIdentifier: stepIdentifier);

  @override
  flutter.Widget createView(
      {required survey_kit.QuestionResult? questionResult}) {
    return EmotionSelectionWidget(
      stepIdentifier: stepIdentifier,
      surveyController: surveyController,
      onResultChange: (result) {
        print(result.valueIdentifier);
      },
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'stepIdentifier': stepIdentifier.id,
    };
  }
}

class EmotionSelectionWidget extends flutter.StatefulWidget {
  final survey_kit.StepIdentifier stepIdentifier;
  final void Function(survey_kit.QuestionResult) onResultChange;
  final survey_kit.SurveyController surveyController;

  const EmotionSelectionWidget({
    super.key,
    required this.stepIdentifier,
    required this.onResultChange,
    required this.surveyController,
  });

  @override
  _EmotionSelectionWidgetState createState() => _EmotionSelectionWidgetState();
}

class _EmotionSelectionWidgetState
    extends flutter.State<EmotionSelectionWidget> {
  String? selectedEmotion;

  void _selectEmotion(String emotion) {
    setState(() {
      selectedEmotion = emotion;
    });

    final result = survey_kit.SingleChoiceQuestionResult(
      id: widget.stepIdentifier,
      startDate: DateTime.now(),
      endDate: DateTime.now(),
      valueIdentifier: emotion,
      result: survey_kit.TextChoice(text: emotion, value: emotion),
    );

    widget.onResultChange(result);
    widget.surveyController.nextStep(context, () => result);
  }

  @override
  flutter.Widget build(flutter.BuildContext context) {
    return flutter.Column(
      children: [
        flutter.Text(
          "Select how you were feeling:",
          style: flutter.TextStyle(
              fontSize: 18, fontWeight: flutter.FontWeight.bold),
        ),
        flutter.Stack(
          children: [
            flutter.Image.asset('assets/stress_question.png'),
            flutter.Positioned(
              top: 50,
              left: 50,
              child: _emotionButton('High Arousal - Unpleasant'),
            ),
            flutter.Positioned(
              top: 50,
              right: 50,
              child: _emotionButton('High Arousal - Pleasant'),
            ),
            flutter.Positioned(
              bottom: 50,
              left: 50,
              child: _emotionButton('Low Arousal - Unpleasant'),
            ),
            flutter.Positioned(
              bottom: 50,
              right: 50,
              child: _emotionButton('Low Arousal - Pleasant'),
            ),
          ],
        ),
      ],
    );
  }

  flutter.Widget _emotionButton(String emotion) {
    return flutter.SizedBox(
      height: 150,
      width: 150,
      child: flutter.OutlinedButton(
        onPressed: () => _selectEmotion(emotion),
        style: flutter.ButtonStyle(
          backgroundColor:
              flutter.MaterialStateProperty.all(flutter.Colors.transparent),
          shape: flutter.MaterialStateProperty.all(
            flutter.RoundedRectangleBorder(
                borderRadius: flutter.BorderRadius.zero),
          ),
          side: flutter.MaterialStateProperty.all(
            const flutter.BorderSide(color: flutter.Colors.transparent),
          ),
        ),
        child: flutter.Text("", textAlign: flutter.TextAlign.center),
      ),
    );
  }
}
