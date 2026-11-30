import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';

import '../support/scripted_inference.dart';

void main() {
  test('prefilter includes new activities and excludes educational help', () {
    expect(
      LocalCoach.mayRequestPractice(
        'I’m revising past tense. Could we do a few activities?',
      ),
      isTrue,
    );
    expect(
      LocalCoach.mayRequestPractice('Can you explain this exercise?'),
      isFalse,
    );
    expect(
      LocalCoach.mayRequestPractice('What is the past tense of go?'),
      isFalse,
    );
    expect(
      LocalCoach.mayRequestPractice('Why is my answer to the quiz wrong?'),
      isFalse,
    );
  });

  test(
    'interpretation accepts only grounded focus and allowed subject',
    () async {
      final response = <String, Object>{
        'action': 'create',
        'focus': 'past tense',
        'topic': 'english',
      };
      final inference = ScriptedInference((_, _) => jsonEncode(response));
      final coach = LocalCoach(inference, '');
      const input = 'I’m revising past tense. Could we do a few activities?';
      final result = await coach.interpretPracticeRequest(
        input,
        KnowledgeTopic.english,
        cancellation: InferenceCancellation(),
      );
      expect(result, (focus: 'past tense', topic: KnowledgeTopic.english));
      expect(inference.prompts.single, contains(input));
      response['focus'] = 'future tense';
      expect(
        await coach.interpretPracticeRequest(
          input,
          KnowledgeTopic.english,
          cancellation: InferenceCancellation(),
        ),
        isNull,
      );
      response['focus'] = 'ten';
      expect(
        await coach.interpretPracticeRequest(
          input,
          KnowledgeTopic.english,
          cancellation: InferenceCancellation(),
        ),
        isNull,
      );
      response['focus'] = 'past tense';
      response['topic'] = 'physics';
      expect(
        await coach.interpretPracticeRequest(
          input,
          KnowledgeTopic.english,
          cancellation: InferenceCancellation(),
        ),
        isNull,
      );
      response['topic'] = 'unknown';
      expect(
        await coach.interpretPracticeRequest(
          input,
          KnowledgeTopic.english,
          cancellation: InferenceCancellation(),
        ),
        isNull,
      );
      response['topic'] = 'english';
      response['action'] = 'none';
      expect(
        await coach.interpretPracticeRequest(
          input,
          KnowledgeTopic.english,
          cancellation: InferenceCancellation(),
        ),
        isNull,
      );
    },
  );

  test(
    'ordinary help never reaches model and malformed JSON fails closed',
    () async {
      final inference = ScriptedInference((_, _) => 'invalid');
      final coach = LocalCoach(inference, '');
      expect(
        await coach.interpretPracticeRequest(
          'Can you explain this exercise?',
          KnowledgeTopic.english,
          cancellation: InferenceCancellation(),
        ),
        isNull,
      );
      expect(inference.prompts, isEmpty);
      expect(
        await coach.interpretPracticeRequest(
          'Could we do activities about physics?',
          KnowledgeTopic.english,
          cancellation: InferenceCancellation(),
        ),
        isNull,
      );
    },
  );
}
