import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/lesson_practice/controlled_sentence.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/controlled_grammar_quiz.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';

void main() {
  test('rejects unvalidated generated article quizzes', () {
    expect(
      AuthoredExercise.parse(KnowledgeTopic.english, 'quiz', {
        'skill': 'articles',
        'instruction': 'Choose',
        'prompt': 'Complete: I saw ___ dog.',
        'options': ['a', 'the', 'an'],
        'correctIndex': 0,
        'optionFeedback': ['yes', 'no', 'no'],
      }),
      isNull,
    );
  });

  test('controlled article questions use contextual answers', () {
    final examples = [
      ('eat', 'apple', 'an', 'vowel sound'),
      ('have', 'dog', 'a', 'consonant sound'),
      ('read', 'book', 'the', 'mentioned earlier'),
      ('eat', 'bread', 'No article', 'in general'),
    ];
    for (final (verb, object, answer, explanation) in examples) {
      final q = controlledArticleQuiz(
        {'subject': 'she', 'verb': verb, 'object': object, 'time': 'today'},
        'en',
        skill: 'articles',
      )!.questions.single;
      final index = q.options.indexOf(answer);
      expect(index, greaterThanOrEqualTo(0));
      for (var i = 0; i < q.options.length; i++) {
        expect(q.isCorrect(i), i == index);
        expect(q.optionFeedback![i], contains(explanation));
      }
    }
  });

  test('role constraints produce matching article questions', () {
    for (final focus in [
      'articles',
      'definite articles',
      'indefinite articles',
      'practice a/an',
      'zero articles',
      'definite and zero articles',
    ]) {
      for (var i = 0; i < 20; i++) {
        final fields = articleRoleFields(focus, retry: true);
        String selected(String field) =>
            ((fields[field] as Map)['enum'] as List).first as String;
        final exercise = controlledArticleQuiz(
          {
            for (final field in ['subject', 'verb', 'object', 'time'])
              field: selected(field),
          },
          'en',
          skill: focus,
        );
        expect(exercise, isNotNull, reason: '$focus: $fields');
      }
    }
  });

  test('generated article questions reflect chosen roles', () {
    Map<String, dynamic> roles(String subject, String time) => {
      'subject': subject,
      'verb': 'read',
      'object': 'book',
      'time': time,
    };
    final first = controlledArticleQuiz(
      roles('she', 'today'),
      'en',
      skill: 'articles',
    )!.questions.single;
    final second = controlledArticleQuiz(
      roles('they', 'yesterday'),
      'en',
      skill: 'articles',
    )!.questions.single;
    expect(first.prompt, contains('She reads a book today.'));
    expect(second.prompt, contains('They read a book yesterday.'));
    expect(first.prompt, isNot(second.prompt));
  });

  test('common nouns cannot masquerade as proper names', () {
    for (final subject in ['Cat', 'Teacher', 'Baker']) {
      final result = controlledSentence({
        'subject': subject,
        'verb': 'read',
        'object': 'book',
        'time': 'every_day',
      });
      expect(
        result == null || result.chunks.first.startsWith('The '),
        isTrue,
        reason: '$subject needs a determiner',
      );
    }
    for (final object in ['Cat', 'Teacher', 'Baker']) {
      expect(
        controlledSentence({
          'subject': 'she',
          'verb': 'help',
          'object': object,
          'time': 'today',
        }),
        isNull,
        reason: '$object must not be treated as a name',
      );
    }
  });
}
