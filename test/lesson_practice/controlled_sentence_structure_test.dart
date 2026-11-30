import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/lesson_practice/controlled_sentence.dart';
import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';

void main() {
  test('first attempt binds verb and object to compatible choices', () {
    final fields = sentenceRoleFields('', retry: false);
    final verbs = (fields['verb']! as Map)['enum'] as List;
    final objects = (fields['object']! as Map)['enum'] as List?;
    expect(verbs, hasLength(1));
    expect(objects, isNotNull);
    for (final object in objects!) {
      expect(
        controlledSentence({
          'subject': 'she',
          'verb': verbs.single,
          'object': object,
          'time': 'today',
        }),
        isNotNull,
      );
    }
  });
  test('structures conjugate and accept fronted time', () {
    const input = {
      'subject': 'she',
      'verb': 'drive',
      'object': 'old_car',
      'time': 'yesterday',
    };
    final expected = {
      'simple': 'She drove the old car yesterday.',
      'negative': 'She did not drive the old car yesterday.',
      'progressive': 'She was driving the old car yesterday.',
      'question': 'Did she drive the old car yesterday?',
    };
    for (final entry in expected.entries) {
      final exercise = controlledSentence(input, structure: entry.key)!;
      expect(formatSentence(exercise, exercise.order), entry.value);
      expect(sentenceOrderIsCorrect(exercise, [3, 0, 1, 2]), isTrue);
    }
    final question = controlledSentence(input, structure: 'question')!;
    expect(
      formatSentence(question, [3, 0, 1, 2]),
      'Yesterday, did she drive the old car?',
    );
    expect(
      sentenceMissingArticlePhrase(
        question,
        'Did she drive old car yesterday?',
      ),
      'the old car',
    );
    final modal = controlledSentence({
      ...input,
      'time': 'today',
    }, structure: 'modal')!;
    expect(
      formatSentence(modal, modal.order),
      'She can drive the old car today.',
    );
    final future = controlledSentence({
      ...input,
      'time': 'tomorrow',
    }, structure: 'future')!;
    expect(
      formatSentence(future, future.order),
      'She will drive the old car tomorrow.',
    );
    expect(controlledSentence(input, structure: 'future'), isNull);
  });

  test('schemas produce valid combinations in every structure', () {
    for (final structure in [
      'simple',
      'negative',
      'modal',
      'future',
      'progressive',
      'question',
    ]) {
      for (var i = 0; i < 100; i++) {
        final fields = sentenceRoleFields(
          '',
          retry: false,
          structure: structure,
        );
        List values(String key) => (fields[key]! as Map)['enum'] as List;
        for (final time in values('time')) {
          for (final object in values('object')) {
            expect(
              controlledSentence({
                'subject': values('subject').first,
                'verb': values('verb').single,
                'object': object,
                'time': time,
              }, structure: structure),
              isNotNull,
              reason: '$structure ${values('verb')} $object $time',
            );
          }
        }
      }
    }
  });

  test('recent actions are excluded unless explicitly requested', () {
    for (var i = 0; i < 40; i++) {
      final fields = sentenceRoleFields(
        '',
        retry: false,
        recentVerbs: ['drive'],
      );
      expect((fields['verb']! as Map)['enum'], isNot(contains('drive')));
    }
    expect(isSpecificSentenceAction('She drove the old car'), isTrue);
    expect(isSpecificSentenceAction('This is a new exercise'), isFalse);
    final fields = sentenceRoleFields(
      'drive',
      retry: false,
      recentVerbs: ['drive'],
    );
    expect((fields['verb']! as Map)['enum'], ['drive']);
  });
  test('tense, recency and explicit objects constrain generated roles', () {
    List values(Map<String, Object?> fields, String key) =>
        (fields[key]! as Map)['enum'] as List;
    expect(isSpecificSentenceAction('practice past tense'), isFalse);
    expect(isSpecificSentenceAction('practice the piano'), isTrue);
    expect(
      values(
        sentenceRoleFields('bread', retry: false, recentVerbs: ['bake', 'eat']),
        'verb',
      ),
      ['bake'],
    );
    final book = sentenceRoleFields('read the red book', retry: false);
    expect(values(book, 'verb'), ['read']);
    expect(values(book, 'object'), ['red_book']);
    for (final focus in ['present continuous', 'past continuous']) {
      for (var i = 0; i < 50; i++) {
        final fields = sentenceRoleFields(
          focus,
          retry: false,
          structure: 'progressive',
        );
        expect(values(fields, 'verb'), isNot(contains('have')));
        expect(
          values(fields, 'time'),
          focus.startsWith('present')
              ? everyElement(isIn(['now', 'today']))
              : everyElement(isIn(['yesterday', 'last_week'])),
        );
      }
    }
    expect(
      controlledSentence({
        'subject': 'she',
        'verb': 'have',
        'object': 'dog',
        'time': 'now',
      }, structure: 'progressive'),
      isNull,
    );
    expect(controlledSentence({'subject': null}), isNull);
  });
}
