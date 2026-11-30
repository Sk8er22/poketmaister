import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/lesson_practice/generated_lesson.dart';

void main() {
  final topics = KnowledgeTopic.values.where((t) => t.usesLessonPractice);
  test('all supported subjects expose distinct valid families', () {
    for (final topic in KnowledgeTopic.values) {
      final families = lessonExerciseFamilies(topic);
      if (topic.usesLessonPractice) {
        expect(families.length, greaterThanOrEqualTo(2), reason: topic.name);
        expect(families.toSet(), hasLength(families.length));
      } else {
        expect(families, isEmpty);
        expect(buildLessonRound(topic, 'en', 'unknown', 0), isEmpty);
      }
    }
  });

  test(
    'rounds are deterministic, varied and well formed in both languages',
    () {
      for (final topic in topics) {
        for (final family in lessonExerciseFamilies(topic)) {
          for (final language in ['en', 'es']) {
            for (final seed in [
              0,
              1,
              -1,
              -9007199254740991,
              9007199254740991,
            ]) {
              final questions = buildLessonRound(topic, language, family, seed);
              final repeat = buildLessonRound(topic, language, family, seed);
              expect(questions, hasLength(4));
              expect(questions.map((q) => q.prompt).toSet(), hasLength(4));
              for (var i = 0; i < questions.length; i++) {
                final q = questions[i];
                expect(q.prompt, repeat[i].prompt);
                expect(q.options, repeat[i].options);
                expect(q.explanation, isNotEmpty);
                expect(q.options, hasLength(3));
                expect(q.options.toSet(), hasLength(3));
                expect(
                  q.correctIndex,
                  inInclusiveRange(0, q.options.length - 1),
                );
              }
            }
            final a = buildLessonRound(
              topic,
              language,
              family,
              0,
            ).map((q) => q.prompt).toSet();
            final b = buildLessonRound(
              topic,
              language,
              family,
              1,
            ).map((q) => q.prompt).toSet();
            expect(
              a.difference(b).length,
              greaterThanOrEqualTo(2),
              reason: '$topic $family $language',
            );
          }
        }
        expect(buildLessonRound(topic, 'en', 'unknown', 0), isEmpty);
      }
    },
  );

  test('map questions use the scale shown in each exercise', () {
    for (final seed in [1, 47, 8472]) {
      for (final question in buildLessonRound(
        KnowledgeTopic.geography,
        'en',
        'mapScale',
        seed,
      )) {
        final numbers = RegExp(r'\d+')
            .allMatches(question.prompt)
            .map((match) => int.parse(match[0]!))
            .toList();
        expect(
          question.options[question.correctIndex],
          '${numbers[1] * numbers[2]}',
        );
      }
    }
  });

  test('numeric answers and explanations match their generated operands', () {
    for (final seed in [-100, -1, 0, 1, 100, 5678]) {
      for (final family in lessonExerciseFamilies(KnowledgeTopic.physics)) {
        for (final q in buildLessonRound(
          KnowledgeTopic.physics,
          'en',
          family,
          seed,
        )) {
          final values = RegExp(
            r'\d+',
          ).allMatches(q.prompt).map((m) => int.parse(m.group(0)!)).toList();
          final expected = values[0] * values[1];
          expect(q.options[q.correctIndex], '$expected');
          expect(q.explanation, contains('= $expected'));
        }
      }
      for (final q in buildLessonRound(
        KnowledgeTopic.logic,
        'en',
        'sequences',
        seed,
      )) {
        final values = RegExp(
          r'\d+',
        ).allMatches(q.prompt).map((m) => int.parse(m.group(0)!)).toList();
        final expected = values[2] + values[1] - values[0];
        expect(q.options[q.correctIndex], '$expected');
        expect(q.explanation, contains('= $expected'));
      }
    }
  });
}
