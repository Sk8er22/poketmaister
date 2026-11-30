import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/verified_practice.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';

void main() {
  test('all paths provide distinct verified examples in both languages', () {
    for (final topic in KnowledgeTopic.values) {
      for (final band in TrailBand.values) {
        final path = learningPath(topic, band);
        expect(path.map((skill) => skill.family).toSet().length, path.length);
        for (final skill in path) {
          for (final language in ['en', 'es']) {
            final offered = <String>{};
            for (var i = 0; i < 2; i++) {
              final exercise = verifiedPracticeExercise(
                topic: topic,
                mode: skill.mode,
                focus: skill.family,
                band: band,
                recentFamilies: const [],
                language: language,
                canOffer: (candidate) =>
                    !offered.contains(candidate.fingerprint),
              );
              expect(
                exercise,
                isNotNull,
                reason: '$topic $band ${skill.family} $language',
              );
              if (exercise == null) continue;
              expect(exercise.practiceFamily, skill.family);
              expect(offered.add(exercise.fingerprint), isTrue);
            }
          }
        }
      }
    }
  });

  test('each subject progresses past three learned skills', () {
    for (final topic in KnowledgeTopic.values) {
      final memory = StudyMemory();
      final progress = LearningPathProgress(topic, TrailBand.early, memory);
      expect(progress.skills.length, greaterThan(3), reason: '$topic');
      for (var i = 0; i < 3; i++) {
        final skill = progress.current!;
        expect(progress.currentExamples, 0);
        // Incorrect responses do not record a demonstration.
        expect(progress.current?.family, skill.family);
        memory.recordSkillDemonstration(skill.family, 'example one');
        memory.recordSkillDemonstration(skill.family, 'example one');
        expect(progress.currentExamples, 1);
        expect(progress.current?.family, skill.family);
        memory.recordSkillDemonstration(skill.family, 'example two');
        expect(progress.learnedCount, i + 1);
      }
      expect(progress.current?.family, progress.skills[3].family);
      final restored = LearningPathProgress(
        topic,
        TrailBand.early,
        StudyMemory.deserialize(memory.serialize()),
      );
      expect(restored.current?.family, progress.current?.family);
      expect(restored.learnedCount, 3);
    }
  });
}
