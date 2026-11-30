import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';

enum TrailBand {
  early,
  middle,
  older;

  String get coachingStyle => switch (this) {
    early =>
      'Use one short sentence and one concrete action. Name what to look at or count.',
    middle =>
      'Give one clue and a short explanation using something visible in this activity.',
    older =>
      'Explain the reasoning behind one step. Invite the learner to predict or justify the next step.',
  };
}

class TrailSkill {
  const TrailSkill(this.family, this.mode);

  final String family;
  final String mode;

  String action(Strings s) {
    final name = label(s);
    return name[0].toLowerCase() + name.substring(1);
  }

  String label(Strings s) => switch (family) {
    'logic_simple_shapes' => s.trailSkill_logic_simple_shapes,
    'logic_before_after' => s.trailSkill_logic_before_after,
    'logic_simple_patterns' => s.trailSkill_logic_simple_patterns,
    'geography_land_water' => s.trailSkill_geography_land_water,
    'geography_map_pictures' => s.trailSkill_geography_map_pictures,
    'geography_near_far' => s.trailSkill_geography_near_far,
    'physics_push_pull' => s.trailSkill_physics_push_pull,
    'physics_falling' => s.trailSkill_physics_falling,
    'physics_motion' => s.trailSkill_physics_motion,
    'english_colors' => s.trailSkill_english_colors,
    'english_animals' => s.trailSkill_english_animals,
    'english_greetings' => s.trailSkill_english_greetings,
    'development' => s.trailSkill_development,
    'capture' => s.trailSkill_capture,
    'check' => s.trailSkill_check,
    'evasion' => s.trailSkill_evasion,
    'quiet' => s.trailSkill_quiet,
    'central' => s.trailSkill_central,
    'promotion' => s.trailSkill_promotion,
    'addition' => s.trailSkill_addition,
    'subtraction' => s.trailSkill_subtraction,
    'multiplication' => s.trailSkill_multiplication,
    'division' => s.trailSkill_division,
    'addition_carry' => s.trailSkill_addition_carry,
    'subtraction_borrow' => s.trailSkill_subtraction_borrow,
    'english_opposites' => s.trailSkill_english_opposites,
    'english_article' => s.trailSkill_english_article,
    'english_agreement' => s.trailSkill_english_agreement,
    'english_past' => s.trailSkill_english_past,
    'english_polite' => s.trailSkill_english_polite,
    'english_price' => s.trailSkill_english_price,
    'logic_shape' => s.trailSkill_logic_shape,
    'logic_order' => s.trailSkill_logic_order,
    'logic_letters' => s.trailSkill_logic_letters,
    'logic_doubling' => s.trailSkill_logic_doubling,
    'logic_pattern' => s.trailSkill_logic_pattern,
    'logic_conditional' => s.trailSkill_logic_conditional,
    'logic_converse' => s.trailSkill_logic_converse,
    'logic_disjunction' => s.trailSkill_logic_disjunction,
    'geography_continent' => s.trailSkill_geography_continent,
    'geography_ocean' => s.trailSkill_geography_ocean,
    'geography_direction' => s.trailSkill_geography_direction,
    'geography_capital' => s.trailSkill_geography_capital,
    'geography_climate' => s.trailSkill_geography_climate,
    'geography_scale' => s.trailSkill_geography_scale,
    'geography_contours' => s.trailSkill_geography_contours,
    'geography_hemisphere' => s.trailSkill_geography_hemisphere,
    'physics_gravity' => s.trailSkill_physics_gravity,
    'physics_elastic' => s.trailSkill_physics_elastic,
    'physics_force' => s.trailSkill_physics_force,
    'physics_force_unit' => s.trailSkill_physics_force_unit,
    'physics_speed' => s.trailSkill_physics_speed,
    'physics_inertia' => s.trailSkill_physics_inertia,
    'physics_net_force' => s.trailSkill_physics_net_force,
    'physics_velocity' => s.trailSkill_physics_velocity,
    'physics_conduction' => s.trailSkill_physics_conduction,
    _ => throw StateError('Unknown trail skill: $family'),
  };
}

/// The ordered curriculum from the learner's placement onward.
List<TrailSkill> learningPath(KnowledgeTopic topic, TrailBand band) {
  final (skills, middle, older) = switch (topic) {
    KnowledgeTopic.chess => (
      const [
        TrailSkill('development', 'chess'),
        TrailSkill('capture', 'chess'),
        TrailSkill('check', 'chess'),
        TrailSkill('evasion', 'chess'),
      ],
      1,
      2,
    ),
    KnowledgeTopic.damas => (
      const [
        TrailSkill('quiet', 'damas'),
        TrailSkill('capture', 'damas'),
        TrailSkill('central', 'damas'),
        TrailSkill('promotion', 'damas'),
      ],
      1,
      2,
    ),
    KnowledgeTopic.math => (
      const [
        TrailSkill('addition', 'math'),
        TrailSkill('subtraction', 'math'),
        TrailSkill('addition_carry', 'math'),
        TrailSkill('subtraction_borrow', 'math'),
        TrailSkill('multiplication', 'math'),
        TrailSkill('division', 'math'),
      ],
      2,
      4,
    ),
    KnowledgeTopic.english => (
      const [
        TrailSkill('english_colors', 'quiz'),
        TrailSkill('english_animals', 'quiz'),
        TrailSkill('english_greetings', 'quiz'),
        TrailSkill('english_article', 'quiz'),
        TrailSkill('english_agreement', 'quiz'),
        TrailSkill('english_past', 'quiz'),
        TrailSkill('english_polite', 'quiz'),
        TrailSkill('english_price', 'quiz'),
      ],
      3,
      5,
    ),
    KnowledgeTopic.logic => (
      const [
        TrailSkill('logic_simple_shapes', 'quiz'),
        TrailSkill('logic_before_after', 'quiz'),
        TrailSkill('logic_simple_patterns', 'quiz'),
        TrailSkill('logic_letters', 'quiz'),
        TrailSkill('logic_doubling', 'quiz'),
        TrailSkill('logic_pattern', 'quiz'),
        TrailSkill('logic_conditional', 'quiz'),
        TrailSkill('logic_converse', 'quiz'),
        TrailSkill('logic_disjunction', 'quiz'),
      ],
      3,
      6,
    ),
    KnowledgeTopic.geography => (
      const [
        TrailSkill('geography_land_water', 'quiz'),
        TrailSkill('geography_map_pictures', 'quiz'),
        TrailSkill('geography_near_far', 'quiz'),
        TrailSkill('geography_ocean', 'quiz'),
        TrailSkill('geography_capital', 'quiz'),
        TrailSkill('geography_climate', 'quiz'),
        TrailSkill('geography_scale', 'quiz'),
        TrailSkill('geography_contours', 'quiz'),
        TrailSkill('geography_hemisphere', 'quiz'),
      ],
      3,
      6,
    ),
    KnowledgeTopic.physics => (
      const [
        TrailSkill('physics_push_pull', 'quiz'),
        TrailSkill('physics_falling', 'quiz'),
        TrailSkill('physics_motion', 'quiz'),
        TrailSkill('physics_force_unit', 'quiz'),
        TrailSkill('physics_speed', 'quiz'),
        TrailSkill('physics_inertia', 'quiz'),
        TrailSkill('physics_net_force', 'quiz'),
        TrailSkill('physics_velocity', 'quiz'),
        TrailSkill('physics_conduction', 'quiz'),
      ],
      3,
      6,
    ),
  };
  final start = switch (band) {
    TrailBand.early => 0,
    TrailBand.middle => middle,
    TrailBand.older => older,
  };
  return List.unmodifiable(skills.skip(start));
}

class LearningPathProgress {
  LearningPathProgress(KnowledgeTopic topic, TrailBand band, this.memory)
    : skills = learningPath(topic, band);

  final StudyMemory memory;
  final List<TrailSkill> skills;

  TrailSkill? get current =>
      skills.where((skill) => !memory.hasLearned(skill.family)).firstOrNull;
  TrailSkill? get next => skills
      .where((skill) => !memory.hasLearned(skill.family))
      .skip(1)
      .firstOrNull;
  int get learnedCount =>
      skills.where((skill) => memory.hasLearned(skill.family)).length;
  int get currentExamples {
    final skill = current;
    return skill == null ? 0 : memory.skillExamples(skill.family);
  }

  double get fractionSolved =>
      skills.fold(0, (sum, skill) => sum + memory.skillExamples(skill.family)) /
      (skills.length * 2);
}
