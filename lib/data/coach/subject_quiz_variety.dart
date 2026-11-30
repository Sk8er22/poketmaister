import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';

const _families = <KnowledgeTopic, List<String>>{
  KnowledgeTopic.physics: [
    'physics_speed',
    'physics_distance',
    'physics_force',
  ],
  KnowledgeTopic.geography: [
    'geography_scale',
    'geography_direction',
    'geography_hemisphere',
  ],
  KnowledgeTopic.logic: [
    'logic_pattern',
    'logic_conditional',
    'logic_converse',
  ],
};

String? plannedQuizFamily(
  KnowledgeTopic topic,
  String focus,
  List<String> recentFamilies, {
  Object? recentEvidence,
  bool reviewMisses = false,
}) {
  final available = _families[topic];
  if (available == null) return null;
  final value = focus.toLowerCase().trim();
  if (available.contains(value) ||
      (topic == KnowledgeTopic.physics && value == 'physics_net_force')) {
    return value;
  }
  final specific = switch (topic) {
    KnowledgeTopic.physics => <(RegExp, String)>[
      (RegExp(r'\b(net force|fuerza neta)\b'), 'physics_net_force'),
      (RegExp(r'\b(speed|velocity|rapidez|velocidad)\b'), 'physics_speed'),
      (RegExp(r'\b(distance|distancia)\b'), 'physics_distance'),
      (RegExp(r'\b(force|forces|fuerza|fuerzas)\b'), 'physics_force'),
    ],
    KnowledgeTopic.geography => <(RegExp, String)>[
      (RegExp(r'\b(scale|escala)\b'), 'geography_scale'),
      (
        RegExp(
          r'\b(direction|directions|compass|direcci[oó]n|puntos cardinales)\b',
        ),
        'geography_direction',
      ),
      (
        RegExp(
          r'\b(hemisphere|hemispheres|latitude|equator|hemisferio|latitud|ecuador)\b',
        ),
        'geography_hemisphere',
      ),
    ],
    KnowledgeTopic.logic => <(RegExp, String)>[
      (RegExp(r'\b(converse|inverse|converso|inversa)\b'), 'logic_converse'),
      (
        RegExp(
          r'\b(conditional|conditionals|if then|condicional|condicionales)\b',
        ),
        'logic_conditional',
      ),
      (
        RegExp(
          r'\b(pattern|sequence|patterns|sequences|patr[oó]n|secuencia)\b',
        ),
        'logic_pattern',
      ),
    ],
    _ => <(RegExp, String)>[],
  };
  for (final (pattern, family) in specific) {
    if (pattern.hasMatch(value)) return family;
  }
  final generic = RegExp(
    r'^(?:(?:please|let.s|let us|a|an|another|more|new|different|some|give me|i want|do|show|create|make|practice|practise|quiz|question|exercise|lesson|about|on|in|the|physics|logic|geography|science|por favor|otro|otra|m[aá]s|pr[aá]ctica|practicar|pregunta|ejercicio|f[ií]sica|l[oó]gica|geograf[ií]a|de|un|una|el|la|y|and)[\s!?.,]*)+$',
  );
  if (value.isNotEmpty && !generic.hasMatch(value)) return null;
  if (reviewMisses && recentEvidence is List && recentFamilies.isNotEmpty) {
    final relevant = recentEvidence.whereType<Map>().where(
      (entry) => available.contains(entry['skill']) && entry['correct'] is bool,
    );
    final attempt = relevant.lastOrNull;
    final missed = attempt?['skill'];
    final offered = recentFamilies.where(available.contains).toList();
    if (attempt?['correct'] == false &&
        offered.isNotEmpty &&
        offered.last == missed &&
        (offered.length == 1 || offered[offered.length - 2] != missed)) {
      return missed as String;
    }
  }
  final choices = [...available];
  choices.sort(
    (a, b) =>
        recentFamilies.lastIndexOf(a).compareTo(recentFamilies.lastIndexOf(b)),
  );
  return choices.first;
}

String? _scene(Strings s, String family, String scenario) =>
    switch ('$family:$scenario') {
      'physics_speed:0' => s.subjectQuiz_physics_speed0,
      'physics_speed:1' => s.subjectQuiz_physics_speed1,
      'physics_speed:2' => s.subjectQuiz_physics_speed2,
      'physics_distance:0' => s.subjectQuiz_physics_distance0,
      'physics_distance:1' => s.subjectQuiz_physics_distance1,
      'physics_distance:2' => s.subjectQuiz_physics_distance2,
      'physics_force:0' => s.subjectQuiz_physics_force0,
      'physics_force:1' => s.subjectQuiz_physics_force1,
      'physics_force:2' => s.subjectQuiz_physics_force2,
      'geography_scale:0' => s.subjectQuiz_geography_scale0,
      'geography_scale:1' => s.subjectQuiz_geography_scale1,
      'geography_scale:2' => s.subjectQuiz_geography_scale2,
      'logic_pattern:0' => s.subjectQuiz_logic_pattern0,
      'logic_pattern:1' => s.subjectQuiz_logic_pattern1,
      'logic_pattern:2' => s.subjectQuiz_logic_pattern2,
      'geography_direction:0' => s.subjectQuiz_geography_direction0,
      'geography_direction:1' => s.subjectQuiz_geography_direction1,
      'geography_direction:2' => s.subjectQuiz_geography_direction2,
      'geography_hemisphere:0' => s.subjectQuiz_geography_hemisphere0,
      'geography_hemisphere:1' => s.subjectQuiz_geography_hemisphere1,
      'geography_hemisphere:2' => s.subjectQuiz_geography_hemisphere2,
      'logic_conditional:0' => s.subjectQuiz_logic_conditional0,
      'logic_conditional:1' => s.subjectQuiz_logic_conditional1,
      'logic_conditional:2' => s.subjectQuiz_logic_conditional2,
      'logic_converse:0' => s.subjectQuiz_logic_converse0,
      'logic_converse:1' => s.subjectQuiz_logic_converse1,
      'logic_converse:2' => s.subjectQuiz_logic_converse2,
      _ => null,
    };

AuthoredExercise? buildSubjectQuiz(
  String family,
  Map<String, dynamic> roles,
  String language,
) {
  final scenario = roles['scenario'];
  final a = roles['a'];
  final b = roles['b'];
  if (scenario is! String ||
      a is! int ||
      b is! int ||
      a < 2 ||
      a > 9 ||
      b < 2 ||
      b > 9) {
    return null;
  }
  final lang = language.toLowerCase();
  final s = lookupStrings(
    Locale(lang.startsWith('es') || lang == 'spanish' ? 'es' : 'en'),
  );
  final scene = _scene(s, family, scenario);
  if (scene == null && family != 'physics_net_force') return null;
  if (family == 'physics_net_force' &&
      !const {'0', '1', '2'}.contains(scenario)) {
    return null;
  }
  final sum = a + b;
  final third = a + 2 * b;
  final distance = a * b;
  final fields = <String, int>{
    'a': a,
    'b': b,
    'sum': sum,
    'third': third,
    'distance': distance,
    'scale': b * 100000,
  };
  String render(String value) {
    for (final entry in fields.entries) {
      value = value.replaceAll('@${entry.key}@', '${entry.value}');
    }
    return value;
  }

  late final String prompt;
  late final List<String> options;
  late final List<String> feedback;
  final parts = scene?.split(' | ') ?? const <String>[];
  if (family == 'physics_net_force') {
    final left = scenario == '0' ? a + b : a;
    final right = scenario == '1' ? a + b : a;
    final net = right - left;
    final magnitude = net == 0 ? b : net.abs();
    final actual = net < 0
        ? s.netForceLeft(magnitude)
        : net > 0
        ? s.netForceRight(magnitude)
        : s.netForceZero;
    prompt = s.netForcePrompt(left, right);
    options = [
      actual,
      ...[
        s.netForceLeft(magnitude),
        s.netForceRight(magnitude),
        s.netForceZero,
      ].where((option) => option != actual),
    ];
    feedback = options
        .map((option) => s.netForceFeedback(option, left, right, actual))
        .toList();
  } else if (family == 'geography_direction') {
    final directions = [
      s.subjectQuizNorth,
      s.subjectQuizEast,
      s.subjectQuizSouth,
      s.subjectQuizWest,
    ];
    final start = a % 4;
    final turns = b % 3 + 1;
    final correct = (start + turns) % 4;
    final degrees = '${turns * 90}';
    prompt = switch (scenario) {
      '0' => s.subjectQuizDirection0(directions[start], degrees),
      '1' => s.subjectQuizDirection1(directions[start], degrees),
      _ => s.subjectQuizDirection2(directions[start], degrees),
    };
    options = [
      directions[correct],
      directions[start],
      directions[(correct + 1) % 4],
    ];
    if (options.toSet().length != 3) {
      options[2] = directions[(correct + 2) % 4];
    }
    feedback = options
        .map(
          (option) => s.subjectQuizDirectionFeedback(
            degrees,
            directions[start],
            directions[correct],
            option,
            option == directions[correct]
                ? s.subjectQuizDirectionCorrect
                : s.subjectQuizDirectionWrong,
          ),
        )
        .toList();
  } else if (parts.length == 7) {
    prompt = render(parts[0]);
    options = parts.sublist(1, 4).map(render).toList();
    feedback = parts.sublist(4, 7).map(render).toList();
  } else if (parts.length == 1) {
    prompt = render(scene!);
    final (answer, alternatives, unit, reason) = switch (family) {
      'physics_speed' => (
        a,
        <int>[a + 1, distance],
        'km/h',
        s.subjectQuizSpeedReason('$distance', '$b', '$a'),
      ),
      'physics_distance' => (
        distance,
        <int>[sum, distance + 1, distance + 2],
        'm',
        s.subjectQuizDistanceReason('$a', '$b', '$distance'),
      ),
      'physics_force' when scenario == '2' => (
        sum + b,
        <int>[a, sum, sum + b + 1],
        'N',
        s.subjectQuizForceSameReason('$sum', '$b', '${sum + b}'),
      ),
      'physics_force' => (
        a,
        <int>[sum, sum + b],
        'N',
        s.subjectQuizForceReason('$sum', '$b', '$a'),
      ),
      'geography_scale' => (
        distance,
        <int>[a, distance + 1, distance * 10],
        'km',
        s.subjectQuizScaleReason('$a', '$b', '$distance'),
      ),
      'logic_pattern' => (
        a + 3 * b,
        <int>[third + 1, a + 3 * b + 1],
        '',
        s.subjectQuizPatternReason('$b', '$third', '${a + 3 * b}'),
      ),
      _ => (0, <int>[], '', ''),
    };
    final values = <int>{
      answer,
      ...alternatives.where((n) => n != answer),
    }.take(3).toList();
    if (values.length != 3) return null;
    options = values.map((n) => unit.isEmpty ? '$n' : '$n $unit').toList();
    feedback = options
        .map(
          (option) =>
              s.subjectQuizNumericFeedback(option, options.first, reason),
        )
        .toList();
  } else {
    return null;
  }
  if (options.toSet().length != 3 || feedback.any((item) => item.isEmpty)) {
    return null;
  }
  var hash = 0;
  for (final rune in prompt.runes) {
    hash = (hash * 31 + rune) & 0x7fffffff;
  }
  final offset = hash % 3;
  final rotated = [...options.skip(offset), ...options.take(offset)];
  final rotatedFeedback = [...feedback.skip(offset), ...feedback.take(offset)];
  final index = (3 - offset) % 3;
  final key = 'subject:$family:${jsonEncode([prompt, options])}';
  return AuthoredExercise(
    skill: family,
    instruction: prompt,
    fingerprint: key,
    contentKeys: [key],
    practiceFamily: family,
    questions: [
      LessonQuestion(
        prompt,
        List.unmodifiable(rotated),
        index,
        feedback.first,
        correctIndices: [index],
        optionFeedback: List.unmodifiable(rotatedFeedback),
      ),
    ],
  );
}
