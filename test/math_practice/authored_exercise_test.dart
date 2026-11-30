import 'package:flutter_test/flutter_test.dart';
// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/presentation/math_practice/math_practice.dart';
import 'package:poketmaister/data/math_practice/math_progress.dart';
import 'package:poketmaister/presentation/math_practice/math_practice_controller.dart';

void main() {
  test('authored problem and prompt survive a solved round trip', () async {
    final controller = MathPracticeController();
    controller.startAuthoredExercise(
      const MathProblem(MathOperation.multiplication, 12, 4, 48),
      instruction: 'Four boxes hold twelve pencils each. How many pencils?',
    );
    expect(controller.problem.expression, '12 × 4');
    expect(controller.instruction, contains('pencils'));
    controller.submit('48');
    await Future<void>.delayed(
      MathPracticeController.advanceDelay + const Duration(milliseconds: 50),
    );
    expect(controller.problem.expression, '12 × 4');
    final restored = MathPracticeController(
      progress: MathProgress.fromJson(controller.progress.toJson())!,
    );
    expect(restored.problem.expression, '12 × 4');
    expect(restored.instruction, controller.instruction);
    expect(restored.solved, isTrue);
    restored.nextQuestion();
    expect(restored.instruction, isNull);
    controller.dispose();
    restored.dispose();
  });
  testWidgets('authored prompt and problem render in inline practice', (
    tester,
  ) async {
    final controller = MathPracticeController();
    controller.startAuthoredExercise(
      const MathProblem(MathOperation.subtraction, 19, 7, 12),
      instruction: 'A basket has 19 apples; 7 are eaten. How many remain?',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MathPractice(controller: controller, inline: true),
          ),
        ),
      ),
    );
    expect(find.textContaining('basket has 19 apples'), findsOneWidget);
    expect(find.text('19 − 7 = ?'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('math-answer')), '10');
    await tester.ensureVisible(find.text('Check'));
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(find.textContaining('10 + 7 should equal 19'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('math-answer')), '12');
    await tester.ensureVisible(find.text('Check'));
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(controller.solved, isTrue);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
}
