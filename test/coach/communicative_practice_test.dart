import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';

import '../support/scripted_inference.dart';

void main() {
  test('requested communicative goals survive invalid model output', () async {
    final coach = LocalCoach(ScriptedInference((_, _) => '{}'), 'English');
    for (final (request, family) in [
      ('ask questions about yesterday', 'english_past_question'),
      ('make a polite request', 'english_polite_request'),
    ]) {
      final exercise = await coach.generateExercise(
        topic: KnowledgeTopic.english,
        mode: 'sentence',
        language: 'English',
        activity: {},
        learning: {},
        request: request,
        cancellation: InferenceCancellation(),
      );
      expect(exercise, isNotNull);
      expect(exercise!.practiceFamily, family);
      final sentence = exercise.sentence!;
      final answer = formatSentence(sentence, sentence.order);
      expect(answer, endsWith('?'));
      expect(
        answer,
        family == 'english_past_question'
            ? matches(RegExp(r'^Did .+ yesterday\?$'))
            : matches(RegExp(r'^Could you .+ please\?$')),
      );
      for (final order in sentenceAcceptedOrders(sentence)) {
        expect(sentenceOrderIsCorrect(sentence, order), isTrue);
      }
      if (family == 'english_polite_request') {
        expect(sentenceAcceptedOrders(sentence), hasLength(3));
      }
    }
  });
  test('local fallback rotates actions and filters used examples', () {
    final first = LocalCoach.localCommunicativeExercise(
      request: 'Practice english_polite_request',
      language: 'English',
    )!;
    final next = LocalCoach.localCommunicativeExercise(
      request: 'Practice english_polite_request',
      language: 'English',
      learning: {
        'englishPatterns': [
          {'verb': first.englishPattern!.verb, 'structure': 'polite_request'},
        ],
      },
      canOffer: (item) => item.fingerprint != first.fingerprint,
    )!;
    expect(next.englishPattern!.verb, isNot(first.englishPattern!.verb));
    final sentence = next.sentence!;
    final front = sentenceAcceptedOrders(sentence)[1];
    final response = formatSentence(sentence, front);
    expect(response, startsWith('Please, could you '));
    expect(sentenceOrderFromText(sentence, response), front);
    expect(
      sentenceOrderIsCorrect(sentence, [
        front[1],
        front[0],
        front[2],
        front[3],
      ]),
      isFalse,
    );
  });
  test(
    'offline English supports verified curriculum and rejects other topics',
    () {
      for (final goal in [
        'simple',
        'negative',
        'question',
        'progressive',
        'modal',
        'future',
      ]) {
        final item = LocalCoach.localEnglishExercise(
          mode: 'sentence',
          request: 'Practice $goal',
          language: 'English',
        );
        expect(item?.englishPattern?.structure, goal, reason: goal);
        expect(
          LocalCoach.supportsEnglishPractice('sentence', 'Practice $goal'),
          isTrue,
        );
      }
      for (final goal in [
        'simple',
        'negative',
        'progressive',
        'modal',
        'future',
        'article',
      ]) {
        final item = LocalCoach.localEnglishExercise(
          mode: 'quiz',
          request: 'Practice $goal',
          language: 'English',
        );
        expect(item?.englishPattern?.structure, goal, reason: goal);
        expect(item!.questions, isNotEmpty);
      }
      for (final goal in [
        'practice forming past-tense questions',
        'help me ask questions in English',
        'ask politely',
      ]) {
        expect(
          LocalCoach.localEnglishExercise(
            mode: 'sentence',
            request: goal,
            language: 'English',
          )?.sentence,
          isNotNull,
          reason: goal,
        );
      }
      expect(
        LocalCoach.localEnglishExercise(
          mode: 'sentence',
          request: 'phrasal verbs',
          language: 'English',
        ),
        isNull,
      );
      expect(
        LocalCoach.supportsEnglishPractice('quiz', 'phrasal verbs'),
        isFalse,
      );
      expect(
        LocalCoach.localEnglishExercise(
          mode: 'quiz',
          request: 'new exercise',
          language: 'English',
        ),
        isNotNull,
      );
      expect(
        LocalCoach.localEnglishExercise(
          mode: 'sentence',
          request: 'new exercise',
          language: 'English',
        ),
        isNotNull,
      );
    },
  );
  test('cycling focus builds riding practice in both paths', () async {
    expect(LocalCoach.supportsEnglishPractice('sentence', 'cycling'), isTrue);
    final local = LocalCoach.localEnglishExercise(
      mode: 'sentence',
      request: 'Give me a new sentence about cycling',
      language: 'English',
    )!;
    expect(local.englishPattern!.verb, 'ride');
    expect(local.sentence!.chunks.join(' '), contains('bike'));
    final model = ScriptedInference((_, schema) {
      return '{"skill":"English grammar","instruction":"Build the exercise.","subject":"you","verb":"ride","object":"bike","time":"yesterday"}';
    });
    final online = await LocalCoach(model, 'English').generateExercise(
      topic: KnowledgeTopic.english,
      mode: 'sentence',
      language: 'English',
      activity: {},
      learning: {},
      request: 'Give me a new sentence about cycling',
      cancellation: InferenceCancellation(),
    );
    expect(online?.englishPattern?.verb, 'ride');
    expect(online?.sentence?.chunks.join(' '), contains('bike'));
  });
  test(
    'review keys preserve past tense and reject wrong time in a past question',
    () {
      for (final structure in ['simple', 'negative']) {
        final first = LocalCoach.localEnglishExercise(
          mode: 'sentence',
          request: 'Practice past $structure',
          language: 'English',
        )!;
        final key = LocalCoach.englishReviewFocus(first);
        expect(key, 'past_$structure');
        final review = LocalCoach.localEnglishExercise(
          mode: 'sentence',
          request: 'Practice $key',
          language: 'English',
        )!;
        expect(review.englishPattern!.structure, structure);
        expect(
          review.sentence!.chunks.join(' '),
          matches(RegExp(r'yesterday|last week')),
        );
      }
      final question = LocalCoach.localCommunicativeExercise(
        request: 'english_past_question',
        language: 'English',
      )!.sentence!;
      final canonical = formatSentence(question, question.order);
      expect(
        sentenceOrderFromText(
          question,
          canonical.replaceFirst('yesterday', 'today'),
        ),
        isNull,
      );
      final inverted = [...question.order];
      final temp = inverted[0];
      inverted[0] = inverted[1];
      inverted[1] = temp;
      expect(sentenceOrderIsCorrect(question, inverted), isFalse);
    },
  );
  test('online past review rejects an out-of-scope present time', () async {
    final model = ScriptedInference((_, schema) {
      final fields = schema['properties'] as Map;
      return jsonEncode({
        for (final entry in fields.entries)
          entry.key: entry.key == 'time'
              ? 'today'
              : (entry.value['enum'] as List).first,
      });
    });
    final item = await LocalCoach(model, 'English').generateExercise(
      topic: KnowledgeTopic.english,
      mode: 'sentence',
      language: 'English',
      activity: {},
      learning: {},
      request: 'Practice past_negative',
      cancellation: InferenceCancellation(),
    );
    expect(item, isNull);
  });
}
