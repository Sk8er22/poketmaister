import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/practice_question_set.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';

AuthoredExercise exercise(
  String id, {
  String skill = 'grammar',
  String family = 'grammar',
  List<String>? keys,
  LessonQuestion? question,
}) => AuthoredExercise(
  skill: skill,
  instruction: 'Choose',
  fingerprint: 'fingerprint:$id',
  contentKeys: keys ?? ['key:$id'],
  practiceFamily: family,
  questions: [
    question ??
        LessonQuestion(
          'Question $id',
          ['wrong $id', 'right $id'],
          1,
          'Explanation $id',
          optionFeedback: ['No $id', 'Yes $id'],
        ),
  ],
);

void main() {
  test(
    'combines fresh verified questions and preserves individual answers',
    () {
      final first = exercise('a');
      final second = exercise('b');
      final third = exercise('c');
      final pool = [first, second, third];
      final result = assemblePracticeQuestionSet(
        first,
        count: 3,
        requestNext: (_, canOffer) => pool.where(canOffer).firstOrNull,
      );
      expect(result.questions.map((q) => q.prompt), [
        'Question a',
        'Question b',
        'Question c',
      ]);
      expect(result.questions[1].options, ['wrong b', 'right b']);
      expect(result.questions[1].isCorrect(1), isTrue);
      expect(result.questions[1].optionFeedback, ['No b', 'Yes b']);
      expect(
        result.contentKeys,
        containsAll([
          'key:a',
          'key:b',
          'key:c',
          'fingerprint:a',
          'fingerprint:b',
          'fingerprint:c',
        ]),
      );
      expect(result.skill, 'grammar');
      expect(result.practiceFamily, 'grammar');
    },
  );

  test('rejects repeated content, wrong skill and wrong family', () {
    final first = exercise('a');
    final sameKey = exercise('b', keys: ['key:a']);
    final sameQuestion = exercise('c', question: first.questions.single);
    final wrongSkill = exercise('d', skill: 'other', family: 'other');
    final wrongFamily = exercise('e', family: 'other');
    final valid = exercise('f');
    final pool = [first, sameKey, sameQuestion, wrongSkill, wrongFamily, valid];
    final result = assemblePracticeQuestionSet(
      first,
      count: 3,
      requestNext: (_, canOffer) => pool.where(canOffer).firstOrNull,
    );
    expect(result.questions.length, 2);
    expect(result.questions.last.prompt, 'Question f');
  });

  test('stops if callback ignores the filter', () {
    final first = exercise('a');
    var calls = 0;
    final result = assemblePracticeQuestionSet(
      first,
      count: 3,
      requestNext: (_, _) {
        calls++;
        return first;
      },
    );
    expect(calls, 1);
    expect(result.questions.length, 1);
  });
  test('prefers different grammar verbs and retains review metadata', () {
    AuthoredExercise grammar(String id, String verb) => AuthoredExercise(
      skill: 'agreement',
      instruction: 'Choose',
      fingerprint: id,
      contentKeys: [id],
      englishPattern: (verb: verb, structure: 'simple'),
      questions: [
        LessonQuestion('Question $id', ['wrong', 'right'], 1, 'ok'),
      ],
    );
    final first = grammar('a', 'go');
    final pool = [grammar('b', 'go'), grammar('c', 'play')];
    final result = assemblePracticeQuestionSet(
      first,
      count: 3,
      requestNext: (_, canOffer) => pool.where(canOffer).firstOrNull,
    );
    expect(result.questions.map((q) => q.prompt), [
      'Question a',
      'Question c',
      'Question b',
    ]);
    expect(result.englishPattern, first.englishPattern);
  });
  test('accepts equivalent skills only with matching validated metadata', () {
    final first = exercise('a');
    final matchingFamily = exercise('b', skill: 'alternate label');
    final noMatchingFamily = exercise(
      'c',
      skill: 'alternate label',
      family: 'different',
    );
    final pool = [noMatchingFamily, matchingFamily];
    final result = assemblePracticeQuestionSet(
      first,
      count: 2,
      requestNext: (_, canOffer) => pool.where(canOffer).firstOrNull,
    );
    expect(result.questions.last.prompt, 'Question b');
    expect(result.skill, first.skill);

    AuthoredExercise grammar(String id, String skill, String structure) =>
        AuthoredExercise(
          skill: skill,
          instruction: 'Choose',
          fingerprint: id,
          contentKeys: [id],
          englishPattern: (verb: id, structure: structure),
          questions: [
            LessonQuestion('Question $id', ['wrong', 'right'], 1, 'ok'),
          ],
        );
    final englishFirst = grammar('go', 'simple', 'simple');
    final englishNext = grammar('play', 'present tense', 'simple');
    final englishResult = assemblePracticeQuestionSet(
      englishFirst,
      count: 2,
      requestNext: (_, canOffer) => canOffer(englishNext) ? englishNext : null,
    );
    expect(englishResult.questions.length, 2);
  });
}
