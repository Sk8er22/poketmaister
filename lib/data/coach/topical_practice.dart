import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';

final _word = RegExp(r'[A-Za-zÀ-ÖØ-öø-ÿ]+');
const _ignored = {
  'the',
  'a',
  'an',
  'and',
  'or',
  'of',
  'in',
  'on',
  'at',
  'to',
  'from',
  'for',
  'with',
  'by',
  'as',
  'is',
  'are',
  'was',
  'were',
  'be',
  'been',
  'can',
  'may',
  'might',
  'will',
  'have',
  'has',
  'had',
  'often',
  'sometimes',
  'usually',
  'when',
  'where',
  'which',
  'that',
  'this',
  'these',
  'their',
  'its',
  'they',
  'it',
  'such',
  'called',
  'known',
  'form',
  'forms',
  'formed',
  'release',
  'releases',
  'released',
  'produce',
  'produces',
  'produced',
  'contain',
  'contains',
  'contained',
  'include',
  'includes',
  'included',
  'occur',
  'occurs',
  'occurred',
  'make',
  'makes',
  'made',
  'use',
  'uses',
  'used',
  'found',
  'located',
  'creates',
  'create',
  'created',
  'el',
  'la',
  'los',
  'las',
  'un',
  'una',
  'unos',
  'unas',
  'y',
  'o',
  'de',
  'del',
  'en',
  'con',
  'por',
  'para',
  'que',
  'es',
  'son',
  'era',
  'eran',
  'puede',
  'pueden',
  'tiene',
  'tienen',
  'hay',
  'como',
  'cuando',
  'donde',
  'sus',
  'su',
  'se',
  'al',
  'entre',
  'durante',
  'suele',
  'suelen',
  'ser',
  'forma',
  'forman',
  'libera',
  'liberan',
  'producen',
  'contiene',
  'contienen',
  'llama',
  'llaman',
  'llamado',
  'llamada',
  'está',
  'están',
};

String _fold(String s) => s
    .toLowerCase()
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u');

String _stem(String s) {
  final word = _fold(s);
  if (word.length > 5 && word.endsWith('es')) {
    return word.substring(0, word.length - 2);
  }
  if (word.length > 4 && word.endsWith('s')) {
    return word.substring(0, word.length - 1);
  }
  return word;
}

List<LessonQuestion>? topicalQuestions(String focus, List<String> statements) {
  if (statements.length != 3) return null;
  final anchors = _word
      .allMatches(focus)
      .map((m) => m.group(0)!)
      .where((s) => s.length > 2 && !_ignored.contains(_fold(s)))
      .map(_stem)
      .toSet();
  if (anchors.isEmpty) return null;
  final words = statements.map((s) => _word.allMatches(s).toList()).toList();
  if (statements.map((s) => s.toLowerCase()).toSet().length != 3) return null;
  final selected = <RegExpMatch>[];
  for (var i = 0; i < 3; i++) {
    final s = statements[i];
    if (s.length < 12 ||
        s.length > 220 ||
        s.contains('\n') ||
        s.contains('____') ||
        !RegExp(r'[.!?]$').hasMatch(s) ||
        !words[i].any((m) => anchors.contains(_stem(m.group(0)!)))) {
      return null;
    }
    final candidates = words[i].where((m) {
      final value = m.group(0)!;
      final folded = _fold(value);
      if (value.length < 3 ||
          _ignored.contains(folded) ||
          anchors.contains(_stem(value))) {
        return false;
      }
      return words.asMap().entries.every((entry) {
        final occurrences = entry.value
            .where((other) => _fold(other.group(0)!) == folded)
            .length;
        return entry.key == i ? occurrences == 1 : occurrences == 0;
      });
    }).toList();
    if (candidates.isEmpty) return null;
    selected.add(candidates.last);
  }
  final answers = selected.map((m) => m.group(0)!).toList();
  return List.generate(3, (i) {
    final s = statements[i];
    final match = selected[i];
    return LessonQuestion(
      s.replaceRange(match.start, match.end, '____'),
      List.unmodifiable(answers),
      i,
      s,
      optionFeedback: List.unmodifiable(List.filled(3, s)),
      correctIndices: [i],
    );
  });
}
