import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';

class SkillChapter {
  const SkillChapter({required this.explanation, required this.example});

  final String explanation;
  final String example;
}

SkillChapter chapterFor(KnowledgeTopic topic, TrailSkill skill, Strings s) =>
    switch ((topic, skill.family)) {
      (KnowledgeTopic.chess, 'development') => SkillChapter(
        explanation: s.chapter_chess_developmentExplanation,
        example: s.chapter_chess_developmentExample,
      ),
      (KnowledgeTopic.chess, 'capture') => SkillChapter(
        explanation: s.chapter_chess_captureExplanation,
        example: s.chapter_chess_captureExample,
      ),
      (KnowledgeTopic.chess, 'check') => SkillChapter(
        explanation: s.chapter_chess_checkExplanation,
        example: s.chapter_chess_checkExample,
      ),
      (KnowledgeTopic.chess, 'evasion') => SkillChapter(
        explanation: s.chapter_chess_evasionExplanation,
        example: s.chapter_chess_evasionExample,
      ),
      (KnowledgeTopic.damas, 'quiet') => SkillChapter(
        explanation: s.chapter_damas_quietExplanation,
        example: s.chapter_damas_quietExample,
      ),
      (KnowledgeTopic.damas, 'capture') => SkillChapter(
        explanation: s.chapter_damas_captureExplanation,
        example: s.chapter_damas_captureExample,
      ),
      (KnowledgeTopic.damas, 'central') => SkillChapter(
        explanation: s.chapter_damas_centralExplanation,
        example: s.chapter_damas_centralExample,
      ),
      (KnowledgeTopic.damas, 'promotion') => SkillChapter(
        explanation: s.chapter_damas_promotionExplanation,
        example: s.chapter_damas_promotionExample,
      ),
      (KnowledgeTopic.math, 'addition') => SkillChapter(
        explanation: s.chapter_math_additionExplanation,
        example: s.chapter_math_additionExample,
      ),
      (KnowledgeTopic.math, 'subtraction') => SkillChapter(
        explanation: s.chapter_math_subtractionExplanation,
        example: s.chapter_math_subtractionExample,
      ),
      (KnowledgeTopic.math, 'addition_carry') => SkillChapter(
        explanation: s.chapter_math_addition_carryExplanation,
        example: s.chapter_math_addition_carryExample,
      ),
      (KnowledgeTopic.math, 'subtraction_borrow') => SkillChapter(
        explanation: s.chapter_math_subtraction_borrowExplanation,
        example: s.chapter_math_subtraction_borrowExample,
      ),
      (KnowledgeTopic.math, 'multiplication') => SkillChapter(
        explanation: s.chapter_math_multiplicationExplanation,
        example: s.chapter_math_multiplicationExample,
      ),
      (KnowledgeTopic.math, 'division') => SkillChapter(
        explanation: s.chapter_math_divisionExplanation,
        example: s.chapter_math_divisionExample,
      ),
      (KnowledgeTopic.english, 'english_colors') => SkillChapter(
        explanation: s.chapter_english_english_colorsExplanation,
        example: s.chapter_english_english_colorsExample,
      ),
      (KnowledgeTopic.english, 'english_animals') => SkillChapter(
        explanation: s.chapter_english_english_animalsExplanation,
        example: s.chapter_english_english_animalsExample,
      ),
      (KnowledgeTopic.english, 'english_greetings') => SkillChapter(
        explanation: s.chapter_english_english_greetingsExplanation,
        example: s.chapter_english_english_greetingsExample,
      ),
      (KnowledgeTopic.english, 'english_article') => SkillChapter(
        explanation: s.chapter_english_english_articleExplanation,
        example: s.chapter_english_english_articleExample,
      ),
      (KnowledgeTopic.english, 'english_agreement') => SkillChapter(
        explanation: s.chapter_english_english_agreementExplanation,
        example: s.chapter_english_english_agreementExample,
      ),
      (KnowledgeTopic.english, 'english_past') => SkillChapter(
        explanation: s.chapter_english_english_pastExplanation,
        example: s.chapter_english_english_pastExample,
      ),
      (KnowledgeTopic.english, 'english_polite') => SkillChapter(
        explanation: s.chapter_english_english_politeExplanation,
        example: s.chapter_english_english_politeExample,
      ),
      (KnowledgeTopic.english, 'english_price') => SkillChapter(
        explanation: s.chapter_english_english_priceExplanation,
        example: s.chapter_english_english_priceExample,
      ),
      (KnowledgeTopic.logic, 'logic_simple_shapes') => SkillChapter(
        explanation: s.chapter_logic_logic_simple_shapesExplanation,
        example: s.chapter_logic_logic_simple_shapesExample,
      ),
      (KnowledgeTopic.logic, 'logic_before_after') => SkillChapter(
        explanation: s.chapter_logic_logic_before_afterExplanation,
        example: s.chapter_logic_logic_before_afterExample,
      ),
      (KnowledgeTopic.logic, 'logic_simple_patterns') => SkillChapter(
        explanation: s.chapter_logic_logic_simple_patternsExplanation,
        example: s.chapter_logic_logic_simple_patternsExample,
      ),
      (KnowledgeTopic.logic, 'logic_letters') => SkillChapter(
        explanation: s.chapter_logic_logic_lettersExplanation,
        example: s.chapter_logic_logic_lettersExample,
      ),
      (KnowledgeTopic.logic, 'logic_doubling') => SkillChapter(
        explanation: s.chapter_logic_logic_doublingExplanation,
        example: s.chapter_logic_logic_doublingExample,
      ),
      (KnowledgeTopic.logic, 'logic_pattern') => SkillChapter(
        explanation: s.chapter_logic_logic_patternExplanation,
        example: s.chapter_logic_logic_patternExample,
      ),
      (KnowledgeTopic.logic, 'logic_conditional') => SkillChapter(
        explanation: s.chapter_logic_logic_conditionalExplanation,
        example: s.chapter_logic_logic_conditionalExample,
      ),
      (KnowledgeTopic.logic, 'logic_converse') => SkillChapter(
        explanation: s.chapter_logic_logic_converseExplanation,
        example: s.chapter_logic_logic_converseExample,
      ),
      (KnowledgeTopic.logic, 'logic_disjunction') => SkillChapter(
        explanation: s.chapter_logic_logic_disjunctionExplanation,
        example: s.chapter_logic_logic_disjunctionExample,
      ),
      (KnowledgeTopic.geography, 'geography_land_water') => SkillChapter(
        explanation: s.chapter_geography_geography_land_waterExplanation,
        example: s.chapter_geography_geography_land_waterExample,
      ),
      (KnowledgeTopic.geography, 'geography_map_pictures') => SkillChapter(
        explanation: s.chapter_geography_geography_map_picturesExplanation,
        example: s.chapter_geography_geography_map_picturesExample,
      ),
      (KnowledgeTopic.geography, 'geography_near_far') => SkillChapter(
        explanation: s.chapter_geography_geography_near_farExplanation,
        example: s.chapter_geography_geography_near_farExample,
      ),
      (KnowledgeTopic.geography, 'geography_ocean') => SkillChapter(
        explanation: s.chapter_geography_geography_oceanExplanation,
        example: s.chapter_geography_geography_oceanExample,
      ),
      (KnowledgeTopic.geography, 'geography_capital') => SkillChapter(
        explanation: s.chapter_geography_geography_capitalExplanation,
        example: s.chapter_geography_geography_capitalExample,
      ),
      (KnowledgeTopic.geography, 'geography_climate') => SkillChapter(
        explanation: s.chapter_geography_geography_climateExplanation,
        example: s.chapter_geography_geography_climateExample,
      ),
      (KnowledgeTopic.geography, 'geography_scale') => SkillChapter(
        explanation: s.chapter_geography_geography_scaleExplanation,
        example: s.chapter_geography_geography_scaleExample,
      ),
      (KnowledgeTopic.geography, 'geography_contours') => SkillChapter(
        explanation: s.chapter_geography_geography_contoursExplanation,
        example: s.chapter_geography_geography_contoursExample,
      ),
      (KnowledgeTopic.geography, 'geography_hemisphere') => SkillChapter(
        explanation: s.chapter_geography_geography_hemisphereExplanation,
        example: s.chapter_geography_geography_hemisphereExample,
      ),
      (KnowledgeTopic.physics, 'physics_push_pull') => SkillChapter(
        explanation: s.chapter_physics_physics_push_pullExplanation,
        example: s.chapter_physics_physics_push_pullExample,
      ),
      (KnowledgeTopic.physics, 'physics_falling') => SkillChapter(
        explanation: s.chapter_physics_physics_fallingExplanation,
        example: s.chapter_physics_physics_fallingExample,
      ),
      (KnowledgeTopic.physics, 'physics_motion') => SkillChapter(
        explanation: s.chapter_physics_physics_motionExplanation,
        example: s.chapter_physics_physics_motionExample,
      ),
      (KnowledgeTopic.physics, 'physics_force_unit') => SkillChapter(
        explanation: s.chapter_physics_physics_force_unitExplanation,
        example: s.chapter_physics_physics_force_unitExample,
      ),
      (KnowledgeTopic.physics, 'physics_speed') => SkillChapter(
        explanation: s.chapter_physics_physics_speedExplanation,
        example: s.chapter_physics_physics_speedExample,
      ),
      (KnowledgeTopic.physics, 'physics_inertia') => SkillChapter(
        explanation: s.chapter_physics_physics_inertiaExplanation,
        example: s.chapter_physics_physics_inertiaExample,
      ),
      (KnowledgeTopic.physics, 'physics_net_force') => SkillChapter(
        explanation: s.chapter_physics_physics_net_forceExplanation,
        example: s.chapter_physics_physics_net_forceExample,
      ),
      (KnowledgeTopic.physics, 'physics_velocity') => SkillChapter(
        explanation: s.chapter_physics_physics_velocityExplanation,
        example: s.chapter_physics_physics_velocityExample,
      ),
      (KnowledgeTopic.physics, 'physics_conduction') => SkillChapter(
        explanation: s.chapter_physics_physics_conductionExplanation,
        example: s.chapter_physics_physics_conductionExample,
      ),
      _ => throw StateError('Unknown chapter: $topic ${skill.family}'),
    };
