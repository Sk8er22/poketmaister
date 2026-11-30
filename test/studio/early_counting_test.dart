import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/verified_practice.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';

void main() {
  test('early math uses countable groups across fresh verified examples', () {
    for (final skill
        in learningPath(KnowledgeTopic.math, TrailBand.early).where(
          (skill) => {
            'addition',
            'subtraction',
            'multiplication',
          }.contains(skill.family),
        )) {
      final seen = <String>{};
      for (var i = 0; i < 6; i++) {
        final item = verifiedPracticeExercise(
          topic: KnowledgeTopic.math,
          mode: skill.mode,
          focus: skill.family,
          band: TrailBand.early,
          language: 'English',
          recentFamilies: const [],
          canOffer: (item) => !seen.contains(item.fingerprint),
        )!;
        final problem = item.math!;
        expect(problem.left, inInclusiveRange(1, 10));
        expect(problem.right, inInclusiveRange(1, 5));
        expect(problem.answer, inInclusiveRange(0, 10));
        seen.add(item.fingerprint);
      }
    }
  });
  test('older learners begin division with a two-digit quotient', () {
    final first = learningPath(
      KnowledgeTopic.math,
      TrailBand.older,
    ).firstWhere((skill) => skill.family == 'division');
    final item = verifiedPracticeExercise(
      topic: KnowledgeTopic.math,
      mode: first.mode,
      focus: first.family,
      band: TrailBand.older,
      language: 'English',
      recentFamilies: const [],
      canOffer: (_) => true,
    )!;
    expect(item.math!.operation.name, 'division');
    expect(item.math!.answer, greaterThanOrEqualTo(12));
    expect(item.math!.left, item.math!.answer * item.math!.right);
  });
}
