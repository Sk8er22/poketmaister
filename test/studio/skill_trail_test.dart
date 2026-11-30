import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/verified_practice.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';

void main() {
  test('every age band has a distinct starting skill for each subject', () {
    for (final topic in KnowledgeTopic.values) {
      final starts = <String>{};
      for (final band in TrailBand.values) {
        final skills = learningPath(topic, band);
        expect(skills.length, greaterThanOrEqualTo(2), reason: '$topic $band');
        expect(
          skills.map((skill) => skill.family).toSet().length,
          skills.length,
          reason: '$topic $band',
        );
        starts.add(skills.first.family);
      }
      expect(starts.length, TrailBand.values.length, reason: '$topic');
    }
  });

  test('every trail skill generates a matching verified exercise', () {
    for (final topic in KnowledgeTopic.values) {
      for (final band in TrailBand.values) {
        for (final skill in learningPath(topic, band)) {
          for (final language in ['en', 'es']) {
            final exercise = verifiedPracticeExercise(
              topic: topic,
              mode: skill.mode,
              focus: skill.family,
              recentFamilies: const [],
              language: language,
              canOffer: (_) => true,
            );
            final reason = '$topic $band ${skill.family} $language';
            expect(exercise, isNotNull, reason: reason);
            expect(exercise?.practiceFamily, skill.family, reason: reason);
            if (exercise == null) continue;
            final next = verifiedPracticeExercise(
              topic: topic,
              mode: skill.mode,
              focus: skill.family,
              recentFamilies: const [],
              language: language,
              canOffer: (candidate) =>
                  candidate.fingerprint != exercise.fingerprint,
            );
            expect(next, isNotNull, reason: 'Second exercise: $reason');
            expect(next?.practiceFamily, skill.family, reason: reason);
            expect(
              next?.fingerprint,
              isNot(exercise.fingerprint),
              reason: reason,
            );
            expect(
              skill.label(lookupStrings(Locale(language))),
              isNotEmpty,
              reason: reason,
            );
          }
        }
      }
    }
  });

  test('early language and discovery skills have three distinct examples', () {
    for (final topic in [
      KnowledgeTopic.english,
      KnowledgeTopic.logic,
      KnowledgeTopic.geography,
      KnowledgeTopic.physics,
    ]) {
      for (final skill in learningPath(topic, TrailBand.early).take(3)) {
        for (final language in ['en', 'es']) {
          final offered = <String>{};
          for (var index = 0; index < 3; index++) {
            final exercise = verifiedPracticeExercise(
              topic: topic,
              mode: skill.mode,
              focus: skill.family,
              recentFamilies: const [],
              language: language,
              canOffer: (candidate) => !offered.contains(candidate.fingerprint),
            );
            expect(
              exercise,
              isNotNull,
              reason: '$topic ${skill.family} $language example $index',
            );
            if (exercise == null) break;
            expect(exercise.practiceFamily, skill.family);
            expect(offered.add(exercise.fingerprint), isTrue);
          }
        }
      }
    }
  });
}
