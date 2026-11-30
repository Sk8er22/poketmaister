import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/numeric_practice_variety.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';
import 'package:poketmaister/data/math_practice/math_problem.dart';

String? stockQuizPracticeFamily(KnowledgeTopic topic, LessonQuestion question) {
  const families = <(KnowledgeTopic, int, int), String>{
    (KnowledgeTopic.english, 0, 0): 'english_agreement',
    (KnowledgeTopic.english, 0, 1): 'english_opposites',
    (KnowledgeTopic.english, 0, 2): 'english_article',
    (KnowledgeTopic.english, 0, 3): 'english_past',
    (KnowledgeTopic.english, 1, 0): 'english_polite',
    (KnowledgeTopic.english, 1, 1): 'english_library',
    (KnowledgeTopic.english, 1, 2): 'english_price',
    (KnowledgeTopic.english, 1, 3): 'english_age',
    (KnowledgeTopic.logic, 0, 0): 'logic_pattern',
    (KnowledgeTopic.logic, 0, 1): 'logic_conditional',
    (KnowledgeTopic.logic, 0, 2): 'logic_disjunction',
    (KnowledgeTopic.logic, 0, 3): 'logic_letters',
    (KnowledgeTopic.logic, 1, 1): 'logic_doubling',
    (KnowledgeTopic.logic, 1, 2): 'logic_shape',
    (KnowledgeTopic.logic, 1, 3): 'logic_order',
    (KnowledgeTopic.geography, 0, 0): 'geography_ocean',
    (KnowledgeTopic.geography, 0, 1): 'geography_capital',
    (KnowledgeTopic.geography, 0, 3): 'geography_continent',
    (KnowledgeTopic.geography, 1, 2): 'geography_contours',
    (KnowledgeTopic.geography, 1, 3): 'geography_climate',
    (KnowledgeTopic.physics, 0, 0): 'physics_gravity',
    (KnowledgeTopic.physics, 0, 1): 'physics_force_unit',
    (KnowledgeTopic.physics, 0, 3): 'physics_elastic',
    (KnowledgeTopic.physics, 1, 1): 'physics_velocity',
    (KnowledgeTopic.physics, 1, 2): 'physics_conduction',
    (KnowledgeTopic.physics, 1, 3): 'physics_inertia',
    (KnowledgeTopic.logic, 1, 0): 'logic_converse',
    (KnowledgeTopic.geography, 0, 2): 'geography_hemisphere',
    (KnowledgeTopic.geography, 1, 0): 'geography_scale',
    (KnowledgeTopic.geography, 1, 1): 'geography_hemisphere',
    (KnowledgeTopic.physics, 0, 2): 'physics_speed',
    (KnowledgeTopic.physics, 1, 0): 'physics_distance',
  };
  for (final entry in families.entries) {
    final (subject, round, index) = entry.key;
    if (subject != topic) continue;
    for (final language in const ['en', 'es']) {
      if (identical(
        lessonQuestions(topic, language, round: round)[index],
        question,
      )) {
        return entry.value;
      }
    }
  }
  return null;
}

String? mathMistakeFamily(MathProblem problem) {
  final left = problem.left;
  final right = problem.right;
  if (left < 0 || right < 0 || left > 10000 || right > 10000) return null;
  final expected = switch (problem.operation) {
    MathOperation.addition => left + right,
    MathOperation.subtraction => left - right,
    MathOperation.multiplication => left * right,
    MathOperation.division =>
      right == 0 || left % right != 0 ? null : left ~/ right,
  };
  if (expected == null || expected != problem.answer) return null;
  if (problem.operation == MathOperation.addition) {
    var a = left;
    var b = right;
    var carry = 0;
    while (a > 0 || b > 0) {
      carry = (a % 10 + b % 10 + carry) ~/ 10;
      if (carry > 0) return 'addition_carry';
      a ~/= 10;
      b ~/= 10;
    }
  }
  if (problem.operation == MathOperation.subtraction && left >= right) {
    var a = left;
    var b = right;
    while (a > 0 || b > 0) {
      if (a % 10 < b % 10) return 'subtraction_borrow';
      a ~/= 10;
      b ~/= 10;
    }
  }
  return problem.operation.name;
}

String? patternMistakeFamily(SequenceExercise pattern) {
  final roles = {
    'terms': pattern.terms,
    'options': pattern.options,
    'step': pattern.step,
  };
  for (final family in const [
    'ascending',
    'descending',
    'geometric',
    'alternating',
  ]) {
    if (numericFamilyMatches('pattern', family, roles)) return family;
  }
  return null;
}
