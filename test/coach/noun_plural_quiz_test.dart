import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/coach/noun_plural_quiz.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/inference/device_inference.dart';

import '../support/scripted_inference.dart';

void main() {
  test(
    'recognizes plural discussions without incidental nouns or verb agreement',
    () {
      for (final text in [
        'Practice plurals',
        '**Dog** - **Dogs**',
        'House - Houses',
        'Person: People',
      ]) {
        expect(isNounPluralDiscussion(text), isTrue, reason: text);
      }
      for (final text in [
        'I like dogs',
        'plural verbs',
        'plural subject agreement',
      ]) {
        expect(isNounPluralDiscussion(text), isFalse, reason: text);
      }
    },
  );
  test(
    'generation retains noun plurals despite unrelated model output',
    () async {
      final coach = LocalCoach(ScriptedInference((_, _) => '{}'), 'English');
      final item = await coach.generateExercise(
        topic: KnowledgeTopic.english,
        mode: 'quiz',
        language: 'English',
        activity: {},
        learning: {},
        request: 'Practice plurals',
        cancellation: InferenceCancellation(),
      );
      expect(item?.practiceFamily, nounPluralFamily);
      expect(item?.questions.single.options, contains('dogs'));
    },
  );

  test('plural quizzes rotate unique nouns with one valid answer', () {
    final answers = <String, String>{
      'dog': 'dogs',
      'house': 'houses',
      'person': 'people',
      'cat': 'cats',
      'box': 'boxes',
      'baby': 'babies',
      'child': 'children',
      'mouse': 'mice',
      'tooth': 'teeth',
      'foot': 'feet',
      'city': 'cities',
      'bus': 'buses',
    };
    final seen = <String>{};
    for (var i = 0; i < answers.length; i++) {
      final exercise = LocalCoach.localEnglishExercise(
        mode: 'quiz',
        request: 'Practice plurals',
        language: 'English',
        canOffer: (item) => !seen.contains(item.fingerprint),
      );
      expect(exercise, isNotNull);
      seen.add(exercise!.fingerprint);
      final question = exercise.questions.single;
      final noun = answers.keys.singleWhere(
        (n) => question.prompt.contains('“$n”'),
      );
      expect(question.options.toSet().length, question.options.length);
      expect(question.options[question.correctIndex], answers[noun]);
      expect(question.options.where((o) => answers.containsValue(o)), [
        answers[noun],
      ]);
      expect(question.optionFeedback, hasLength(question.options.length));
      for (final feedback in question.optionFeedback!) {
        expect(feedback, contains(answers[noun]!));
      }
    }
    expect(
      LocalCoach.localEnglishExercise(
        mode: 'quiz',
        request: 'Practice plurals',
        language: 'English',
        canOffer: (item) => !seen.contains(item.fingerprint),
      ),
      isNull,
    );
    expect(
      LocalCoach.localEnglishExercise(
        mode: 'sentence',
        request: 'Practice plurals',
        language: 'English',
      ),
      isNull,
    );
  });
}
