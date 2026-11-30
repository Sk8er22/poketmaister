import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/controlled_grammar_quiz.dart';

void main() {
  test('grammar progression changes task and cycles', () {
    final roles = {
      'subject': 'she',
      'verb': 'eat',
      'object': 'apple',
      'time': 'today',
    };
    quiz(int step) => controlledGrammarQuiz(
      roles,
      'en',
      timePlacement: false,
      skill: 'grammar',
      structure: 'negative',
      progressionStep: step,
    )!;
    final first = quiz(0).questions.single;
    final gap = quiz(1).questions.single;
    final transform = quiz(2).questions.single;
    expect(first.prompt, contains('She does not eat an apple today.'));
    expect(first.options, contains('On this day'));
    expect(first.isCorrect(first.options.indexOf('On this day')), isTrue);
    expect(first.hint, contains('today'));
    expect(gap.hint, contains('She'));
    expect(transform.hint, contains('action'));
    expect(gap.prompt, contains('___'));
    expect(gap.options, contains('does not eat'));
    expect(
      gap.options.where((dynamic o) => o.toString().contains('apple')),
      isEmpty,
    );
    expect(transform.prompt, contains('She eats an apple today.'));
    expect(transform.options, contains('She does not eat an apple today.'));
    expect(first.prompt, quiz(3).questions.single.prompt);
    for (final q in [gap, transform]) {
      expect(
        List.generate(
          q.options.length,
          (i) => q.isCorrect(i),
        ).where((v) => v).length,
        1,
      );
      expect(q.optionFeedback!.length, q.options.length);
    }
  });
  test('reading task explains every supported time phrase', () {
    for (final entry in [
      ('yesterday', 'simple', 'The day before today'),
      ('last_week', 'simple', 'The previous week'),
      ('today', 'simple', 'On this day'),
      ('now', 'progressive', 'At this moment'),
      ('every_day', 'simple', 'Each day'),
      ('every_morning', 'simple', 'Each morning'),
      ('tomorrow', 'future', 'The day after today'),
      ('next_week', 'future', 'The following week'),
    ]) {
      final roles = {
        'subject': 'she',
        'verb': 'eat',
        'object': 'apple',
        'time': entry.$1,
      };
      final q = controlledGrammarQuiz(
        roles,
        'en',
        timePlacement: false,
        skill: 'grammar',
        structure: entry.$2,
        progressionStep: 0,
      )!.questions.single;
      expect(q.options.toSet().length, 3);
      if (entry.$1 == 'now') expect(q.options, isNot(contains('On this day')));
      if (entry.$1 == 'every_morning') {
        expect(q.options, isNot(contains('Each day')));
      }
      final answer = q.options.indexOf(entry.$3);
      expect(answer, greaterThanOrEqualTo(0));
      expect(q.isCorrect(answer), isTrue);
      expect(
        List.generate(q.options.length, q.isCorrect).where((v) => v).length,
        1,
      );
      for (final feedback in q.optionFeedback!) {
        expect(feedback, contains(entry.$3));
      }
    }
    final legacy = controlledGrammarQuiz(
      {'subject': 'she', 'verb': 'eat', 'object': 'apple', 'time': 'today'},
      'en',
      timePlacement: false,
      skill: 'grammar',
    )!.questions.single;
    expect(
      legacy.prompt,
      'Which sentence uses the correct present-tense verb for its subject?',
    );
  });
  test('progressive tasks target the requested form across structures', () {
    for (final entry in [
      ('simple', 'yesterday', 'ate', 'simple past'),
      ('simple', 'today', 'eats', 'simple present'),
      ('negative', 'yesterday', 'did not eat', 'past negative'),
      ('progressive', 'now', 'is eating', 'present progressive'),
      ('progressive', 'last_week', 'was eating', 'past progressive'),
      ('modal', 'today', 'can eat', 'sentence with can'),
      ('future', 'tomorrow', 'will eat', 'future with will'),
    ]) {
      for (final step in [1, 2]) {
        final q = controlledGrammarQuiz(
          {
            'subject': 'she',
            'verb': 'eat',
            'object': 'apple',
            'time': entry.$2,
          },
          'en',
          timePlacement: false,
          skill: 'grammar',
          structure: entry.$1,
          progressionStep: step,
        )!.questions.single;
        expect(q.prompt, contains(entry.$4));
        final correct = List.generate(
          q.options.length,
          (i) => i,
        ).singleWhere(q.isCorrect);
        expect(
          q.options[correct],
          contains(entry.$3),
          reason: '$entry step $step',
        );
        expect(
          List.generate(q.options.length, q.isCorrect).where((v) => v).length,
          1,
        );
        for (var i = 0; i < q.options.length; i++) {
          expect(q.optionFeedback![i], contains(entry.$3));
          if (i != correct) {
            expect(q.optionFeedback![i], contains(q.options[i]));
          }
        }
      }
    }
  });
  test('each focused article type offers varied valid actions', () {
    for (final focus in ['definite articles', 'zero articles']) {
      final seen = <String>{};
      for (var i = 0; i < 100; i++) {
        final fields = articleRoleFields(focus, retry: true);
        String selected(String key) =>
            ((fields[key] as Map)['enum'] as List).first as String;
        seen.add(selected('verb'));
        final roles = {
          for (final key in ['subject', 'verb', 'object', 'time'])
            key: selected(key),
        };
        expect(controlledArticleQuiz(roles, 'en', skill: focus), isNotNull);
      }
      expect(seen.length, greaterThan(1), reason: focus);
    }
  });
  test('recent verbs rotate before repeating, including on exhaustion', () {
    for (final focus in ['definite articles', 'zero articles']) {
      final recent = <String>[];
      final seen = <String>{};
      for (var i = 0; i < 2; i++) {
        final fields = articleRoleFields(
          focus,
          retry: true,
          recentVerbs: recent,
        );
        final verb = ((fields['verb'] as Map)['enum'] as List).single as String;
        expect(seen.add(verb), isTrue, reason: focus);
        recent.add(verb);
      }
      final fields = articleRoleFields(focus, retry: true, recentVerbs: recent);
      expect(((fields['verb'] as Map)['enum'] as List), isNotEmpty);
    }
  });

  test('structured quizzes grade the exact requested verb phrase', () {
    for (final entry in [
      ('negative', 'She does not eat an apple today.', 'does not eat'),
      ('modal', 'She can eat an apple today.', 'can eat'),
      ('future', 'She will eat an apple today.', 'will eat'),
      ('progressive', 'She is eating an apple today.', 'is eating'),
    ]) {
      final quiz = controlledGrammarQuiz(
        {'subject': 'she', 'verb': 'eat', 'object': 'apple', 'time': 'today'},
        'en',
        timePlacement: false,
        skill: 'grammar',
        structure: entry.$1,
      )!.questions.single;
      final correct = quiz.options.indexOf(entry.$2);
      expect(correct, greaterThanOrEqualTo(0));
      for (var i = 0; i < quiz.options.length; i++) {
        expect(quiz.isCorrect(i), i == correct);
        if (!quiz.isCorrect(i) &&
            quiz.options[i].contains('apple') &&
            !quiz.options[i].startsWith('She an apple')) {
          expect(quiz.optionFeedback![i], contains(entry.$3));
        }
      }
    }
  });
  test('zero articles cover several general nouns', () {
    for (final entry in [
      ('eat', 'bread'),
      ('cook', 'rice'),
      ('drink', 'water'),
    ]) {
      final q = controlledArticleQuiz(
        {
          'subject': 'she',
          'verb': entry.$1,
          'object': entry.$2,
          'time': 'today',
        },
        'en',
        skill: 'zero articles',
      )!.questions.single;
      expect(q.prompt, contains('___ ${entry.$2}'));
      final index = q.options.indexOf('No article');
      expect(q.isCorrect(index), isTrue);
      expect(q.optionFeedback![index], contains(entry.$2));
      expect(q.optionFeedback![index], contains('in general'));
    }
  });

  test('grammar distractors use realistic verb errors', () {
    for (final entry in [
      ('negative', 'does not eats'),
      ('modal', 'can eats'),
      ('future', 'will eats'),
      ('progressive', 'is eat'),
    ]) {
      final q = controlledGrammarQuiz(
        {'subject': 'she', 'verb': 'eat', 'object': 'apple', 'time': 'today'},
        'en',
        timePlacement: false,
        skill: 'grammar',
        structure: entry.$1,
      )!.questions.single;
      final index = q.options.indexWhere(
        (option) => option.contains('${entry.$2} an apple'),
      );
      expect(index, greaterThanOrEqualTo(0), reason: entry.$1);
      expect(q.isCorrect(index), isFalse);
    }
  });
}
