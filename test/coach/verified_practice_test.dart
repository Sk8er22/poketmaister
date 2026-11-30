import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/subject_quiz_variety.dart';
import 'package:poketmaister/data/coach/verified_practice.dart';

void main() {
  AuthoredExercise? build(
    KnowledgeTopic topic,
    String mode,
    String focus, {
    List<String> recent = const [],
    bool Function(AuthoredExercise)? allow,
    String language = 'en',
  }) => verifiedPracticeExercise(
    topic: topic,
    mode: mode,
    focus: focus,
    recentFamilies: recent,
    language: language,
    canOffer: allow ?? (_) => true,
  );

  test('requested numeric families are locally validated and rotated', () {
    final carry = build(KnowledgeTopic.math, 'math', 'addition with carrying')!;
    expect(carry.practiceFamily, 'addition_carry');
    expect(
      carry.math!.left % 10 + carry.math!.right % 10,
      greaterThanOrEqualTo(10),
    );
    final alternating = build(KnowledgeTopic.logic, 'pattern', 'alternating')!;
    expect(alternating.practiceFamily, 'alternating');
    final terms = alternating.pattern!.terms;
    expect(terms[1] - terms[0], terms[3] - terms[2]);
    expect(alternating.pattern!.step, terms[2] - terms[1]);
    expect(
      build(
        KnowledgeTopic.math,
        'math',
        '',
        recent: ['addition'],
      )!.practiceFamily,
      'subtraction',
    );
  });

  test('unknown specificity and unsupported mode fail closed', () {
    for (final (topic, mode, focus) in [
      (KnowledgeTopic.math, 'math', 'division with fractions'),
      (KnowledgeTopic.physics, 'quiz', 'quantum force'),
      (KnowledgeTopic.chess, 'chess', 'capture the queen'),
      (KnowledgeTopic.english, 'quiz', ''),
    ]) {
      expect(supportsVerifiedPractice(topic, mode, focus), isFalse);
      expect(build(topic, mode, focus), isNull);
    }
    expect(
      supportsVerifiedPractice(KnowledgeTopic.physics, 'quiz', 'force'),
      isTrue,
    );
  });

  test('subject quizzes honour family, language and candidate rejection', () {
    final exercise = build(
      KnowledgeTopic.physics,
      'quiz',
      'physics_force',
      language: 'es',
    )!;
    expect(exercise.practiceFamily, 'physics_force');
    expect(exercise.questions, isNotEmpty);
    expect(
      build(KnowledgeTopic.geography, 'quiz', 'scale', allow: (_) => false),
      isNull,
    );
    final first = build(KnowledgeTopic.geography, 'quiz', 'scale')!;
    final second = build(
      KnowledgeTopic.geography,
      'quiz',
      'scale',
      allow: (e) => e.fingerprint != first.fingerprint,
    )!;
    expect(second.fingerprint, isNot(first.fingerprint));
  });

  test('board candidate is legal, family-specific and can be declined', () {
    final board = build(KnowledgeTopic.chess, 'chess', 'capture')!;
    expect(board.practiceFamily, 'capture');
    expect(board.boardAcceptedMoves, contains(board.targetMove));
    expect(
      build(KnowledgeTopic.damas, 'damas', 'promotion')!.practiceFamily,
      'promotion',
    );
    expect(
      build(KnowledgeTopic.chess, 'chess', 'capture', allow: (_) => false),
      isNull,
    );
  });
  test(
    'net force reviews both directions and balance with verified feedback',
    () {
      expect(
        supportsVerifiedPractice(
          KnowledgeTopic.physics,
          'quiz',
          'physics_net_force',
        ),
        isTrue,
      );
      final expected = ['3 N left', '3 N right', '0 N (balanced)'];
      for (var scenario = 0; scenario < 3; scenario++) {
        final quiz = buildSubjectQuiz('physics_net_force', {
          'scenario': '$scenario',
          'a': 4,
          'b': 3,
        }, 'en')!;
        final question = quiz.questions.single;
        expect(question.options[question.correctIndex], expected[scenario]);
        expect(question.prompt, contains('←'));
        expect(question.prompt, contains('→'));
        for (var i = 0; i < question.options.length; i++) {
          expect(question.optionFeedback![i], contains(expected[scenario]));
          expect(question.optionFeedback![i], contains(question.options[i]));
        }
      }
      final generated = build(
        KnowledgeTopic.physics,
        'quiz',
        'physics_net_force',
      )!;
      expect(generated.practiceFamily, 'physics_net_force');
    },
  );
}
