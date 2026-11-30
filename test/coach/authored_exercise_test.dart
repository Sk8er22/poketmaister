import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';

import '../support/scripted_inference.dart';

void main() {
  Future<dynamic> generate(
    Map<String, Object?> response,
    String mode,
    KnowledgeTopic topic,
  ) {
    final coach = LocalCoach(
      ScriptedInference((_, _) => jsonEncode(response)),
      'context',
      topicContexts: {
        for (final topic in KnowledgeTopic.values) topic: 'context',
      },
    );
    return coach.generateExercise(
      topic: topic,
      mode: mode,
      language: 'en',
      activity: {},
      learning: {},
      request: mode == 'quiz' && topic == KnowledgeTopic.english
          ? 'vocabulary'
          : mode == 'math' && response['operation'] is String
          ? response['operation'] as String
          : '',
      cancellation: InferenceCancellation(),
    );
  }

  test('quiz retains distinct feedback for each option', () async {
    final result = await generate(
      {
        'skill': 'vocabulary',
        'instruction': 'Choose',
        'questions': [
          {
            'prompt': 'Which word means joyful?',
            'options': ['sad', 'happy', 'angry'],
            'correctIndex': 1,
            'optionFeedback': [
              'Sad means unhappy',
              'Happy means joyful',
              'Angry means annoyed',
            ],
          },
        ],
      },
      'quiz',
      KnowledgeTopic.english,
    );
    expect(result.questions.single.optionFeedback, [
      'Sad means unhappy',
      'Happy means joyful',
      'Angry means annoyed',
    ]);
    expect(result.contentKeys, isNotEmpty);
  });

  test('quiz uses a flat schema and retains all option feedback', () async {
    final client = ScriptedInference((prompt, schema) {
      final properties = schema['properties'] as Map;
      expect(
        properties.keys,
        containsAll(['prompt', 'options', 'correctIndices', 'optionFeedback']),
      );
      expect(properties, isNot(contains('questions')));
      return jsonEncode({
        'skill': 'capitals',
        'instruction': 'Choose',
        'prompt': 'Which is Portugal’s capital?',
        'options': ['Lisbon', 'Porto', 'Madrid'],
        'correctIndex': 0,
        'optionFeedback': [
          'Lisbon is correct.',
          'Porto is a city.',
          'Madrid is in Spain.',
        ],
      });
    });
    final result = await LocalCoach(client, 'context').generateExercise(
      topic: KnowledgeTopic.geography,
      mode: 'quiz',
      language: 'en',
      activity: {},
      learning: {},
      request: 'volcanoes',
      cancellation: InferenceCancellation(),
    );
    expect(result?.questions.single.optionFeedback, hasLength(3));
  });

  test(
    'compact quiz uses scalar schema and builds a contrastive question',
    () async {
      final client = ScriptedInference((prompt, schema) {
        expect((schema['properties'] as Map).keys.toSet(), {
          'prompt',
          'correctAnswer',
          'wrongAnswer',
          'explanation',
        });
        expect(prompt, contains('past tense'));
        return jsonEncode({
          'prompt': 'Which describes yesterday?',
          'correctAnswer': 'She walked',
          'wrongAnswer': 'She walks',
          'explanation': 'Walked is past; walks is present.',
        });
      });
      final coach = LocalCoach(client, 'context');
      Future<dynamic> ask() => coach.generateExercise(
        topic: KnowledgeTopic.english,
        mode: 'quiz',
        language: 'English',
        activity: {},
        learning: {
          'weakSkills': ['past tense'],
        },
        request: 'vocabulary',
        cancellation: InferenceCancellation(),
        compactQuiz: true,
      );
      final result = await ask();
      final other = await ask();
      final question = result.questions.single;
      expect(result.skill, 'past tense');
      expect(result.instruction, question.prompt);
      expect(question.options, containsAll(['She walked', 'She walks']));
      expect(question.options[question.correctIndex], 'She walked');
      expect(
        question.optionFeedback,
        everyElement('Walked is past; walks is present.'),
      );
      expect(other.questions.single.options, question.options);
      expect(other.contentKeys, result.contentKeys);
    },
  );

  test(
    'compact quiz rejects identical answers or missing explanation',
    () async {
      for (final response in [
        {
          'prompt': 'Which verb is past?',
          'correctAnswer': 'Walked',
          'wrongAnswer': ' walked ',
          'explanation': 'Walked marks past.',
        },
        {
          'prompt': 'Which verb is past?',
          'correctAnswer': 'Walked',
          'wrongAnswer': 'Walks',
          'explanation': '',
        },
      ]) {
        final coach = LocalCoach(
          ScriptedInference((_, _) => jsonEncode(response)),
          'context',
        );
        final result = await coach.generateExercise(
          topic: KnowledgeTopic.english,
          mode: 'quiz',
          language: 'English',
          activity: {},
          learning: {},
          request: '',
          cancellation: InferenceCancellation(),
          compactQuiz: true,
        );
        expect(result, isNull);
      }
    },
  );

  test('sentence assembles valid subject, verb, object and time', () async {
    final examples = [
      (
        ['baker', 'bake', 'bread', 'every_morning'],
        ['The baker', 'bakes', 'bread', 'every morning.'],
      ),
      (
        ['he', 'drive', 'old_car', 'yesterday'],
        ['He', 'drove', 'the old car', 'yesterday.'],
      ),
      (
        ['he', 'climb', 'hill', 'yesterday'],
        ['He', 'climbed', 'the hill', 'yesterday.'],
      ),
      (
        ['they', 'read', 'book', 'every_morning'],
        ['They', 'read', 'a book', 'every morning.'],
      ),
    ];
    for (final (ids, expected) in examples) {
      final result = await generate(
        {
          'skill': 'sentence',
          'instruction': 'Order',
          'subject': ids[0],
          'verb': ids[1],
          'object': ids[2],
          'time': ids[3],
        },
        'sentence',
        KnowledgeTopic.english,
      );
      expect(
        result.sentence.order.map((i) => result.sentence.chunks[i]).toList(),
        expected,
      );
      expect(result.sentence.order, isNot([0, 1, 2, 3]));
    }
  });

  test(
    'sentence permits distinct authored names with licensed verbs',
    () async {
      final result = await generate(
        {
          'skill': 'sentence',
          'instruction': 'Order',
          'subject': 'Maria',
          'verb': 'visit',
          'object': 'Lucas',
          'time': 'last_week',
        },
        'sentence',
        KnowledgeTopic.english,
      );
      expect(
        result.sentence.order.map((i) => result.sentence.chunks[i]).toList(),
        ['Maria', 'visited', 'Lucas', 'last week.'],
      );
      expect(
        await generate(
          {
            'skill': 'sentence',
            'instruction': 'Order',
            'subject': 'Maria',
            'verb': 'visit',
            'object': 'Maria',
            'time': 'last_week',
          },
          'sentence',
          KnowledgeTopic.english,
        ),
        isNull,
      );
    },
  );

  test('sentence inflects have and progressive be', () async {
    for (final (data, expected) in [
      (
        {'subject': 'he', 'verb': 'have', 'object': 'dog', 'time': 'today'},
        ['He', 'has', 'a dog', 'today.'],
      ),
      (
        {
          'subject': 'she',
          'verb': 'be',
          'object': 'reading_book',
          'time': 'now',
        },
        ['She', 'is', 'reading a book', 'now.'],
      ),
      (
        {
          'subject': 'they',
          'verb': 'be',
          'object': 'going_to_park',
          'time': 'now',
        },
        ['They', 'are', 'going to the park', 'now.'],
      ),
    ]) {
      final result = await generate(
        {'skill': 'sentence', 'instruction': 'Order', ...data},
        'sentence',
        KnowledgeTopic.english,
      );
      expect(
        result.sentence.order.map((i) => result.sentence.chunks[i]).toList(),
        expected,
      );
    }
    expect(
      await generate(
        {
          'skill': 'sentence',
          'instruction': 'Order',
          'subject': 'she',
          'verb': 'be',
          'object': 'reading_book',
          'time': 'every_day',
        },
        'sentence',
        KnowledgeTopic.english,
      ),
      isNull,
    );
  });

  test('sentence display is shuffled while identity stays canonical', () async {
    final result = await generate(
      {
        'skill': 'sentence',
        'instruction': 'Order',
        'subject': 'she',
        'verb': 'go',
        'object': 'to_school',
        'time': 'every_day',
      },
      'sentence',
      KnowledgeTopic.english,
    );
    expect(result.sentence.order, isNot([0, 1, 2, 3]));
    expect(
      result.sentence.order.map((i) => result.sentence.chunks[i]).toList(),
      ['She', 'goes', 'to school', 'every day.'],
    );
    expect(result.fingerprint, contains('she goes to school every day.'));
  });

  test(
    'sentence normalizes pronouns and rejects function words as names',
    () async {
      final result = await generate(
        {
          'skill': 'sentence',
          'instruction': 'Order',
          'subject': 'They',
          'verb': 'bake',
          'object': 'bread',
          'time': 'every_morning',
        },
        'sentence',
        KnowledgeTopic.english,
      );
      expect(
        result.sentence.order.map((i) => result.sentence.chunks[i]).toList(),
        ['They', 'bake', 'bread', 'every morning.'],
      );
      for (final subject in ['The', 'Are']) {
        expect(
          await generate(
            {
              'skill': 'sentence',
              'instruction': 'Order',
              'subject': subject,
              'verb': 'bake',
              'object': 'bread',
              'time': 'yesterday',
            },
            'sentence',
            KnowledgeTopic.english,
          ),
          isNull,
        );
      }
      expect(
        await generate(
          {
            'skill': 'sentence',
            'instruction': 'Order',
            'subject': 'Maria',
            'verb': 'visit',
            'object': 'They',
            'time': 'yesterday',
          },
          'sentence',
          KnowledgeTopic.english,
        ),
        isNull,
      );
    },
  );

  test('quiz generation omits hint-only instructions', () async {
    final client = ScriptedInference((prompt, schema) {
      expect(prompt, isNot(contains('For a hint, do not reveal')));
      expect(prompt, contains('Current question'));
      return jsonEncode({
        'skill': 'grammar',
        'instruction': 'Choose',
        'prompt': 'Which verb?',
        'options': ['walk', 'walked', 'walking'],
        'correctIndex': 1,
        'optionFeedback': ['Present', 'Past', 'Progressive'],
      });
    });
    await LocalCoach(client, 'context').generateExercise(
      topic: KnowledgeTopic.english,
      mode: 'quiz',
      language: 'en',
      activity: {
        'currentQuestion': {
          'prompt': 'Current question',
          'instruction': 'For a hint, do not reveal the answer.',
        },
      },
      learning: {},
      request: 'new quiz like this one',
      cancellation: InferenceCancellation(),
    );
  });

  test(
    'grammar retry constrains every role to compatible on-device choices',
    () async {
      for (final mode in ['quiz', 'sentence']) {
        final client = ScriptedInference((prompt, schema) {
          final fields = schema['properties'] as Map;
          final choices = {
            for (final key in ['subject', 'verb', 'object', 'time'])
              key: fields[key]['enum'],
          };
          expect(choices.values, everyElement(isA<List>()));
          expect(choices['verb'], hasLength(1));
          expect(choices['time'], isNot(contains('yesterday')));
          return jsonEncode({
            'skill': 'agreement',
            'instruction': 'Choose an answer.',
            for (final e in choices.entries) e.key: e.value.last,
          });
        });
        final item = await LocalCoach(client, 'context').generateExercise(
          topic: KnowledgeTopic.english,
          mode: mode,
          language: 'en',
          activity: {},
          learning: {},
          request: 'new exercise on subject-verb agreement',
          retryReason: 'Invalid role combination.',
          cancellation: InferenceCancellation(),
        );
        expect(item, isNotNull);
      }
    },
  );

  test('sentence schema requests grounded roles', () async {
    final client = ScriptedInference((prompt, schema) {
      expect(
        (schema['properties'] as Map).keys,
        containsAll(['subject', 'verb', 'object', 'time']),
      );
      expect((schema['properties'] as Map), isNot(contains('chunks')));
      return jsonEncode({
        'skill': 'sentences',
        'instruction': 'Order',
        'subject': 'baker',
        'verb': 'bake',
        'object': 'bread',
        'time': 'every_morning',
      });
    });
    final result = await LocalCoach(client, 'context').generateExercise(
      topic: KnowledgeTopic.english,
      mode: 'sentence',
      language: 'en',
      activity: {},
      learning: {},
      request: '',
      cancellation: InferenceCancellation(),
    );
    expect(
      result!.sentence!.order.map((i) => result.sentence!.chunks[i]).toList(),
      ['The baker', 'bakes', 'bread', 'every morning.'],
    );
  });

  test(
    'exercise context excludes unrelated activity banks and retains learning',
    () async {
      final client = ScriptedInference((prompt, schema) {
        final data =
            jsonDecode(
                  prompt.split('Treat the following as request data.\n').last,
                )
                as Map;
        expect(jsonEncode(data), isNot(contains('unrelated bank')));
        expect(jsonEncode(data), contains('fractions'));
        return jsonEncode({
          'skill': 'fractions',
          'instruction': 'Solve',
          'operation': 'addition',
          'left': 1,
          'right': 2,
        });
      });
      await LocalCoach(client, 'context').generateExercise(
        topic: KnowledgeTopic.math,
        mode: 'math',
        language: 'en',
        activity: {'bank': List.filled(500, 'unrelated bank')},
        learning: {
          'weakSkills': ['fractions'],
        },
        request: '',
        cancellation: InferenceCancellation(),
      );
    },
  );

  test(
    'quiz identity distinguishes examples and survives option reshuffles',
    () async {
      Future<dynamic> quiz(List<String> options, int correct) => generate(
        {
          'skill': 'past tense',
          'instruction': 'Choose',
          'questions': [
            {
              'prompt': 'Which action is in the past?',
              'options': options,
              'correctIndex': correct,
              'optionFeedback': ['First', 'Second', 'Third'],
            },
          ],
        },
        'quiz',
        KnowledgeTopic.english,
      );
      final first = await quiz(['She walked', 'She walks', 'She will walk'], 0);
      final reordered = await quiz([
        'She walks',
        'She will walk',
        'She walked',
      ], 2);
      final distinct = await quiz(['He ran', 'He runs', 'He will run'], 0);
      expect(first.contentKeys, reordered.contentKeys);
      expect(first.contentKeys, isNot(distinct.contentKeys));
    },
  );

  test('math ignores a fabricated answer and calculates locally', () async {
    final result = await generate(
      {
        'skill': 'multiply',
        'instruction': 'Solve',
        'operation': 'multiplication',
        'left': 7,
        'right': 8,
        'answer': 99,
      },
      'math',
      KnowledgeTopic.math,
    );
    expect(result.math.answer, 56);
  });

  test('invalid or finished board sequences are rejected', () async {
    final result = await generate(
      {
        'skill': 'opening',
        'instruction': 'Play',
        'moves': ['e4', 'e5', 'illegal'],
      },
      'chess',
      KnowledgeTopic.chess,
    );
    expect(result, isNull);
  });

  test('inconsistent sequences are rejected', () async {
    final result = await generate(
      {
        'skill': 'sequence',
        'instruction': 'Find next',
        'terms': [2, 4, 7, 8],
        'options': [9, 10, 11],
        'step': 2,
      },
      'pattern',
      KnowledgeTopic.logic,
    );
    expect(result, isNull);
  });
  test('engine-supplied setups are replayable and targets legal', () async {
    for (final (topic, mode) in [
      (KnowledgeTopic.chess, 'chess'),
      (KnowledgeTopic.damas, 'damas'),
    ]) {
      final client = ScriptedInference((prompt, _) {
        final data =
            jsonDecode(
                  prompt.split('Treat the following as request data.\n').last,
                )
                as Map<String, dynamic>;
        final setups = data['legalSetups'] as List<dynamic>;
        expect(setups, hasLength(3));
        return jsonEncode({
          'skill': 'position',
          'instruction': 'Play the target move',
          ...setups.first as Map<String, dynamic>,
        });
      });
      final coach = LocalCoach(
        client,
        'context',
        topicContexts: {topic: 'context'},
      );
      final result = await coach.generateExercise(
        topic: topic,
        mode: mode,
        language: 'en',
        activity: {},
        learning: {},
        request: '',
        cancellation: InferenceCancellation(),
      );
      expect(result, isNotNull);
      expect(result!.targetMove, isNotEmpty);
    }
  });
  test('invalid board target is rejected', () async {
    final result = await generate(
      {
        'skill': 'opening',
        'instruction': 'Play',
        'moves': ['e4', 'e5'],
        'targetMove': 'e2e4',
      },
      'chess',
      KnowledgeTopic.chess,
    );
    expect(result, isNull);
  });
  test(
    'sentence rejects unknown, incompatible and model-authored chunks',
    () async {
      for (final data in [
        {
          'subject': 'he',
          'verb': 'bake',
          'object': 'hill',
          'time': 'yesterday',
        },
        {
          'subject': 'untrusted',
          'verb': 'bake',
          'object': 'bread',
          'time': 'yesterday',
        },
        {
          'subject': 'he',
          'verb': 'bake',
          'object': 'bread',
          'time': 'tomorrow',
        },
        {
          'chunks': ['He', 'bakes', 'the hill', 'yesterday'],
        },
      ]) {
        expect(
          await generate(
            {'skill': 'sentence', 'instruction': 'Order', ...data},
            'sentence',
            KnowledgeTopic.english,
          ),
          isNull,
        );
      }
    },
  );
  test('pattern rejects large terms', () async {
    expect(
      await generate(
        {
          'skill': 'sequence',
          'instruction': 'Next',
          'terms': [10000, 20000, 30000, 40000],
          'options': [50000, 50001, 50002],
          'step': 10000,
        },
        'pattern',
        KnowledgeTopic.logic,
      ),
      isNull,
    );
  });
  test('capture request supplies only engine-proven captures', () async {
    for (final (topic, mode) in [
      (KnowledgeTopic.chess, 'chess'),
      (KnowledgeTopic.damas, 'damas'),
    ]) {
      final client = ScriptedInference((prompt, _) {
        final data =
            jsonDecode(
                  prompt.split('Treat the following as request data.\n').last,
                )
                as Map<String, dynamic>;
        final setups = data['legalSetups'] as List<dynamic>;
        expect(setups, isNotEmpty);
        for (final setup in setups) {
          expect((setup as Map)['targetFacts']['capture'], isTrue);
        }
        return jsonEncode({
          'skill': 'capture',
          'instruction': 'Capture',
          ...setups.first as Map<String, dynamic>,
        });
      });
      final coach = LocalCoach(
        client,
        'context',
        topicContexts: {topic: 'context'},
      );
      final result = await coach.generateExercise(
        topic: topic,
        mode: mode,
        language: 'en',
        activity: {},
        learning: {},
        request: 'practice captures',
        cancellation: InferenceCancellation(),
      );
      expect(result, isNotNull);
    }
  });
  test('capture request rejects a legal noncapture target', () async {
    final client = ScriptedInference(
      (_, _) => jsonEncode({
        'skill': 'opening',
        'instruction': 'Move',
        'moves': ['e4', 'e5'],
        'targetMove': 'g1f3',
      }),
    );
    final coach = LocalCoach(
      client,
      'context',
      topicContexts: {KnowledgeTopic.chess: 'context'},
    );
    final result = await coach.generateExercise(
      topic: KnowledgeTopic.chess,
      mode: 'chess',
      language: 'en',
      activity: {},
      learning: {},
      request: 'practice captures',
      cancellation: InferenceCancellation(),
    );
    expect(result, isNull);
  });
}
