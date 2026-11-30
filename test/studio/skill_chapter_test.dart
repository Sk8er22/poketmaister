import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/skill_chapter.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';

void main() {
  test('every curriculum skill has a rule and worked example', () {
    final strings = lookupStrings(const Locale('en'));
    for (final topic in KnowledgeTopic.values) {
      for (final band in TrailBand.values) {
        for (final skill in learningPath(topic, band)) {
          final chapter = chapterFor(topic, skill, strings);
          final reason = '$topic $band ${skill.family}';
          expect(chapter.explanation.trim(), isNotEmpty, reason: reason);
          expect(chapter.example.trim(), isNotEmpty, reason: reason);
          expect(chapter.example, isNot(chapter.explanation), reason: reason);
        }
      }
    }
  });

  test('capture chapters respect the subject and reject mismatches', () {
    final strings = lookupStrings(const Locale('en'));
    const skill = TrailSkill('capture', 'chess');
    final chess = chapterFor(KnowledgeTopic.chess, skill, strings);
    final damas = chapterFor(KnowledgeTopic.damas, skill, strings);
    expect(chess.explanation, contains('chess'));
    expect(damas.explanation, contains('jumping'));
    expect(chess.example, isNot(damas.example));
    expect(
      () => chapterFor(KnowledgeTopic.math, skill, strings),
      throwsStateError,
    );
  });
}
