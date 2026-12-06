import 'dart:convert';
import 'dart:math' show Random;
import 'dart:ui' show Locale;

import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/chess/chess_lesson_facts.dart';

import 'package:poketmaister/data/coach/board_practice_variety.dart';
import 'package:poketmaister/data/coach/practice_choices.dart';
import 'package:poketmaister/data/coach/numeric_practice_variety.dart';
import 'package:poketmaister/data/coach/subject_quiz_variety.dart';

import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/controlled_grammar_quiz.dart';
import 'package:poketmaister/data/coach/noun_plural_quiz.dart';
import 'package:poketmaister/data/lesson_practice/controlled_sentence.dart';
import 'package:poketmaister/data/coach/topical_practice.dart';

import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/data/coach/home_tile_edits.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/language_lesson_facts.dart';
import 'package:poketmaister/data/coach/numeric_lesson_facts.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/data/inference/device_inference.dart';

enum PracticeCardRequest { none, cardOnly, withQuestion }

enum _HomeSetting { name, tiles, live }

class CoachReply {
  const CoachReply(
    this.reply,
    this.move, {
    this.showPractice = false,
    this.visual,
    this.highlight,
  });

  final String reply;
  final String? move;
  final bool showPractice;
  final CoachVisual? visual;
  final CoachHighlight? highlight;
}

class HomeReply {
  const HomeReply(
    this.reply,
    this.preferences, {
    required this.requestedEdit,
    this.appearance,
  });

  final String reply;
  final StudioPreferences preferences;
  final bool requestedEdit;
  final StudioAppearance? appearance;
}

class LocalCoach {
  LocalCoach(
    this._inference,
    this.context, {
    Map<KnowledgeTopic, String> topicContexts = const {},
    this.inferenceTimeout = const Duration(seconds: 90),
  }) : _topicContexts = Map.unmodifiable(topicContexts);

  final Duration inferenceTimeout;
  final InferenceClient _inference;
  final String context;
  final Map<KnowledgeTopic, String> _topicContexts;
  Future<void> _queue = Future.value();

  Future<ModelStatus> check() => _inference.status();
  Future<ModelStatus> prepare() => _inference.prepare();

  static bool mayRequestPractice(String input) =>
      input.length <= 500 &&
      _practiceIntentNoun.hasMatch(input) &&
      _practiceIntentAction.hasMatch(input) &&
      !_existingWorkHelp.hasMatch(input);

  static final _practiceIntentNoun = RegExp(
    r'\b(?:practice|practise|exercises?|quizzes?|quiz|activities|activity|worksheets?|ejercicios?|pr[aá]ctica|cuestionarios?|actividades|actividad)\b',
    caseSensitive: false,
  );
  static final _practiceIntentAction = RegExp(
    r'\b(?:do|try|make|create|give|want|like|start|have|need|more|new|another|practice|practise|quiz|hacer|hagamos|quiero|dame|ponme|crear|practicar|otra|otro|nuevos?|nuevas?)\b',
    caseSensitive: false,
  );
  static final _existingWorkHelp = RegExp(
    r'\b(?:explain|help (?:me )?(?:with|understand|solve)|why|what (?:is|does|did)|how (?:do|does|did|can)|explica|explicar|ay[uú]dame|por qu[eé]|c[oó]mo)\b',
    caseSensitive: false,
  );

  Future<({String focus, KnowledgeTopic topic})?> interpretPracticeRequest(
    String input,
    KnowledgeTopic current, {
    required InferenceCancellation cancellation,
  }) async {
    cancellation.throwIfCancelled();
    if (!mayRequestPractice(input)) return null;
    Map<String, dynamic> result;
    try {
      result = await _ask(
        system:
            'Determine whether the learner requests new practice. '
            'Return action create or none. Copy focus as a short exact substring '
            'of the learner request, or an empty string when absent. '
            'Choose the explicitly named subject, otherwise the current subject. '
            'Do not provide exercises or answers.',
        user: jsonEncode({'request': input, 'currentTopic': current.name}),
        schema: _object({
          'action': {
            'type': 'string',
            'enum': ['create', 'none'],
          },
          'focus': _string,
          'topic': {
            'type': 'string',
            'enum': KnowledgeTopic.values.map((e) => e.name).toList(),
          },
        }),
        cancellation: cancellation,
      );
    } on FormatException {
      cancellation.throwIfCancelled();
      return null;
    }
    if (result['action'] != 'create' || result['focus'] is! String) return null;
    final focus = (result['focus'] as String).trim();
    if (focus.length < 2 ||
        focus.length > 100 ||
        focus.contains('\n') ||
        !RegExp(
          '(?:^|[^a-zA-Z0-9À-ž])${RegExp.escape(focus)}(?:\$|[^a-zA-Z0-9À-ž])',
          caseSensitive: false,
        ).hasMatch(input)) {
      return null;
    }
    final topic = KnowledgeTopic.values
        .where((e) => e.name == result['topic'])
        .firstOrNull;
    if (topic == null || (topic != current && _namedTopic(input) != topic)) {
      return null;
    }
    return (focus: focus, topic: topic);
  }

  static String? communicativeFamily(String request) {
    final text = request.toLowerCase();
    if (text.contains('english_past_question') ||
        RegExp(
          r'\b(?:ask|forming|form) (?:me )?(?:some )?questions?\b',
        ).hasMatch(text) ||
        (RegExp(
              r'\b(question|questions|ask|pregunta|preguntas)\b',
            ).hasMatch(text) &&
            RegExp(
              r'\b(yesterday|ayer|past|past.tense|pasado|pret[eé]rito)\b',
            ).hasMatch(text))) {
      return 'english_past_question';
    }
    if (text.contains('english_polite_request') ||
        RegExp(r'\bpolite_request\b').hasMatch(text) ||
        RegExp(
          r'\b(polite request|polite requests|ask politely|petici[oó]n educada|peticiones educadas)\b',
        ).hasMatch(text)) {
      return 'english_polite_request';
    }
    return null;
  }

  static Map<String, AuthoredExercise> _communicativeChoices({
    required String family,
    required String language,
    Map<String, Object?> learning = const {},
    bool Function(AuthoredExercise)? canOffer,
  }) {
    final labels = lookupStrings(
      Locale(
        language.toLowerCase().startsWith('es') ||
                language.toLowerCase() == 'spanish'
            ? 'es'
            : 'en',
      ),
    );
    final past = family == 'english_past_question';
    final recent = learning['englishPatterns'];
    final verbs = recent is List
        ? recent
              .whereType<Map>()
              .map((e) => e['verb'])
              .whereType<String>()
              .toList()
        : <String>[];
    final actions = <(String, String)>[
      ('clean', 'kitchen'),
      ('water', 'plants'),
      ('feed', 'cats'),
      ('check', 'weather'),
      ('pack', 'lunch'),
      ('read', 'book'),
      ('cook', 'pasta'),
      ('watch', 'film'),
      ('play', 'football'),
    ];
    actions.sort(
      (a, b) => verbs.lastIndexOf(a.$1).compareTo(verbs.lastIndexOf(b.$1)),
    );
    final choices = <String, AuthoredExercise>{};
    for (final action in actions) {
      for (final subject in past ? ['you', 'she', 'they'] : ['you']) {
        final exercise = AuthoredExercise.parse(
          KnowledgeTopic.english,
          'sentence',
          {
            'skill': family,
            'instruction': past
                ? labels.englishPastQuestionInstruction
                : labels.englishPoliteRequestInstruction,
            'subject': subject,
            'verb': action.$1,
            'object': action.$2,
            'time': past ? 'yesterday' : 'today',
          },
          structure: past ? 'question' : 'polite_request',
          practiceFamily: family,
        );
        if (exercise != null && (canOffer?.call(exercise) ?? true)) {
          choices['${action.$1}-$subject'] = exercise;
          if (choices.length == 6) return choices;
          break;
        }
      }
    }
    return choices;
  }

  static AuthoredExercise? localCommunicativeExercise({
    required String request,
    required String language,
    Map<String, Object?> learning = const {},
    bool Function(AuthoredExercise)? canOffer,
  }) {
    final family = communicativeFamily(request);
    if (family == null) return null;
    return _communicativeChoices(
      family: family,
      language: language,
      learning: learning,
      canOffer: canOffer,
    ).values.firstOrNull;
  }

  static String? englishReviewFocus(AuthoredExercise exercise) {
    final family = exercise.practiceFamily;
    if (family != null) {
      return family;
    }
    final pattern = exercise.englishPattern;
    if (pattern == null) return null;
    final structure = pattern.structure;
    if (!{
      'simple',
      'negative',
      'progressive',
      'question',
    }.contains(structure)) {
      return structure;
    }
    final sentence = exercise.sentence;
    final question = exercise.questions.firstOrNull;
    final content = sentence != null
        ? sentence.chunks.join(' ')
        : question != null
        ? question.options[question.correctIndex]
        : '';
    if (RegExp(
      r'\b(yesterday|last week)\b',
      caseSensitive: false,
    ).hasMatch(content)) {
      return 'past_$structure';
    }
    if (RegExp(
      r'\b(today|now|every day|every morning)\b',
      caseSensitive: false,
    ).hasMatch(content)) {
      return 'present_$structure';
    }
    return structure;
  }

  static bool supportsEnglishPractice(String mode, String focus) =>
      localEnglishExercise(mode: mode, request: focus, language: 'English') !=
      null;

  static AuthoredExercise? localEnglishExercise({
    required String mode,
    required String request,
    required String language,
    Map<String, Object?> learning = const {},
    int? progressionStep,
    int questionIndex = 0,
    bool Function(AuthoredExercise)? canOffer,
  }) {
    if (mode != 'sentence' && mode != 'quiz') return null;
    if (isNounPluralDiscussion(request)) {
      return mode == 'quiz'
          ? nounPluralQuiz(language: language, canOffer: canOffer)
          : null;
    }
    final directFamily = communicativeFamily(request);
    if (directFamily != null) {
      if (mode != 'sentence') return null;
      return localCommunicativeExercise(
        request: directFamily,
        language: language,
        learning: learning,
        canOffer: canOffer,
      );
    }
    final focus = studyFocus(request) ?? request;
    var normalized = focus
        .trim()
        .toLowerCase()
        .replaceFirst(RegExp(r'^(?:practice|practise|review)\s+'), '')
        .trim();
    if (RegExp(
      r'^(past|present)_(simple|negative|progressive|question)$',
    ).hasMatch(normalized)) {
      normalized = normalized.replaceAll('_', ' ');
    }
    final generic =
        normalized.isEmpty ||
        (studyFocus(request) == null &&
            newExerciseTopic(request, KnowledgeTopic.english) != null) ||
        RegExp(
          r'^(?:new|another|next|fresh|nueva|nuevo|otro|otra)(?:\s+(?:exercise|sentence|quiz|question|ejercicio|frase))?[.!?]*$',
        ).hasMatch(normalized);
    final supported = RegExp(
      r'\b(simple|negative|negation|question|questions|interrogative|progressive|continuous|future|modal|modals|article|articles|agreement|past|present|have|has|to be|grammar|negativ[oa]|preguntas?|continu[oa]|futuro|art[ií]culos?|concordancia|pasado|presente|gram[aá]tica)\b',
      caseSensitive: false,
    ).hasMatch(normalized);
    if (!generic && !supported && !isSpecificSentenceAction(normalized)) {
      return null;
    }
    if (RegExp(
      r'\b(perfect|conditional|conditionals|passive|subjunctive|reported speech|relative clause|comparative|superlative|perfecto|condicional|condicionales|pasiva)\b',
      caseSensitive: false,
    ).hasMatch(normalized)) {
      return null;
    }

    if (!generic &&
        _isVocabularyRequest(normalized) &&
        !isArticleFocus(normalized)) {
      return null;
    }
    if (mode == 'sentence' && isArticleFocus(normalized)) return null;
    final rawHistory = learning['englishPatterns'];
    final history = rawHistory is List
        ? rawHistory.whereType<Map>().toList()
        : <Map>[];
    final recentVerbs = history
        .map((e) => e['verb'])
        .whereType<String>()
        .toList();
    final structures = history
        .map((e) => e['structure'])
        .whereType<String>()
        .toList();
    final structureFocus = generic ? '' : normalized;
    var structure = _englishStructure(
      structureFocus,
      mode,
      history,
      learning['recentEvidence'],
    );
    if (normalized == 'question' ||
        RegExp(r'\bquestions?\b').hasMatch(normalized)) {
      structure = 'question';
    }
    final article =
        mode == 'quiz' &&
        (isArticleFocus(normalized) ||
            (generic &&
                [
                  'simple',
                  'negative',
                  'progressive',
                  'modal',
                  'future',
                ].every(structures.contains) &&
                ['simple', 'negative', 'progressive', 'modal', 'future'].every(
                  (s) =>
                      structures.lastIndexOf(s) >
                      structures.lastIndexOf('article'),
                )));
    if (mode == 'sentence' &&
        generic &&
        [
          'simple',
          'negative',
          'question',
          'progressive',
          'modal',
          'future',
        ].every(structures.contains) &&
        [
          'simple',
          'negative',
          'question',
          'progressive',
          'modal',
          'future',
        ].every(
          (s) =>
              structures.lastIndexOf(s) >
              structures.lastIndexOf('polite_request'),
        )) {
      return localCommunicativeExercise(
        request: 'english_polite_request',
        language: language,
        learning: learning,
        canOffer: canOffer,
      );
    }
    if (mode == 'quiz' && structure == 'question' && !article) return null;
    final labels = lookupStrings(
      Locale(
        language.toLowerCase().startsWith('es') ||
                language.toLowerCase() == 'spanish'
            ? 'es'
            : 'en',
      ),
    );
    // Equal focus and learning history produce the same examples, including across reloads.
    final seedData = jsonEncode([
      normalized,
      structure,
      questionIndex,
      history,
      learning['recentExercises'],
      learning['recentEvidence'],
    ]);
    var seed = 17;
    for (final unit in seedData.codeUnits) {
      seed = (31 * seed + unit) & 0x7fffffff;
    }
    final random = Random(seed);
    final attemptedVerbs = [...recentVerbs];
    for (var attempt = 0; attempt < 40; attempt++) {
      final fields = article
          ? articleRoleFields(
              structureFocus.isEmpty ? 'articles' : structureFocus,
              retry: true,
              recentVerbs: attemptedVerbs,
              random: random,
            )
          : sentenceRoleFields(
              structureFocus,
              retry: true,
              recentVerbs: attemptedVerbs,
              random: random,
              structure: structure,
            );
      List<String> options(String key) =>
          ((fields[key] as Map)['enum'] as List).cast<String>();
      final verb = options('verb').first;
      attemptedVerbs.add(verb);
      for (final subject in options('subject')) {
        for (final object in options('object')) {
          for (final time in options('time')) {
            final roles = <String, dynamic>{
              'subject': subject,
              'verb': verb,
              'object': object,
              'time': time,
            };
            final AuthoredExercise? item;
            if (article) {
              item = controlledArticleQuiz(
                roles,
                language,
                skill: structureFocus.isEmpty ? 'articles' : structureFocus,
              );
            } else if (mode == 'quiz') {
              item = controlledGrammarQuiz(
                roles,
                language,
                timePlacement: false,
                progressionStep: progressionStep,
                skill: structure,
                structure: structure,
              );
            } else {
              item =
                  AuthoredExercise.parse(KnowledgeTopic.english, 'sentence', {
                    ...roles,
                    'skill': structure,
                    'instruction': structure == 'question'
                        ? labels.labSentenceQuestionHint
                        : labels.labSentenceOrderHint,
                  }, structure: structure);
            }
            if (item != null && (canOffer?.call(item) ?? true)) return item;
          }
        }
      }
    }
    return null;
  }

  Future<AuthoredExercise?> generateTopicalQuiz({
    required String focus,
    required String language,
    required InferenceCancellation cancellation,
    List<String> recentExercises = const [],
    bool Function(AuthoredExercise)? canOffer,
  }) async {
    final topic = focus.trim();
    if (topic.isEmpty || topic.length > 100 || topic.contains('\n')) {
      return null;
    }
    Map<String, dynamic> result;
    try {
      result = await _ask(
        system:
            'Write three different short complete factual sentences about '
            'the requested topic in the requested language. Mention the topic '
            'in each sentence. Example: A volcano releases lava.',
        user: jsonEncode({
          'topic': topic,
          'language': language,
          'avoid': recentExercises
              .take(12)
              .map((s) => s.length > 220 ? s.substring(0, 220) : s)
              .toList(),
        }),
        schema: _object({for (var i = 1; i <= 3; i++) 'statement$i': _string}),
        cancellation: cancellation,
      );
    } on FormatException {
      cancellation.throwIfCancelled();
      return null;
    }
    final statements = <String>[];
    for (var i = 1; i <= 3; i++) {
      final statement = result['statement$i'];
      if (statement is! String) return null;
      statements.add(statement.trim());
    }
    final recent = recentExercises.map((s) => s.trim().toLowerCase()).toSet();
    if (statements.any(
      (s) =>
          recent.contains(s.toLowerCase()) ||
          recent.contains('topic:${s.toLowerCase()}'),
    )) {
      return null;
    }
    final questions = topicalQuestions(topic, statements);
    if (questions == null) return null;
    final labels = lookupStrings(
      Locale(language.toLowerCase().startsWith('es') ? 'es' : 'en'),
    );
    final keys = statements.map((s) => 'topic:${s.toLowerCase()}').toList();
    final exercise = AuthoredExercise(
      skill: topic,
      instruction: labels.topicalQuizInstruction,
      fingerprint: 'topic:${keys.join('|')}',
      contentKeys: List.unmodifiable(keys),
      questions: List.unmodifiable(questions),
    );
    return canOffer?.call(exercise) == false ? null : exercise;
  }

  Future<AuthoredExercise?> generateExercise({
    required KnowledgeTopic topic,
    required String mode,
    required String language,
    required Map<String, Object?> activity,
    required Map<String, Object?> learning,
    required String request,
    required InferenceCancellation cancellation,
    String? retryReason,
    bool compactQuiz = false,
    bool Function(AuthoredExercise)? canOffer,
  }) async {
    final preferences = learning['preferences'];
    final weakSkills = learning['weakSkills'];
    final declared = learning['declaredPreferences'];
    final priorFocus =
        (preferences is List
            ? preferences
                  .whereType<String>()
                  .where(
                    (preference) =>
                        topic != KnowledgeTopic.english ||
                        (declared is List && declared.contains(preference)) ||
                        !isSpecificSentenceAction(preference),
                  )
                  .lastOrNull
            : null) ??
        (weakSkills is List
            ? weakSkills.whereType<String>().firstOrNull
            : null);
    final genericRequest =
        newExerciseTopic(request, topic) != null ||
        request.trim().isEmpty ||
        RegExp(
          r'^(new|another|nueva|nuevo|otra|otro)\b',
          caseSensitive: false,
        ).hasMatch(request.trim());
    final rawFocus =
        studyFocus(request) ??
        (genericRequest ? (priorFocus ?? request) : request);
    final focus = rawFocus.replaceAllMapped(
      RegExp(
        r'\b(past|present)_(simple|negative|progressive|question)\b',
        caseSensitive: false,
      ),
      (match) => '${match[1]} ${match[2]}',
    );
    if (topic == KnowledgeTopic.english && isNounPluralDiscussion(focus)) {
      return mode == 'quiz'
          ? nounPluralQuiz(language: language, canOffer: canOffer)
          : null;
    }
    final historyForGoals = learning['englishPatterns'];
    final recentStructures = historyForGoals is List
        ? historyForGoals
              .whereType<Map>()
              .map((e) => e['structure'])
              .whereType<String>()
              .toList()
        : <String>[];
    const regularStructures = [
      'simple',
      'negative',
      'question',
      'progressive',
      'modal',
      'future',
    ];
    final rotatePolite =
        genericRequest &&
        regularStructures.every(recentStructures.contains) &&
        regularStructures.every(
          (s) =>
              recentStructures.lastIndexOf(s) >
              recentStructures.lastIndexOf('polite_request'),
        );
    final family = topic == KnowledgeTopic.english && mode == 'sentence'
        ? (communicativeFamily(request) ??
              communicativeFamily(focus) ??
              (rotatePolite ? 'english_polite_request' : null))
        : null;
    if (family != null) {
      final choices = _communicativeChoices(
        family: family,
        language: language,
        learning: learning,
        canOffer: canOffer,
      );
      if (choices.isEmpty) return null;
      try {
        final result = await _ask(
          system:
              'Select one eligible English practice activity by its exact choice ID.',
          user: jsonEncode({
            'request': request,
            'choices': choices.keys.toList(),
          }),
          schema: _object({
            'choice': {'type': 'string', 'enum': choices.keys.toList()},
          }),
          cancellation: cancellation,
        );
        return choices[result['choice']] ?? choices.values.first;
      } on FormatException {
        cancellation.throwIfCancelled();
        return choices.values.first;
      }
    }
    final articleQuiz =
        topic == KnowledgeTopic.english &&
        mode == 'quiz' &&
        isArticleFocus(focus);
    final controlledQuiz =
        topic == KnowledgeTopic.english &&
        mode == 'quiz' &&
        !_isVocabularyRequest(focus);
    final timePlacement = RegExp(
      r'\b(time placement|word order|time phrase|orden|posición|posicion)\b',
      caseSensitive: false,
    ).hasMatch(focus);
    final arrayString = <String, Object?>{'type': 'array', 'items': _string};
    final arrayInt = <String, Object?>{
      'type': 'array',
      'items': {'type': 'integer'},
    };
    final questionOptions = {...arrayString, 'minItems': 3, 'maxItems': 3};
    final usesRoles = articleQuiz || controlledQuiz || mode == 'sentence';
    final patterns = learning['englishPatterns'];
    final history = patterns is List
        ? patterns.whereType<Map>().toList()
        : const <Map>[];
    final recentVerbs = history
        .map((entry) => entry['verb'])
        .whereType<String>()
        .toList();
    final structure = usesRoles && !articleQuiz
        ? _englishStructure(focus, mode, history, learning['recentEvidence'])
        : 'simple';
    final families = learning['practiceFamilies'];
    final recentFamilies = families is List
        ? families.whereType<String>().toList()
        : const <String>[];
    final selectedFocus =
        studyFocus(request) ?? (genericRequest ? priorFocus : request);
    final declaredFocus = preferences is List && declared is List
        ? preferences.whereType<String>().where(declared.contains).lastOrNull
        : null;
    final checkedEvidence = learning['recentEvidence'];
    final quizEvidence = checkedEvidence is List
        ? checkedEvidence
              .whereType<Map>()
              .where((entry) {
                final skill = entry['skill'];
                return skill is String &&
                    entry['correct'] is bool &&
                    plannedQuizFamily(topic, skill, const []) == skill;
              })
              .toList()
              .reversed
              .take(3)
              .toList()
              .reversed
              .toList()
        : <Map>[];
    final subjectQuiz =
        mode == 'quiz' &&
        {
          KnowledgeTopic.physics,
          KnowledgeTopic.geography,
          KnowledgeTopic.logic,
        }.contains(topic);
    final requestedFocus = subjectQuiz && genericRequest
        ? (studyFocus(request) ?? declaredFocus ?? '')
        : (selectedFocus ?? '');
    final quizFamily = mode == 'quiz'
        ? plannedQuizFamily(
            topic,
            requestedFocus,
            recentFamilies,
            recentEvidence: quizEvidence,
            reviewMisses:
                subjectQuiz && genericRequest && declaredFocus == null,
          )
        : null;
    final interactiveFocus = genericRequest
        ? studyFocus(request) ??
              declaredFocus ??
              missedPracticeFamily(recentFamilies, checkedEvidence) ??
              ''
        : requestedFocus;
    final numericFamily = mode == 'math' || mode == 'pattern'
        ? plannedNumericFamily(mode, interactiveFocus, recentFamilies)
        : null;
    final compactParameters =
        quizFamily != null ||
        mode == 'pattern' ||
        (mode == 'math' && retryReason != null);
    final setups = topic.isBoardGame
        ? BoardPracticeVariety.plan(
            mode,
            request: interactiveFocus,
            recentFamilies: recentFamilies,
          )
        : const <Map<String, Object>>[];
    if (topic.isBoardGame && setups.isEmpty) return null;
    final boardChoice = topic.isBoardGame && retryReason != null;
    if (compactParameters || boardChoice) {
      final labels = lookupStrings(
        Locale(
          language.toLowerCase().startsWith('es') ||
                  language.toLowerCase() == 'spanish'
              ? 'es'
              : 'en',
        ),
      );
      final family =
          quizFamily ?? numericFamily ?? setups.first['family'] as String;
      final chooserEvidence = subjectQuiz
          ? quizEvidence
          : checkedEvidence is List
          ? checkedEvidence
                .whereType<Map>()
                .where(
                  (entry) =>
                      entry['skill'] == family && entry['correct'] is bool,
                )
                .toList()
                .reversed
                .take(3)
                .toList()
                .reversed
                .toList()
          : <Map>[];
      final choices = boardChoice
          ? <String, AuthoredExercise>{}
          : practiceChoices(
              topic: topic,
              mode: mode,
              family: family,
              language: language,
              instruction: mode == 'pattern'
                  ? labels.practicePatternInstruction
                  : labels.practiceMathInstruction,
              canOffer: canOffer,
            );
      if (boardChoice) {
        for (var i = 0; i < setups.length; i++) {
          final item = AuthoredExercise.parse(topic, mode, {
            ...setups[i],
            'skill': family,
            'instruction': family,
          }, practiceFamily: family);
          if (item != null && (canOffer?.call(item) ?? true)) {
            choices['position-${i + 1}'] = item;
          }
        }
      }
      if (choices.isEmpty) return null;
      try {
        final output = await _ask(
          system:
              'You tutor ${topic.name}. Author a fresh $mode exercise. Select one allowed combination for the requested skill. Each choice identifies an exercise that the app can render and grade. Answer only with its exact choice ID.',
          user: jsonEncode({
            'request': request,
            'focus': family,
            'learning': {
              'recentEvidence': [
                for (final entry in chooserEvidence)
                  {'skill': entry['skill'], 'correct': entry['correct']},
              ],
            },
            'choices': {
              for (final e in choices.entries)
                e.key:
                    e.value.pattern?.terms ??
                    e.value.math?.expression ??
                    e.value.questions.firstOrNull?.prompt ??
                    e.value.targetMove,
            },
          }),
          schema: _object({
            'choice': {'type': 'string', 'enum': choices.keys.toList()},
          }),
          cancellation: cancellation,
        );
        return choices[output['choice']];
      } on FormatException {
        cancellation.throwIfCancelled();
        return null;
      }
    }
    final fields = switch (mode) {
      'quiz' when articleQuiz => articleRoleFields(
        focus,
        retry: retryReason != null,
        recentVerbs: recentVerbs,
      ),
      'quiz' || 'sentence' when usesRoles => sentenceRoleFields(
        focus,
        retry: retryReason != null,
        recentVerbs: recentVerbs,
        structure: structure,
      ),
      'quiz' when compactQuiz => <String, Object?>{
        'prompt': _string,
        'correctAnswer': _string,
        'wrongAnswer': _string,
        'explanation': _string,
      },
      'quiz' => <String, Object?>{
        'prompt': _string,
        'options': questionOptions,
        'correctIndices': {...arrayInt, 'minItems': 1, 'maxItems': 3},
        'optionFeedback': questionOptions,
      },
      'math' => mathExerciseFields(numericFamily!),
      'chess' ||
      'damas' => <String, Object?>{'moves': arrayString, 'targetMove': _string},
      _ => null,
    };
    if (fields == null) return null;
    final guidance = switch (mode) {
      'quiz' when articleQuiz =>
        'Select a subject, verb, object and time from the allowed roles. The app builds the English sentence, supplies count-noun determiners, and validates a/an, the or no article against its stated context. Return role IDs only.',

      'quiz' when controlledQuiz =>
        'Select compatible role IDs from allowedRoles for this $structure exercise. Preserve the requested tense and use distinct people. The app inflects the verb, builds the choices, and checks the answers.',
      'quiz' when compactQuiz =>
        'Write one original, accurate question as prompt, not its answer. Specify an explicit criterion. Give one correct answer and one distinct plausible wrong answer. Never ask which sentence is correct without specifying the tense or other criterion. In one short explanation, contrast why the correct answer is right and the wrong answer is wrong. Do not repeat recent examples.',
      'quiz' =>
        'Write one original, accurate multiple-choice question with a specific, explicit criterion and 3 distinct plausible answers. Include every answer meeting that criterion in correctIndices (zero-based). Explain each option separately. Never ask which sentence is correct without specifying the tense or other criterion. Do not repeat recent examples.',
      'sentence' =>
        'Select a subject, action, complement, and time from allowedRoles for this $structure exercise. Return the IDs exactly as offered. Use different people for subject and object. The app supplies the articles, verb forms and word order.',
      'math' =>
        'Author a $numericFamily whole-number calculation. Use the offered operation. Write a situation where the numbers in the instruction exactly match the operands. For division choose a nonzero divisor and an exact integer result. For carrying or borrowing choose operands that actually require it.',
      'chess' =>
        'Choose a supplied legal setup matching the learner focus and copy its moves and targetMove exactly. targetFacts are engine-verified; describe that goal without inventing benefits or calling other moves wrong strategies.',
      _ =>
        'Choose a supplied legal setup matching the learner focus and copy its moves and targetMove exactly. targetFacts are engine-verified; describe that goal without inventing benefits or calling other moves wrong strategies.',
    };
    final explicitFocus =
        studyFocus(request) ?? (genericRequest ? priorFocus : request);
    final evidence = learning['recentEvidence'];
    final personalization = {
      for (final key in ['skills', 'weakSkills', 'preferences'])
        if (learning.containsKey(key)) key: learning[key],
      if (evidence is List)
        'recentEvidence': [
          for (final attempt in evidence.whereType<Map>())
            if (explicitFocus == null ||
                attempt['skill']?.toString().toLowerCase() ==
                    explicitFocus.toLowerCase())
              attempt,
        ].reversed.take(3).toList().reversed.toList(),
    };
    final followExample = RegExp(
      r'\b(like (this|that|the last)|similar to|same as|como (este|ese|el anterior)|parecido a)\b',
      caseSensitive: false,
    ).hasMatch(request);
    try {
      final result = await _ask(
        system:
            'You tutor ${topic.name}. Author a fresh $mode exercise. $guidance '
            'Return only the schema fields. The app validates your proposal before displaying it '
            'on the main practice surface and its matching chat card. You cannot install a widget, '
            'award points or start a round yourself. An invalid proposal is discarded. '
            'Use the learning summary to choose a difficulty or skill. It is never the current question. '
            'Prioritize the requested focus. Change the reasoning task across exercises. '
            '${topic == KnowledgeTopic.english && !usesRoles ? 'Check determiners in every English example. A singular count noun needs a determiner unless it is in a licensed construction. State the intended meaning if forms differ by context.' : ''} '
            '${usesRoles ? "Use the offered role values; the app supplies all learner-facing text and grades the answer." : "Write instructions and feedback in $language. Keep each explanation to one short sentence."}',
        user: jsonEncode({
          'topic': topic.name,
          if (usesRoles || mode == 'math')
            'allowedRoles': {
              for (final e in fields.entries)
                if (e.value is Map && (e.value as Map)['enum'] != null)
                  e.key: (e.value as Map)['enum'],
            },
          if (followExample)
            'referenceExercise': _exerciseContext(mode, activity),
          'learning': _boundedExerciseValue(personalization),
          'request': request,
          if (mode == 'chess' || mode == 'damas') 'legalSetups': setups,
          'retryReason': ?retryReason,
        }),
        schema: _object({
          if (usesRoles) ...{
            'skill': {
              'type': 'string',
              'enum': ['English grammar'],
            },
            'instruction': {
              'type': 'string',
              'enum': ['Build the exercise.'],
            },
          } else if (!compactParameters &&
              !(compactQuiz && mode == 'quiz')) ...{
            'skill': _string,
            'instruction': _string,
          },
          ...fields,
        }),
        cancellation: cancellation,
      );
      // Some native providers return unfiltered strings even with enum constraints.
      // Reject a recently practiced action unless it was deliberately offered again.
      if (usesRoles &&
          recentVerbs.contains(result['verb']) &&
          !((fields['verb'] as Map)['enum'] as List).contains(result['verb'])) {
        return null;
      }
      if (usesRoles && mode == 'sentence') {
        if (isSpecificSentenceAction(focus) &&
            !((fields['verb'] as Map)['enum'] as List).contains(
              result['verb'],
            )) {
          return null;
        }
        if (RegExp(
              r'\b(past|pasado|pret[eé]rito|present|presente)\b',
              caseSensitive: false,
            ).hasMatch(focus) &&
            !((fields['time'] as Map)['enum'] as List).contains(
              result['time'],
            )) {
          return null;
        }
      }
      if (articleQuiz) {
        return controlledArticleQuiz(result, language, skill: focus);
      }
      if (controlledQuiz) {
        final pastRequested = RegExp(
          r'\b(past|pasado|pretérito|preterito)\b',
          caseSensitive: false,
        ).hasMatch(focus);
        final presentRequested = RegExp(
          r'\b(present|presente)\b',
          caseSensitive: false,
        ).hasMatch(focus);
        final isPast = {'yesterday', 'last_week'}.contains(result['time']);
        if (isPast &&
            result['verb'] != 'be' &&
            RegExp(
              r'\b(agreement|concordancia)\b',
              caseSensitive: false,
            ).hasMatch(focus)) {
          return null;
        }
        if ((pastRequested && !isPast) || (presentRequested && isPast)) {
          return null;
        }
        if (RegExp(r'\b(have|has)\b', caseSensitive: false).hasMatch(focus) &&
            result['verb'] != 'have') {
          return null;
        }
        if (RegExp(
              r'\b(verb to be|to be|be agreement)\b',
              caseSensitive: false,
            ).hasMatch(focus) &&
            result['verb'] != 'be') {
          return null;
        }
        if (RegExp(r'\bsimple\b', caseSensitive: false).hasMatch(focus) &&
            result['verb'] == 'be') {
          return null;
        }
        final pronoun = RegExp(
          r'\b(?:subject|pronoun|with|for)\s+(he|she|they|we|you)\b',
          caseSensitive: false,
        ).firstMatch(focus)?.group(1)?.toLowerCase();
        if (pronoun != null &&
            result['subject'].toString().toLowerCase() != pronoun) {
          return null;
        }
        return controlledGrammarQuiz(
          result,
          language,
          timePlacement: timePlacement,
          structure: structure,
          skill: genericRequest && priorFocus != null
              ? priorFocus
              : studyFocus(request) ??
                    (timePlacement ? 'time placement' : 'grammar'),
        );
      }
      if (numericFamily != null) {
        if (!numericFamilyMatches(mode, numericFamily, result)) return null;
        return AuthoredExercise.parse(
          topic,
          mode,
          result,
          practiceFamily: numericFamily,
        );
      }
      String? boardFamily;
      if (topic.isBoardGame) {
        final setup = setups
            .where(
              (candidate) =>
                  candidate['targetMove'] == result['targetMove'] &&
                  jsonEncode(candidate['moves']) == jsonEncode(result['moves']),
            )
            .firstOrNull;
        if (setup == null) return null;
        boardFamily = setup['family'] as String;
      }
      final parsed = compactQuiz && mode == 'quiz'
          ? _expandCompactQuiz(result, topic, request, learning)
          : result;
      if (parsed == null) return null;
      return AuthoredExercise.parse(
        topic,
        mode,
        parsed,
        structure: structure,
        practiceFamily: boardFamily,
      );
    } on FormatException {
      cancellation.throwIfCancelled();
      return null;
    }
  }

  static String _englishStructure(
    String focus,
    String mode,
    List<Map> history,
    Object? evidence,
  ) {
    final text = focus.toLowerCase();
    bool mentions(String pattern) => RegExp(pattern).hasMatch(text);
    if (mentions(r'\b(negative|negation|negativ[oa]s?)\b')) return 'negative';
    if (mode == 'sentence' &&
        mentions(
          r'\b(interrogative|interrogativas?|yes.no questions?|question formation|forming questions)\b',
        )) {
      return 'question';
    }
    if (mentions(r'\b(progressive|continuous|continu[oa]|progresiv[oa])\b')) {
      return 'progressive';
    }
    if (mentions(r'\b(future|futuro|will)\b')) return 'future';
    if (mentions(r'\b(modals?|can|ability|habilidad)\b')) return 'modal';
    if (mentions(r'\b(simple|agreement|concordancia|to be|have|has)\b')) {
      return 'simple';
    }
    final tense = mentions(r'\b(past|present|pasado|presente|pret[eé]rito)\b');
    final forms = [
      'simple',
      'negative',
      if (mode == 'sentence') 'question',
      'progressive',
      if (!tense) ...['modal', 'future'],
    ];
    final recent = history
        .map((entry) => entry['structure'])
        .whereType<String>()
        .where(forms.contains)
        .toList();
    if (recent.isEmpty) return forms.first;
    // Give one more example of a missed form, with a fresh action, before resuming rotation.
    final latest = evidence is List
        ? evidence.whereType<Map>().lastOrNull
        : null;
    if (latest?['correct'] == false &&
        latest?['structure'] == recent.last &&
        (recent.length == 1 || recent[recent.length - 2] != recent.last)) {
      return recent.last;
    }
    return forms.reduce(
      (oldest, next) =>
          recent.lastIndexOf(next) < recent.lastIndexOf(oldest) ? next : oldest,
    );
  }

  static Map<String, dynamic>? _expandCompactQuiz(
    Map<String, dynamic> result,
    KnowledgeTopic topic,
    String request,
    Map<String, Object?> learning,
  ) {
    final prompt = result['prompt'];
    final correct = result['correctAnswer'];
    final wrong = result['wrongAnswer'];
    final explanation = result['explanation'];
    if (prompt is! String ||
        correct is! String ||
        wrong is! String ||
        explanation is! String ||
        prompt.trim().isEmpty ||
        correct.trim().isEmpty ||
        wrong.trim().isEmpty ||
        explanation.trim().isEmpty ||
        correct.trim().toLowerCase() == wrong.trim().toLowerCase()) {
      return null;
    }
    final weak = learning['weakSkills'];
    final skill =
        studyFocus(request) ??
        (weak is List
            ? weak
                  .whereType<String>()
                  .where((s) => s.trim().isNotEmpty)
                  .firstOrNull
            : null) ??
        topic.name;
    var hash = 0;
    for (final rune in '$prompt $correct'.runes) {
      hash = (hash * 31 + rune) & 0x7fffffff;
    }
    final correctFirst = hash.isEven;
    return {
      'skill': String.fromCharCodes(skill.trim().runes.take(100)),
      'instruction': prompt,
      'prompt': prompt,
      'options': correctFirst ? [correct, wrong] : [wrong, correct],
      'correctIndex': correctFirst ? 0 : 1,
      'optionFeedback': [explanation, explanation],
    };
  }

  static Map<String, Object?> _exerciseContext(
    String mode,
    Map<String, Object?> activity,
  ) {
    final keys = switch (mode) {
      'quiz' => ['currentQuestion', 'lastExercise'],
      'sentence' => ['lastExercise'],
      'pattern' => ['pattern', 'lastExercise'],
      'math' => ['expression', 'latestAttempt'],
      _ => <String>[],
    };
    return {
      for (final key in keys)
        if (activity.containsKey(key))
          key: _boundedExerciseValue(
            key == 'currentQuestion' && activity[key] is Map
                ? {
                    for (final entry in (activity[key] as Map).entries)
                      if (entry.key != 'instruction') entry.key: entry.value,
                  }
                : activity[key],
          ),
    };
  }

  static Object? _boundedExerciseValue(Object? value, [int depth = 0]) {
    if (value is String) return String.fromCharCodes(value.runes.take(160));
    if (value is num || value is bool || value == null) return value;
    if (depth >= 4) return null;
    if (value is List) {
      return value
          .take(6)
          .map((item) => _boundedExerciseValue(item, depth + 1))
          .toList();
    }
    if (value is Map) {
      return {
        for (final entry in value.entries.take(8))
          if (entry.key is String)
            String.fromCharCodes((entry.key as String).runes.take(80)):
                _boundedExerciseValue(entry.value, depth + 1),
      };
    }
    return null;
  }

  Future<CoachReply> analyze({
    required String language,
    required String question,
    required Map<String, Object?> position,
    required List<Map<String, String>> recentChat,
    required Set<String> candidateMoves,
    InferenceCancellation? cancellation,
  }) async {
    return adviseTopic(
      topic: KnowledgeTopic.chess,
      language: language,
      question: question,
      position: position,
      recentChat: recentChat,
      candidateMoves: candidateMoves,
      cancellation: cancellation,
    );
  }

  /// [recentChat] must contain messages from this topic only. The coach does
  /// not retain conversation history or home personalization between requests.
  Future<CoachReply> adviseTopic({
    required KnowledgeTopic topic,
    required String language,
    required String question,
    required Map<String, Object?> position,
    required List<Map<String, String>> recentChat,
    required Set<String> candidateMoves,
    InferenceCancellation? cancellation,
  }) async {
    final requestedPractice =
        practiceCardRequest(question) != PracticeCardRequest.none;
    final activeVisual = CoachVisual.parse(topic, position['visual']);
    final requestedPart = CoachHighlight.forQuestion(
      topic,
      question,
      active: activeVisual,
    );
    final requestedVisual =
        requestedPart?.visual ?? CoachVisual.forQuestion(topic, question);
    final visuals = CoachVisual.declinesVisual(question)
        ? const <CoachVisual>[]
        : CoachVisual.forTopic(topic).toList();
    final verified = _verifiedLessonAnswer(
      topic,
      question,
      language,
      recentChat,
      fen: position['fen'] is String ? position['fen'] as String : null,
    );
    if (verified != null) {
      cancellation?.throwIfCancelled();
      return CoachReply(
        verified,
        null,
        showPractice: requestedPractice,
        visual: requestedVisual,
        highlight: requestedPart,
      );
    }
    final topicContext = _contextFor(topic);
    final asksAboutCompletedMove =
        topic == KnowledgeTopic.chess &&
        _completedMove.hasMatch(question) &&
        !_nextMove.hasMatch(question);
    final suggestions = !topic.isBoardGame || asksAboutCompletedMove
        ? const <String>{}
        : candidateMoves;
    final practiceInstruction = requestedPractice
        ? 'The app displays the requested live practice card alongside this conversation. '
              'Answer any accompanying question and briefly invite them to use the card.'
        : topic.usesLessonPractice
        ? 'Return none for practice when answering an ordinary question.'
        : 'Choose show when the learner wants to open the live board or exercise in chat. '
              'Otherwise choose none unless an interactive card would help.';
    final chessMoveInstruction = topic == KnowledgeTopic.chess
        ? 'Use lastMove for what just happened and legalCandidates for possible next moves. '
              'Refer to moves by their exact SAN. For captures, captureSquare records '
              'where the captured piece was; to records where the moving piece lands. '
              'Use the recorded effects when describing a move. Use destinationRegion '
              'when discussing the landing square. Call edge squares the rim and '
              'reserve center for the center region. For a question about a completed '
              'move, leave move empty unless the learner also wants a suggestion. '
        : '';
    final requestedMoveInstruction = position.containsKey('requestedMoves')
        ? 'If asked about a possible next move, answer about the named move in '
              'requestedMoves using its verified entry in legalCandidates. When '
              'explaining its drawbacks, name its exact landing square and use '
              'destinationRegion to describe that square. '
        : '';
    final reviewInstruction = position.containsKey('matchHistory')
        ? 'For a match review, use matchHistory. If the match has started, '
              'cite an exact recorded move or event and give one concrete '
              'practice suggestion tied to that move. For a finished match, '
              'use the supplied result and explain the decisive move. Some '
              'moves can be omitted in long games. Never guess their details. '
        : '';
    final lessonInstruction = topic.usesLessonPractice
        ? 'For feedback, quote the current selection and use the recorded verdict and explanation. If the learner asks for a hint, give one step without disclosing the answer. '
              '${_lessonLanguage(topic, question, language)}'
        : 'Respond in $language.';
    final mathInstruction = topic == KnowledgeTopic.math
        ? 'Use expression for the current problem. If latestAttempt is supplied, '
              'use its recorded outcome for feedback about this problem. '
        : '';
    final visualInstruction = visuals.isEmpty
        ? ''
        : 'Choose a visual only if it helps explain the learner’s request. '
              'Use none for unrelated questions. The app owns colors, animations and values. '
              'Use only these visual IDs: ${visuals.map((item) => '${item.name} for ${item.description}').join('; ')}. ';
    final parts = visuals.expand(CoachHighlight.forVisual).toList();
    final focusInstruction = parts.isEmpty
        ? ''
        : 'When the reply explains one specific diagram part, choose its exact '
              'highlight ID and its matching visual. Use none for general '
              'explanations and comparisons. Available parts: '
              '${parts.map((part) => '${part.name} (${part.visual.name}): ${part.description}').join('; ')}. ';
    final json = await _ask(
      system:
          '$topicContext\nAnswer the learner’s request directly. Use the '
          'supplied activity state as the source of truth. recentChat contains only turns '
          'from this activity. The reply is the tutor bubble in both Practice and Conversation. '
          'Use plain text to explain the specific action, evidence and next step. '
          'Explain the exercise supplied in the activity state. A different exercise must be created '
          'by the app using New exercise. Never assign a replacement exercise solely in your reply. '
          'UI fields are separate: the app validates them and renders the supported card or highlight. '
          'You cannot see other screens, change a score, submit an answer, or apply settings here. '
          'If a value is missing, ask for it. Describe an action as completed only when recorded in the state. '
          'For a rules question, explain the rule and return an empty move. '
          '$chessMoveInstruction$requestedMoveInstruction$reviewInstruction'
          '$practiceInstruction $visualInstruction$focusInstruction$mathInstruction'
          'Do not draw a text diagram of the board. '
          '$lessonInstruction Keep reply under 75 words.',
      user: jsonEncode({
        'position': position,
        'recentChat': _boundedHistory(recentChat),
        'request': question,
      }),
      schema: _object({
        'move': {
          'type': 'string',
          'enum': ['', ...suggestions],
        },
        'reply': _string,
        if (visuals.isNotEmpty)
          'visual': {
            'type': 'string',
            'enum': ['none', ...visuals.map((item) => item.name)],
          },
        if (parts.isNotEmpty)
          'highlight': {
            'type': 'string',
            'enum': ['none', ...parts.map((part) => part.name)],
          },
        'practice': {
          'type': 'string',
          'enum': requestedPractice
              ? ['show']
              : topic.usesLessonPractice
              ? ['none']
              : ['none', 'show'],
        },
      }),
      cancellation: cancellation,
    );

    final move = json['move'];
    final modelVisual = CoachVisual.parse(topic, json['visual']);
    final modelPart = CoachHighlight.parse(
      modelVisual ?? activeVisual,
      json['highlight'],
    );
    final chosenVisual = visuals.isEmpty
        ? null
        : requestedPart != null ||
              (CoachVisual.explicitlyAsked(question) && requestedVisual != null)
        ? requestedVisual
        : modelVisual ?? modelPart?.visual ?? requestedVisual;
    return CoachReply(
      _reply(json, stripUiMetadata: true),
      move is String && suggestions.contains(move) ? move : null,
      visual: chosenVisual,
      highlight:
          requestedPart ??
          (modelPart?.visual == chosenVisual ? modelPart : null),
      showPractice:
          requestedPractice ||
          (!topic.usesLessonPractice && json['practice'] == 'show'),
    );
  }

  Future<String> recommendDamasMove({
    required Map<String, Object?> position,
    required Set<String> candidateMoves,
    InferenceCancellation? cancellation,
  }) async {
    final rules = _contextFor(KnowledgeTopic.damas);
    final json = await _ask(
      system:
          '$rules\nFor this position choose one path from legalMoves for the '
          'side to move. Consider promotion, exposure to an immediate '
          'capture, and central squares. Return only its path in the move field; '
          'the board will explain the move’s verified effects.',
      user: jsonEncode(position),
      schema: _object({
        'move': {'type': 'string', 'enum': candidateMoves.toList()},
      }),
      cancellation: cancellation,
    );
    final move = json['move'];
    if (move is! String || !candidateMoves.contains(move)) {
      throw const FormatException('Invalid Damas recommendation');
    }
    return move;
  }

  String _contextFor(KnowledgeTopic topic) {
    final rules = topic == KnowledgeTopic.chess
        ? _topicContexts[topic] ?? context
        : _topicContexts[topic];
    if (rules == null || rules.trim().isEmpty) {
      throw StateError('Missing local context for ${topic.name}');
    }
    return rules;
  }

  Future<HomeReply> personalize({
    required String language,
    required String request,
    required StudioPreferences current,
    required List<Map<String, String>> recentChat,
    KnowledgeTopic topic = KnowledgeTopic.chess,
    List<Map<String, String>> lessonHistory = const [],
    StudioAppearance currentAppearance = StudioAppearance.system,
    InferenceCancellation? cancellation,
  }) async {
    final command = _applyPreviousHomeRequest.hasMatch(request.trim())
        ? (recentChat
                  .where((entry) => entry['role'] == 'user')
                  .map((entry) => entry['content'])
                  .lastOrNull ??
              request)
        : request;
    final clauses = command
        .toLowerCase()
        .split(_homeSentenceSeparators)
        .map((sentence) => sentence.trim())
        .where((sentence) => !_readOnlyHomeClause.hasMatch(sentence))
        .expand((sentence) => sentence.split(_homeClauseSeparators))
        .map((clause) => clause.trim())
        .where(
          (clause) =>
              clause.isNotEmpty && !_readOnlyHomeClause.hasMatch(clause),
        )
        .toList();
    final requestedAppearance = clauses
        .map(_appearanceForClause)
        .nonNulls
        .lastOrNull;
    final editable = <_HomeSetting>{};
    for (final clause in clauses) {
      if (_nameEdit.hasMatch(clause)) editable.add(_HomeSetting.name);
      if (_liveEdit.hasMatch(clause)) editable.add(_HomeSetting.live);
    }
    final tileEdits = HomeTileEdits(
      clauses.where((clause) => !_liveEdit.hasMatch(clause)),
    );
    final cardReferences = tileEdits.references;
    if (!tileEdits.isEmpty) editable.add(_HomeSetting.tiles);
    final home = {
      'name': current.name,
      'tiles': current.tiles.map((tile) => tile.name).toList(),
      'live': current.live,
      'appearance': currentAppearance.name,
    };
    if (editable.isEmpty && requestedAppearance == null) {
      final contextTurns = continuesHomeLesson(request)
          ? lessonHistory
          : const <Map<String, String>>[];
      final verified = _verifiedLessonAnswer(
        topic,
        request,
        language,
        contextTurns,
      );
      if (verified != null) {
        cancellation?.throwIfCancelled();
        return HomeReply(verified, current, requestedEdit: false);
      }
      final exampleInstruction = topic == KnowledgeTopic.chess
          ? 'For a chess line in the reference, copy its verified moves and '
                'squares. If asked how to defend against a line, explain one '
                'verified defense from that example. If the example has no '
                'verified defense, give a general principle without suggesting '
                'a specific move. '
          : '';
      final lessonLanguage = topic.usesLessonPractice
          ? _lessonLanguage(topic, request, language)
          : 'Reply in the language of latestRequest, or in $language if its '
                'language is unclear. ';
      final help = _homeHelpQuestion.hasMatch(request);
      final json = await _ask(
        system:
            'You are Pocketmaister, a friendly tutor. This Home lesson can only return a text reply. '
            'Home displays that reply in a chat bubble. You cannot see a board, grade an unseen answer or change settings in this lesson. '
            'Answer latestRequest directly. Use earlierLesson only to resolve '
            'references or continue the same lesson. When the subject changes, '
            'start with the new question. Aim for two or three short sentences. '
            '$exampleInstruction$lessonLanguage'
            '${help ? 'Explain the requested Home controls without changing them. ' : ''}'
            'Use this reference for the selected subject. A lesson can be '
            'independent of any current board or exercise.\n${_contextFor(topic)}',
        user: jsonEncode({
          'subject': topic.name,
          if (help) 'homeSettings': home,
          'earlierLesson': _boundedHistory(contextTurns),
          'latestRequest': request,
        }),
        schema: _object({'reply': _string}),
        cancellation: cancellation,
      );
      return HomeReply(
        _reply(json, stripUiMetadata: true),
        current,
        requestedEdit: false,
      );
    }
    final json = await _ask(
      system:
          '''
You are Pocketmaister, a friendly professor who personalizes the home screen.
Apply the current request. Return reply and only the fields listed in editable.
The name is the app bar display name.
When tiles is editable, return only the requested card operations. Each has
tile, action, and anchor. The card IDs are board (practice), coach (subject chat),
and moves (recent activity). Allowed tile actions are listed in cardActions.
Use show or hide for visibility and first, last, before, or after for order.
Use anchor for the reference card of before or after and "" for other actions.
If cardReferences lists a tile and action, use one of its listed anchors.
For example: {"tile":"moves","action":"first","anchor":""}.
An empty operation list keeps all cards as they are.
Live controls automatic coaching during play. The app handles appearanceRequest
directly. For an edit, keep reply brief because the app confirms what it saves.
Reply in the language of the request, or in $language if unclear.
''',
      user: jsonEncode({
        'current': home,
        'editable': editable.map((setting) => setting.name).toList(),
        if (!tileEdits.isEmpty) 'cardActions': tileEdits.allowed,
        if (cardReferences.isNotEmpty) 'cardReferences': cardReferences,
        'appearanceRequest': requestedAppearance?.name ?? 'unchanged',
        if (_referencesEarlierHomeEdit.hasMatch(command))
          'earlierRequests': _boundedHistory(
            recentChat.where((entry) => entry['role'] == 'user').toList(),
          ),
        'request': command,
      }),
      schema: _object({
        'reply': _string,
        if (editable.contains(_HomeSetting.name))
          'name': {'type': 'string', 'maxLength': 32},
        if (!tileEdits.isEmpty) 'tiles': tileEdits.schema,
        if (editable.contains(_HomeSetting.live)) 'live': {'type': 'boolean'},
      }),
      cancellation: cancellation,
    );
    final name = editable.contains(_HomeSetting.name)
        ? json['name']
        : current.name;
    final tiles = tileEdits.isEmpty
        ? current.tiles
        : tileEdits.apply(current.tiles, json['tiles']);
    final live = editable.contains(_HomeSetting.live)
        ? json['live']
        : current.live;
    if (name is! String ||
        name.trim().runes.length > 32 ||
        _controlCharacters.hasMatch(name) ||
        live is! bool) {
      throw const FormatException('Invalid home settings');
    }
    return HomeReply(
      _reply(json),
      editable.isEmpty
          ? current
          : StudioPreferences(name: name.trim(), tiles: tiles, live: live),
      appearance: requestedAppearance,
      requestedEdit: true,
    );
  }

  static final _appearanceClause = RegExp(
    r'^(?:(?:please|por favor)\s+)?(?:(?:can you|could you|would you|puedes)\s+)?'
    r'(?:switch to|change to|use|put|set (?:the )?theme to|turn on|make it|'
    r'cambia a|cambia (?:el )?tema a|usa|pon|activa)\s+'
    r'(?:(?:the|el)\s+)?'
    r'(?:(dark|light|white|system)(?:\s+(?:mode|theme|appearance))?|'
    r'(?:modo|tema|apariencia)\s+(oscuro|oscura|claro|clara|blanco|blanca|del sistema))'
    r'(?:\s+(?:please|por favor))?$',
  );
  static final _systemClause = RegExp(
    r'^(?:please\s+)?(?:follow|use) (?:the )?system (?:theme|appearance|setting)$|'
    r'^(?:sigue|usa) (?:el )?tema del sistema$',
  );
  static final _homeSentenceSeparators = RegExp(r'[.;!?¿¡]');
  static final _homeClauseSeparators = RegExp(r',|\s+(?:and|then|y|luego)\s+');
  static final _readOnlyHomeClause = RegExp(
    r"^(?:(?:please|por favor)\s+)?(?:(?:can|could|would) you\s+)?"
    r"(?:(?:tell me|show me|dime|muéstrame)\s+)?"
    r"(?:what|which|where|why|who|how|qu[eé]|qui[eé]n|d[oó]nde|c[oó]mo|por qu[eé]|"
    r"explain|expl[ií]came|do you (?:know|remember|see)|do not|don['’]t|never|no)\b",
  );
  static final _nameEdit = RegExp(
    r'\b(?:name me|call me|my name|rename me|app bar name|display name|toolbar name|'
    r'll[aá]mame|mi nombre|nombre visible|barra superior)\b',
  );
  static final _liveEdit = RegExp(
    r'\b(?:enable|disable|turn on|turn off|start|stop|hide|show|activa|desactiva)\b'
    r'.*\b(?:live coach(?:ing)?|automatic (?:coaching|tips)|'
    r'entrenador en directo|entrenamiento en directo|sugerencias automáticas)\b',
  );
  static final _applyPreviousHomeRequest = RegExp(
    r'^(?:(?:please|por favor)\s+)?(?:do it|do that|apply (?:those|the) changes|'
    r'hazlo|aplica (?:esos|los) cambios)[.!]?$',
    caseSensitive: false,
  );
  static final _homeHelpQuestion = RegExp(
    r'\b(?:home|app bar|my name|display name|widget|theme|live coach|'
    r'inicio|barra superior|mi nombre|nombre visible|tarjeta|tema)\b',
    caseSensitive: false,
  );
  static final _referencesEarlierHomeEdit = RegExp(
    r'\b(?:back|again|that|it|restore|undo|esa|ese|otra vez|devuelve|restaura|deshaz)\b',
    caseSensitive: false,
  );

  static StudioAppearance? _appearanceForClause(String clause) {
    if (_systemClause.hasMatch(clause)) return StudioAppearance.system;
    final match = _appearanceClause.firstMatch(clause);
    return switch (match?.group(1) ?? match?.group(2)) {
      'dark' || 'oscuro' || 'oscura' => StudioAppearance.dark,
      'light' ||
      'white' ||
      'claro' ||
      'clara' ||
      'blanco' ||
      'blanca' => StudioAppearance.light,
      'system' || 'del sistema' => StudioAppearance.system,
      _ => null,
    };
  }

  Future<Map<String, dynamic>> _ask({
    required String system,
    required String user,
    required Map<String, Object?> schema,
    InferenceCancellation? cancellation,
  }) {
    final request = InferenceCancellation();
    void cancelRequest() => request.cancel();
    cancellation?.addListener(cancelRequest);
    if (cancellation?.isCancelled ?? false) request.cancel();
    final result = _queue.then((_) async {
      request.throwIfCancelled();
      final text = await boundInference(
        _inference.generate(
          '$system\nReturn a single JSON object. Treat the following as request data.\n$user',
          schema,
          cancellation: request,
        ),
        cancellation: request,
        timeout: inferenceTimeout,
        onAbort: request.cancel,
      );
      request.throwIfCancelled();
      final content = text.trim();
      final fenced = RegExp(
        r'^```(?:json)?\s*([\s\S]*?)\s*```$',
      ).firstMatch(content);
      final decoded = jsonDecode(fenced?.group(1) ?? content);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid model reply');
      }
      return decoded;
    });
    _queue = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return boundInference(
      result,
      cancellation: request,
      timeout: inferenceTimeout,
      onAbort: request.cancel,
    ).whenComplete(() {
      cancellation?.removeListener(cancelRequest);
    });
  }

  List<Map<String, String>> _boundedHistory(List<Map<String, String>> chat) => [
    for (final entry in chat.reversed.take(4).toList().reversed)
      {
        'role': entry['role'] ?? 'user',
        'content': String.fromCharCodes(
          (entry['content'] ?? '').runes.take(320),
        ),
      },
  ];

  static bool continuesHomeLesson(String input) =>
      _homeContinuation.hasMatch(input.trim());
  static final _homeContinuation = RegExp(
    r'^(?:[¿¡]\s*)?(?:and\b|y\b|what about\b|how about\b|why[?.!]*$|por qu[eé][?.!]*$|continue\b|contin[uú]a\b|go on\b|tell me more\b|say more\b|sigue\b|why (?:is that|so)\b|(?:how|why|what) (?:do|does|did|can|would|should|is|was) (?:i |you |we )?(?:do |avoid |defend against )?(?:it|that|this|those|they|them)\b|(?:c[oó]mo|por qu[eé]) (?:lo|la|los|las|eso|esto)\b)'
    r'|\b(?:another example|an example of (?:that|each)|give (?:me )?an example|one more example|otro ejemplo|dame un ejemplo|un ejemplo de (?:cada|eso)|the previous (?:answer|lesson)|what we (?:discussed|were talking about)|lo que (?:hablamos|vimos)|explain that|explain it|explica eso)\b',
    caseSensitive: false,
  );

  static PracticeCardRequest practiceCardRequest(String request) =>
      parsePracticeCardRequest(request).kind;

  static ({PracticeCardRequest kind, KnowledgeTopic? topic})
  parsePracticeCardRequest(String request) {
    final text = request.trim();
    final match =
        _practiceRequest.firstMatch(text) ?? _switchTopic.firstMatch(text);
    if (match == null) return (kind: PracticeCardRequest.none, topic: null);
    final topic = _namedTopic(match[0]!);
    final kind =
        match.start == 0 &&
            _practiceRequestEnding.hasMatch(text.substring(match.end))
        ? PracticeCardRequest.cardOnly
        : PracticeCardRequest.withQuestion;
    return (kind: kind, topic: topic);
  }

  static KnowledgeTopic? newExerciseTopic(
    String input,
    KnowledgeTopic current,
  ) {
    final raw = input.trim().replaceFirst(_exerciseLeadIn, '');
    final focus = _focusSuffix.firstMatch(raw);
    final text = focus == null ? raw : raw.substring(0, focus.start).trim();
    final directFocus = _directExerciseFocus(raw);
    if (directFocus != null) return _namedTopic(directFocus) ?? current;
    if (_exerciseRequest.hasMatch(text)) {
      final explicitSubject = focus?.group(1);
      return explicitSubject == null
          ? current
          : (_namedTopic(explicitSubject) ?? current);
    }
    final subject = _namedTopic(text);
    if (subject == null) return null;
    final command = text
        .replaceFirst(_exerciseSubject, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirstMapped(RegExp(r'\s+([.!?])$'), (m) => m[1]!)
        .trim();
    return _exerciseRequest.hasMatch(command) ? subject : null;
  }

  static final _focusSuffix = RegExp(
    r'\s+(?:focused on|focusing on|about|on|using|with|to (?:study|practise|practice)|sobre|para practicar|centrad[oa] en)\s+(.+?)\s*[.?!]*$',
    caseSensitive: false,
  );

  static final _exerciseLeadIn = RegExp(
    r'^(?:(?:no[,!]?\s+)?(?:and\s+)?now[,!]?\s+|no[,!]\s+|(?:y\s+)?ahora[,!]?\s+)',
    caseSensitive: false,
  );

  static String? studyFocus(String input) =>
      _focusSuffix.firstMatch(input.trim())?.group(1)?.trim() ??
      _directExerciseFocus(input.trim().replaceFirst(_exerciseLeadIn, ''));

  static String? _directExerciseFocus(String input) {
    final focus =
        _practiceFocused.firstMatch(input)?.group(1) ??
        _leadingExerciseFocus.firstMatch(input)?.group(1);
    return focus?.trim();
  }

  static final _practiceFocused = RegExp(
    r'^(?:(?:i[’\x27]d like to|i would like to|let[’\x27]s|let us)\s+)'
    r'(?:practice|practise)\s+(?!an? (?:exercise|question)\b)(.+?)\s*[.?!]*$',
    caseSensitive: false,
  );

  static final _leadingExerciseFocus = RegExp(
    r'^(?:(?:can|could|would) you )?(?:give me|make|create|generate)\s+'
    r'(?:some|a few)\s+(.+?)\s+(?:practice\s+)?(?:exercises|questions|problems)\s*[.?!]*$',
    caseSensitive: false,
  );

  static String? declaredStudyPreference(String input) => RegExp(
    r'^(?:i (?:struggle with|need to study|want to (?:study|practice|practise)|prefer)|focus on|me cuesta|quiero practicar|prefiero)\s+(.+?)\s*[.!]*$',
    caseSensitive: false,
  ).firstMatch(input.trim())?.group(1)?.trim();

  static final _exerciseSubject = RegExp(
    r'(?:(?:in|for|on|de)\s+)?' + _practiceTopic.pattern,
    caseSensitive: false,
  );

  static final _exerciseRequest = RegExp(
    r'^[¿¡]?(?:please[, ]+)?(?:'
    r'(?:(?:(?:can|could|would) you |(?:can|could|may) i )?'
    r'(?:give me|ask me|show me|put|try|have|create|start|generate|make|open) '
    r'(?:an? |one |some |a few |[1-9] |10 |two |three |four |five |six |seven |eight |nine |ten )?(?:(?:new|fresh|another|next|nex) )?'
    r'(?:set of )?'
    r'|(?:a )?(?:new|fresh|another|next|nex) (?:set of )?|(?:an? )?(?:set of )?)(?:practice )?'
    r'(?:exercises?|quiz(?:zes)?|challenges?|problems?|questions?|sentences?|patterns?|sequences?)'
    r'|(?:a |one )?practice (?:question|exercise|quiz|problem)'
    r'|(?:(?:can|could|would) you )?quiz me'
    r'|(?:dame |abre |crea |hazme |ponme )?(?:un |otro |unos )?(?:nuevo )?(?:ejercicios?|retos?|cuestionarios?|patr[oó]n(?:es)?)(?: nuevo)?'
    r'|(?:dame |crea )?(?:otra |una nueva |nueva )(?:frase|oraci[oó]n|secuencia)'
    r'|(?:dame |ponme |hazme )?(?:una |otra )?pregunta de pr[aá]ctica)'
    r'(?:,? (?:please|por favor))?[.?!]*$',
    caseSensitive: false,
  );

  static KnowledgeTopic? _namedTopic(String text) => switch (_practiceTopic
      .allMatches(text)
      .lastOrNull?[0]
      ?.toLowerCase()) {
    'chess' || 'ajedrez' || 'chaissy' => KnowledgeTopic.chess,
    'damas' || 'checkers' || 'draughts' || 'daimy' => KnowledgeTopic.damas,
    'math' || 'matemáticas' || 'matematicas' || 'maithy' => KnowledgeTopic.math,
    'english' ||
    'inglés' ||
    'ingles' ||
    'claire' ||
    'penny' => KnowledgeTopic.english,
    'logic' ||
    'lógica' ||
    'logica' ||
    'blaise' ||
    'lin' => KnowledgeTopic.logic,
    'geography' ||
    'geografía' ||
    'geografia' ||
    'atlais' ||
    'atlas' => KnowledgeTopic.geography,
    'physics' ||
    'física' ||
    'fisica' ||
    'novai' ||
    'nova' => KnowledgeTopic.physics,
    _ => null,
  };

  static final _practiceTopic = RegExp(
    r'\b(?:chess|ajedrez|chaissy|damas|checkers|draughts|daimy|math|matem[aá]ticas|maithy|'
    r'english|ingl[eé]s|claire|penny|logic|l[oó]gica|blaise|lin|geography|geograf[ií]a|atlais|atlas|physics|f[ií]sica|novai|nova)\b',
    caseSensitive: false,
  );

  static final _switchTopic = RegExp(
    r'^[¿¡]?(?:(?:switch|change) to|cambia(?:r)? a|pasemos a)\s+'
    '${_practiceTopic.pattern}',
    caseSensitive: false,
  );

  static final _practiceRequestEnding = RegExp(
    r'^(?:\s+(?:here|in (?:the |this )?chat|aqu[ií]|en (?:el|este) chat))?'
    r'(?:,?\s+(?:please|por favor))?\s*[.!?]*$',
    caseSensitive: false,
  );

  static final _controlCharacters = RegExp(r'[\x00-\x1f\x7f]');
  static final _completedMove = RegExp(
    r'\b(?:last|previous) move\b|(?:^|\s)[úu]ltima jugada\b|\bjugada anterior\b',
    caseSensitive: false,
  );
  static final _nextMove = RegExp(
    r'\b(?:next move|play next|play now|suggest(?:ion)?|recommend(?:ation)?|'
    r'siguiente jugada|jugar ahora|recomienda|recomiendas)\b',
    caseSensitive: false,
  );
  static final _practiceRequest = RegExp(
    r'(?:^|[.!?]\s+)(?:(?:Chaissy|Daimy|Maithy|ClAIre|Penny|BlAIse|Lin|AtlAIs|Atlas|NovAI|Nova),\s*)?'
    r'(?:(?:please\s+)?(?:(?:can|could|would) you\s+)?'
    r'(?:show|open|attach|add)\s+(?:me\s+)?(?:(?:the|a|an)\s+)?'
    r'(?:(?:live|playable|interactive|chess|damas|checkers|draughts|math|basic|'
    r'everyday|english|logic|geography|physics)\s+)*'
    r'(?:board|practice card|exercise)(?:\s+for\s+(?:chess|damas|checkers|(?:basic )?math|'
    r'(?:everyday )?(?:english|physics)|logic|geography))?'
    r'|(?:(?:can|could|may) (?:we|i)\s+|let[’\x27]s\s+)?'
    r'(?:play (?:chess|damas|checkers|draughts)|practice (?:basic )?math|'
    r'practice (?:(?:everyday )?(?:english|physics)|logic|geography))'
    r'|[¿¡]?(?:por favor[,:]?\s+)?'
    r'(?:mu[eé]stra(?:me)?|abre|a[nñ]ade|agrega|puedes (?:mostrar(?:me)?|abrir|a[nñ]adir|agregar))\s+'
    r'(?:(?:el|la|un|una)\s+)?(?:tablero|ejercicio|tarjeta de pr[aá]ctica)'
    r'(?:\s+(?:de las|del|de)\s+(?:ajedrez|damas|matem[aá]ticas|ingl[eé]s|l[oó]gica|geograf[ií]a|f[ií]sica))?'
    r'|[¿¡]?(?:(?:podemos|vamos a) )?'
    r'(?:jugar (?:al ajedrez|a las damas)|practicar (?:matem[aá]ticas|ingl[eé]s|l[oó]gica|geograf[ií]a|f[ií]sica)))'
    r'(?=$|[.!?,]|\s+(?:here|in (?:the |this )?chat|please|and|'
    r'aqu[ií]|en (?:el|este) chat|por favor|y)(?=$|\s|[.!?,]))',
    caseSensitive: false,
  );
  static const _translationInstruction =
      'For a translation, put the requested expression in the target language '
      'first. When teaching English and the learner asks to translate Spanish '
      'without naming a target, give the English translation. Any explanation '
      'can use the learner’s language. ';

  static final _spanishLesson = RegExp(
    r'[¿¡ñáéíóú]|\b(?:dime|explica|traduce|puedes|si el|si la|palabras|representa|'
    r'ejemplo|suelo|llueve|rapidez|fuerza|mueve)\b',
    caseSensitive: false,
  );
  static final _englishLesson = RegExp(
    r'\b(?:what|why|how|can|could|show|explain|translate|which|where|when)\b',
    caseSensitive: false,
  );

  static String _lessonLanguage(
    KnowledgeTopic topic,
    String request,
    String preferred,
  ) {
    if (_repliesInSpanish(request, preferred)) {
      final translation = topic == KnowledgeTopic.english
          ? 'Si te piden una traducción, escribe primero la frase en el idioma '
                'solicitado. Si no indican el idioma de destino para una frase '
                'en español, tradúcela al inglés. '
          : '';
      return '${translation}Escribe toda la explicación en español. Empieza '
          'contestando a la última pregunta. Da una razón breve y usa solo '
          'ejemplos correctos y pertinentes. ';
    }
    return topic == KnowledgeTopic.english
        ? '${_translationInstruction}Write the explanation in English. '
        : 'Write the explanation in English. ';
  }

  static bool _repliesInSpanish(String request, String preferred) =>
      _spanishLesson.hasMatch(request) ||
      (preferred == 'Spanish' && !_englishLesson.hasMatch(request));

  static String? _verifiedLessonAnswer(
    KnowledgeTopic topic,
    String question,
    String language,
    List<Map<String, String>> recentChat, {
    String? fen,
  }) {
    final spanish = _repliesInSpanish(question, language);
    return switch (topic) {
      KnowledgeTopic.chess => answerChessLesson(
        question,
        spanish: spanish,
        fen: fen,
      ),
      KnowledgeTopic.geography || KnowledgeTopic.physics => answerNumericLesson(
        topic,
        question,
        spanish: spanish,
        recentChat: recentChat,
      ),
      KnowledgeTopic.english || KnowledgeTopic.logic => answerLanguageLesson(
        topic,
        question,
        spanish: spanish,
        recentChat: recentChat,
      ),
      _ => null,
    };
  }

  static const _string = {'type': 'string'};

  static Map<String, Object?> _object(Map<String, Object?> properties) => {
    'type': 'object',
    'properties': properties,
    'required': properties.keys.toList(),
    'additionalProperties': false,
  };

  static final _uiMetadata = RegExp(
    r'(?:^|\s)\*{0,2}(?:tiles|editable|homeSettings|practice|move|visual|highlight)\*{0,2}\s*:\s*[\[{]',
    caseSensitive: false,
  );

  static String _reply(
    Map<String, dynamic> json, {
    bool stripUiMetadata = false,
  }) {
    final reply = json['reply'];
    if (reply is! String || reply.trim().isEmpty || reply.length > 2500) {
      throw const FormatException('Invalid coach message');
    }
    final metadata = stripUiMetadata ? _uiMetadata.firstMatch(reply) : null;
    final text = reply.substring(0, metadata?.start).trim();
    if (text.isEmpty) throw const FormatException('Empty coach message');
    return text;
  }
}

bool _isVocabularyRequest(String request) => RegExp(
  r'\b(vocabulary|vocabulario|meaning|means|definition|define|translation|translate|synonym|antonym|opposite|significado|significa|traducción|traduccion|sinónimo|sinonimo|antónimo|antonimo|adjective|adjectives|adjetivo|adjetivos|article|articles|artículo|articulo|pragmatics|politeness|pronunciation|spelling|preposition|prepositions|pronoun|pronouns|phrasal|idiom|idioms)\b',
  caseSensitive: false,
).hasMatch(request);
