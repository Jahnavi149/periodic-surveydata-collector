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
        print("User clicked at: ${result.valueIdentifier}");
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
  flutter.Offset? selectedCoordinates;
  String? coordinates;

  void _selectCoordinates(flutter.Offset tapPosition, flutter.Size imageSize) {
    double normalizedX = (tapPosition.dx / imageSize.width) * 10;
    double normalizedY =
        ((imageSize.height - tapPosition.dy) / imageSize.height) * 10;

    setState(() {
      selectedCoordinates = flutter.Offset(normalizedX, normalizedY);
      coordinates =
          'X: "${normalizedX.toStringAsFixed(2)}", Y: "${normalizedY.toStringAsFixed(2)}"';
    });
  }

  void _submitAnswer() {
    if (coordinates == null) return;

    final result = survey_kit.SingleChoiceQuestionResult(
      id: widget.stepIdentifier,
      startDate: DateTime.now(),
      endDate: DateTime.now(),
      valueIdentifier: coordinates!,
      result: survey_kit.TextChoice(text: coordinates!, value: coordinates!),
    );

    widget.onResultChange(result);
    widget.surveyController.nextStep(context, () => result);
  }

  @override
  flutter.Widget build(flutter.BuildContext context) {
    return flutter.Column(
      children: [
        flutter.Text(
          "You can tap anywhere on the grid. Use the emotions named in the four quadrants to guide your choice:",
          style: flutter.TextStyle(
              fontSize: 18, fontWeight: flutter.FontWeight.bold),
        ),
        flutter.Expanded(
          child: flutter.LayoutBuilder(
            builder: (context, constraints) {
              return flutter.GestureDetector(
                onTapDown: (details) {
                  _selectCoordinates(
                      details.localPosition, constraints.biggest);
                },
                child: flutter.Stack(
                  children: [
                    flutter.Image.asset(
                      'assets/stress_question.png',
                      fit: flutter.BoxFit.cover,
                    ),
                    if (selectedCoordinates != null)
                      flutter.Positioned(
                        left:
                            selectedCoordinates!.dx / 10 * constraints.maxWidth,
                        top: (1 - selectedCoordinates!.dy / 10) *
                            constraints.maxHeight,
                        child: flutter.Icon(flutter.Icons.circle,
                            color: flutter.Colors.red, size: 15),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        flutter.Padding(
          padding: const flutter.EdgeInsets.all(50.0),
          child: flutter.SizedBox(
            width: 150,
            height: 100,
            child: flutter.ElevatedButton(
              onPressed: coordinates != null ? _submitAnswer : null,
              child: flutter.Text("Next"),
            ),
          ),
        ),
      ],
    );
  }
}
