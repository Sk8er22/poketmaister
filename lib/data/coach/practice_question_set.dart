import 'dart:convert';

import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';

AuthoredExercise assemblePracticeQuestionSet(
  AuthoredExercise first, {
  required int count,
  required AuthoredExercise? Function(
    int index,
    bool Function(AuthoredExercise) canOffer,
  )
  requestNext,
}) {
  if (count <= first.questions.length || first.questions.isEmpty) return first;

  String identity(LessonQuestion question) {
    String normalize(String value) =>
        value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final options = question.options.map(normalize).toList()..sort();
    return jsonEncode([normalize(question.prompt), options]);
  }

  final questions = [...first.questions];
  final identities = questions.map(identity).toSet();
  final memoryKeys = <String>{first.fingerprint, ...first.contentKeys};
  final fingerprints = [first.fingerprint];
  final verbs = <String>{
    if (first.englishPattern case final pattern?)
      pattern.verb.toLowerCase().trim(),
  };

  bool canOffer(AuthoredExercise item) {
    final sameFamily =
        first.practiceFamily != null &&
        first.practiceFamily == item.practiceFamily;
    final sameStructure =
        first.englishPattern != null &&
        first.englishPattern?.structure == item.englishPattern?.structure;
    if ((item.skill != first.skill && !sameFamily && !sameStructure) ||
        item.practiceFamily != first.practiceFamily ||
        item.englishPattern?.structure != first.englishPattern?.structure ||
        item.questions.isEmpty ||
        questions.length + item.questions.length > count ||
        [item.fingerprint, ...item.contentKeys].any(memoryKeys.contains)) {
      return false;
    }
    final proposed = item.questions.map(identity).toList();
    return proposed.toSet().length == proposed.length &&
        !proposed.any(identities.contains);
  }

  while (questions.length < count) {
    bool freshVerb(AuthoredExercise item) =>
        canOffer(item) &&
        (item.englishPattern == null ||
            !verbs.contains(item.englishPattern!.verb.toLowerCase().trim()));
    final preferred = requestNext(questions.length, freshVerb);
    if (preferred != null && !freshVerb(preferred)) break;
    final next = preferred ?? requestNext(questions.length, canOffer);
    if (next == null || !canOffer(next)) break;
    questions.addAll(next.questions);
    identities.addAll(next.questions.map(identity));
    memoryKeys.addAll([next.fingerprint, ...next.contentKeys]);
    fingerprints.add(next.fingerprint);
    if (next.englishPattern case final pattern?) {
      verbs.add(pattern.verb.toLowerCase().trim());
    }
  }
  if (fingerprints.length == 1) return first;
  return AuthoredExercise(
    skill: first.skill,
    instruction: first.instruction,
    fingerprint: 'quiz-set:${jsonEncode(fingerprints)}',
    contentKeys: List.unmodifiable(memoryKeys),
    questions: List.unmodifiable(questions),
    practiceFamily: first.practiceFamily,
    englishPattern: first.englishPattern,
  );
}
