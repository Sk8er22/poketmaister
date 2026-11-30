// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/lesson_practice/question_measurements.dart';
import 'package:poketmaister/presentation/lesson_practice/concept_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';
import 'package:poketmaister/presentation/studio/topic_labels.dart';

class QuestionExperiment extends StatelessWidget {
  const QuestionExperiment({
    required this.visual,
    required this.question,
    required this.session,
    required this.highlight,
    required this.onObserved,
    super.key,
  });
  final CoachVisual? visual;
  final LessonQuestion question;
  final LessonSession session;
  final CoachHighlight? highlight;
  final ValueChanged<LabObservation> onObserved;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final label = highlight == null
        ? null
        : s.coachHighlighted(highlight!.label(s));
    if (visual == CoachVisual.heatFlow) {
      return HeatFlowLab(
        spanish: language == 'es',
        session: session.lab,
        onObserved: onObserved,
        highlight: highlight,
        highlightLabel: label,
      );
    }
    if (visual == CoachVisual.latitude) {
      final origin = questionLatitude(question.prompt);
      return LatitudeLab(
        readLatitude: () =>
            (origin + session.experimentStep).clamp(-90, 90).toDouble(),
        onLatitudeChanged: (n) => session.setExperimentStep(n.round() - origin),
        spanish: language == 'es',
        session: session.lab,
        onObserved: onObserved,
        highlight: highlight,
        highlightLabel: label,
      );
    }
    final model = questionMeasurements(
      question.prompt,
      visual,
      example: session.inlineVisual != null,
    );
    if (model == null) return const SizedBox.shrink();
    final digits = NumberFormat.decimalPattern(language);
    final forces = model.kind == MeasurementKind.forces;
    final step = session.experimentStep.clamp(0, model.steps);
    String position(int n) => forces
        ? '← ${model.total - n} N     ·     ${digits.format(model.quantity - n)} N →'
        : '${digits.format(n)} ${model.unit}     →     ${digits.format(model.quantity * n)} ${model.outputUnit}';
    final colors = Theme.of(context).colorScheme;
    final maximumForce = math.max(1, math.max(model.total, model.quantity));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(
          model.example
              ? s.questionExtraExample
              : switch (model.kind) {
                  MeasurementKind.forces => s.questionCancelForces,
                  MeasurementKind.map => s.questionTraceMap,
                  MeasurementKind.journey => s.questionTraceJourney,
                },
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        if (forces)
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: (model.total - step) / maximumForce,
                  color: highlight == CoachHighlight.leftForce
                      ? colors.tertiary
                      : colors.primary,
                ),
              ),
              const Icon(Icons.circle, size: 10),
              Expanded(
                child: LinearProgressIndicator(
                  value: (model.quantity - step) / maximumForce,
                  color: highlight == CoachHighlight.rightForce
                      ? colors.tertiary
                      : colors.secondary,
                ),
              ),
            ],
          ),
        if (label != null) Text(label),
        Text(
          position(step),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (model.steps > 0)
          Slider(
            key: const ValueKey('question-measurement-slider'),
            min: 0,
            max: model.steps.toDouble(),
            divisions: model.steps.clamp(1, 1000),
            value: step.toDouble(),
            label: position(step),
            semanticFormatterCallback: (n) => position(n.round()),
            onChanged: (n) => session.setExperimentStep(n.round()),
            onChangeEnd: (n) => onObserved((
              input: position(n.round()),
              result: position(n.round()),
              correct: null,
            )),
          ),
      ],
    );
  }
}
