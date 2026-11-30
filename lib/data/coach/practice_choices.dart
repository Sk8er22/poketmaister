import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/data/coach/numeric_practice_variety.dart';
import 'package:poketmaister/data/coach/subject_quiz_variety.dart';

String? missedPracticeFamily(List<String> recent, Object? evidence) {
  if (recent.isEmpty || evidence is! List) return null;
  final last = evidence.whereType<Map>().lastOrNull;
  if (last?['correct'] != false || last?['skill'] != recent.last) return null;
  if (recent.length > 1 && recent[recent.length - 2] == recent.last) {
    return null;
  }
  return recent.last;
}

// Construct fresh, already-gradable combinations before asking the local model.
// Chrome can reliably constrain a string choice even when numeric bounds fail.
Map<String, AuthoredExercise> practiceChoices({
  required KnowledgeTopic topic,
  required String mode,
  required String family,
  required String language,
  required String instruction,
  TrailBand? band,
  required bool Function(AuthoredExercise)? canOffer,
}) {
  final pattern = mode == 'pattern';
  final math = mode == 'math';
  final scenarios = pattern || math ? [family] : ['0', '1', '2'];
  final bounds = switch ((mode, band, family)) {
    ('math', TrailBand.early, 'addition' || 'subtraction') => (
      minA: 1,
      maxA: 5,
      minB: 1,
      maxB: 5,
    ),
    ('math', TrailBand.early, 'multiplication') => (
      minA: 1,
      maxA: 3,
      minB: 1,
      maxB: 3,
    ),
    ('math', TrailBand.older, _) => (minA: 12, maxA: 30, minB: 4, maxB: 9),
    ('math', _, _) => (minA: 2, maxA: 18, minB: 2, maxB: 9),
    ('pattern', _, 'geometric') => (minA: 1, maxA: 8, minB: 2, maxB: 3),
    ('pattern', _, _) => (minA: 1, maxA: 20, minB: 2, maxB: 6),
    _ => (minA: 2, maxA: 9, minB: 2, maxB: 9),
  };
  final parameters = [
    for (final scenario in scenarios)
      for (var a = bounds.minA; a <= bounds.maxA; a++)
        for (var b = bounds.minB; b <= bounds.maxB; b++)
          (scenario: scenario, a: a, b: b),
  ]..shuffle();
  final choices = <String, AuthoredExercise>{};
  final seen = <String>{};
  for (final p in parameters) {
    final args = {'scenario': p.scenario, 'a': p.a, 'b': p.b};
    AuthoredExercise? exercise;
    if (pattern || math) {
      final op = family.split('_').first;
      final result = pattern
          ? expandPatternParameters(family, args)
          : {
              'operation': op,
              'left': switch (op) {
                'division' => p.a * p.b,
                'subtraction' => p.a + p.b,
                _ => p.a,
              },
              'right': p.b,
            };
      if (result == null || !numericFamilyMatches(mode, family, result)) {
        continue;
      }
      exercise = AuthoredExercise.parse(topic, mode, {
        ...result,
        'skill': family,
        'instruction': instruction,
      }, practiceFamily: family);
    } else {
      exercise = buildSubjectQuiz(family, args, language);
    }
    if (exercise == null ||
        !seen.add(exercise.fingerprint) ||
        (canOffer != null && !canOffer(exercise))) {
      continue;
    }
    choices['${p.scenario}:${p.a}:${p.b}'] = exercise;
    if (choices.length == 6) break;
  }
  return choices;
}
