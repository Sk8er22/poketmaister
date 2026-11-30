import 'dart:ui' show Locale;

import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';

const nounPluralFamily = 'english_noun_plurals';

const _nouns = <(String, String, String, String)>[
  ('dog', 'dogs', 'doges', 'dogies'),
  ('house', 'houses', 'housies', 'housees'),
  ('person', 'people', 'person', 'peopels'),
  ('cat', 'cats', 'cates', 'caties'),
  ('box', 'boxes', 'boxs', 'boxies'),
  ('baby', 'babies', 'babys', 'babyes'),
  ('child', 'children', 'childs', 'childrens'),
  ('mouse', 'mice', 'mouses', 'mices'),
  ('tooth', 'teeth', 'tooths', 'teeths'),
  ('foot', 'feet', 'foots', 'feets'),
  ('city', 'cities', 'citys', 'cityes'),
  ('bus', 'buses', 'buss', 'busies'),
];

bool isNounPluralDiscussion(String text) {
  if (text.trim().toLowerCase() == nounPluralFamily) return true;
  final lower = text.toLowerCase().replaceAll(RegExp(r'[*_`~]'), '');
  if (RegExp(
    r'\bplural(?:s|es)?\s+(?:verbs?|subjects?|agreement)\b',
  ).hasMatch(lower)) {
    return false;
  }
  return RegExp(r'\bplural(?:s|es)?\b|\bplurales?\b').hasMatch(lower) ||
      _nouns.any(
        (pair) => RegExp(
          '\\b${pair.$1}\\s*(?:[-–—:]|->|→)\\s*${pair.$2}\\b',
        ).hasMatch(lower),
      );
}

AuthoredExercise? nounPluralQuiz({
  required String language,
  bool Function(AuthoredExercise)? canOffer,
}) {
  final strings = lookupStrings(
    Locale(
      language.toLowerCase().startsWith('es') ||
              language.toLowerCase() == 'spanish'
          ? 'es'
          : 'en',
    ),
  );
  for (final (noun, plural, wrong1, wrong2) in _nouns) {
    final prompt = strings.nounPluralPrompt(noun);
    final feedback = strings.nounPluralFeedback(noun, plural);
    final offset = noun.codeUnits.fold<int>(0, (sum, c) => sum + c) % 3;
    final original = [plural, wrong1, wrong2];
    final options = [...original.skip(offset), ...original.take(offset)];
    final key = 'english:noun_plural:$noun';
    final item = AuthoredExercise(
      skill: nounPluralFamily,
      practiceFamily: nounPluralFamily,
      instruction: prompt,
      fingerprint: key,
      contentKeys: [key],
      questions: [
        LessonQuestion(
          prompt,
          options,
          options.indexOf(plural),
          feedback,
          optionFeedback: [feedback, feedback, feedback],
        ),
      ],
    );
    if (canOffer == null || canOffer(item)) return item;
  }
  return null;
}
