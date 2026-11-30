import 'package:poketmaister/data/lesson_practice/sequence_rule.dart';

const _patternFamilies = [
  'ascending',
  'descending',
  'geometric',
  'alternating',
];
const _mathFamilies = ['addition', 'subtraction', 'multiplication', 'division'];

String plannedNumericFamily(
  String mode,
  String focus,
  List<String> recentFamilies,
) {
  final text = focus.toLowerCase();
  bool has(String pattern) => RegExp(pattern).hasMatch(text);
  if (mode == 'math') {
    if (text == 'addition_carry') return text;
    if (text == 'subtraction_borrow') return text;
    if (has(r'\b(borrow|borrowing|prestando|llevadas en la resta)\b')) {
      return 'subtraction_borrow';
    }
    if (has(r'\b(carry|carrying|llevar|llevadas)\b')) return 'addition_carry';
    if (has(r'\b(add|addition|plus|sum|suma|sumar)\b')) return 'addition';
    if (has(r'\b(subtract|subtraction|minus|resta|restar)\b')) {
      return 'subtraction';
    }
    if (has(
      r'\b(multiply|multiplication|times|multiplicar|multiplicación|multiplicacion)\b',
    )) {
      return 'multiplication';
    }
    if (has(r'\b(divide|division|división|dividir)\b')) return 'division';
  } else if (mode == 'pattern') {
    if (has(r'\b(descending|decreasing|decrease|descendente|decreciente)\b')) {
      return 'descending';
    }
    if (has(
      r'\b(geometric|multiply|doubling|geométric[oa]|geometric[oa]|duplicar)\b',
    )) {
      return 'geometric';
    }
    if (has(r'\b(alternating|alternate|alternante|alternar)\b')) {
      return 'alternating';
    }
    if (has(r'\b(ascending|increasing|ascendente|creciente)\b')) {
      return 'ascending';
    }
  }
  final families = mode == 'pattern' ? _patternFamilies : _mathFamilies;
  for (final family in families) {
    if (!recentFamilies.contains(family)) return family;
  }
  return families.reduce(
    (a, b) =>
        recentFamilies.lastIndexOf(a) <= recentFamilies.lastIndexOf(b) ? a : b,
  );
}

Map<String, Object?> mathExerciseFields(String family) {
  final operation = switch (family) {
    'addition_carry' => 'addition',
    'subtraction_borrow' => 'subtraction',
    _ => family,
  };
  return {
    'operation': {
      'type': 'string',
      'enum': [operation],
    },
    'left': {'type': 'integer'},
    'right': {'type': 'integer'},
  };
}

Map<String, dynamic>? expandPatternParameters(
  String family,
  Map<String, dynamic> roles,
) {
  if (!_patternFamilies.contains(family) || roles['scenario'] != family) {
    return null;
  }
  final a = roles['a'];
  final b = roles['b'];
  final maxStart = family == 'geometric' ? 8 : 20;
  if (a is! int ||
      b is! int ||
      a < 1 ||
      a > maxStart ||
      b < 2 ||
      b > (family == 'geometric' ? 3 : 6)) {
    return null;
  }
  final terms = <int>[family == 'descending' ? a + 4 * b : a];
  for (var i = 0; i < 3; i++) {
    final previous = terms.last;
    terms.add(switch (family) {
      'ascending' => previous + b,
      'descending' => previous - b,
      'geometric' => previous * b,
      'alternating' => previous + (i.isEven ? b : b + 1),
      _ => previous,
    });
  }
  final next = switch (family) {
    'ascending' => terms.last + b,
    'descending' => terms.last - b,
    'geometric' => terms.last * b,
    'alternating' => terms.last + b + 1,
    _ => terms.last,
  };
  final answers = [next - 1, next, next + 1];
  final rotation = (a + b) % answers.length;
  final options = [...answers.skip(rotation), ...answers.take(rotation)];
  final expanded = <String, dynamic>{
    ...roles,
    'terms': terms,
    'step': next - terms.last,
    'options': options,
  };
  return numericFamilyMatches('pattern', family, expanded) ? expanded : null;
}

bool numericFamilyMatches(
  String mode,
  String family,
  Map<String, dynamic> roles,
) {
  if (mode == 'math') {
    final left = roles['left'];
    final right = roles['right'];
    if (left is! int ||
        right is! int ||
        left.abs() > 10000 ||
        right.abs() > 10000) {
      return false;
    }
    final op = roles['operation'];
    if (family == 'addition_carry') {
      return op == 'addition' &&
          left >= 0 &&
          right >= 0 &&
          left % 10 + right % 10 >= 10;
    }
    if (family == 'subtraction_borrow') {
      return op == 'subtraction' &&
          left >= right &&
          right >= 0 &&
          left % 10 < right % 10;
    }
    return _mathFamilies.contains(family) &&
        op == family &&
        (op != 'division' || (right != 0 && left % right == 0));
  }
  if (mode != 'pattern' || !_patternFamilies.contains(family)) return false;
  final terms = roles['terms'];
  final options = roles['options'];
  final step = roles['step'];
  if (terms is! List ||
      terms.length != 4 ||
      terms.any((n) => n is! int || n.abs() > 1000) ||
      options is! List ||
      options.length != 3 ||
      options.any((n) => n is! int || n.abs() > 1000) ||
      options.toSet().length != 3 ||
      step is! int ||
      step == 0 ||
      step.abs() > 1000) {
    return false;
  }
  final values = terms.cast<int>();
  final rule = SequenceRule.fromTerms(values);
  if (rule == null) return false;
  final matches = switch (family) {
    'ascending' =>
      rule.kind == SequenceRuleKind.arithmetic && rule.nextDelta > 0,
    'descending' =>
      rule.kind == SequenceRuleKind.arithmetic && rule.nextDelta < 0,
    'alternating' => rule.kind == SequenceRuleKind.alternating,
    'geometric' => rule.kind == SequenceRuleKind.geometric,
    _ => false,
  };
  return matches &&
      rule.answer.abs() <= 1000 &&
      step == rule.nextDelta &&
      options.where((n) => n == rule.answer).length == 1;
}
