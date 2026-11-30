import 'dart:convert';

import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import '../support/scripted_inference.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/subject_quiz_variety.dart';

void main() {
  test('generic topics rotate families and validate every option', () {
    for (final topic in [
      KnowledgeTopic.physics,
      KnowledgeTopic.geography,
      KnowledgeTopic.logic,
    ]) {
      final recent = <String>[];
      for (var i = 0; i < 3; i++) {
        final family = plannedQuizFamily(topic, 'practice', recent)!;
        expect(recent, isNot(contains(family)));
        recent.add(family);
        for (final scenario in ['0', '1', '2']) {
          final exercise = buildSubjectQuiz(family, {
            'scenario': scenario,
            'a': 3,
            'b': 4,
          }, 'en')!;
          final q = exercise.questions.single;
          expect(q.options.toSet().length, 3);
          expect(List.generate(3, q.isCorrect).where((x) => x).length, 1);
          expect(q.optionFeedback, hasLength(3));
          expect(q.optionFeedback!.every((x) => x.isNotEmpty), isTrue);
        }
      }
    }
  });
  test('focus selects supported family and rejects unsupported requests', () {
    expect(
      plannedQuizFamily(KnowledgeTopic.physics, 'speed', []),
      'physics_speed',
    );
    expect(
      plannedQuizFamily(KnowledgeTopic.physics, 'quantum entanglement', []),
      isNull,
    );
    expect(
      buildSubjectQuiz('physics_speed', {
        'scenario': '0',
        'a': -1,
        'b': 0,
      }, 'en'),
      isNull,
    );
  });
  test('numeric answers are correct for every supported input', () {
    for (var a = 2; a <= 9; a++) {
      for (var b = 2; b <= 9; b++) {
        for (final entry in [
          ('physics_speed', '$a km/h'),
          ('physics_distance', '${a * b} m'),
          ('physics_force', '$a N'),
          ('geography_scale', '${a * b} km'),
          ('logic_pattern', '${a + 3 * b}'),
        ]) {
          final q = buildSubjectQuiz(entry.$1, {
            'scenario': '0',
            'a': a,
            'b': b,
          }, 'en')!.questions.single;
          final index = q.options.indexOf(entry.$2);
          expect(index, greaterThanOrEqualTo(0));
          expect(q.isCorrect(index), isTrue, reason: '${entry.$1}: $a $b');
          expect(q.options.toSet(), hasLength(3));
          for (var i = 0; i < 3; i++) {
            expect(q.optionFeedback![i], contains(q.options[i]));
          }
        }
      }
    }
  });
  test('qualitative parameters alter actual question content', () {
    for (final family in [
      'geography_direction',
      'geography_hemisphere',
      'logic_conditional',
      'logic_converse',
    ]) {
      final prompts = <String>{};
      final fingerprints = <String>{};
      for (final a in [2, 3, 4, 5]) {
        final e = buildSubjectQuiz(family, {
          'scenario': '0',
          'a': a,
          'b': 4,
        }, 'en')!;
        prompts.add(e.questions.single.prompt);
        fingerprints.add(e.fingerprint);
        expect(e.questions.single.prompt, isNot(contains('@')));
      }
      expect(prompts.length, 4, reason: family);
      expect(fingerprints.length, 4, reason: family);
    }
  });
  test('compass rotations and same-direction forces are computed', () {
    const names = ['north', 'east', 'south', 'west'];
    for (var a = 2; a <= 9; a++) {
      for (var b = 2; b <= 9; b++) {
        final direction = buildSubjectQuiz('geography_direction', {
          'scenario': '0',
          'a': a,
          'b': b,
        }, 'en')!.questions.single;
        final answer = names[(a % 4 + b % 3 + 1) % 4];
        expect(direction.isCorrect(direction.options.indexOf(answer)), isTrue);
        final force = buildSubjectQuiz('physics_force', {
          'scenario': '2',
          'a': a,
          'b': b,
        }, 'en')!.questions.single;
        expect(
          force.isCorrect(force.options.indexOf('${a + 2 * b} N')),
          isTrue,
        );
      }
    }
  });
  test('checked misses receive one review before rotation resumes', () {
    const miss = [
      {'skill': 'physics_speed', 'correct': false},
    ];
    expect(
      plannedQuizFamily(
        KnowledgeTopic.physics,
        'practice',
        ['physics_speed'],
        recentEvidence: miss,
        reviewMisses: true,
      ),
      'physics_speed',
    );
    expect(
      plannedQuizFamily(
        KnowledgeTopic.physics,
        'practice',
        ['physics_speed', 'physics_speed'],
        recentEvidence: miss,
        reviewMisses: true,
      ),
      'physics_distance',
    );
    expect(
      plannedQuizFamily(
        KnowledgeTopic.physics,
        'force',
        ['physics_speed'],
        recentEvidence: miss,
        reviewMisses: true,
      ),
      'physics_force',
    );
    expect(
      plannedQuizFamily(KnowledgeTopic.physics, 'physics_speed', []),
      'physics_speed',
    );
    expect(
      plannedQuizFamily(
        KnowledgeTopic.physics,
        'practice',
        ['physics_force'],
        recentEvidence: miss,
        reviewMisses: true,
      ),
      'physics_speed',
    );
    expect(
      plannedQuizFamily(
        KnowledgeTopic.physics,
        'practice',
        ['physics_speed'],
        recentEvidence: [
          {'skill': 'geography_scale', 'correct': false},
        ],
        reviewMisses: true,
      ),
      'physics_distance',
    );
    expect(
      plannedQuizFamily(
        KnowledgeTopic.physics,
        'practice',
        ['physics_speed'],
        recentEvidence: [
          {'skill': 'physics_speed', 'correct': true},
        ],
        reviewMisses: true,
      ),
      'physics_distance',
    );
  });
  test('coach reviews a checked miss once and honors declared focus', () async {
    final model = ScriptedInference((_, schema) {
      final properties = schema['properties'] as Map;
      final choice = (properties['choice'] as Map)['enum'] as List;
      return jsonEncode({'choice': choice.first});
    });
    final coach = LocalCoach(model, 'physics');
    Future<String?> generate(Map<String, Object?> learning) async =>
        (await coach.generateExercise(
          topic: KnowledgeTopic.physics,
          mode: 'quiz',
          language: 'English',
          activity: {'currentQuestion': 'STALE'},
          learning: learning,
          request: 'New exercise',
          cancellation: InferenceCancellation(),
        ))?.practiceFamily;
    final evidence = [
      {
        'skill': 'physics_speed',
        'correct': false,
        'prompt': 'PRIVATE_OLD_TEXT',
      },
      {'skill': 'geography_scale', 'correct': false},
    ];
    expect(
      await generate({
        'weakSkills': ['physics_speed'],
        'practiceFamilies': ['physics_speed'],
        'recentEvidence': evidence,
      }),
      'physics_speed',
    );
    expect(model.prompts.last, contains('physics_speed'));
    expect(model.prompts.last, contains('recentEvidence'));
    expect(model.prompts.last, isNot(contains('PRIVATE_OLD_TEXT')));
    expect(model.prompts.last, isNot(contains('geography_scale')));
    expect(
      await generate({
        'weakSkills': ['physics_speed'],
        'practiceFamilies': ['physics_speed', 'physics_speed'],
        'recentEvidence': evidence,
      }),
      'physics_distance',
    );
    expect(
      await generate({
        'preferences': ['force'],
        'declaredPreferences': ['force'],
        'practiceFamilies': ['physics_speed'],
        'recentEvidence': evidence,
      }),
      'physics_force',
    );
  });
}
