import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';

const stockQuizReviewFamilies = <KnowledgeTopic, Set<String>>{
  KnowledgeTopic.english: {
    'english_colors',
    'english_animals',
    'english_greetings',
    'english_agreement',
    'english_opposites',
    'english_article',
    'english_past',
    'english_polite',
    'english_library',
    'english_price',
    'english_age',
  },
  KnowledgeTopic.logic: {
    'logic_simple_shapes',
    'logic_before_after',
    'logic_simple_patterns',
    'logic_disjunction',
    'logic_letters',
    'logic_doubling',
    'logic_shape',
    'logic_order',
  },
  KnowledgeTopic.geography: {
    'geography_land_water',
    'geography_map_pictures',
    'geography_near_far',
    'geography_ocean',
    'geography_capital',
    'geography_continent',
    'geography_contours',
    'geography_climate',
  },
  KnowledgeTopic.physics: {
    'physics_push_pull',
    'physics_falling',
    'physics_motion',
    'physics_gravity',
    'physics_force_unit',
    'physics_elastic',
    'physics_velocity',
    'physics_conduction',
    'physics_inertia',
  },
};

AuthoredExercise? stockQuizReview({
  required KnowledgeTopic topic,
  required String family,
  required String language,
  required bool Function(AuthoredExercise) canOffer,
}) {
  if (!(stockQuizReviewFamilies[topic]?.contains(family) ?? false)) return null;
  final s = lookupStrings(
    Locale(
      language.toLowerCase().startsWith('es') ||
              language.toLowerCase() == 'spanish'
          ? 'es'
          : 'en',
    ),
  );
  final data = switch (family) {
    'logic_simple_shapes' => s.stockReview_logic_simple_shapes,
    'logic_before_after' => s.stockReview_logic_before_after,
    'logic_simple_patterns' => s.stockReview_logic_simple_patterns,
    'geography_land_water' => s.stockReview_geography_land_water,
    'geography_map_pictures' => s.stockReview_geography_map_pictures,
    'geography_near_far' => s.stockReview_geography_near_far,
    'physics_push_pull' => s.stockReview_physics_push_pull,
    'physics_falling' => s.stockReview_physics_falling,
    'physics_motion' => s.stockReview_physics_motion,
    'english_colors' => s.stockReview_english_colors,
    'english_animals' => s.stockReview_english_animals,
    'english_greetings' => s.stockReview_english_greetings,
    'english_agreement' => s.stockReview_english_agreement,
    'english_opposites' => s.stockReview_english_opposites,
    'english_article' => s.stockReview_english_article,
    'english_past' => s.stockReview_english_past,
    'english_polite' => s.stockReview_english_polite,
    'english_library' => s.stockReview_english_library,
    'english_price' => s.stockReview_english_price,
    'english_age' => s.stockReview_english_age,

    'logic_disjunction' => s.stockReview_logic_disjunction,
    'logic_letters' => s.stockReview_logic_letters,
    'logic_doubling' => s.stockReview_logic_doubling,
    'logic_shape' => s.stockReview_logic_shape,
    'logic_order' => s.stockReview_logic_order,
    'geography_ocean' => s.stockReview_geography_ocean,
    'geography_capital' => s.stockReview_geography_capital,
    'geography_continent' => s.stockReview_geography_continent,
    'geography_contours' => s.stockReview_geography_contours,
    'geography_climate' => s.stockReview_geography_climate,
    'physics_gravity' => s.stockReview_physics_gravity,
    'physics_force_unit' => s.stockReview_physics_force_unit,
    'physics_elastic' => s.stockReview_physics_elastic,
    'physics_velocity' => s.stockReview_physics_velocity,
    'physics_conduction' => s.stockReview_physics_conduction,
    'physics_inertia' => s.stockReview_physics_inertia,
    _ => '',
  };
  final parts = data.split(' | ');
  if (parts.length < 5 ||
      parts.length % 5 != 0 ||
      parts.any((part) => part.trim().isEmpty)) {
    return null;
  }
  for (var index = 0; index < parts.length ~/ 5; index++) {
    final row = parts.skip(index * 5).take(5).toList();
    final options = row.sublist(1, 4);
    if (options.toSet().length != 3) continue;
    final key = 'stock-review:$family:${jsonEncode([row[0], options])}';
    var hash = 0;
    for (final rune in row[0].runes) {
      hash = (hash * 31 + rune) & 0x7fffffff;
    }
    final offset = hash % options.length;
    final rotated = [...options.skip(offset), ...options.take(offset)];
    final exercise = AuthoredExercise(
      skill: family,
      instruction: row[0],
      fingerprint: key,
      contentKeys: [key],
      practiceFamily: family,
      questions: [
        LessonQuestion(
          row[0],
          rotated,
          (options.length - offset) % options.length,
          row[4],
          optionFeedback: [row[4], row[4], row[4]],
        ),
      ],
    );
    if (canOffer(exercise)) return exercise;
  }
  return null;
}
