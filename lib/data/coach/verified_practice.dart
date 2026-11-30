import 'dart:ui' show Locale;

import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/board_practice_variety.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/numeric_practice_variety.dart';
import 'package:poketmaister/data/coach/practice_choices.dart';
import 'package:poketmaister/data/coach/subject_quiz_variety.dart';
import 'package:poketmaister/data/coach/stock_quiz_review.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';

// Match whole requests: a recognised word inside a more specific unsupported
// request must not silently turn it into a different exercise.
String? _focusFamily(KnowledgeTopic topic, String mode, String focus) {
  final text = focus
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[?!.,]+'), '')
      .trim();
  final generic = RegExp(
    r'^(?:(?:please|let.s|another|more|new|different|some|a|an|the|give me|i want|do|show|create|make|practice|practise|quiz|question|exercise|lesson|about|on|in|physics|logic|geography|math|mathematics|chess|checkers|damas|science|por favor|otro|otra|más|mas|práctica|practica|practicar|pregunta|ejercicio|física|fisica|lógica|logica|geografía|geografia|matemáticas|matematicas|ajedrez|de|un|una|el|la|y|and)\s*)*$',
  );
  if (text.isEmpty || generic.hasMatch(text)) return '';
  if (mode == 'quiz' &&
      (stockQuizReviewFamilies[topic]?.contains(text) ?? false)) {
    return text;
  }
  final expressions = switch ((topic, mode)) {
    (KnowledgeTopic.math, 'math') => <String, String>{
      'addition_carry':
          r'addition_carry|addition with carrying|carry|carrying|llevar|llevadas|suma con llevadas',
      'subtraction_borrow':
          r'subtraction_borrow|subtraction with borrowing|borrow|borrowing|prestando|resta con llevadas',
      'addition': r'addition|add|plus|sum|suma|sumar',
      'subtraction': r'subtraction|subtract|minus|resta|restar',
      'multiplication':
          r'multiplication|multiply|times|multiplicación|multiplicacion|multiplicar',
      'division': r'division|divide|división|dividir',
    },
    (KnowledgeTopic.logic, 'pattern') => <String, String>{
      'ascending': r'ascending|increasing|ascendente|creciente',
      'descending': r'descending|decreasing|descendente|decreciente',
      'geometric':
          r'geometric|doubling|geométrico|geometrico|geométrica|geometrica|duplicar',
      'alternating': r'alternating|alternate|alternante|alternar',
    },
    (KnowledgeTopic.chess, 'chess') => <String, String>{
      'capture': r'capture|captures|capturar|captura|take a piece',
      'check': r'check|jaque',
      'development': r'development|develop|desarrollo|desarrollar',
      'evasion':
          r'evasion|escape|escape check|evadir|salir del jaque|defend against check',
    },
    (KnowledgeTopic.damas, 'damas') => <String, String>{
      'capture': r'capture|captures|capturar|captura|comer',
      'quiet': r'quiet|quiet move|sin captura|sin comer',
      'central': r'central|center|centre|centro',
      'promotion':
          r'promotion|promote|promoción|promocion|coronar|coronación|coronacion',
    },
    (
      KnowledgeTopic.physics ||
          KnowledgeTopic.geography ||
          KnowledgeTopic.logic,
      'quiz',
    ) =>
      <String, String>{
        if (topic == KnowledgeTopic.physics) ...{
          'physics_net_force': r'physics_net_force|net force|fuerza neta',
          'physics_speed': r'physics_speed|speed|velocity|rapidez|velocidad',
          'physics_distance': r'physics_distance|distance|distancia',
          'physics_force': r'physics_force|force|forces|fuerza|fuerzas',
        },
        if (topic == KnowledgeTopic.geography) ...{
          'geography_scale': r'geography_scale|scale|escala',
          'geography_direction':
              r'geography_direction|direction|directions|compass|dirección|direccion|puntos cardinales',
          'geography_hemisphere':
              r'geography_hemisphere|hemisphere|hemispheres|latitude|equator|hemisferio|latitud|ecuador',
        },
        if (topic == KnowledgeTopic.logic) ...{
          'logic_pattern':
              r'logic_pattern|pattern|patterns|sequence|sequences|patrón|patron|secuencia',
          'logic_conditional':
              r'logic_conditional|conditional|conditionals|if then|condicional|condicionales',
          'logic_converse': r'logic_converse|converse|inverse|converso|inversa',
        },
      },
    _ => <String, String>{},
  };
  for (final entry in expressions.entries) {
    if (RegExp(
      '^(?:(?:practice|practise|exercise|quiz|about|on|practicar|práctica|practica|ejercicio|de|la|el) +)*(?:${entry.value})(?: +(?:practice|exercise|quiz|práctica|practica|ejercicio))?\$',
    ).hasMatch(text)) {
      return entry.key;
    }
  }
  return null;
}

bool supportsVerifiedPractice(KnowledgeTopic topic, String mode, String focus) {
  if (topic == KnowledgeTopic.english && mode == 'quiz') {
    return stockQuizReviewFamilies[topic]?.contains(
          focus.trim().toLowerCase(),
        ) ??
        false;
  }
  final supported = switch ((topic, mode)) {
    (KnowledgeTopic.math, 'math') ||
    (KnowledgeTopic.logic, 'pattern') ||
    (KnowledgeTopic.chess, 'chess') ||
    (KnowledgeTopic.damas, 'damas') ||
    (
      KnowledgeTopic.physics ||
          KnowledgeTopic.geography ||
          KnowledgeTopic.logic,
      'quiz',
    ) => true,
    _ => false,
  };
  return supported && _focusFamily(topic, mode, focus) != null;
}

AuthoredExercise? verifiedPracticeExercise({
  required KnowledgeTopic topic,
  required String mode,
  required String focus,
  required List<String> recentFamilies,
  TrailBand? band,
  required String language,
  required bool Function(AuthoredExercise) canOffer,
}) {
  if (!supportsVerifiedPractice(topic, mode, focus)) return null;
  final requested = _focusFamily(topic, mode, focus)!;
  if (mode == 'quiz' &&
      (stockQuizReviewFamilies[topic]?.contains(requested) ?? false)) {
    return stockQuizReview(
      topic: topic,
      family: requested,
      language: language,
      canOffer: canOffer,
    );
  }
  final labels = lookupStrings(
    Locale(
      language.toLowerCase().startsWith('es') ||
              language.toLowerCase() == 'spanish'
          ? 'es'
          : 'en',
    ),
  );
  if (topic.isBoardGame) {
    final tried = <String>[...recentFamilies];
    for (var attempt = 0; attempt < 12; attempt++) {
      final setups = BoardPracticeVariety.plan(
        mode,
        request: requested,
        recentFamilies: tried,
      );
      if (setups.isEmpty) return null;
      final family = setups.first['family'] as String;
      for (final setup in setups) {
        if (setup['family'] != family ||
            (requested.isNotEmpty && family != requested)) {
          continue;
        }
        final instruction = switch (family) {
          'capture' => labels.boardPracticeCapture,
          'check' => labels.boardPracticeCheck,
          'development' => labels.boardPracticeDevelopment,
          'evasion' => labels.boardPracticeEvasion,
          'quiet' => labels.boardPracticeQuiet,
          'central' => labels.boardPracticeCentral,
          'promotion' => labels.boardPracticePromotion,
          _ => '',
        };
        final exercise = AuthoredExercise.parse(topic, mode, {
          ...setup,
          'skill': family,
          'instruction': instruction,
        }, practiceFamily: family);
        if (exercise != null && canOffer(exercise)) return exercise;
      }
      if (requested.isEmpty) tried.add(family);
    }
    return null;
  }
  final tried = <String>[...recentFamilies];
  for (var attempt = 0; attempt < 20; attempt++) {
    final family = mode == 'quiz'
        ? plannedQuizFamily(topic, requested, tried)
        : plannedNumericFamily(mode, requested, tried);
    if (family == null || (requested.isNotEmpty && family != requested)) {
      return null;
    }
    final choices = practiceChoices(
      topic: topic,
      mode: mode,
      family: family,
      band: band,
      language: language,
      instruction: mode == 'pattern'
          ? labels.practicePatternInstruction
          : labels.practiceMathInstruction,
      canOffer: canOffer,
    );
    if (choices.isNotEmpty) return choices.values.first;
    if (requested.isEmpty) tried.add(family);
  }
  return null;
}
