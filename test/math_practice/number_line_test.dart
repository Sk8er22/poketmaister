// ignore_for_file: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/presentation/math_practice/math_practice.dart';
import 'package:poketmaister/presentation/math_practice/math_practice_controller.dart';

void main() {
  testWidgets(
    'number line exploration does not submit and resets per problem',
    (tester) async {
      final controller = MathPracticeController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: MathPractice(controller: controller)),
        ),
      );
      expect(find.text('Step right'), findsNothing);
      await tester.tap(find.text('Explore a number line'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Step right'));
      await tester.tap(find.text('Step right'));
      await tester.pumpAndSettle();
      expect(controller.totalAttempts, 0);
      expect(controller.solvedCount, 0);
      expect(controller.lastAnswer, isNull);
      expect(find.text('${controller.problem.left + 1}'), findsOneWidget);
      controller.selectOperation(MathOperation.subtraction);
      await tester.pumpAndSettle();
      expect(find.text('${controller.problem.left}'), findsOneWidget);
      expect(controller.totalAttempts, 0);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
}
