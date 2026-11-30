import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/data/lesson_practice/question_measurements.dart';

void main() {
  test(
    'the map and motion diagrams use the numbers printed in the question',
    () {
      for (final ratio in ['250,000', '250.000', '250000']) {
        final route = questionMeasurements(
          'On a 1:$ratio map two towns are 3 cm apart.',
          CoachVisual.mapScale,
        )!;
        expect(route.steps, 3);
        expect(route.atStep(3)['distanceAtStep'], 7.5);
      }
      final speed = questionMeasurements(
        'A train travels 120 km in 3 hours.',
        CoachVisual.motion,
      )!;
      expect(speed.atStep(1)['distanceAtStep'], 40);
      final run = questionMeasurements(
        'Una corredora va a 4 m/s durante 6 s.',
        CoachVisual.motion,
      )!;
      expect(run.atStep(5)['distanceAtStep'], 20);
      expect(
        questionMeasurements(
          'A 1:50000 map shows 2.5 cm.',
          CoachVisual.mapScale,
        ),
        isNull,
      );
      expect(questionLatitude('20° S'), -20);
    },
  );

  test(
    'an opposing-force diagram cancels equal pairs and labels sample data',
    () {
      final force = questionMeasurements('← 9 N | 3 N →', CoachVisual.forces)!;
      expect(force.steps, 3);
      expect(force.atStep(1)['remainingLeftN'], 8);
      expect(force.atStep(1)['remainingRightN'], 2);
      expect(
        questionMeasurements('Which is water?', CoachVisual.forces),
        isNull,
      );
      expect(
        questionMeasurements(
          'What is a force?',
          CoachVisual.forces,
          example: true,
        )!.example,
        isTrue,
      );
    },
  );
}
