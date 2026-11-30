import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/lesson_practice/sequence_rule.dart';
import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';
import 'package:poketmaister/presentation/lesson_practice/word_pattern_labs.dart';

final _series = RegExp(
  r'[-−]?\d+(?:\.\d+)?(?:\s*(?:,|;|→)\s*[-−]?\d+(?:\.\d+)?){2,}',
);
final _spacedSeries = RegExp(
  r'[-−]?\d+(?:\.\d+)?(?:\s+[-−]?\d+(?:\.\d+)?){2,}',
);
final _request = RegExp(
  r"^(?:why|how so|explain|explain (?:this|that|it)|why not|how come|por qu[eé]|expl[ií]ca(?:lo|melo)?)[?!. ]*$|\b(?:pattern|sequence|what (?:comes|happens) next|what.s next|next (?:number|term)|qu[eé] (?:sigue|viene)|this rule|next step|my answer|the answer|the result|my mistake|am i wrong|is (?:it|that|this) (?:wrong|right|correct)|why (?:is|was|isn.t|not)|how (?:did|do) (?:you|we) (?:get|know)|(?:why|how) (?:do|did|are|does|is) .{0,25}(?:add|subtract|double|multiply|alternat|multiplic|resta|suma)|doesn.t make sense|patr[oó]n|secuencia|siguiente (?:n[uú]mero|t[eé]rmino)|resultado|mi respuesta|mi error|respuesta correcta|no tiene sentido)\b",
  caseSensitive: false,
);
final _proposed = RegExp(
  r"(?:why (?:not|isn.t (?:it|the answer))|(?:could|can) (?:it|the answer) be|is (?:it|the answer)|(?:por qu[eé] no|podr[ií]a ser))\s+([-−]?\d+)\b",
  caseSensitive: false,
);
final _hint = RegExp(
  r'\b(hint|pista|without (?:the )?answer|sin la respuesta)\b',
  caseSensitive: false,
);

List<int>? _terms(String input) {
  final series = _series.hasMatch(input) ? _series : _spacedSeries;
  final matches = series.allMatches(input).take(2).toList();
  if (matches.isEmpty) return null;
  if (matches.length != 1) return const [];
  final terms = matches.single[0]!
      .replaceAll('−', '-')
      .trim()
      .split(RegExp(r'\s*[,;→]\s*|\s+'))
      .map((term) => int.tryParse(term.trim()))
      .toList();
  if (terms.length > 40 || terms.any((v) => v == null || v.abs() > 1000000)) {
    return const [];
  }
  return terms.cast<int>();
}

String? logicPatternGuidance(
  Strings labels,
  String input, {
  SequenceExercise? exercise,
  int? selectedNumber,
  LessonQuestion? question,
  int? selectedOption,
  bool quizPattern = false,
}) {
  final supplied = _terms(input);
  final hint = _hint.hasMatch(input);
  if (supplied != null) {
    final rule = SequenceRule.fromTerms(supplied);
    return rule == null
        ? labels.patternRuleUnverified
        : explainSequenceRule(labels, rule, hint: hint);
  }
  final candidate = _proposed.firstMatch(input)?.group(1)?.replaceAll('−', '-');
  final proposed = int.tryParse(candidate ?? '');
  if (!_request.hasMatch(input) && !hint && proposed == null) return null;
  String explain(SequenceRule rule, int? choice) {
    final explanation = explainSequenceRule(
      labels,
      rule,
      choice: proposed == null ? choice : null,
      hint: hint,
    );
    if (proposed == null || hint) return explanation;
    return '$explanation ($proposed ${proposed == rule.answer ? '=' : '≠'} ${rule.answer})';
  }

  if (exercise != null) {
    final rule = SequenceRule.fromTerms(exercise.terms);
    return rule == null
        ? labels.patternRuleUnverified
        : explain(rule, selectedNumber);
  }
  if (!quizPattern || question == null) return null;
  final values = _terms(question.prompt);
  final rule = values == null ? null : SequenceRule.fromTerms(values);
  if (rule != null &&
      int.tryParse(question.options[question.correctIndex]) == rule.answer) {
    final choice = selectedOption == null
        ? null
        : int.tryParse(question.options[selectedOption]);
    return explain(rule, choice);
  }
  if (hint) return labels.logicLetterPatternHint;
  return selectedOption == null
      ? question.explanation
      : question.optionFeedback?[selectedOption] ?? question.explanation;
}
