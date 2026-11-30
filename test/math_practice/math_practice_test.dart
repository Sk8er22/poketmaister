import 'dart:ui' show Locale;
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/presentation/math_practice/math_feedback.dart';
import 'dart:convert';

import 'package:poketmaister/data/math_practice/math_calculation.dart';
import 'package:poketmaister/data/math_practice/math_progress.dart';
import 'package:poketmaister/presentation/math_practice/math_practice_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'wrong answers get a concrete inverse check without revealing the result',
    () {
      final s = lookupStrings(const Locale('en'));
      final cases = [
        (
          const MathProblem(MathOperation.addition, 7, 8, 15),
          12,
          '12 − 8',
          'equal 7',
        ),
        (
          const MathProblem(MathOperation.subtraction, 12, 5, 7),
          6,
          '6 + 5',
          'equal 12',
        ),
        (
          const MathProblem(MathOperation.multiplication, 7, 8, 56),
          48,
          '48 ÷ 8',
          'equal 7',
        ),
        (
          const MathProblem(MathOperation.division, 24, 6, 4),
          3,
          '3 × 6',
          'equal 24',
        ),
        (
          const MathProblem(MathOperation.multiplication, 0, 0, 0),
          1,
          'zero',
          'try again',
        ),
      ];
      for (final (problem, choice, check, expected) in cases) {
        final hint = mathRetryFeedback(s, problem, choice).toLowerCase();
        expect(hint, contains(check));
        expect(hint, contains(expected));
        expect(hint, contains('try again'));
      }
    },
  );

  test('direct arithmetic uses exact values and valid checks', () {
    const questions = {
      'What is seven times six? Explain in one short sentence.':
          '7 × 6 = 42\n42 ÷ 6 = 7',
      '¿Cuánto es nueve menos doce? Explícalo brevemente.':
          '9 − 12 = -3\n-3 + 12 = 9',
      'Explain 7 + 8': '7 + 8 = 15\n15 − 8 = 7',
      'Calculate 15   divided   by 5': '15 ÷ 5 = 3',
      '7 ÷ -14 = ?': '7 ÷ -14 = -1/2',
      'Explain 6 x 0': '6 × 0 = 0\n0 ÷ 6 = 0',
      '999999 × 999999': '999999 × 999999 = 999998000001',
    };
    for (final entry in questions.entries) {
      expect(MathCalculation.tryParse(entry.key)?.solution, entry.value);
    }
    final undefined = MathCalculation.tryParse('12 dividido entre cero');
    expect(undefined, isNotNull);
    expect(undefined!.solution, isNull);
  });

  test('hints and work checking remain conversational requests', () {
    for (final question in [
      'Give me a hint about 7 × 6',
      'I think 7 × 6 is 40. Can you check?',
      'How do I know whether to add or multiply?',
      '7 × 6 + 12',
      'What is 7 × 6? Is 40 right?',
      'Give me an exercise for 9 minus 4',
    ]) {
      expect(MathCalculation.tryParse(question), isNull, reason: question);
    }
  });

  test(
    'a saved question restores the last valid attempt and checked result',
    () {
      final practice = MathPracticeController()
        ..selectOperation(MathOperation.division)
        ..submit('5')
        ..nextQuestion()
        ..submit('99')
        ..submit('invalid');
      addTearDown(practice.dispose);
      final json = jsonDecode(jsonEncode(practice.progress.toJson()));
      final restored = MathPracticeController(
        progress: MathProgress.fromJson(json)!,
      );
      addTearDown(restored.dispose);
      expect(restored.problem.expression, practice.problem.expression);
      expect(restored.operation, MathOperation.division);
      expect(restored.attempts, 1);
      expect(restored.totalAttempts, 2);
      expect(restored.solvedCount, 1);
      expect(restored.lastAnswer, 99);
      expect(restored.feedback, MathFeedback.incorrect);

      restored.submit(restored.problem.answer.toString());
      final solved = MathPracticeController(
        progress: MathProgress.fromJson(restored.progress.toJson())!,
      );
      addTearDown(solved.dispose);
      expect(solved.solved, isTrue);
      solved.submit(solved.problem.answer.toString());
      expect(solved.solvedCount, 2);
      expect(solved.totalAttempts, 3);
      solved.nextQuestion();
      expect(solved.solved, isFalse);
      expect(solved.problem.expression, isNot(restored.problem.expression));
    },
  );

  test('inconsistent math snapshots do not restore partial progress', () {
    final fresh = const MathProgress().toJson();
    expect(MathProgress.fromJson({...fresh, 'operation': 'unknown'}), isNull);
    expect(MathProgress.fromJson({...fresh, 'questionIndex': 1}), isNull);
    expect(MathProgress.fromJson({...fresh, 'attempts': 1}), isNull);
    expect(MathProgress.fromJson({...fresh, 'lastAnswer': 99}), isNull);
    expect(
      MathProgress.fromJson({
        ...fresh,
        'attempts': 1,
        'totalAttempts': 1,
        'lastAnswer': 8,
      }),
      isNull,
    );
    expect(MathProgress.fromJson(fresh)?.toJson(), fresh);
  });

  test('normal practice offers more than nine distinct problems', () {
    for (final operation in MathOperation.values) {
      final expressions = {
        for (var i = 0; i < 27; i++)
          MathProblem.forIndex(operation, i).expression,
      };
      expect(expressions.length, greaterThan(9), reason: operation.name);
    }
  });

  test('seeded exercises persist and do not reset on duplicate start', () {
    for (final operation in MathOperation.values) {
      final c = MathPracticeController();
      c.submit(c.problem.answer.toString());
      c.nextQuestion();
      c.startExercise(operation: operation, seed: 12345);
      final expression = c.problem.expression;
      c.submit('${c.problem.answer + 1}');
      final revision = c.revision;
      c.startExercise(operation: operation, seed: 12345);
      expect(c.revision, revision);
      expect(c.attempts, 1);
      final saved = MathProgress.fromJson(c.progress.toJson())!;
      final restored = MathPracticeController(progress: saved);
      expect(restored.problem.expression, expression);
      expect(restored.feedback, MathFeedback.incorrect);
      expect(restored.solvedCount, 1);
      expect(restored.totalAttempts, 2);
      restored.submit(restored.problem.answer.toString());
      expect(restored.solvedCount, 2);
      restored.nextQuestion();
      expect(restored.progress.problemSeed, isNull);
      expect(restored.attempts, 0);
      c.dispose();
      restored.dispose();
    }
  });

  test('legacy snapshots restore the original problem beyond nine', () {
    final legacy = <String, Object?>{
      'operation': 'addition',
      'questionIndex': 9,
      'solvedCount': 9,
      'totalAttempts': 10,
      'attempts': 1,
      'lastAnswer': 9,
    };
    final progress = MathProgress.fromJson(legacy)!;
    final controller = MathPracticeController(progress: progress);
    expect(controller.problem.expression, '5 + 3');
    expect(controller.feedback, MathFeedback.incorrect);
    expect(MathProgress.fromJson(progress.toJson()), isNotNull);
    controller.dispose();
  });

  test('every generated operation has correct whole-number arithmetic', () {
    for (final operation in MathOperation.values) {
      for (var i = 0; i < 30; i++) {
        final p = MathProblem.forIndex(operation, i);
        final expected = switch (operation) {
          MathOperation.addition => p.left + p.right,
          MathOperation.subtraction => p.left - p.right,
          MathOperation.multiplication => p.left * p.right,
          MathOperation.division => p.left ~/ p.right,
        };
        expect(p.answer, expected);
        if (operation == MathOperation.division) {
          expect(p.right, isNot(0));
          expect(p.left % p.right, 0);
        }
      }
    }
  });

  test(
    'checks answers, preserves attempts and progresses only when solved',
    () {
      final c = MathPracticeController();
      final initial = c.problem.expression;
      c.nextQuestion();
      expect(c.problem.expression, initial);
      c.submit('2.5');
      expect(c.feedback, MathFeedback.invalid);
      expect(c.attempts, 0);
      c.submit('${c.problem.answer + 1}');
      expect(c.feedback, MathFeedback.incorrect);
      expect(c.coachContext['lastAnswerCorrect'], false);
      c.submit('  ${c.problem.answer}  ');
      expect(c.feedback, MathFeedback.correct);
      expect(c.attempts, 2);
      expect(c.solvedCount, 1);
      c.submit('${c.problem.answer}');
      expect(c.solvedCount, 1);
      final revision = c.revision;
      c.nextQuestion();
      expect(c.revision, revision + 1);
      expect(c.problem.expression, isNot(initial));
      expect(c.attempts, 0);
      expect(c.coachContext['lastAnswerCorrect'], isNull);
      c.selectOperation(MathOperation.division);
      expect(c.problem.operation, MathOperation.division);
      expect(c.solvedCount, 1);
      c.dispose();
    },
  );
}
