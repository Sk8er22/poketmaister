import 'dart:convert';
import 'dart:math';
import 'dart:ui' show Locale;

import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/lesson_practice/controlled_sentence.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';

AuthoredExercise? controlledGrammarQuiz(
  Map<String, dynamic> roles,
  String language, {
  required bool timePlacement,
  required String skill,
  String structure = 'simple',
  int? progressionStep,
}) {
  final sentence = controlledSentence(roles, structure: structure);
  if (sentence == null) return null;
  final subjectId = (roles['subject'] as String).toLowerCase();
  final alternate = controlledSentence({
    ...roles,
    'subject': {'i', 'you', 'we', 'they'}.contains(subjectId) ? 'she' : 'they',
  }, structure: structure);
  if (alternate == null) return null;
  final parts = sentence.chunks;
  final otherVerb = alternate.chunks[1];
  final isPast = {'yesterday', 'last_week'}.contains(roles['time']);
  final oppositeTime = isPast ? 'every_day' : 'yesterday';
  final opposite = controlledSentence({...roles, 'time': oppositeTime});
  final base = controlledSentence({
    ...roles,
    'subject': 'they',
    'time': 'every_day',
  })?.chunks[1];
  final thirdPersonVerb = controlledSentence({
    ...roles,
    'subject': 'she',
    'time': 'every_day',
  })?.chunks[1];
  final malformedPhrase = switch (structure) {
    'progressive' when base != null => '${parts[1].split(' ').first} $base',
    'negative' when thirdPersonVerb != null && base != thirdPersonVerb =>
      '${parts[1].substring(0, parts[1].lastIndexOf(' ') + 1)}$thirdPersonVerb',
    'modal' || 'future'
        when thirdPersonVerb != null && base != thirdPersonVerb =>
      '${parts[1].split(' ').first} $thirdPersonVerb',
    _ => 'to ${parts[1]}',
  };
  final wrongVerb = structure != 'simple'
      ? malformedPhrase
      : otherVerb != parts[1]
      ? otherVerb
      : opposite?.chunks[1] != null && opposite!.chunks[1] != parts[1]
      ? opposite.chunks[1]
      : base != null
      ? 'to $base'
      : null;
  if (wrongVerb == null || wrongVerb == parts[1]) return null;
  final s = lookupStrings(
    Locale(
      language.toLowerCase().startsWith('es') ||
              language.toLowerCase() == 'spanish'
          ? 'es'
          : 'en',
    ),
  );
  final normal = parts.join(' ');
  final wrong = [parts[0], wrongVerb, parts[2], parts[3]].join(' ');
  final front = formatSentence(sentence, sentenceAcceptedOrders(sentence).last);
  final fragment = '${parts[0]} ${parts[2]} ${parts[3]}';
  var options = timePlacement
      ? [normal, front, fragment]
      : [normal, wrong, fragment];
  if (options.toSet().length != 3) return null;
  final correct = timePlacement ? [0, 1] : [0];
  var feedback = timePlacement
      ? [
          s.grammarQuizTimeCorrect,
          s.grammarQuizTimeCorrect,
          s.grammarQuizMissingVerb,
        ]
      : [
          structure == 'simple'
              ? s.grammarQuizCorrect
              : s.grammarQuizStructureCorrect(parts[1]),
          s.grammarQuizWrong(parts[1], parts[0]),
          s.grammarQuizMissingVerb,
        ];
  var prompt = timePlacement
      ? s.grammarQuizTimePrompt
      : structure != 'simple'
      ? s.grammarQuizStructurePrompt
      : (isPast ? s.grammarQuizPastPrompt : s.grammarQuizPrompt);
  final step = progressionStep == null ? null : progressionStep % 3;
  String? hint;
  if (!timePlacement &&
      step == 0 &&
      {
        'simple',
        'negative',
        'progressive',
        'modal',
        'future',
      }.contains(structure)) {
    final meanings = {
      'yesterday': s.grammarTimeYesterday,
      'last_week': s.grammarTimeLastWeek,
      'today': s.grammarTimeToday,
      'now': s.grammarTimeNow,
      'every_day': s.grammarTimeEveryDay,
      'every_morning': s.grammarTimeEveryMorning,
      'tomorrow': s.grammarTimeTomorrow,
      'next_week': s.grammarTimeNextWeek,
    };
    final meaning = meanings[roles['time']];
    if (meaning == null) return null;
    final distractorTimes = switch (roles['time']) {
      'yesterday' => ['today', 'tomorrow'],
      'last_week' => ['today', 'next_week'],
      'tomorrow' => ['yesterday', 'today'],
      'next_week' => ['last_week', 'today'],
      _ => ['yesterday', 'tomorrow'],
    };
    options = [meaning, for (final time in distractorTimes) meanings[time]!];
    prompt = s.grammarQuizMeaningPrompt(normal);
    hint = s.grammarQuizMeaningHint(
      parts[3].replaceFirst(RegExp(r'[.!?]$'), ''),
    );
    feedback = [
      s.grammarQuizMeaningCorrect(meaning),
      s.grammarQuizMeaningWrong(options[1], meaning),
      s.grammarQuizMeaningWrong(options[2], meaning),
    ];
  }
  if (!timePlacement &&
      step != null &&
      step != 0 &&
      {
        'simple',
        'negative',
        'progressive',
        'modal',
        'future',
      }.contains(structure)) {
    final alternatives = <String>[];
    for (final alternativeStructure in [
      'simple',
      'negative',
      'progressive',
      'modal',
      'future',
    ]) {
      if (alternativeStructure == structure) continue;
      final candidate = controlledSentence(
        roles,
        structure: alternativeStructure,
      );
      if (candidate != null &&
          candidate.chunks[1] != parts[1] &&
          !alternatives.contains(candidate.chunks[1])) {
        alternatives.add(candidate.chunks[1]);
      }
    }
    for (final candidate in [wrongVerb, 'to ${parts[1]}']) {
      if (candidate != parts[1] && !alternatives.contains(candidate)) {
        alternatives.add(candidate);
      }
    }
    if (alternatives.length < 2) return null;
    final target = switch (structure) {
      'negative' =>
        isPast ? s.grammarTargetPastNegative : s.grammarTargetPresentNegative,
      'progressive' =>
        isPast
            ? s.grammarTargetPastProgressive
            : s.grammarTargetPresentProgressive,
      'modal' => s.grammarTargetModal,
      'future' => s.grammarTargetFuture,
      _ => isPast ? s.grammarTargetPast : s.grammarTargetPresent,
    };
    if (step == 1) {
      final gap = [parts[0], '___', parts[2], parts[3]].join(' ');
      options = [parts[1], ...alternatives.take(2)];
      prompt = s.grammarQuizGapPrompt(target, gap);
      hint = s.grammarQuizGapHint(parts[0]);
    } else {
      final baseTime = structure == 'simple'
          ? (isPast ? 'today' : 'yesterday')
          : ({'now', 'tomorrow', 'next_week'}.contains(roles['time'])
                ? 'today'
                : roles['time']);
      final positive = controlledSentence({...roles, 'time': baseTime});
      if (positive == null) return null;
      options = [
        normal,
        for (final verb in alternatives.take(2))
          [parts[0], verb, parts[2], parts[3]].join(' '),
      ];
      prompt = s.grammarQuizTransformPrompt(
        positive.chunks.join(' '),
        target,
        parts[3].replaceFirst(RegExp(r'[.!?]$'), ''),
      );
      hint = s.grammarQuizTransformHint;
    }
    feedback = [
      s.grammarQuizChoiceCorrect(parts[1]),
      s.grammarQuizChoiceWrong(options[1], parts[1]),
      s.grammarQuizChoiceWrong(options[2], parts[1]),
    ];
  }
  var hash = 0;
  for (final c in normal.runes) {
    hash = (hash * 31 + c) & 0x7fffffff;
  }
  final offset = hash % options.length;
  final orderedOptions = [...options.skip(offset), ...options.take(offset)];
  final orderedFeedback = [...feedback.skip(offset), ...feedback.take(offset)];
  final orderedCorrect = correct
      .map((i) => (i - offset + options.length) % options.length)
      .toList();
  final question = LessonQuestion(
    prompt,
    List.unmodifiable(orderedOptions),
    orderedCorrect.first,
    feedback[0],
    correctIndices: List.unmodifiable(orderedCorrect),
    optionFeedback: List.unmodifiable(orderedFeedback),
    hint: hint,
  );
  final key = 'grammar:${jsonEncode([prompt, normal]).toLowerCase()}';
  return AuthoredExercise(
    skill: skill,
    practiceFamily: {'simple', 'negative', 'progressive'}.contains(structure)
        ? '${isPast ? 'past' : 'present'}_$structure'
        : structure,
    englishPattern: (verb: roles['verb'] as String, structure: structure),
    instruction: prompt,
    fingerprint: key,
    contentKeys: [key],
    questions: [question],
  );
}

bool isArticleFocus(String focus) => RegExp(
  r'\b(articles?|artículos?|articulos?)\b|\ba\s*/\s*an\b',
  caseSensitive: false,
).hasMatch(focus);

Set<String> _articleTypes(String focus) {
  final lower = focus.toLowerCase();
  final types = <String>{};
  if (RegExp(r'\b(definite|definido|definida)\b').hasMatch(lower)) {
    types.add('definite');
  }
  if (RegExp(
    r'\b(indefinite|indefinido|indefinida)\b|\ba\s*/\s*an\b',
  ).hasMatch(lower)) {
    types.add('indefinite');
  }
  if (RegExp(
    r'\b(zero|no article|sin artículo|sin articulo)\b',
  ).hasMatch(lower)) {
    types.add('zero');
  }
  return types.isEmpty ? {'definite', 'indefinite', 'zero'} : types;
}

Map<String, Object?> articleRoleFields(
  String focus, {
  required bool retry,
  List<String> recentVerbs = const [],
  Random? random,
}) {
  final types = _articleTypes(focus);
  final pairs = <(String, String)>[
    if (types.contains('definite')) ...[
      ('read', 'book'),
      ('read', 'letter'),
      ('read', 'red_book'),
      ('write', 'letter'),
      ('paint', 'picture'),
      ('watch', 'film'),
      ('drive', 'old_car'),
      ('climb', 'hill'),
    ],
    if (types.contains('indefinite')) ...[
      ('eat', 'apple'),
      ('have', 'dog'),
      ('watch', 'film'),
      ('paint', 'picture'),
    ],
    if (types.contains('zero')) ...[
      ('eat', 'bread'),
      ('bake', 'bread'),
      ('cook', 'rice'),
      ('drink', 'water'),
    ],
  ];
  final verbs = pairs.map((pair) => pair.$1).toSet().toList()..shuffle(random);
  verbs.sort(
    (a, b) => recentVerbs.lastIndexOf(a).compareTo(recentVerbs.lastIndexOf(b)),
  );
  final verb = verbs.first;
  final objects =
      pairs.where((pair) => pair.$1 == verb).map((pair) => pair.$2).toList()
        ..shuffle(random);
  Map<String, Object?> choice(List<String> options) => {
    'type': 'string',
    'enum': options,
  };
  return {
    'subject': choice(
      ['she', 'he', 'they', 'we', 'Amelia', 'Felix']..shuffle(random),
    ),
    'verb': choice([verb]),
    'object': choice(objects),
    'time': choice(
      ['today', 'yesterday', 'every_day', 'last_week']..shuffle(random),
    ),
  };
}

AuthoredExercise? controlledArticleQuiz(
  Map<String, dynamic> roles,
  String language, {
  required String skill,
}) {
  final sentence = controlledSentence(roles);
  if (sentence == null) return null;
  final object = roles['object'];
  final kind = switch (object) {
    'book' || 'letter' || 'red_book' || 'old_car' || 'hill' => 'definite',
    'picture'
        when roles['verb'] == 'paint' &&
            _articleTypes(skill).contains('definite') &&
            !_articleTypes(skill).contains('indefinite') =>
      'definite',
    'film'
        when roles['verb'] == 'watch' &&
            _articleTypes(skill).contains('definite') &&
            !_articleTypes(skill).contains('indefinite') =>
      'definite',
    'apple' => 'vowel',
    'dog' || 'film' || 'picture' => 'consonant',
    'bread' || 'rice' || 'water' => 'zero',
    _ => null,
  };
  if (kind == null ||
      !_articleTypes(skill).contains(
        kind == 'vowel' || kind == 'consonant' ? 'indefinite' : kind,
      )) {
    return null;
  }
  final noun = switch (object) {
    'red_book' => 'red book',
    'old_car' => 'old car',
    _ => object as String,
  };
  final base = sentence.chunks.join(' ');
  final definiteDescription = switch (object) {
    'hill' => 'is steep',
    'old_car' => 'is reliable',
    'letter' => 'is important',
    'picture' => 'is colorful',
    'film' || 'book' || 'red_book' => 'is interesting',
    _ => 'is here',
  };
  final generalDescription = switch (object) {
    'rice' => 'is eaten around the world',
    'water' => 'is essential for life',
    _ => 'is a common food',
  };
  final text = switch (kind) {
    'definite' => '$base ___ $noun $definiteDescription.',
    'zero' => '$base In general, ___ $noun $generalDescription.',
    _ => [
      sentence.chunks[0],
      sentence.chunks[1],
      '___ $noun',
      sentence.chunks[3],
    ].join(' '),
  };
  final answerValue = switch (kind) {
    'definite' => 'the',
    'zero' => 'zero',
    'vowel' => 'an',
    _ => 'a',
  };
  final s = lookupStrings(
    Locale(
      language.toLowerCase().startsWith('es') ||
              language.toLowerCase() == 'spanish'
          ? 'es'
          : 'en',
    ),
  );
  final prompt = switch (kind) {
    'definite' => s.articleQuizDefinitePrompt(text),
    'zero' => s.articleQuizZeroPrompt(text),
    _ => s.articleQuizIndefinitePrompt(text),
  };
  final reason = switch (kind) {
    'definite' => s.articleDefiniteReason(noun),
    'zero' => s.articleZeroReason(noun),
    'vowel' => s.articleVowelReason(noun),
    _ => s.articleConsonantReason(noun),
  };
  final options = ['a', 'an', 'the', s.articleNoArticle];
  final correct = answerValue == 'zero' ? 3 : options.indexOf(answerValue);
  var hash = 0;
  for (final rune in jsonEncode(roles).runes) {
    hash = (hash * 31 + rune) & 0x7fffffff;
  }
  final offset = hash % options.length;
  final ordered = [...options.skip(offset), ...options.take(offset)];
  final answer = (correct - offset + options.length) % options.length;
  final key = 'article:${text.toLowerCase()}';
  return AuthoredExercise(
    skill: skill,
    englishPattern: (verb: roles['verb'] as String, structure: 'article'),
    instruction: prompt,
    fingerprint: key,
    contentKeys: [key],
    questions: [
      LessonQuestion(
        prompt,
        ordered,
        answer,
        reason,
        correctIndices: [answer],
        optionFeedback: List.filled(options.length, reason),
      ),
    ],
  );
}
