import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';

import '../support/scripted_inference.dart';

void main() {
  test('an independent Home question omits the previous lesson', () async {
    final model = ScriptedInference(
      (_, _) => '{"reply":"A bishop moves diagonally."}',
    );
    final coach = LocalCoach(model, 'Chess rules');
    for (final question in [
      'How does a bishop move?',
      'Say more about that.',
    ]) {
      await coach.personalize(
        language: 'English',
        request: question,
        current: const StudioPreferences(),
        recentChat: [],
        lessonHistory: [
          {'role': 'user', 'content': 'EARLIER_LESSON'},
          {'role': 'assistant', 'content': 'An earlier explanation.'},
        ],
      );
    }
    expect(model.prompts.first, isNot(contains('EARLIER_LESSON')));
    expect(model.prompts.last, contains('EARLIER_LESSON'));
  });

  test(
    'new exercise authoring separates study focus from last screen and unrelated mistakes',
    () async {
      final model = ScriptedInference((_, _) => '{}');
      await LocalCoach(model, 'English').generateExercise(
        topic: KnowledgeTopic.english,
        mode: 'quiz',
        language: 'English',
        activity: {
          'currentQuestion': {'prompt': 'OLDER_QUESTION'},
          'lastExercise': {'selected': 'OLDER_ANSWER'},
        },
        learning: {
          'preferences': ['vocabulary'],
          'weakSkills': ['past tense'],
          'recentEvidence': [
            {'skill': 'past tense', 'answer': 'UNRELATED_ATTEMPT'},
            {'skill': 'vocabulary', 'answer': 'RELEVANT_ATTEMPT'},
          ],
        },
        request: 'new quiz on vocabulary',
        cancellation: InferenceCancellation(),
      );
      final prompt = model.prompts.single;
      expect(prompt, isNot(contains('OLDER_QUESTION')));
      expect(prompt, isNot(contains('OLDER_ANSWER')));
      expect(prompt, isNot(contains('UNRELATED_ATTEMPT')));
      expect(prompt, contains('RELEVANT_ATTEMPT'));
    },
  );

  test(
    'a new English quiz uses an article weakness when there is no preference',
    () async {
      final model = ScriptedInference(
        (_, _) => jsonEncode({
          'skill': 'articles',
          'instruction': 'Choose',
          'subject': 'she',
          'verb': 'read',
          'object': 'book',
          'time': 'today',
        }),
      );
      final exercise = await LocalCoach(model, 'rules').generateExercise(
        topic: KnowledgeTopic.english,
        mode: 'quiz',
        request: 'New exercise',
        language: 'English',
        activity: {},
        learning: {
          'weakSkills': ['definite articles'],
        },
        cancellation: InferenceCancellation(),
      );
      expect(exercise?.questions.single.prompt, contains('same item'));
    },
  );

  test('lesson replies expose validated presentation fields only', () async {
    final model = ScriptedInference(
      (_, _) => jsonEncode({
        'reply': 'Try comparing the two cities.',
        'move': 'e2e4',
        'visual': 'chess',
        'highlight': 'invented',
        'practice': 'show',
      }),
    );
    final result =
        await LocalCoach(
          model,
          'rules',
          topicContexts: {KnowledgeTopic.geography: 'Geography'},
        ).adviseTopic(
          topic: KnowledgeTopic.geography,
          language: 'English',
          question: 'Tell me about the two cities.',
          position: {},
          recentChat: [],
          candidateMoves: {'e2e4'},
        );
    expect(result.move, isNull);
    expect(result.visual, isNull);
    expect(result.highlight, isNull);
    expect(result.showPractice, isFalse);
    expect(model.prompts.single, contains('reply is the tutor bubble'));
  });
}
