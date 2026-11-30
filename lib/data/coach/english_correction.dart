import 'dart:ui' show Locale;

import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';

enum EnglishCorrectionGoal {
  indefiniteA,
  indefiniteAn,
  definite,
  didBase,
  objectOrder,
  thirdPerson,
  pastTense,
}

extension EnglishCorrectionGoalKey on EnglishCorrectionGoal {
  String get key => switch (this) {
    EnglishCorrectionGoal.indefiniteA => 'english_error_indefinite_a',
    EnglishCorrectionGoal.indefiniteAn => 'english_error_indefinite_an',
    EnglishCorrectionGoal.definite => 'english_error_definite',
    EnglishCorrectionGoal.didBase => 'english_error_did_base',
    EnglishCorrectionGoal.objectOrder => 'english_error_object_order',
    EnglishCorrectionGoal.thirdPerson => 'english_error_third_person',
    EnglishCorrectionGoal.pastTense => 'english_error_past_tense',
  };
}

String _normalize(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z\s]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

const _forms = <(String, String, String)>[
  ('go', 'goes', 'went'),
  ('play', 'plays', 'played'),
  ('eat', 'eats', 'ate'),
  ('write', 'writes', 'wrote'),
  ('drink', 'drinks', 'drank'),
  ('read', 'reads', 'read'),
  ('have', 'has', 'had'),
  ('do', 'does', 'did'),
  ('watch', 'watches', 'watched'),
  ('clean', 'cleans', 'cleaned'),
  ('paint', 'paints', 'painted'),
  ('visit', 'visits', 'visited'),
  ('feed', 'feeds', 'fed'),
  ('ride', 'rides', 'rode'),
  ('drive', 'drives', 'drove'),
  ('bake', 'bakes', 'baked'),
  ('climb', 'climbs', 'climbed'),
  ('help', 'helps', 'helped'),
  ('greet', 'greets', 'greeted'),
  ('water', 'waters', 'watered'),
  ('check', 'checks', 'checked'),
  ('pack', 'packs', 'packed'),
  ('cook', 'cooks', 'cooked'),
  ('practice', 'practices', 'practiced'),
];

EnglishCorrectionGoal? deriveEnglishCorrection({
  required String selected,
  required List<String> accepted,
  String prompt = '',
}) {
  final wrong = _normalize(selected);
  if (wrong.isEmpty) return null;
  final candidates = <EnglishCorrectionGoal>{};
  for (final original in accepted) {
    final right = _normalize(original);
    if (right.isEmpty || right == wrong) continue;
    if ((right == 'a' || right == 'an') &&
        _normalize(prompt).isNotEmpty &&
        prompt.contains('___')) {
      candidates.add(
        right == 'a'
            ? EnglishCorrectionGoal.indefiniteA
            : EnglishCorrectionGoal.indefiniteAn,
      );
      continue;
    }
    final r = right.split(' '), w = wrong.split(' ');
    if (r.length == w.length + 1) {
      for (var i = 0; i < r.length; i++) {
        if ((r[i] == 'a' || r[i] == 'an' || r[i] == 'the') &&
            [...r.take(i), ...r.skip(i + 1)].join(' ') == wrong) {
          candidates.add(
            r[i] == 'a'
                ? EnglishCorrectionGoal.indefiniteA
                : r[i] == 'an'
                ? EnglishCorrectionGoal.indefiniteAn
                : EnglishCorrectionGoal.definite,
          );
        }
      }
    }
    if (r.length != w.length) continue;
    final differences = [
      for (var i = 0; i < r.length; i++)
        if (r[i] != w[i]) i,
    ];
    if (differences.length == 1) {
      final i = differences.single;
      if (r.length > 1 &&
          {'a', 'an', 'the'}.contains(r[i]) &&
          {'a', 'an', 'the'}.contains(w[i])) {
        candidates.add(switch (r[i]) {
          'a' => EnglishCorrectionGoal.indefiniteA,
          'an' => EnglishCorrectionGoal.indefiniteAn,
          _ => EnglishCorrectionGoal.definite,
        });
      }
      for (final (base, third, past) in _forms) {
        if (r[i] == base && w[i] == past && r.take(i).contains('did')) {
          candidates.add(EnglishCorrectionGoal.didBase);
        }
        if (r[i] == third &&
            w[i] == base &&
            i > 0 &&
            {'she', 'he', 'it'}.contains(r[i - 1])) {
          candidates.add(EnglishCorrectionGoal.thirdPerson);
        }
        if (r[i] == past &&
            w[i] == base &&
            RegExp(r'\b(yesterday|last week)\b').hasMatch(right)) {
          candidates.add(EnglishCorrectionGoal.pastTense);
        }
      }
    } else if (differences.length >= 2 &&
        r.length >= 4 &&
        _forms.any(
          (form) =>
              r.contains(form.$1) || r.contains(form.$2) || r.contains(form.$3),
        )) {
      final a = [...r]..sort();
      final b = [...w]..sort();
      if (a.join(' ') == b.join(' ')) {
        candidates.add(EnglishCorrectionGoal.objectOrder);
      }
    }
  }
  return candidates.length == 1 ? candidates.single : null;
}

EnglishCorrectionGoal? englishCorrectionGoalFromKey(String key) {
  for (final goal in EnglishCorrectionGoal.values) {
    if (goal.key == key) return goal;
  }
  return null;
}

String englishCorrectionHint(EnglishCorrectionGoal goal, Strings labels) =>
    switch (goal) {
      EnglishCorrectionGoal.indefiniteA => labels.articleConsonantReason('dog'),
      EnglishCorrectionGoal.indefiniteAn => labels.articleVowelReason('apple'),
      EnglishCorrectionGoal.definite => labels.articleDefiniteReason('book'),
      EnglishCorrectionGoal.didBase => labels.englishCorrectionDidBaseReason,
      EnglishCorrectionGoal.objectOrder => labels.labSentenceOrderHint,
      EnglishCorrectionGoal.thirdPerson => labels.grammarQuizCorrect,
      EnglishCorrectionGoal.pastTense => labels.englishCorrectionPastReason,
    };

AuthoredExercise? buildEnglishCorrection(
  EnglishCorrectionGoal goal, {
  required String language,
  bool Function(AuthoredExercise)? canOffer,
  String originalPrompt = '',
  List<String> originalAnswers = const [],
}) {
  final spanish =
      language.toLowerCase().startsWith('es') ||
      language.toLowerCase() == 'spanish';
  final s = lookupStrings(Locale(spanish ? 'es' : 'en'));
  final generic = lessonQuestions(
    KnowledgeTopic.english,
    spanish ? 'es' : 'en',
  ).first.prompt;
  final data = switch (goal) {
    EnglishCorrectionGoal.indefiniteA => <(String, List<String>, String)>[
      ('She has ___ dog.', ['a', 'an'], s.articleConsonantReason('dog')),
      (
        'They painted ___ picture.',
        ['a', 'an'],
        s.articleConsonantReason('picture'),
      ),
      ('We watched ___ film.', ['a', 'an'], s.articleConsonantReason('film')),
      ('She adopted ___ cat.', ['a', 'an'], s.articleConsonantReason('cat')),
      ('He bought ___ car.', ['a', 'an'], s.articleConsonantReason('car')),
      ('She opened ___ box.', ['a', 'an'], s.articleConsonantReason('box')),
    ],
    EnglishCorrectionGoal.indefiniteAn => <(String, List<String>, String)>[
      ('He ate ___ apple.', ['an', 'a'], s.articleVowelReason('apple')),
      ('She saw ___ elephant.', ['an', 'a'], s.articleVowelReason('elephant')),
      ('We found ___ orange.', ['an', 'a'], s.articleVowelReason('orange')),
      (
        'She opened ___ umbrella.',
        ['an', 'a'],
        s.articleVowelReason('umbrella'),
      ),
      ('He cooked ___ egg.', ['an', 'a'], s.articleVowelReason('egg')),
      ('She peeled ___ onion.', ['an', 'a'], s.articleVowelReason('onion')),
    ],
    EnglishCorrectionGoal.definite => <(String, List<String>, String)>[
      (
        'She found a book. ___ book is interesting.',
        ['the', 'a', 'an'],
        s.articleDefiniteReason('book'),
      ),
      (
        'He found a letter. ___ letter is important.',
        ['the', 'a', 'an'],
        s.articleDefiniteReason('letter'),
      ),
      (
        'They found a car. ___ car is old.',
        ['the', 'a', 'an'],
        s.articleDefiniteReason('car'),
      ),
      (
        'She found a key. ___ key is small.',
        ['the', 'a', 'an'],
        s.articleDefiniteReason('key'),
      ),
      (
        'He found a lamp. ___ lamp is bright.',
        ['the', 'a', 'an'],
        s.articleDefiniteReason('lamp'),
      ),
      (
        'She found a chair. ___ chair is comfortable.',
        ['the', 'a', 'an'],
        s.articleDefiniteReason('chair'),
      ),
    ],
    EnglishCorrectionGoal.didBase => <(String, List<String>, String)>[
      (
        '',
        ['Did Maya eat lunch?', 'Did Maya ate lunch?', 'Did Maya eats lunch?'],
        s.englishCorrectionDidBaseReason,
      ),
      (
        '',
        ['Did Leo go home?', 'Did Leo went home?', 'Did Leo goes home?'],
        s.englishCorrectionDidBaseReason,
      ),
      (
        '',
        [
          'Did Nora write a letter?',
          'Did Nora wrote a letter?',
          'Did Nora writes a letter?',
        ],
        s.englishCorrectionDidBaseReason,
      ),
      (
        '',
        [
          'Did Maya drink water?',
          'Did Maya drank water?',
          'Did Maya drinks water?',
        ],
        s.englishCorrectionDidBaseReason,
      ),
      (
        '',
        [
          'Did Leo drive a car?',
          'Did Leo drove a car?',
          'Did Leo drives a car?',
        ],
        s.englishCorrectionDidBaseReason,
      ),
      (
        '',
        [
          'Did Nora visit the museum?',
          'Did Nora visited the museum?',
          'Did Nora visits the museum?',
        ],
        s.englishCorrectionDidBaseReason,
      ),
    ],
    EnglishCorrectionGoal.objectOrder => <(String, List<String>, String)>[
      (
        '',
        [
          'She reads the letter today.',
          'She the letter reads today.',
          'She reads letter the today.',
        ],
        s.labSentenceOrderHint,
      ),
      (
        '',
        [
          'He paints the fence every day.',
          'He the fence paints every day.',
          'He paints fence the every day.',
        ],
        s.labSentenceOrderHint,
      ),
      (
        '',
        [
          'They clean the kitchen on Sundays.',
          'They the kitchen clean on Sundays.',
          'They clean kitchen the on Sundays.',
        ],
        s.labSentenceOrderHint,
      ),
      (
        '',
        [
          'She packs a lunch each morning.',
          'She a lunch packs each morning.',
          'She packs lunch a each morning.',
        ],
        s.labSentenceOrderHint,
      ),
      (
        '',
        [
          'He waters the plants on Fridays.',
          'He the plants waters on Fridays.',
          'He waters plants the on Fridays.',
        ],
        s.labSentenceOrderHint,
      ),
      (
        '',
        [
          'She feeds the cats after breakfast.',
          'She the cats feeds after breakfast.',
          'She feeds cats the after breakfast.',
        ],
        s.labSentenceOrderHint,
      ),
    ],
    EnglishCorrectionGoal.thirdPerson => <(String, List<String>, String)>[
      (
        '',
        [
          'She reads the letter every day.',
          'She read the letter every day.',
          'She reading the letter every day.',
        ],
        s.grammarQuizCorrect,
      ),
      (
        '',
        [
          'He watches a film every week.',
          'He watch a film every week.',
          'He watching a film every week.',
        ],
        s.grammarQuizCorrect,
      ),
      (
        '',
        ['She has a dog.', 'She have a dog.', 'She having a dog.'],
        s.grammarQuizCorrect,
      ),
      (
        '',
        [
          'She plays the piano every day.',
          'She play the piano every day.',
          'She playing the piano every day.',
        ],
        s.grammarQuizCorrect,
      ),
      (
        '',
        [
          'He eats breakfast every morning.',
          'He eat breakfast every morning.',
          'He eating breakfast every morning.',
        ],
        s.grammarQuizCorrect,
      ),
      (
        '',
        [
          'She drives to work every day.',
          'She drive to work every day.',
          'She driving to work every day.',
        ],
        s.grammarQuizCorrect,
      ),
    ],
    EnglishCorrectionGoal.pastTense => <(String, List<String>, String)>[
      (
        '',
        [
          'They visited Maya yesterday.',
          'They visit Maya yesterday.',
          'They will visit Maya yesterday.',
        ],
        s.englishCorrectionPastReason,
      ),
      (
        '',
        [
          'He went home yesterday.',
          'He go home yesterday.',
          'He goes home yesterday.',
        ],
        s.englishCorrectionPastReason,
      ),
      (
        '',
        [
          'She ate an apple last week.',
          'She eat an apple last week.',
          'She eats an apple last week.',
        ],
        s.englishCorrectionPastReason,
      ),
      (
        '',
        [
          'She wrote a letter yesterday.',
          'She write a letter yesterday.',
          'She writes a letter yesterday.',
        ],
        s.englishCorrectionPastReason,
      ),
      (
        '',
        [
          'He drank water yesterday.',
          'He drink water yesterday.',
          'He drinks water yesterday.',
        ],
        s.englishCorrectionPastReason,
      ),
      (
        '',
        [
          'She painted a picture last week.',
          'She paint a picture last week.',
          'She paints a picture last week.',
        ],
        s.englishCorrectionPastReason,
      ),
    ],
  };
  for (final name in [
    'Maya',
    'Leo',
    'Nora',
    'Ada',
    'Sam',
    'Iris',
    'Elias',
    'Noah',
  ]) {
    for (final (template, choices, explanation) in data) {
      String vary(String value) => value
          .replaceFirst(RegExp(r'^She '), '$name ')
          .replaceFirst(RegExp(r'^He '), '$name ')
          .replaceFirst(RegExp(r'^They '), '$name and Alex ')
          .replaceFirst(RegExp(r'^We '), '$name and Alex ')
          .replaceFirst(RegExp(r'^Did (Maya|Leo|Nora) '), 'Did $name ');
      final sentence = vary(template);
      final options = choices.map(vary).toList();
      final prompt = sentence.isEmpty
          ? switch (goal) {
              EnglishCorrectionGoal.thirdPerson => s.grammarQuizPrompt,
              EnglishCorrectionGoal.pastTense => s.grammarQuizPastPrompt,
              EnglishCorrectionGoal.didBase => s.grammarQuizStructurePrompt,
              _ => generic,
            }
          : goal == EnglishCorrectionGoal.definite
          ? s.articleQuizDefinitePrompt(sentence)
          : s.articleQuizIndefinitePrompt(sentence);
      final content = _normalize(sentence.isEmpty ? options.first : sentence);
      final identity = 'correction:${goal.key}:$content';
      final original = _normalize(
        '$originalPrompt ${originalAnswers.join(' ')}',
      );
      const contentWords = {
        'dog',
        'picture',
        'film',
        'apple',
        'elephant',
        'orange',
        'book',
        'letter',
        'car',
        'lunch',
        'home',
        'fence',
        'kitchen',
      };
      final originalWords = original.split(' ').toSet();
      final repeatedSubjectMatter = content
          .split(' ')
          .any(
            (word) =>
                contentWords.contains(word) && originalWords.contains(word),
          );
      if (repeatedSubjectMatter ||
          original.contains(content) ||
          originalAnswers.any((answer) => _normalize(answer) == content)) {
        continue;
      }
      final hash = content.runes.fold<int>(
        0,
        (v, c) => (v * 31 + c) & 0x7fffffff,
      );
      final offset = hash % options.length;
      final ordered = [...options.skip(offset), ...options.take(offset)];
      final exercise = AuthoredExercise(
        skill: goal.key,
        practiceFamily: goal.key,
        instruction: prompt,
        fingerprint: identity,
        contentKeys: [identity],
        questions: [
          LessonQuestion(
            prompt,
            ordered,
            (options.length - offset) % options.length,
            explanation,
          ),
        ],
      );
      if (canOffer == null || canOffer(exercise)) return exercise;
    }
  }
  return null;
}
