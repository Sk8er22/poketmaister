import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';

import '../support/scripted_inference.dart';

void main() {
  final facts = <String, Object?>{
    'statement1': 'A volcano can release lava.',
    'statement2': 'Volcanoes can release clouds of ash.',
    'statement3': 'A volcano may have a crater.',
  };

  Future<dynamic> generate(Map<String, Object?> result) =>
      LocalCoach(
        ScriptedInference((_, _) => jsonEncode(result)),
        'stale chess context',
      ).generateTopicalQuiz(
        focus: 'volcanoes',
        language: 'en',
        cancellation: InferenceCancellation(),
      );

  test('creates three distinct grounded cloze questions', () async {
    final quiz = await generate(facts);
    expect(quiz, isNotNull);
    expect(quiz.questions, hasLength(3));
    expect(quiz.instruction.toLowerCase(), contains('check'));
    for (var i = 0; i < 3; i++) {
      final question = quiz.questions[i];
      expect(question.prompt.toLowerCase(), contains('volcano'));
      expect(question.prompt, contains('____'));
      expect(question.options.toSet(), hasLength(3));
      expect([
        'lava',
        'ash',
        'crater',
      ], contains(question.options[question.correctIndex]));
      expect(question.explanation, facts['statement${i + 1}']);
      expect(question.correctIndices, [question.correctIndex]);
    }
  });

  test('rejects unrelated, duplicate and malformed responses', () async {
    for (final result in [
      {...facts, 'statement2': 'Chess has pieces called bishops.'},
      {...facts, 'statement1': 'Volcanoes release lava and lava.'},
      {...facts, 'statement2': facts['statement1']},
      {...facts, 'statement3': 42},
    ]) {
      expect(await generate(result), isNull, reason: '$result');
    }
  });

  test('does not leak stale context or history into the request', () async {
    final model = ScriptedInference((_, _) => jsonEncode(facts));
    await LocalCoach(model, 'stale chess context').generateTopicalQuiz(
      focus: 'volcanoes',
      language: 'en',
      cancellation: InferenceCancellation(),
    );
    expect(model.prompts.single, contains('volcanoes'));
    expect(model.prompts.single, isNot(contains('stale chess context')));
  });

  test('rejects an already offered statement', () async {
    final model = ScriptedInference((_, _) => jsonEncode(facts));
    final quiz = await LocalCoach(model, '').generateTopicalQuiz(
      focus: 'volcanoes',
      language: 'en',
      recentExercises: [
        'topic:${facts['statement1'].toString().toLowerCase()}',
      ],
      cancellation: InferenceCancellation(),
    );
    expect(quiz, isNull);
  });

  test('invalid JSON has no fabricated fallback', () async {
    final quiz = await LocalCoach(ScriptedInference((_, _) => 'not json'), '')
        .generateTopicalQuiz(
          focus: 'volcanoes',
          language: 'en',
          cancellation: InferenceCancellation(),
        );
    expect(quiz, isNull);
  });
}
