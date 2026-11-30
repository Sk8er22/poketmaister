import 'package:poketmaister/presentation/lesson_practice/logic_pattern_guidance.dart';
import 'package:poketmaister/data/lesson_practice/sequence_rule.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/data/studio/skill_chapter.dart';
import 'package:poketmaister/data/coach/controlled_grammar_quiz.dart';
import 'package:poketmaister/data/coach/verified_practice.dart';
import 'package:poketmaister/data/coach/practice_mistake.dart';
import 'package:poketmaister/data/coach/practice_question_set.dart';
import 'package:poketmaister/data/coach/stock_quiz_review.dart';
import 'package:poketmaister/data/coach/english_correction.dart';
import 'package:poketmaister/presentation/math_practice/math_feedback.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/lesson_practice/question_measurements.dart';
import 'dart:async';

import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/coach/noun_plural_quiz.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/data/inference/device_inference.dart';

import 'package:poketmaister/data/math_practice/math_calculation.dart';
import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';
import 'package:poketmaister/data/lesson_practice/controlled_sentence.dart';
import 'package:poketmaister/presentation/lesson_practice/word_pattern_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';
import 'package:poketmaister/presentation/math_practice/math_practice_controller.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/topic_labels.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:poketmaister/app/l10n/strings.dart';

class KnowledgeStudio {
  KnowledgeStudio(
    this.chess, {
    DamasController? initialDamas,
    MathPracticeController? initialMath,
  }) : topic = chess.selectedHomeTopic,
       damas = initialDamas ?? DamasController(),
       math = initialMath ?? MathPracticeController() {
    damasTutor = SubjectTutor(
      topic: KnowledgeTopic.damas,
      studio: chess,
      damas: damas,
      revision: () => damas.revision,
      context: () => damas.coachContext,
      trailContext: () => _trailTutorContext(KnowledgeTopic.damas),
      candidates: () => damas.candidateMoves,
      play: _playDamas,
      live: () => _canCoachDamasLive,
    );
    mathTutor = SubjectTutor(
      topic: KnowledgeTopic.math,
      studio: chess,
      revision: () => math.revision,
      scope: () => math.questionRevision,
      context: () => math.coachContext,
      trailContext: () => _trailTutorContext(KnowledgeTopic.math),
      submitPracticeAnswer: math.trySubmitChatAnswer,
      applyVisual: _applyVisual,
      live: () => _canGuideActivity(KnowledgeTopic.math),
    );
    _lessonTutors = {
      for (final subject in KnowledgeTopic.values.where(
        (topic) => topic.usesLessonPractice,
      ))
        subject: SubjectTutor(
          topic: subject,
          studio: chess,
          revision: () => _activityRevision(subject),
          scope: () => _lessonScope(subject),
          context: () => _lessonContext(subject),
          trailContext: () => _trailTutorContext(subject),
          submitPracticeAnswer: (text) => _submitLessonAnswer(subject, text),
          explainPractice: subject == KnowledgeTopic.logic
              ? _explainLogic
              : null,
          applyVisual: _applyVisual,
          applyRequestedVisual: _applyRequestedVisual,
          showingLab: () => lessonSession(subject).exploring,
          live: () => _canGuideActivity(subject),
        ),
    };
    _lastChapterBand = chess.trailBand;
    chess.addListener(_syncChapterBand);
    _damasPaths = damas.playedPaths;
    _damasMatchNumber = damas.matchNumber;
    damas.addListener(damasTutor.positionChanged);
    damas.addListener(_recordDamasActivity);
    damas.addListener(_recordBoardTarget);
    _mathAttempts = math.totalAttempts;
    _mathOperation = math.operation;
    math.addListener(mathTutor.positionChanged);
    math.addListener(_recordMathActivity);
    chess.addListener(_recordBoardTarget);
    chess.addListener(_syncHomeLesson);
    chess.addListener(_syncDamasLive);
    damasTutor.addListener(_syncDamasLive);
    changes = Listenable.merge([
      chess,
      damas,
      math,
      damasTutor,
      mathTutor,
      ..._lessonTutors.values,
      _lessonChanges,
    ]);
    navigate(StudioScreen.home);
  }

  final StudioController chess;
  late final Future<Map<KnowledgeTopic, StudyMemory>> starTrailMemories =
      _loadStarTrail();

  Future<Map<KnowledgeTopic, StudyMemory>> _loadStarTrail() async {
    final subjects = KnowledgeTopic.values;
    final memories = await Future.wait(subjects.map(chess.studyMemory));
    return Map.fromIterables(subjects, memories);
  }

  final DamasController damas;
  final MathPracticeController math;
  late final SubjectTutor damasTutor;
  late final SubjectTutor mathTutor;
  late final Map<KnowledgeTopic, SubjectTutor> _lessonTutors;
  final _lessonAttempts =
      <
        KnowledgeTopic,
        ({
          int correct,
          int total,
          LessonPracticeAnswer last,
          int round,
          int questionIndex,
        })
      >{};
  final _lessonChanges = ValueNotifier(0);
  Timer? _starCelebrationTimer;
  ({KnowledgeTopic subject, int count})? _starCelebration;
  int? get celebratingStars =>
      _starCelebration?.subject == topic ? _starCelebration?.count : null;

  void _celebrateStar(KnowledgeTopic subject, int count) {
    if (_closed || topic != subject || screen == StudioScreen.home) return;
    _starCelebrationTimer?.cancel();
    _starCelebration = (subject: subject, count: count);
    _lessonChanges.value++;
    _starCelebrationTimer = Timer(const Duration(seconds: 4), () {
      if (_closed) return;
      _starCelebration = null;
      _lessonChanges.value++;
    });
  }

  Future<void> playStarChallenge(KnowledgeTopic subject) async {
    openSession(subject);
    if (subject.usesLessonPractice) {
      setLessonMode(subject, false);
      final session = lessonSession(subject);
      final total = session.questions(subject, _spanish ? 'es' : 'en').length;
      if (session.selected != null && session.questionIndex + 1 == total) {
        await newExercise(subject);
      }
    } else if ((subject.isBoardGame && _pendingBoardTarget[subject] == null) ||
        (subject == KnowledgeTopic.math && math.solved)) {
      await newExercise(subject);
    }
  }

  late TrailBand? _lastChapterBand;
  final _chapters = <KnowledgeTopic, ({TrailSkill skill, TrailBand band})>{};

  void _syncChapterBand() {
    if (_lastChapterBand == chess.trailBand) return;
    _lastChapterBand = chess.trailBand;
    for (final subject in KnowledgeTopic.values) {
      _clearChapter(subject);
    }
  }

  final _chapterEpoch = <KnowledgeTopic, int>{};

  TrailSkill? get activeChapter {
    final chapter = _chapters[topic];
    if (chapter == null || chapter.band != chess.trailBand) return null;
    return chapter.skill;
  }

  void _clearChapter(KnowledgeTopic subject) {
    _chapterEpoch.update(subject, (value) => value + 1, ifAbsent: () => 1);
    if (_chapters.remove(subject) != null && !_closed) _lessonChanges.value++;
  }

  Future<void> continueChapter() async {
    final subject = topic;
    final skill = activeChapter;
    if (skill == null) return;
    await newExercise(
      subject,
      correction: (family: skill.family, mode: skill.mode),
      keepPresentation: true,
    );
  }

  final _sessions = <KnowledgeTopic, LessonSession>{};
  final _lastLab =
      <
        KnowledgeTopic,
        ({Object scope, int wordRevision, LabObservation observation})
      >{};
  late List<String> _damasPaths;
  late int _damasMatchNumber;
  StudioMessage? _lastHomeReply;
  late int _mathAttempts;
  late MathOperation _mathOperation;

  bool get _spanish => chess.language == 'Spanish';
  LessonSession lessonSession(KnowledgeTopic topic) =>
      _sessions.putIfAbsent(topic, LessonSession.new);

  CoachVisual? activeVisual(KnowledgeTopic value) {
    if (!value.usesLessonPractice) return null;
    final session = lessonSession(value);
    if (session.exploring) {
      return session.visual ?? CoachVisual.defaultFor(value);
    }
    return session.inlineVisual ?? questionVisual(value);
  }

  // Only offer a diagram when its subject directly matches the question.
  // Sentence and pattern labs contain independent exercises, not quiz data.
  CoachVisual? questionVisual(KnowledgeTopic subject) {
    if (!subject.usesLessonPractice) return null;
    final session = lessonSession(subject);
    final questions = session.questions(subject, _spanish ? 'es' : 'en');
    final question = questions.elementAtOrNull(session.questionIndex);
    if (question == null) return null;
    final family = stockQuizPracticeFamily(subject, question);
    final authored = _authored[subject];
    final matchedFamily =
        authored != null && authored.questions.contains(question)
        ? _reviewFamily(authored)
        : family;
    return switch (matchedFamily) {
      'geography_hemisphere' => CoachVisual.latitude,
      'geography_scale' => CoachVisual.mapScale,
      'physics_net_force' => CoachVisual.forces,
      'physics_conduction' => CoachVisual.heatFlow,
      'physics_speed' || 'physics_distance' => CoachVisual.motion,
      _ => null,
    };
  }

  String? questionHint(KnowledgeTopic subject) {
    if (subject != topic || !subject.usesLessonPractice) return null;
    final session = lessonSession(subject);
    final question = session
        .questions(subject, _spanish ? 'es' : 'en')
        .elementAtOrNull(session.questionIndex);
    if (question == null) return null;
    final authored = _authored[subject];
    final family = authored != null && authored.questions.contains(question)
        ? _reviewFamily(authored)
        : stockQuizPracticeFamily(subject, question);
    return question.hint ??
        _practiceHint('hint') ??
        _trailSkillHint(
          family ?? '',
          lookupStrings(Locale(_spanish ? 'es' : 'en')),
        );
  }

  CoachHighlight? activeHighlight(KnowledgeTopic topic) {
    final visual = activeVisual(topic);
    if (visual == null) return null;
    final highlight = lessonSession(topic).highlight;
    return highlight?.visual == visual ? highlight : null;
  }

  bool canReturnToExercise(KnowledgeTopic subject) =>
      subject.usesLessonPractice &&
      lessonSession(subject).exerciseBeforeTool != null;

  void _startExerciseDetour(KnowledgeTopic subject, CoachVisual target) {
    final session = lessonSession(subject);
    if (session.exerciseBeforeTool != null ||
        (session.exploring && activeVisual(subject) == target)) {
      return;
    }
    session.exerciseBeforeTool = (
      exploring: session.exploring,
      visual: session.visual,
      highlight: session.highlight,
    );
  }

  void returnToExercise(KnowledgeTopic subject) {
    if (!subject.usesLessonPractice) return;
    final session = lessonSession(subject);
    final original = session.exerciseBeforeTool;
    if (original == null) return;
    session.exploring = original.exploring;
    session.visual = original.visual;
    session.highlight = original.highlight;
    session.exerciseBeforeTool = null;
    session.activityEpoch++;
    session.revision++;
    _lessonChanges.value++;
  }

  void openStandaloneVisual(CoachVisual visual) {
    if (_closed || topic != visual.topic || !visual.topic.usesLessonPractice) {
      return;
    }
    if (!lessonSession(visual.topic).exploring &&
        (visual.topic == KnowledgeTopic.physics ||
            visual.topic == KnowledgeTopic.geography)) {
      showVisual(visual);
      return;
    }
    _startExerciseDetour(visual.topic, visual);
    setLessonMode(visual.topic, true);
    showVisual(visual);
  }

  void showVisual(CoachVisual visual, {CoachHighlight? highlight}) {
    if (_closed || topic != visual.topic) return;
    _applyRequestedVisual(visual, highlight: highlight);
    _subjectTutor(topic)?.addPracticeMessages([
      StudioMessage(
        user: true,
        notice: ChatNotice.visualSelected,
        visual: visual,
        highlight: highlight,
      ),
      StudioMessage(
        text:
            highlight?.explanation(spanish: _spanish) ??
            visual.explanation(spanish: _spanish),
        practiceCard: true,
      ),
    ]);
  }

  void _applyRequestedVisual(CoachVisual visual, {CoachHighlight? highlight}) {
    if (visual.topic.usesLessonPractice) {
      final session = lessonSession(visual.topic);
      if (!session.exploring &&
          (visual.topic == KnowledgeTopic.physics ||
              visual.topic == KnowledgeTopic.geography)) {
        final changed = activeVisual(visual.topic) != visual;
        session.inlineVisual = questionVisual(visual.topic) == visual
            ? null
            : visual;
        session.highlight = highlight?.visual == visual ? highlight : null;
        if (changed) session.setExperimentStep(0);
        session.revision++;
        _lessonChanges.value++;
        return;
      }
      if (!session.exploring && questionVisual(visual.topic) != visual) {
        _startExerciseDetour(visual.topic, visual);
        setLessonMode(visual.topic, true);
      }
    }
    _applyVisual(visual, highlight: highlight);
  }

  void _applyVisual(CoachVisual visual, {CoachHighlight? highlight}) {
    if (visual == CoachVisual.numberLine) {
      if (!math.numberLineExpanded) {
        math.numberLineExpanded = true;
        _lessonChanges.value++;
      }
      return;
    }
    final session = lessonSession(visual.topic);
    final valid = highlight?.visual == visual ? highlight : null;
    if (!session.exploring) {
      if (activeVisual(visual.topic) != visual) return;
      session.highlight = valid;
      session.revision++;
      _lessonChanges.value++;
      return;
    }
    if (activeVisual(visual.topic) == visual &&
        (valid == null || session.highlight == valid)) {
      return;
    }
    if (session.exerciseBeforeTool == null) _clearChapter(visual.topic);
    session.visual = visual;
    session.highlight = valid;
    session.exploring = true;
    session.activityEpoch++;
    session.revision++;
    _lessonChanges.value++;
  }

  void setLessonMode(KnowledgeTopic topic, bool exploring) {
    final session = lessonSession(topic);
    if (session.exploring == exploring) return;
    if (session.exerciseBeforeTool == null) _clearChapter(topic);
    session.exploring = exploring;
    session.activityEpoch++;
    session.revision++;
    lessonTutor(topic).addPracticeMessages([
      StudioMessage(
        user: true,
        notice: exploring
            ? ChatNotice.lessonExploreSelected
            : ChatNotice.lessonQuizSelected,
      ),
      StudioMessage(
        text: exploring
            ? (_spanish
                  ? 'Cambia una opción y vemos qué ocurre.'
                  : 'Change a setting and see what happens.')
            : (_spanish
                  ? 'Continuemos con tu pregunta.'
                  : 'Let’s continue with your question.'),
        practiceCard: true,
      ),
    ]);
  }

  String? _reviewFamily(AuthoredExercise exercise) =>
      LocalCoach.englishReviewFocus(exercise) ?? exercise.practiceFamily;

  ({PracticeGoal goal, String prompt})? _currentPractice(
    KnowledgeTopic subject,
  ) {
    final active = _authored[subject];
    if (subject.isBoardGame) {
      if (!isBoardExercise || active?.practiceFamily == null) return null;
      return (
        goal: (family: active!.practiceFamily!, mode: subject.name),
        prompt: active.fingerprint,
      );
    }
    if (subject == KnowledgeTopic.math) {
      return (
        goal: (
          family:
              (math.instruction == null ? null : active?.practiceFamily) ??
              mathMistakeFamily(math.problem) ??
              math.operation.name,
          mode: 'math',
        ),
        prompt: math.problem.expression,
      );
    }
    final session = lessonSession(subject);
    final lab = session.lab;
    if (!session.exploring) {
      final questions = session.questions(subject, _spanish ? 'es' : 'en');
      final question = questions.elementAtOrNull(session.questionIndex);
      if (question == null) return null;
      final family = active != null && active.questions.contains(question)
          ? _reviewFamily(active)
          : stockQuizPracticeFamily(subject, question);
      if (family == null) return null;
      return (
        goal: (family: family, mode: 'quiz'),
        prompt: _questionEvidence(question),
      );
    }
    final visual = activeVisual(subject);
    final patternFamily = visual == CoachVisual.pattern
        ? patternMistakeFamily(lab.currentPattern)
        : null;
    return switch (visual) {
      CoachVisual.pattern when patternFamily != null => (
        goal: (family: patternFamily, mode: 'pattern'),
        prompt: lab.currentPattern.terms.join(', '),
      ),
      CoachVisual.sentence => (
        goal: (
          family: active?.sentence != null
              ? _reviewFamily(active!) ?? 'simple'
              : 'simple',
          mode: 'sentence',
        ),
        prompt: lab.currentSentence.order
            .map((i) => lab.currentSentence.chunks[i])
            .join(' '),
      ),
      CoachVisual.forces => (
        goal: (family: 'physics_net_force', mode: 'quiz'),
        prompt: 'forces ${lab.leftForce} ${lab.rightForce}',
      ),
      CoachVisual.mapScale => (
        goal: (family: 'geography_scale', mode: 'quiz'),
        prompt: 'scale ${lab.kilometresPerCm}',
      ),
      _ => null,
    };
  }

  String _questionEvidence(LessonQuestion question) {
    final accepted = [
      for (var i = 0; i < question.options.length; i++)
        if (question.isCorrect(i)) question.options[i],
    ]..sort();
    return '${question.prompt} ${accepted.join(' | ')}';
  }

  void _addTutorMessages(KnowledgeTopic subject, List<StudioMessage> messages) {
    if (subject == KnowledgeTopic.chess) {
      chess.addPracticeMessages(messages);
    } else {
      _subjectTutor(subject)!.addPracticeMessages(messages);
    }
  }

  String? _explainLogic(String input) {
    final labels = lookupStrings(Locale(_spanish ? 'es' : 'en'));
    const subject = KnowledgeTopic.logic;
    final session = lessonSession(subject);
    if (session.exploring) {
      return logicPatternGuidance(
        labels,
        input,
        exercise: session.lab.currentPattern,
        selectedNumber: session.lab.sequenceChoice,
      );
    }
    final question = session.questions(
      subject,
      _spanish ? 'es' : 'en',
    )[session.questionIndex];
    final authored = _authored[subject];
    final family = authored != null && authored.questions.contains(question)
        ? authored.practiceFamily
        : stockQuizPracticeFamily(subject, question);
    return logicPatternGuidance(
      labels,
      input,
      question: question,
      selectedOption: session.selected,
      quizPattern: const {
        'logic_pattern',
        'logic_doubling',
        'logic_letters',
      }.contains(family),
    );
  }

  String? _trailSkillHint(String family, Strings s) => switch (family) {
    'english_colors' => s.trailHint_english_colors,
    'english_animals' => s.trailHint_english_animals,
    'english_greetings' => s.trailHint_english_greetings,
    'english_article' => s.trailHint_english_article,
    'english_agreement' => s.trailHint_english_agreement,
    'english_past' => s.trailHint_english_past,
    'english_polite' => s.trailHint_english_polite,
    'english_price' => s.trailHint_english_price,
    'logic_simple_shapes' => s.trailHint_logic_simple_shapes,
    'logic_before_after' => s.trailHint_logic_before_after,
    'logic_simple_patterns' => s.trailHint_logic_simple_patterns,
    'logic_letters' => s.trailHint_logic_letters,
    'logic_doubling' => s.trailHint_logic_doubling,
    'logic_pattern' => s.trailHint_logic_pattern,
    'logic_conditional' => s.trailHint_logic_conditional,
    'logic_converse' => s.trailHint_logic_converse,
    'logic_disjunction' => s.trailHint_logic_disjunction,
    'geography_land_water' => s.trailHint_geography_land_water,
    'geography_map_pictures' => s.trailHint_geography_map_pictures,
    'geography_near_far' => s.trailHint_geography_near_far,
    'geography_ocean' => s.trailHint_geography_ocean,
    'geography_capital' => s.trailHint_geography_capital,
    'geography_climate' => s.trailHint_geography_climate,
    'geography_scale' => s.trailHint_geography_scale,
    'geography_contours' => s.trailHint_geography_contours,
    'geography_hemisphere' => s.trailHint_geography_hemisphere,
    'physics_push_pull' => s.trailHint_physics_push_pull,
    'physics_falling' => s.trailHint_physics_falling,
    'physics_motion' => s.trailHint_physics_motion,
    'physics_force_unit' => s.trailHint_physics_force_unit,
    'physics_speed' => s.trailHint_physics_speed,
    'physics_inertia' => s.trailHint_physics_inertia,
    'physics_net_force' => s.trailHint_physics_net_force,
    'physics_velocity' => s.trailHint_physics_velocity,
    'physics_conduction' => s.trailHint_physics_conduction,
    _ => null,
  };

  String? _practiceHint(String input) {
    final subject = topic;
    final item = _currentPractice(subject);
    final s = lookupStrings(Locale(_spanish ? 'es' : 'en'));
    final lab = subject.usesLessonPractice ? lessonSession(subject).lab : null;
    final session = subject.usesLessonPractice ? lessonSession(subject) : null;
    final questionHint = session != null && !session.exploring
        ? session
              .questions(subject, _spanish ? 'es' : 'en')[session.questionIndex]
              .hint
        : null;
    final family = item?.goal.family;
    final logicHint = subject == KnowledgeTopic.logic
        ? _explainLogic(input)
        : null;
    final hint =
        questionHint ??
        switch (subject) {
          KnowledgeTopic.math => switch (math.operation) {
            MathOperation.addition => s.practiceHintAdd(
              math.problem.left,
              math.problem.right,
            ),
            MathOperation.subtraction => s.practiceHintSubtract(
              math.problem.left,
              math.problem.right,
            ),
            MathOperation.multiplication => s.practiceHintMultiply(
              math.problem.left,
              math.problem.right,
            ),
            MathOperation.division => s.practiceHintDivide(
              math.problem.left,
              math.problem.right,
            ),
          },
          KnowledgeTopic.logic when logicHint != null => logicHint,
          _ when item?.goal.mode == 'sentence' => sentenceOrderHint(
            s,
            lab!.currentSentence,
          ),
          _ when subject.isBoardGame && item != null => s.practiceHintBoard(
            _instruction(_authored[subject]!),
          ),
          _ => switch (family) {
            'physics_net_force' => s.practiceHintForce,
            'physics_force' => s.practiceHintCombinedForces,
            'physics_speed' => s.practiceHintSpeed,
            'physics_distance' => s.practiceHintDistance,
            'geography_direction' => s.practiceHintDirection,
            'geography_scale' => s.practiceHintScale,
            'geography_hemisphere' => s.practiceHintHemisphere,
            'logic_converse' => s.practiceHintConverse,
            'logic_conditional' => s.practiceHintConditional,
            _ => null,
          },
        };
    return hint ??
        (chess.trailBand == null ? null : _trailSkillHint(family ?? '', s));
  }

  Future<bool> _givePracticeHint(String input) async {
    final subject = topic;
    final item = _currentPractice(subject);
    final hint = _practiceHint(input);
    if (hint == null) return false;
    _addTutorMessages(subject, [
      StudioMessage(user: true, text: input),
      StudioMessage(text: hint, practiceCard: true),
    ]);
    if (item != null) {
      final memory = await chess.studyMemory(subject);
      memory.noteHelp(item.goal, item.prompt);
      unawaited(chess.saveStudyMemory(subject));
    }
    return true;
  }

  void recordLabObservation(KnowledgeTopic topic, LabObservation observation) {
    final scope = _lessonScope(topic);
    final session = lessonSession(topic);
    final record = (
      scope: scope,
      wordRevision: session.lab.wordRevision,
      observation: observation,
    );
    if (_lastLab[topic] == record) return;
    _lastLab[topic] = record;
    session.revision++;
    final s = lookupStrings(Locale(_spanish ? 'es' : 'en'));
    final lab = session.lab;
    if (observation.correct case final correct? when session.exploring) {
      final item = _currentPractice(topic);
      if (item != null) {
        final authored = _authored[topic];
        final checkedResult = switch (activeVisual(topic)) {
          CoachVisual.sentence => lab.sentenceCorrect,
          CoachVisual.pattern when lab.sequenceChoice != null =>
            switch (SequenceRule.fromTerms(lab.currentPattern.terms)) {
              final rule? => lab.sequenceChoice == rule.answer,
              null => null,
            },
          CoachVisual.forces => lab.forcePredictionCorrect,
          CoachVisual.mapScale => lab.mapPredictionCorrect,
          _ => null,
        };
        _rememberAnswer(
          topic,
          authored?.skill ?? item.goal.family,
          item.prompt,
          observation.input,
          correct,
          observation.result,
          verified: session.exploring && checkedResult == correct,
          caption: observation.result,
          goal: !correct && activeVisual(topic) == CoachVisual.sentence
              ? _englishCorrection(observation.input, [
                      for (final order in sentenceAcceptedOrders(
                        lab.currentSentence,
                      ))
                        formatSentence(lab.currentSentence, order),
                    ]) ??
                    item.goal
              : item.goal,
          structure: authored?.englishPattern?.structure,
        );
      }
    }
    final forceGap = (lab.rightForce - lab.leftForce).abs().round();
    final suggestion = switch (activeVisual(topic)) {
      CoachVisual.forces when forceGap == 0 => s.labForcesBalancedNext,
      CoachVisual.forces => s.labForcesNext(forceGap),
      CoachVisual.heatFlow when lab.leftTemperature == lab.rightTemperature =>
        s.labHeatBalancedNext,
      CoachVisual.heatFlow => s.labHeatNext(
        (lab.leftTemperature - lab.rightTemperature).abs().round(),
      ),
      CoachVisual.mapScale => s.labMapNext(
        lab.kilometresPerCm.toStringAsFixed(1),
      ),
      CoachVisual.latitude when lab.latitude == 0 => s.labEquatorNext,
      CoachVisual.latitude => s.labLatitudeNext(lab.latitude.abs().round()),
      CoachVisual.motion => s.labMotionNext(lab.speed.toStringAsFixed(1)),
      _ => null,
    };
    lessonTutor(topic).recordFeedback(
      observation.input,
      suggestion == null
          ? observation.result
          : '${observation.result} $suggestion',
      correct: observation.correct,
      guide: observation.correct == null && topic != KnowledgeTopic.english,
    );
  }

  void finishRound(KnowledgeTopic topic, int correct, int total) {
    lessonTutor(topic).addPracticeMessages([
      StudioMessage(
        roundScore: (correct: correct, total: total),
        practiceTone: PracticeTone.celebration,
        practiceCard: true,
      ),
    ]);
  }

  void advanceLessonQuiz(KnowledgeTopic subject, {bool retry = false}) {
    if (subject != topic || !subject.usesLessonPractice) return;
    final session = lessonSession(subject);
    if (session.exploring || session.selected == null) return;
    final questions = session.questions(subject, _spanish ? 'es' : 'en');
    if (retry) {
      if (!quizAnswerCanRetry(
        subject,
        questions[session.questionIndex].isCorrect(session.selected!),
      )) {
        return;
      }
      session.retry();
    } else {
      if (session.questionIndex + 1 >= questions.length) return;
      _clearChapter(subject);
      session.next(newRound: false);
    }
    final labels = lookupStrings(Locale(_spanish ? 'es' : 'en'));
    lessonTutor(subject).addPracticeMessages([
      StudioMessage(
        user: true,
        text: retry ? labels.lessonTryAgain : labels.lessonNextQuestion,
      ),
      StudioMessage(
        text: labels.practiceCurrentQuestion(
          questions[session.questionIndex].prompt,
        ),
        practiceCard: true,
      ),
    ]);
  }

  void startNextRound(KnowledgeTopic topic) {
    unawaited(newExercise(topic));
  }

  final _exerciseRequests = <KnowledgeTopic, InferenceCancellation>{};
  final _exerciseSequences = <KnowledgeTopic, int>{};
  final _installedExercises = <KnowledgeTopic, int>{};
  int get exerciseVersion => _installedExercises[topic] ?? 0;

  final _authored = <KnowledgeTopic, AuthoredExercise>{};
  final _quizSets = <KnowledgeTopic, ({String focus, int count})>{};
  final _exerciseErrors = <KnowledgeTopic, String>{};
  String? get exerciseError => _exerciseErrors[topic];
  final _pendingBoardTarget = <KnowledgeTopic, AuthoredExercise>{};
  String _instruction(AuthoredExercise exercise) {
    final labels = lookupStrings(Locale(_spanish ? 'es' : 'en'));
    if (exercise.sentence case final sentence?) {
      return LocalCoach.communicativeFamily(exercise.practiceFamily ?? '') !=
              null
          ? exercise.instruction
          : sentenceOrderHint(labels, sentence);
    }
    if (exercise.math != null) return labels.practiceMathInstruction;
    final target = exercise.targetMove;
    if (target == null) return exercise.instruction;
    return switch (exercise.practiceFamily) {
      'capture' => labels.boardPracticeCapture,
      'check' => labels.boardPracticeCheck,
      'development' => labels.boardPracticeDevelopment,
      'evasion' => labels.boardPracticeEvasion,
      'quiet' => labels.boardPracticeQuiet,
      'central' => labels.boardPracticeCentral,
      'promotion' => labels.boardPracticePromotion,
      _ => '${exercise.instruction} ${labels.exerciseBoardGoal(target)}',
    };
  }

  String? get practiceInstruction {
    final item = _authored[topic];
    if (item == null || topic == KnowledgeTopic.math) return null;
    if (topic.isBoardGame) return isBoardExercise ? _instruction(item) : null;
    final exploring = lessonSession(topic).exploring;
    if (_quizSets[topic] case final set? when !exploring) {
      final labels = lookupStrings(Locale(_spanish ? 'es' : 'en'));
      final title = labels.topicQuizTitle(
        set.focus.isEmpty ? topic.label(labels) : set.focus,
        item.questions.length,
      );
      return item.fingerprint.startsWith('topic:')
          ? '$title\n${item.instruction}'
          : title;
    }
    if (!exploring && item.questions.any((q) => q.prompt == item.instruction)) {
      return null;
    }
    final authoredLab = item.sentence != null || item.pattern != null;
    return exploring == authoredLab ? _instruction(item) : null;
  }

  String? get boardExerciseInstruction =>
      isBoardExercise ? practiceInstruction : null;

  void _recordBoardTarget() {
    final item = _pendingBoardTarget[topic];
    if (item == null || screen == StudioScreen.home || !isBoardExercise) return;
    final ply = item.moves.length;
    final move = topic == KnowledgeTopic.chess
        ? (chess.match.history.length > ply
              ? chess.match.history[ply].uci
              : null)
        : (damas.playedPaths.length > ply ? damas.playedPaths[ply] : null);
    if (move == null) return;
    _pendingBoardTarget.remove(topic);
    final target = item.targetMove!;
    final correct = item.boardAcceptedMoves.isEmpty
        ? move == target
        : item.boardAcceptedMoves.contains(move);
    final labels = lookupStrings(Locale(_spanish ? 'es' : 'en'));
    _rememberAnswer(
      topic,
      item.practiceFamily ?? item.skill,
      item.practiceFamily == null ? _instruction(item) : item.fingerprint,
      move,
      correct,
      item.practiceFamily == null
          ? labels.exerciseBoardGoal(target)
          : _instruction(item),
      verified: true,
      caption: '${_instruction(item)} — $move',
      goal: _currentPractice(topic)?.goal,
    );
    final feedback = [
      StudioMessage(
        text: item.practiceFamily == null
            ? (correct
                  ? labels.exerciseTargetMatched(move)
                  : labels.exerciseTargetMissed(move, target))
            : (correct
                  ? labels.boardPracticeMet(move)
                  : labels.boardPracticeMissed(move, target)),
        practiceTone: correct ? PracticeTone.correct : PracticeTone.retry,
      ),
    ];
    if (topic == KnowledgeTopic.chess) {
      chess.addPracticeMessages(feedback);
    } else {
      damasTutor.addPracticeMessages(feedback);
    }
  }

  PracticeGoal? _englishCorrection(
    String answer,
    List<String> accepted, {
    String prompt = '',
  }) {
    final correction = deriveEnglishCorrection(
      selected: answer,
      accepted: accepted,
      prompt: prompt,
    );
    return correction == null ? null : (family: correction.key, mode: 'quiz');
  }

  final _lastMistake = <KnowledgeTopic, PracticeGoal>{};
  bool canReviewMistake(KnowledgeTopic subject) =>
      _lastMistake.containsKey(subject);
  Future<void> reviewMistake(KnowledgeTopic subject) =>
      newExercise(subject, correction: _lastMistake[subject]);

  final _savedEvidence = <KnowledgeTopic, Future<void>>{};

  void _rememberAnswer(
    KnowledgeTopic subject,
    String skill,
    String prompt,
    String answer,
    bool correct,
    String feedback, {
    required bool verified,
    String? structure,
    String? quizFamily,
    PracticeGoal? goal,
    String? caption,
  }) {
    if (!correct) {
      if (goal != null) {
        _lastMistake[subject] = goal;
      } else {
        _lastMistake.remove(subject);
      }
    }
    final chapterEpoch = _chapterEpoch[subject] ?? 0;
    final chapterVersion = _installedExercises[subject];
    final chapterBand = chess.trailBand;
    final chapterRevision = _activityRevision(subject);
    final chapterScope = subject.usesLessonPractice
        ? _lessonScope(subject)
        : null;
    final write = _storeAnswer(
      subject,
      skill,
      prompt,
      answer,
      correct,
      feedback,
      structure,
      goal,
      quizFamily,
      verified,
      caption,
      chapterEpoch,
      chapterVersion,
      chapterBand,
      chapterRevision,
      chapterScope,
    );
    _savedEvidence[subject] = write;
  }

  Future<void> _storeAnswer(
    KnowledgeTopic subject,
    String skill,
    String prompt,
    String answer,
    bool correct,
    String feedback,
    String? structure,
    PracticeGoal? goal,
    String? quizFamily,
    bool verified,
    String? caption,
    int chapterEpoch,
    int? chapterVersion,
    TrailBand? chapterBand,
    int chapterRevision,
    Object? chapterScope,
  ) async {
    final transcript = _subjectTutor(subject)?.messages ?? chess.matchChat;
    final firstNewMessage = transcript.length;
    final answeredGoal = _currentPractice(subject)?.goal;
    final band = chess.trailBand;
    // The caller adds the graded response immediately after starting this write.
    // Capture that exact message before waiting for storage or later attempts.
    final pendingResponse = Future<StudioMessage?>.microtask(() {
      final expected = correct ? PracticeTone.correct : PracticeTone.retry;
      return transcript
          .skip(firstNewMessage)
          .where((m) => m.practiceTone == expected)
          .firstOrNull;
    });
    final memory = await chess.studyMemory(subject);
    if (verified && correct && memory.earnPracticeStar(prompt)) {
      _celebrateStar(subject, memory.stars);
    }
    var learnedNow = false;
    var addedExample = false;
    if (verified && correct && goal != null) {
      final wasLearned = memory.hasLearned(goal.family);
      if (memory.recordSkillDemonstration(
        goal.family,
        prompt,
        caption: caption,
      )) {
        addedExample = true;
        if (memory.skillExamples(goal.family) == 1 &&
            chapterBand != null &&
            chapterVersion != null &&
            chapterEpoch == (_chapterEpoch[subject] ?? 0) &&
            chapterVersion == _installedExercises[subject] &&
            chapterBand == chess.trailBand &&
            chapterRevision == _activityRevision(subject) &&
            topic == subject &&
            screen != StudioScreen.home &&
            (!subject.usesLessonPractice ||
                chapterScope == _lessonScope(subject)) &&
            answeredGoal?.family == goal.family) {
          final pathSkill = learningPath(
            subject,
            chapterBand,
          ).where((item) => item.family == goal.family).firstOrNull;
          if (pathSkill != null) {
            _chapters[subject] = (skill: pathSkill, band: chapterBand);
          }
        }
        learnedNow = !wasLearned && memory.hasLearned(goal.family);
        if (!_closed) _lessonChanges.value++;
      }
    }
    final milestone = memory.recordAnswer(
      quizFamily: quizFamily,
      goal: goal,
      skill: skill,
      prompt: prompt,
      answer: answer,
      correct: correct,
      feedback: feedback,
      structure: structure,
    );
    unawaited(chess.saveStudyMemory(subject));
    if (!_closed) {
      final labels = lookupStrings(Locale(_spanish ? 'es' : 'en'));
      final notes = <String>[
        if (milestone == PracticeMilestone.solvedWithHelp)
          labels.practiceSolvedWithHelp,
        if (milestone == PracticeMilestone.independentReview)
          labels.practiceIndependentReview,
      ];
      if (verified && goal != null && answeredGoal != null && band != null) {
        final progress = LearningPathProgress(subject, band, memory);
        final answered = progress.skills
            .where((s) => s.family == answeredGoal.family)
            .firstOrNull;
        if (answered != null) {
          if (!correct) {
            notes.add(labels.pathAnswerRetry(answered.action(labels)));
          } else if (goal.family == answered.family && learnedNow) {
            final next = progress.current;
            notes.add(
              next == null
                  ? labels.trailMasteredComplete(answered.action(labels))
                  : labels.trailMasteredNext(
                      answered.action(labels),
                      next.action(labels),
                    ),
            );
          } else if (goal.family == answered.family && addedExample) {
            notes.add(labels.pathAnswerFirst(answered.action(labels)));
          } else if (goal.family == answered.family &&
              !memory.hasLearned(answered.family)) {
            notes.add(labels.pathAnswerReview(answered.action(labels)));
          }
        }
      }
      if (notes.isEmpty) return;
      final response = await pendingResponse;
      if (_closed) return;
      final index = response == null ? -1 : transcript.indexOf(response);
      if (index >= 0 && response != null) {
        transcript[index] = StudioMessage(
          text: '${response.text} ${notes.join(' ')}',
          practiceCard: response.practiceCard,
          practiceTone: response.practiceTone,
          visual: response.visual,
          highlight: response.highlight,
        );
        _lessonChanges.value++;
      }
    }
  }

  bool generatingExercise(KnowledgeTopic subject) =>
      _exerciseRequests.containsKey(subject);

  bool get isBoardExercise => switch (topic) {
    KnowledgeTopic.chess => chess.inBoardExercise,
    KnowledgeTopic.damas => damas.inBoardExercise,
    _ => false,
  };

  void resumeMatch() {
    _clearChapter(topic);
    _exerciseRequests.remove(topic)?.cancel();
    _pendingBoardTarget.remove(topic);
    switch (topic) {
      case KnowledgeTopic.chess:
        chess.resumeBoardMatch();
      case KnowledgeTopic.damas:
        damas.resumeBoardMatch();
      default:
        return;
    }
  }

  int _activityRevision(KnowledgeTopic subject) => switch (subject) {
    KnowledgeTopic.chess => chess.positionRevision,
    KnowledgeTopic.damas => damas.revision,
    KnowledgeTopic.math => math.revision,
    _ =>
      lessonSession(subject).revision + lessonSession(subject).lab.wordRevision,
  };

  Object _lessonScope(KnowledgeTopic subject) {
    final session = lessonSession(subject);
    return session.exploring
        ? (
            true,
            session.activityEpoch,
            activeVisual(subject),
            session.lab.exerciseRevision,
          )
        : (
            false,
            session.activityEpoch,
            session.round,
            session.questionIndex,
            activeVisual(subject),
          );
  }

  TrailSkill _nextTrailSkill(
    KnowledgeTopic subject,
    TrailBand band,
    StudyMemory memory,
  ) {
    final progress = LearningPathProgress(subject, band, memory);
    final path = progress.skills;
    final unlearned = progress.current;
    if (unlearned != null) return unlearned;
    final recent =
        (memory.toPrompt()['practiceFamilies'] as List?)
            ?.whereType<String>()
            .toList() ??
        const <String>[];
    return path.reduce(
      (a, b) =>
          recent.lastIndexOf(a.family) <= recent.lastIndexOf(b.family) ? a : b,
    );
  }

  Map<String, Object?> _trailTutorContext(KnowledgeTopic subject) {
    final band = chess.trailBand;
    final current = topic == subject ? _currentPractice(subject) : null;
    if (band == null || current == null || _authored[subject] == null) {
      return const {};
    }
    final skill = learningPath(
      subject,
      band,
    ).where((s) => s.family == current.goal.family).firstOrNull;
    if (skill == null) return const {};
    final labels = lookupStrings(Locale(_spanish ? 'es' : 'en'));
    final chapter = topic == subject && activeChapter != null
        ? chapterFor(subject, activeChapter!, labels)
        : null;
    return {
      if (chapter != null)
        'activeChapter': {
          'explanation': chapter.explanation,
          'workedExample': chapter.example,
        },
      'guidedSkill': skill.label(labels),
      'guidance':
          'Help with this skill using the verified activity. Do not claim mastery or reveal an answer unless requested.',
    };
  }

  Future<void> openHomePractice(
    KnowledgeTopic subject, {
    bool focused = true,
  }) async {
    if (!focused || chess.trailBand == null) {
      openSession(subject, focused: focused);
      return;
    }
    openSession(subject);
    final memory = await chess.studyMemory(subject);
    await _savedEvidence[subject];
    if (_closed ||
        topic != subject ||
        screen != StudioScreen.board ||
        chess.trailBand == null) {
      return;
    }
    final target = _nextTrailSkill(subject, chess.trailBand!, memory);
    final current = _currentPractice(subject);
    final unfinished = switch (subject) {
      KnowledgeTopic.chess ||
      KnowledgeTopic.damas => _pendingBoardTarget[subject] != null,
      KnowledgeTopic.math => !math.solved,
      _ =>
        !lessonSession(subject).exploring &&
            lessonSession(subject).selected == null,
    };
    if (_authored[subject] != null &&
        current?.goal.family == target.family &&
        unfinished) {
      return;
    }
    await startTrailPractice(subject);
  }

  Future<void> startTrailPractice(KnowledgeTopic subject) async {
    openSession(subject);
    await newExercise(subject, guided: true);
  }

  Future<void> newExercise(
    KnowledgeTopic subject, {
    String? request,
    String? requestedSkill,
    PracticeGoal? correction,
    bool acceptedQuizOffer = false,
    bool guided = false,
    bool keepPresentation = false,
  }) async {
    if (_closed || topic != subject) return;
    _practiceIntent?.cancel();
    if (generatingExercise(subject)) {
      if (request == null) return;
      _exerciseRequests.remove(subject)?.cancel();
    }
    final fromHome = screen == StudioScreen.home;
    if (fromHome) {
      openSession(subject);
    } else if (screen == StudioScreen.chat && !keepPresentation) {
      navigate(StudioScreen.board);
    }
    final token = _exerciseRequests[subject] = InferenceCancellation();
    final sequence = _exerciseSequences.update(
      subject,
      (n) => n + 1,
      ifAbsent: () => 1,
    );
    final revision = _activityRevision(subject);
    bool current() =>
        !_closed &&
        !token.isCancelled &&
        topic == subject &&
        screen != StudioScreen.home &&
        _activityRevision(subject) == revision;
    final labels = lookupStrings(Locale(_spanish ? 'es' : 'en'));
    _exerciseErrors.remove(subject);
    if (subject == KnowledgeTopic.chess) chess.pausePositionGuidance();
    _subjectTutor(subject)?.stopLive();
    _lessonChanges.value++;
    try {
      // Chrome needs the originating button or submit gesture to start its model.
      final preparation = switch (chess.connection) {
        CoachConnection.unknown ||
        CoachConnection.available ||
        CoachConnection.checking => chess.prepareModel(),
        _ => null,
      };
      if (!current()) return;
      final memory = await chess.studyMemory(subject);
      await _savedEvidence[subject];
      if (!current()) return;
      final generationRequest = acceptedQuizOffer
          ? 'new practice question'
          : request;
      final focus =
          requestedSkill ??
          LocalCoach.studyFocus(request ?? '') ??
          (subject == KnowledgeTopic.english
              ? LocalCoach.communicativeFamily(request ?? '')
              : null);
      if (focus != null &&
          (subject != KnowledgeTopic.english ||
              !isSpecificSentenceAction(focus))) {
        memory.rememberPreference(focus);
        unawaited(chess.saveStudyMemory(subject));
      }
      final learner = memory.toPrompt();
      final declared = (learner['declaredPreferences'] as List?)
          ?.whereType<String>()
          .lastOrNull;
      final generic =
          generationRequest == null ||
          LocalCoach.newExerciseTopic(generationRequest, subject) != null;
      final continuePlurals =
          generic &&
          subject == KnowledgeTopic.english &&
          _currentPractice(subject)?.goal.family == nounPluralFamily;
      final priorSet =
          subject.usesLessonPractice && !lessonSession(subject).exploring
          ? _quizSets[subject]
          : null;
      final desired =
          focus ??
          (generic ? priorSet?.focus : null) ??
          (continuePlurals ? nounPluralFamily : declared) ??
          (generic ? '' : generationRequest);
      var mode = _exerciseMode(subject, generationRequest ?? '', focus != null);
      if (subject == KnowledgeTopic.english &&
          LocalCoach.communicativeFamily(desired) != null) {
        mode = 'sentence';
      }
      if (subject == KnowledgeTopic.logic &&
          RegExp(
            r'alternat|descend|ascend|geometric|geométric',
          ).hasMatch(desired)) {
        mode = 'pattern';
      }
      if (subject == KnowledgeTopic.english &&
          (isArticleFocus(desired) || isNounPluralDiscussion(desired))) {
        mode = 'quiz';
      }
      final explicitMode =
          generationRequest != null &&
          RegExp(
            r'\b(quiz|question|sentence|cuestionario|frase)\b',
            caseSensitive: false,
          ).hasMatch(generationRequest);
      final mistake = _lastMistake[subject];
      final review = guided
          ? null
          : correction ??
                (focus == null && generic && chess.trailBand == null
                    ? ((!explicitMode || mistake?.mode == mode
                              ? mistake
                              : null) ??
                          memory.nextReview(explicitMode ? mode : null))
                    : null);
      final band = chess.trailBand;
      final useTrail =
          band != null &&
          focus == null &&
          (guided || (generic && review == null));
      final trail = useTrail ? _nextTrailSkill(subject, band, memory) : null;
      if (review != null && !guided) mode = review.mode;
      if (trail != null) mode = trail.mode;
      final target = trail?.family ?? review?.family ?? desired;
      final englishCorrection =
          subject == KnowledgeTopic.english && review != null
          ? englishCorrectionGoalFromKey(review.family)
          : null;
      final singleQuestion =
          acceptedQuizOffer ||
          RegExp(
            r'\b(?:a|one|single|una|1) (?:practice )?(?:question|pregunta)\b',
            caseSensitive: false,
          ).hasMatch(generationRequest ?? '');
      final asksForSet = RegExp(
        r'\b(?:set|batch|round|exercises|questions|serie|ronda|ejercicios|preguntas)\b',
        caseSensitive: false,
      ).hasMatch(request ?? '');
      final setFocus =
          trail?.family ??
          focus ??
          priorSet?.focus ??
          (asksForSet ? declared ?? '' : null);
      final countMatch = RegExp(
        r'\b(10|[1-9]|one|two|three|four|five|six|seven|eight|nine|ten) (?:practice )?(?:exercises?|questions?|problems?)\b',
        caseSensitive: false,
      ).firstMatch(request ?? '')?.group(1)?.toLowerCase();
      final requestedCount = countMatch == null
          ? null
          : int.tryParse(countMatch) ??
                const [
                      'one',
                      'two',
                      'three',
                      'four',
                      'five',
                      'six',
                      'seven',
                      'eight',
                      'nine',
                      'ten',
                    ].indexOf(countMatch) +
                    1;
      final setCount = trail != null
          ? requestedCount ?? 1
          : review != null || singleQuestion || setFocus == null
          ? 1
          : requestedCount ?? (focus == null ? priorSet?.count : null) ?? 3;
      final recentFamilies =
          (learner['practiceFamilies'] as List?)
              ?.whereType<String>()
              .toList() ??
          const <String>[];
      bool fresh(AuthoredExercise item) =>
          !_matchesCurrentExercise(subject, mode, item) &&
          ![item.fingerprint, ...item.contentKeys].any(memory.hasSeen);
      final stockReview =
          (stockQuizReviewFamilies[subject]?.contains(target) ?? false) &&
          (review != null || trail != null);
      int? startingStep;
      AuthoredExercise? local(
        bool Function(AuthoredExercise) canOffer, {
        int index = 0,
      }) {
        if (stockReview) {
          return stockQuizReview(
            topic: subject,
            family: target,
            language: chess.language,
            canOffer: canOffer,
          );
        }
        if (englishCorrection != null) {
          final session = lessonSession(subject);
          final question = session
              .questions(subject, _spanish ? 'es' : 'en')
              .elementAtOrNull(session.questionIndex);
          final sentence = session.lab.currentSentence;
          return buildEnglishCorrection(
            englishCorrection,
            language: chess.language,
            canOffer: canOffer,
            originalPrompt: session.exploring ? '' : question?.prompt ?? '',
            originalAnswers: session.exploring
                ? [formatSentence(sentence, sentence.order)]
                : question?.options ?? [],
          );
        }
        if (subject == KnowledgeTopic.english) {
          return LocalCoach.localEnglishExercise(
            mode: mode,
            request: target,
            progressionStep: startingStep == null ? null : startingStep + index,
            questionIndex: index,
            language: chess.language,
            learning: learner,
            canOffer: canOffer,
          );
        }
        return verifiedPracticeExercise(
          topic: subject,
          mode: mode,
          focus: target,
          recentFamilies: recentFamilies,
          language: chess.language,
          canOffer: canOffer,
          band: trail != null || review != null ? band : null,
        );
      }

      final supported = subject == KnowledgeTopic.english
          ? (stockReview ||
                englishCorrection != null ||
                LocalCoach.supportsEnglishPractice(mode, target) ||
                (mode == 'sentence' && isSpecificSentenceAction(target)))
          : supportsVerifiedPractice(subject, mode, target);
      AuthoredExercise? exercise;
      if (!supported) {
        if (target.isEmpty || !subject.usesLessonPractice || review != null) {
          _exerciseErrors[subject] = labels.practiceUnsupported;
          return;
        }
        if (preparation != null) await preparation;
        if (!current()) return;
        if (chess.connection != CoachConnection.ready) {
          _exerciseErrors[subject] = labels.topicQuizNeedsModel(target);
          return;
        }
        mode = 'quiz';
        exercise = await chess.coach.generateTopicalQuiz(
          focus: target,
          language: chess.language,
          cancellation: token,
          recentExercises: [
            if (_authored[subject] case final previous?)
              ...previous.contentKeys.where((k) => k.startsWith('topic:')),
          ],
        );
        if (!current()) return;
        if (exercise == null || !fresh(exercise)) {
          _exerciseErrors[subject] = labels.topicQuizFailed(target);
          return;
        }
      }
      final unseen = supported ? local(fresh) : null;
      // A small curriculum can exhaust its examples. Revisit the same skill
      // with a different item, and tell the learner it is a review.
      final pluralQuiz =
          subject == KnowledgeTopic.english && isNounPluralDiscussion(target);
      final revisiting = supported && unseen == null;
      final recentExercises = (learner['recentExercises'] as List?) ?? const [];
      final planned =
          unseen ??
          (revisiting
              ? local(
                  (item) =>
                      !_matchesCurrentExercise(subject, mode, item) &&
                      (!pluralQuiz ||
                          !recentExercises.contains(
                            _exerciseDescription(item),
                          )),
                )
              : null);
      final plannedFamily = planned == null ? null : _reviewFamily(planned);
      final grammar =
          subject == KnowledgeTopic.english &&
          mode == 'quiz' &&
          planned != null &&
          plannedFamily != null &&
          review == null &&
          {
            'simple',
            'negative',
            'progressive',
            'modal',
            'future',
          }.contains(planned.englishPattern?.structure);
      if (grammar) {
        startingStep = memory.grammarStartingStep(plannedFamily);
        exercise =
            local(
              (item) => fresh(item) && _reviewFamily(item) == plannedFamily,
            ) ??
            planned;
      }
      if (!current()) return;
      exercise ??= planned;
      if (exercise != null &&
          mode == 'quiz' &&
          setCount > exercise.questions.length &&
          supported) {
        final family = _reviewFamily(exercise);
        exercise = assemblePracticeQuestionSet(
          exercise,
          count: setCount,
          requestNext: (index, canOffer) => local(
            (item) =>
                fresh(item) && _reviewFamily(item) == family && canOffer(item),
            index: index,
          ),
        );
      }
      if (exercise == null || !_installAuthored(subject, mode, exercise)) {
        _exerciseErrors[subject] = labels.exerciseGenerationFailed;
        return;
      }
      _clearChapter(subject);
      _lastMistake.remove(subject);
      _authored[subject] = exercise;
      if (mode == 'quiz' && setFocus != null && exercise.questions.length > 1) {
        _quizSets[subject] = (
          focus: setFocus,
          count: exercise.questions.length,
        );
      } else {
        _quizSets.remove(subject);
      }
      if (exercise.targetMove != null) _pendingBoardTarget[subject] = exercise;
      _installedExercises[subject] = sequence;
      final offered = _reviewFamily(exercise);
      memory.practiceOffered(
        offered == null ? null : (family: offered, mode: mode),
      );
      memory.rememberExercise(
        [exercise.fingerprint, ...exercise.contentKeys],
        description: _exerciseDescription(exercise),
        englishPattern: exercise.englishPattern,
        practiceFamily: exercise.practiceFamily,
      );
      final instruction = _quizSets[subject] != null && supported
          ? practiceInstruction!
          : _instruction(exercise);
      final prompt = exercise.questions.firstOrNull?.prompt;
      final questionText = prompt == null || instruction.contains(prompt)
          ? instruction
          : '$instruction $prompt'.trim();
      final clue = trail == null
          ? null
          : _practiceHint('hint') ??
                _trailSkillHint(trail.family, labels) ??
                labels.trailSkillClue;
      final messages = [
        StudioMessage(
          user: true,
          text: request ?? '',
          notice: request == null ? ChatNotice.lessonRoundStarted : null,
        ),
        StudioMessage(
          text: trail != null
              ? '${labels.trailGoalOpening(trail.action(labels))} $questionText $clue'
              : review == null && !revisiting
              ? questionText
              : [
                  revisiting
                      ? labels.practiceRevisitOpening
                      : labels.practiceReviewOpening,
                  if (englishCorrection != null)
                    englishCorrectionHint(englishCorrection, labels),
                  questionText,
                ].join(' '),
          practiceCard: true,
        ),
      ];
      if (fromHome && request != null) {
        chess.recordHomeExercise(subject, messages);
      }
      if (subject == KnowledgeTopic.chess) {
        chess.addPracticeMessages(messages);
      } else {
        _subjectTutor(subject)!.addPracticeMessages(messages);
      }
      unawaited(chess.saveStudyMemory(subject));
    } catch (_) {
      if (current()) _exerciseErrors[subject] = labels.exerciseGenerationFailed;
    } finally {
      if (!_closed && identical(_exerciseRequests[subject], token)) {
        if (_exerciseErrors[subject] case final failure?) {
          final exchange = [
            StudioMessage(user: true, text: request ?? labels.tutorNewExercise),
            StudioMessage(text: failure),
          ];
          if (fromHome && request != null) {
            chess.recordHomeExercise(subject, exchange);
          }
          if (subject == KnowledgeTopic.chess) {
            chess.addPracticeMessages(exchange);
          } else {
            _subjectTutor(subject)!.addPracticeMessages(exchange);
          }
        }
        _exerciseRequests.remove(subject);
        _lessonChanges.value++;
      }
    }
  }

  bool _matchesCurrentExercise(
    KnowledgeTopic subject,
    String mode,
    AuthoredExercise candidate,
  ) {
    if (subject.isBoardGame) return false;
    if (subject == KnowledgeTopic.math) {
      return candidate.math?.expression == math.problem.expression;
    }
    final session = lessonSession(subject);
    String normalize(String text) => text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirst(RegExp(r'[.!?]+$'), '');
    if (mode == 'sentence') {
      final current = session.lab.currentSentence;
      final text = current.order.map((i) => current.chunks[i]).join(' ');
      return normalize(text) == normalize(_exerciseDescription(candidate));
    }
    if (mode == 'pattern') {
      return listEquals(
        candidate.pattern?.terms,
        session.lab.currentPattern.terms,
      );
    }
    final previous = session.questions(subject, _spanish ? 'es' : 'en');
    return candidate.questions.any(
      (q) => previous.any(
        (old) =>
            normalize(q.prompt) == normalize(old.prompt) &&
            setEquals(
              {
                for (var i = 0; i < q.options.length; i++)
                  if (q.isCorrect(i)) normalize(q.options[i]),
              },
              {
                for (var i = 0; i < old.options.length; i++)
                  if (old.isCorrect(i)) normalize(old.options[i]),
              },
            ),
      ),
    );
  }

  String _exerciseDescription(AuthoredExercise exercise) {
    final question = exercise.questions.firstOrNull;
    if (question != null) {
      final answers = [
        for (var i = 0; i < question.options.length; i++)
          if (question.isCorrect(i)) question.options[i],
      ];
      return '${question.prompt} — ${answers.join(' / ')}';
    }
    final sentence = exercise.sentence;
    return exercise.math?.expression ??
        (sentence?.order.map((i) => sentence.chunks[i]).join(' ')) ??
        exercise.pattern?.terms.join(', ') ??
        _instruction(exercise);
  }

  String _exerciseMode(KnowledgeTopic subject, String request, bool focused) {
    if (!subject.usesLessonPractice) return subject.name;
    final exploring = lessonSession(subject).exploring;
    final text = request.toLowerCase();
    final quiz = RegExp(
      r'\b(quiz|question|cuestionario|pregunta)\b',
    ).hasMatch(text);
    if (!quiz &&
        subject == KnowledgeTopic.english &&
        ((exploring && !focused) ||
            RegExp(
              r'\bsentences?\b|\bfrases?\b|\boraci[oó]n\b',
            ).hasMatch(text))) {
      return 'sentence';
    }
    if (!quiz &&
        subject == KnowledgeTopic.logic &&
        ((exploring && !focused) ||
            RegExp(r'sequence|pattern|patrón|secuencia').hasMatch(text))) {
      return 'pattern';
    }
    return 'quiz';
  }

  bool _installAuthored(
    KnowledgeTopic subject,
    String mode,
    AuthoredExercise exercise,
  ) {
    if (subject.isBoardGame) {
      final previous = _pendingBoardTarget.remove(subject);
      final accepted = subject == KnowledgeTopic.chess
          ? chess.startBoardExercise(
              exercise.moves,
              skillFamily: exercise.practiceFamily,
            )
          : damas.startBoardExercise(exercise.moves);
      if (!accepted && previous != null) {
        _pendingBoardTarget[subject] = previous;
      }
      return accepted;
    }
    if (subject == KnowledgeTopic.math) {
      final problem = exercise.math;
      if (problem == null) return false;
      math.startAuthoredExercise(
        problem,
        instruction: lookupStrings(
          Locale(_spanish ? 'es' : 'en'),
        ).practiceMathInstruction,
      );
      return true;
    }
    final session = lessonSession(subject);
    switch (mode) {
      case 'sentence':
        final item = exercise.sentence;
        if (item == null) return false;
        session.lab.useSentence(item);
        session.next(newRound: true);
        session.visual = CoachVisual.sentence;
      case 'pattern':
        final item = exercise.pattern;
        if (item == null) return false;
        session.lab.usePattern(item);
        session.next(newRound: true);
        session.visual = CoachVisual.pattern;
      default:
        if (exercise.questions.isEmpty) return false;
        session.useRound(exercise.questions);
    }
    session.exerciseBeforeTool = null;
    session.exploring = mode != 'quiz';
    session.activityEpoch++;
    session.highlight = null;
    _lastLab.remove(subject);
    return true;
  }

  void _recordDamasActivity() {
    final paths = damas.playedPaths;
    final previous = _damasPaths;
    final sameMatch = _damasMatchNumber == damas.matchNumber;
    _damasPaths = paths;
    _damasMatchNumber = damas.matchNumber;
    if (!sameMatch ||
        paths.length == previous.length ||
        topic != KnowledgeTopic.damas ||
        screen == StudioScreen.home) {
      return;
    }
    if (paths.length < previous.length) {
      damasTutor.addPracticeMessages([
        StudioMessage(
          notice: ChatNotice.sessionUndo,
          text: previous.skip(paths.length).join(', '),
          practiceCard: true,
        ),
      ]);
      return;
    }
    final path = paths.last;
    final opponent = damas.againstComputer && damas.turn == DamasSide.white;
    damasTutor.addPracticeMessages([
      StudioMessage(
        text: opponent
            ? (_spanish
                  ? 'La otra parte jugó $path.'
                  : 'Opponent played $path.')
            : (_spanish ? 'Jugué $path.' : 'Played $path.'),
        user: !opponent,
        practiceCard: true,
      ),
    ]);
  }

  void recordMathMarker(int value) {
    if (topic != KnowledgeTopic.math ||
        screen == StudioScreen.home ||
        math.solved) {
      return;
    }
    final s = lookupStrings(Locale(_spanish ? 'es' : 'en'));
    final start = math.problem.left;
    final addition = math.operation == MathOperation.addition;
    final subtraction = math.operation == MathOperation.subtraction;
    final target = math.problem.right;
    final travelled = addition ? value - start : start - value;
    final remaining = target - travelled;
    final response = switch (remaining) {
      _ when !addition && !subtraction => s.mathMarkerPosition(value, start),
      0 => s.mathMarkerGoal(value, target),
      > 0 => s.mathMarkerRemaining(
        value,
        remaining,
        addition ? s.mathMarkerRight : s.mathMarkerLeft,
      ),
      _ => s.mathMarkerOvershot(
        value,
        -remaining,
        addition ? s.mathMarkerLeft : s.mathMarkerRight,
      ),
    };
    mathTutor.recordFeedback(s.mathMarkerMoved(value), response);
  }

  void _recordMathActivity() {
    final newAttempt = math.totalAttempts > _mathAttempts;
    final changedOperation = math.operation != _mathOperation;
    if (changedOperation) _clearChapter(KnowledgeTopic.math);
    _mathAttempts = math.totalAttempts;
    _mathOperation = math.operation;
    if (topic != KnowledgeTopic.math || screen == StudioScreen.home) return;
    final attempt = math.latestAttempt;
    if (newAttempt && attempt != null) {
      final expression = attempt.problem.expression;
      final answer = attempt.answer;
      final s = lookupStrings(Locale(_spanish ? 'es' : 'en'));
      _rememberAnswer(
        topic,
        math.instruction == null
            ? math.operation.name
            : (_authored[topic]?.practiceFamily ?? math.operation.name),
        expression,
        '$answer',
        attempt.correct,
        '$expression = ${attempt.problem.answer}',
        verified: true,
        caption: expression,
        goal: !attempt.correct && mathMistakeFamily(attempt.problem) != null
            ? (family: mathMistakeFamily(attempt.problem)!, mode: 'math')
            : _currentPractice(topic)?.goal,
      );
      final result = attempt.correct
          ? (_spanish
                ? '¡Correcto! $expression = $answer.'
                : 'Correct! $expression = $answer.')
          : mathRetryFeedback(s, attempt.problem, answer);
      mathTutor.recordFeedback(
        '$expression = $answer',
        result,
        correct: attempt.correct,
        guide: false,
      );
    } else if (changedOperation) {
      final operation = math.operation.symbol;
      mathTutor.addPracticeMessages([
        StudioMessage(
          user: true,
          text: _spanish
              ? 'Operación elegida: $operation'
              : 'Selected operation: $operation',
        ),
        StudioMessage(
          text: _spanish
              ? 'Probemos con ${math.problem.expression}.'
              : 'Let’s try ${math.problem.expression}.',
          practiceCard: true,
        ),
      ]);
    }
  }

  late final Listenable changes;
  KnowledgeTopic topic;

  SubjectTutor lessonTutor(KnowledgeTopic topic) => _lessonTutors[topic]!;

  ({int correct, int total}) lessonActivity(KnowledgeTopic topic) {
    final practice = _lessonAttempts[topic];
    return (correct: practice?.correct ?? 0, total: practice?.total ?? 0);
  }

  bool _submitLessonAnswer(KnowledgeTopic subject, String text) {
    final session = lessonSession(subject);
    if (session.exploring) {
      if (subject == KnowledgeTopic.logic &&
          activeVisual(subject) == CoachVisual.pattern) {
        final lab = session.lab;
        final exercise = lab.currentPattern;
        final choice = int.tryParse(text.trim());
        if (choice == null) return false;
        final labels = lookupStrings(Locale(_spanish ? 'es' : 'en'));
        if (SequenceRule.fromTerms(exercise.terms) == null) {
          _addTutorMessages(subject, [
            StudioMessage(user: true, text: text),
            StudioMessage(
              text: labels.patternRuleUnverified,
              practiceCard: true,
            ),
          ]);
          return true;
        }
        lab.chooseSequence(choice);
        recordLabObservation(
          subject,
          patternObservation(labels, exercise, choice),
        );
        return true;
      }
      if (activeVisual(subject) != CoachVisual.sentence) {
        return false;
      }
      final lab = session.lab;
      final exercise = lab.currentSentence;
      final order = sentenceOrderFromText(exercise, text);
      final strings = lookupStrings(Locale(_spanish ? 'es' : 'en'));
      if (order == null) {
        final phrase = sentenceMissingArticlePhrase(exercise, text);
        final goal = deriveEnglishCorrection(
          selected: text,
          accepted: [
            for (final accepted in sentenceAcceptedOrders(exercise))
              formatSentence(exercise, accepted),
          ],
        );
        if (phrase == null && goal == null) return false;
        final feedback = phrase != null
            ? strings.labSentenceMissingArticle(phrase)
            : englishCorrectionHint(goal!, strings);
        lab.submitIncompleteSentence(text, feedback);
        recordLabObservation(subject, (
          input: text,
          result: feedback,
          correct: false,
        ));
        return true;
      }
      final observation = sentenceObservation(strings, exercise, order);
      lab.submitSentence(order, correct: observation.correct!);
      recordLabObservation(subject, observation);
      return true;
    }
    final question = session.questions(
      subject,
      _spanish ? 'es' : 'en',
    )[session.questionIndex];
    final input = text.trim();
    var index = question.options.indexOf(input);
    if (index < 0) {
      String normalize(String value) => value
          .toLowerCase()
          .replaceAll(',', ' ')
          .replaceFirst(RegExp(r'[.!?]+$'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      final answer = normalize(input);
      final matches = question.options.asMap().entries.where(
        (option) => normalize(option.value) == answer,
      );
      if (matches.length == 1) {
        index = matches.single.key;
      } else {
        final ordinal = RegExp(
          r'^(?:(?:option|choice|answer|opci[oó]n)\s+)?([a-z]|[1-9])[.)]?$',
          caseSensitive: false,
        ).firstMatch(input)?.group(1)?.toLowerCase();
        if (ordinal == null) return false;
        index = int.tryParse(ordinal) != null
            ? int.parse(ordinal) - 1
            : ordinal.codeUnitAt(0) - 97;
        if (index < 0 || index >= question.options.length) return false;
      }
    }
    if (session.selected != null) {
      if (!quizAnswerCanRetry(subject, question.isCorrect(session.selected!))) {
        return true;
      }
      session.retry();
    }
    final correct = question.isCorrect(index);
    session.selectAnswer(index, correct: correct);
    final s = lookupStrings(Locale(_spanish ? 'es' : 'en'));
    recordLessonAnswer(subject, (
      correct: correct,
      question: question.prompt,
      selected: question.options[index],
      explanation: lessonAnswerExplanation(s, subject, question, index),
    ));
    if (!quizAnswerCanRetry(subject, correct) &&
        session.questionIndex ==
            session.questions(subject, _spanish ? 'es' : 'en').length - 1) {
      finishRound(
        subject,
        session.score,
        session.questions(subject, _spanish ? 'es' : 'en').length,
      );
    }
    return true;
  }

  void recordLessonAnswer(KnowledgeTopic topic, LessonPracticeAnswer answer) {
    final session = lessonSession(topic);
    final active = _authored[topic];
    final questions = topic.usesLessonPractice
        ? session.questions(topic, _spanish ? 'es' : 'en')
        : <LessonQuestion>[];
    final currentQuestion = session.questionIndex < questions.length
        ? questions[session.questionIndex]
        : null;
    final selectedIndex =
        currentQuestion?.options.indexOf(answer.selected) ?? -1;
    final checked =
        currentQuestion != null &&
        currentQuestion.prompt == answer.question &&
        selectedIndex >= 0 &&
        (session.selected == null || session.selected == selectedIndex) &&
        currentQuestion.isCorrect(selectedIndex) == answer.correct;
    final matchesActive =
        checked &&
        active != null &&
        active.questions.any((q) => identical(q, currentQuestion));
    final skill = matchesActive ? active.skill : topic.name;
    var evidencePrompt = answer.question;
    if (checked) evidencePrompt = _questionEvidence(currentQuestion);
    _rememberAnswer(
      topic,
      skill,
      evidencePrompt,
      answer.selected,
      answer.correct,
      answer.explanation,
      verified: checked,
      caption: checked ? currentQuestion.prompt : null,
      goal: checked
          ? ((topic == KnowledgeTopic.english && !answer.correct
                    ? _englishCorrection(answer.selected, [
                        for (var i = 0; i < currentQuestion.options.length; i++)
                          if (currentQuestion.isCorrect(i))
                            currentQuestion.options[i],
                      ], prompt: currentQuestion.prompt)
                    : null) ??
                _currentPractice(topic)?.goal)
          : null,
      quizFamily: matchesActive && active.englishPattern != null
          ? _reviewFamily(active)
          : null,
      structure: matchesActive ? active.englishPattern?.structure : null,
    );
    final activity = lessonActivity(topic);
    _lessonAttempts[topic] = (
      correct: activity.correct + (answer.correct ? 1 : 0),
      total: activity.total + 1,
      last: answer,
      round: session.round,
      questionIndex: session.questionIndex,
    );
    _lessonChanges.value++;
    lessonTutor(topic).recordFeedback(
      answer.selected,
      answer.explanation,
      correct: answer.correct,
      visual: CoachVisual.forQuestion(topic, answer.question),
      guide: false,
    );
  }

  Map<String, Object?> _lessonContext(KnowledgeTopic topic) {
    final session = lessonSession(topic);
    final attempt = _lessonAttempts[topic];
    final answer =
        session.exploring ||
            attempt?.round != session.round ||
            attempt?.questionIndex != session.questionIndex
        ? null
        : attempt?.last;
    final lab = session.lab;
    final visual = activeVisual(topic);
    final highlight = activeHighlight(topic);
    final storedObservation = _lastLab[topic];
    final observation =
        (session.exploring || visual != null) &&
            storedObservation?.scope == _lessonScope(topic) &&
            storedObservation?.wordRevision == lab.wordRevision
        ? storedObservation?.observation
        : null;
    final questions = session.questions(topic, _spanish ? 'es' : 'en');
    final question = questions[session.questionIndex];
    final measurements = session.exploring
        ? null
        : questionMeasurements(
            question.prompt,
            visual,
            example: session.inlineVisual != null,
          );
    final sentence = visual == CoachVisual.sentence
        ? lab.currentSentence
        : null;
    final sequence = visual == CoachVisual.pattern ? lab.currentPattern : null;
    return {
      if (sentence != null)
        'sentenceBuilder': {
          'availableChunks': [
            for (final (index, word) in sentence.chunks.indexed)
              if (!lab.sentence.contains(index)) word,
          ],
          'assembledChunks': [
            for (final index in lab.sentence) sentence.chunks[index],
          ],
          'lastCheckCorrect': lab.sentenceCorrect,
          'acceptedSentences': [
            for (final order in sentenceAcceptedOrders(sentence))
              formatSentence(sentence, order),
          ],
        },
      if (sequence != null)
        'pattern': {
          'terms': sequence.terms,
          'options': sequence.options,
          'selectedOption': lab.sequenceChoice,
          if (SequenceRule.fromTerms(sequence.terms) case final rule?) ...{
            'verifiedRule': rule.kind.name,
            'verifiedChanges': rule.transitions,
            if (rule.ratio != null) 'multiplier': rule.ratio,
            'verifiedNextTerm': rule.answer,
            'verifiedNextChange': rule.nextDelta,
          },
        },
      'activity': session.exploring ? 'interactive lab' : 'quiz',
      if (visual != null) 'visual': visual.name,
      if (highlight != null) 'highlight': highlight.name,
      if (visual == CoachVisual.latitude)
        'latitudeDegrees': session.exploring
            ? lab.latitude
            : (questionLatitude(question.prompt) + session.experimentStep)
                  .clamp(-90, 90),
      if (session.exploring && visual == CoachVisual.forces)
        'forceDiagram': {
          'leftNewtons': lab.leftForce,
          'rightNewtons': lab.rightForce,
          'netRightNewtons': lab.rightForce - lab.leftForce,
        },
      if (visual == CoachVisual.heatFlow)
        'heatFlow': {
          'leftCelsius': lab.leftTemperature,
          'rightCelsius': lab.rightTemperature,
        },
      if (measurements != null)
        'experiment': measurements.atStep(session.experimentStep),
      'round': session.round + 1,
      'questionNumber': session.questionIndex + 1,
      if (!session.exploring)
        'currentQuestion': {
          'prompt': question.prompt,
          'choices': question.options,
          'verifiedHint': ?question.hint,
          if (session.prediction case final prediction?
              when prediction >= 0 && prediction < question.options.length)
            'tentativePrediction': question.options[prediction],
          'acceptedAnswers': [
            for (var i = 0; i < question.options.length; i++)
              if (question.isCorrect(i)) question.options[i],
          ],
          'verifiedExplanation': question.explanation,
          'selectedAnswer': session.selected == null
              ? null
              : question.options[session.selected!],
          'instruction':
              'The tentative prediction is unsubmitted. Do not grade it or say whether it is correct unless the learner explicitly submits an answer in chat. Use the verified hint for hints. Reveal a solution only when requested or reviewing a submitted answer. The app controls grading and progression.',
        },
      if (answer != null)
        'lastExercise': {
          'question': answer.question,
          'selectedAnswer': answer.selected,
          'correct': answer.correct,
          'verifiedExplanation': answer.explanation,
        },
      if (observation != null)
        'lastObservation': {
          'learnerAction': observation.input,
          'verifiedResult': observation.result,
        },
      if (session.exploring && visual == CoachVisual.mapScale)
        'mapScale': {
          'mapCentimetres': 4,
          'kilometresPerCentimetre': lab.kilometresPerCm,
          'realKilometres': lab.kilometresPerCm * 4,
        },
      if (session.exploring && visual == CoachVisual.motion)
        'race': {
          'speedMps': lab.speed,
          'metres': lab.distance,
          'seconds': lab.seconds,
        },
    };
  }

  String get account => chess.account;
  StudioScreen get screen => chess.screen;
  bool _damasLive = false;
  bool _closed = false;
  InferenceCancellation? _practiceIntent;
  final _chatRequests = <KnowledgeTopic, Future<void>>{};

  bool _canGuideActivity(KnowledgeTopic subject) =>
      topic == subject && screen != StudioScreen.home && chess.canAutoAnalyze;

  bool get _canCoachDamasLive =>
      topic == KnowledgeTopic.damas &&
      chess.preferences.live &&
      (chess.connection == CoachConnection.ready ||
          damas.playedPaths.isNotEmpty) &&
      (screen == StudioScreen.board ||
          (screen == StudioScreen.chat &&
              damasTutor.messages.any((message) => message.practiceCard)));

  void select(KnowledgeTopic value) {
    if (topic == value) return;
    _selectTopic(value);
    navigate(StudioScreen.home);
  }

  void _selectTopic(KnowledgeTopic value) {
    if (topic == value) return;
    _practiceIntent?.cancel();
    _clearChapter(topic);
    _subjectTutor(topic)?.leaveActivity();
    _exerciseRequests.remove(topic)?.cancel();
    topic = value;
    chess.selectHomeTopic(value);
  }

  void openSession(KnowledgeTopic value, {bool focused = true}) {
    _selectTopic(value);
    _ensureConversation();
    navigate(focused ? StudioScreen.board : StudioScreen.chat);
  }

  SubjectTutor? _subjectTutor(KnowledgeTopic value) => switch (value) {
    KnowledgeTopic.chess => null,
    KnowledgeTopic.damas => damasTutor,
    KnowledgeTopic.math => mathTutor,
    _ => lessonTutor(value),
  };

  void _syncHomeLesson() {
    final exchange = chess.latestHomeLesson;
    if (exchange == null || identical(exchange.reply, _lastHomeReply)) return;
    _lastHomeReply = exchange.reply;
    final tutor = _subjectTutor(exchange.topic);
    final messages = tutor?.messages ?? chess.matchChat;
    if (!messages.any((message) => message.opening != null)) return;
    final turns = [exchange.input, exchange.reply];
    if (tutor == null) {
      chess.addVisibleMatchMessages(turns);
    } else {
      tutor.addVisibleMessages(turns);
    }
  }

  void _ensureConversation() {
    final currentTopic = topic;
    final tutor = _subjectTutor(currentTopic);
    final messages = tutor?.messages ?? chess.matchChat;
    if (messages.any((message) => message.opening != null)) return;
    final lesson = currentTopic.usesLessonPractice
        ? lessonSession(currentTopic)
        : null;
    final initial = [
      if (messages.isEmpty) ...chess.homeLessonMessages(currentTopic),
      StudioMessage(
        notice: ChatNotice.sessionOpening,
        opening: (topic: currentTopic, lab: lesson?.exploring ?? false),
        practiceCard: true,
      ),
    ];
    if (tutor == null) {
      chess.addVisibleMatchMessages(initial);
    } else {
      tutor.addVisibleMessages(initial);
    }
  }

  void navigate(StudioScreen screen) {
    if (screen == StudioScreen.home) {
      _practiceIntent?.cancel();
      _subjectTutor(topic)?.leaveActivity();
      _exerciseRequests.remove(topic)?.cancel();
    } else {
      _ensureConversation();
    }
    chess.navigate(screen, chessActive: topic == KnowledgeTopic.chess);
  }

  Future<void> sendChat(String input) async {
    if (_closed || input.trim().isEmpty) return;
    _practiceIntent?.cancel();
    final text = input.trim().toLowerCase();
    if (screen != StudioScreen.home &&
        (RegExp(
              r'^(?:(?:can you |could you )?help me (?:with |solve )?(?:this|the current) (?:step|one|question|exercise)|how (?:do i|can i) (?:solve|approach|start) this(?: one| step| question)?|ay[uú]dame con est[ae] (?:paso|pregunta))[?!. ]*$',
            ).hasMatch(text) ||
            RegExp(
              r'^(?:(?:please |please, |can (?:i have|you give me) |give me |i need |i want |show me |dame |necesito )?(?:a |one |un |una )?(?:hint|pista)(?: for (?:this|what i.m working on)| para est[oa])?[.!? ]*)$',
            ).hasMatch(text)) &&
        await _givePracticeHint(input)) {
      return;
    }
    if (RegExp(
          r"^(?:what(?: is|'s) (?:my |the |our )?(?:current )?(?:question|exercise|problem)|(?:show|repeat|resume|continue) (?:my |the |our )?(?:current )?(?:question|exercise|practice)|what (?:am i|are we) (?:doing|working on)|(?:where(?: is|'s) (?:the |my |our |that )?|show me (?:the |my |our |that ))(?:current |practice )?(?:question|exercise|problem)|d[oó]nde est[aá] (?:la pregunta|el ejercicio))[.!?]*$",
        ).hasMatch(text) &&
        topic.usesLessonPractice) {
      if (screen == StudioScreen.home) openSession(topic, focused: false);
      final session = lessonSession(topic);
      final labels = lookupStrings(Locale(_spanish ? 'es' : 'en'));
      final current = session.exploring
          ? (practiceInstruction ??
                activeVisual(topic)?.explanation(spanish: _spanish))
          : session
                .questions(topic, _spanish ? 'es' : 'en')[session.questionIndex]
                .prompt;
      if (current != null) {
        _addTutorMessages(topic, [
          StudioMessage(user: true, text: input),
          StudioMessage(
            text: session.exploring
                ? current
                : labels.practiceCurrentQuestion(current),
            practiceCard: true,
          ),
        ]);
        return;
      }
    }
    final learningRequest = RegExp(
      r'\b(help me|teach me|i want to (?:learn|practi[cs]e)|i always get confused|i struggle|practi[cs]e|ay[uú]dame|quiero (?:aprender|practicar))\b',
    ).hasMatch(text);
    final englishGoal = LocalCoach.communicativeFamily(text);
    if (learningRequest &&
        englishGoal != null &&
        LocalCoach.studyFocus(input) == null) {
      _selectTopic(KnowledgeTopic.english);
      await newExercise(
        KnowledgeTopic.english,
        request: input,
        requestedSkill: englishGoal,
      );
      return;
    }
    if (learningRequest &&
        RegExp(
          r'(?:pattern|sequence).{0,20}(?:changes|alternat)|alternating (?:patterns?|sequences?)',
        ).hasMatch(text)) {
      _selectTopic(KnowledgeTopic.logic);
      await newExercise(
        KnowledgeTopic.logic,
        request: input,
        requestedSkill: 'alternating',
      );
      return;
    }
    final naturalFocus = RegExp(
      r'^(?:help me (?:with|practice|practise|learn)|teach me|i want to (?:learn|practice|practise)|practice|practise|quiero (?:aprender|practicar)|enséñame)\s+(.+?)[.!?]*$',
      caseSensitive: false,
    ).firstMatch(text)?.group(1);
    if (naturalFocus != null &&
        LocalCoach.practiceCardRequest(input) == PracticeCardRequest.none) {
      for (final subject in {topic, ...KnowledgeTopic.values}) {
        final modes = subject == KnowledgeTopic.logic
            ? ['pattern', 'quiz']
            : subject.usesLessonPractice
            ? ['quiz']
            : [subject.name];
        if (modes.any(
          (mode) =>
              supportsVerifiedPractice(subject, mode, naturalFocus) ||
              (subject == KnowledgeTopic.english &&
                  LocalCoach.supportsEnglishPractice(mode, naturalFocus)),
        )) {
          _selectTopic(subject);
          await newExercise(
            subject,
            request: input,
            requestedSkill: naturalFocus,
          );
          return;
        }
      }
    }
    if (screen != StudioScreen.home &&
        topic.usesLessonPractice &&
        !lessonSession(topic).exploring &&
        RegExp(
          r'^(?:next(?: question)?|siguiente(?: pregunta)?|try again|retry|intentar de nuevo)[.!?]*$',
        ).hasMatch(text)) {
      final session = lessonSession(topic);
      final questions = session.questions(topic, _spanish ? 'es' : 'en');
      final selected = session.selected;
      final retry = RegExp(r'try again|retry|intentar').hasMatch(text);
      if (selected != null &&
          (retry || session.questionIndex + 1 < questions.length)) {
        advanceLessonQuiz(topic, retry: retry);
        return;
      }
      if (selected != null && !retry) {
        await newExercise(topic);
        return;
      }
    }
    if (screen != StudioScreen.home &&
        RegExp(
          r'^(?:(?:give me|let.s (?:try|do)) )?(?:another one|one more|another like (?:this|that)|practi[cs]e (?:this|that|my) mistake|otra como esta)[.!?]*$',
        ).hasMatch(text)) {
      await newExercise(topic);
      return;
    }
    final recent = screen == StudioScreen.home
        ? chess.homeChatFor(topic)
        : _subjectTutor(topic)?._currentExchange ?? const <StudioMessage>[];
    final last = recent.lastOrNull;
    final acceptsOffer =
        last != null &&
        !last.user &&
        RegExp(
          r'^(?:yes(?:,? please)?|sure|okay|ok|let.s try(?: it)?|s[ií](?:,? por favor)?)[.! ]*$',
        ).hasMatch(text) &&
        RegExp(
          r'(?:try|want|like|ready for|do|hacer|probar).{0,55}(?:practice question|practice exercise|quiz|pregunta de pr[aá]ctica)\s*\?\s*$',
          caseSensitive: false,
        ).hasMatch(last.text);
    var exercise =
        LocalCoach.newExerciseTopic(input, topic) ??
        (acceptsOffer ? topic : null);
    String? interpretedFocus;
    if (exercise == null &&
        chess.connection == CoachConnection.ready &&
        LocalCoach.practiceCardRequest(input) == PracticeCardRequest.none &&
        LocalCoach.mayRequestPractice(input)) {
      final token = _practiceIntent = InferenceCancellation();
      final revision = _activityRevision(topic);
      try {
        final intent = await chess.coach.interpretPracticeRequest(
          input,
          topic,
          cancellation: token,
        );
        if (_closed ||
            token.isCancelled ||
            revision != _activityRevision(topic)) {
          return;
        }
        exercise = intent?.topic;
        interpretedFocus = intent?.focus;
      } catch (_) {
        if (_closed || token.isCancelled) return;
      } finally {
        if (identical(_practiceIntent, token)) _practiceIntent = null;
      }
    }
    if (exercise != null) {
      final sameSubject = exercise == topic;
      if (!sameSubject) {
        if (screen == StudioScreen.home) {
          _selectTopic(exercise);
        } else {
          openSession(exercise);
        }
      }
      final explicitFocus = interpretedFocus ?? LocalCoach.studyFocus(input);
      final refersBack =
          explicitFocus == null ||
          RegExp(
            r'^(?:(?:the|this|that) )?(?:it|this|that|topic|subject|what we (?:discussed|just discussed)|topic we (?:just )?discussed|eso|este tema)[.!?]*$',
            caseSensitive: false,
          ).hasMatch(explicitFocus);
      String? focus = explicitFocus;
      if (sameSubject && refersBack) {
        final preceding = recent.reversed.take(2);
        final discussion =
            preceding.where((m) => m.user).firstOrNull?.text ?? '';
        final introduced = RegExp(
          r'^(?:(?:can|could) you )?(?:explain|tell me about|teach me about|what (?:is|are)|expl[ií]came|qu[eé] es)\s+(.+?)[.!?]*$',
          caseSensitive: false,
        ).firstMatch(discussion)?.group(1);
        focus =
            introduced ??
            (exercise == KnowledgeTopic.english &&
                    preceding.any((m) => isNounPluralDiscussion(m.text))
                ? 'plurals'
                : _quizSets[exercise]?.focus);
      }
      await newExercise(
        exercise,
        request: input.trim(),
        requestedSkill: focus,
        acceptedQuizOffer: acceptsOffer,
      );
      return;
    }
    final preference = LocalCoach.declaredStudyPreference(input);
    if (preference != null) {
      final subject = topic;
      final memory = await chess.studyMemory(subject);
      memory.rememberPreference(preference, declared: true);
      unawaited(chess.saveStudyMemory(subject));
      if (_closed || topic != subject) return;
    }
    if (screen == StudioScreen.home) {
      if (topic == KnowledgeTopic.logic) {
        final result = logicPatternGuidance(
          lookupStrings(Locale(_spanish ? 'es' : 'en')),
          input,
        );
        if (result != null) {
          chess.recordHomeExercise(topic, [
            StudioMessage(user: true, text: input),
            StudioMessage(text: result),
          ]);
          return;
        }
      }
      await chess.sendHome(input, topic: topic);
      return;
    }
    final request = LocalCoach.parsePracticeCardRequest(input);
    final target = request.topic ?? topic;
    if (target != topic) {
      openSession(target, focused: false);
    }

    final send = switch (target) {
      KnowledgeTopic.chess => chess.sendMatch,
      KnowledgeTopic.damas => damasTutor.send,
      KnowledgeTopic.math => mathTutor.send,
      _ => lessonTutor(target).send,
    };
    if (request.kind == PracticeCardRequest.cardOnly) {
      await send(input);
      return;
    }
    final pending = _chatRequests[target];
    final queued = pending == null
        ? send(input)
        : pending.then((_) async {
            if (!_closed) await send(input);
          });
    _chatRequests[target] = queued;
    try {
      await queued;
    } finally {
      if (identical(_chatRequests[target], queued)) {
        _chatRequests.remove(target);
      }
    }
  }

  bool _playDamas(String notation) {
    if (damas.againstComputer && damas.turn == DamasSide.black) return false;
    final played = damas.play(notation);
    if (played && damas.againstComputer && !damas.gameOver) {
      damas.playComputer();
    }
    return played;
  }

  void _syncDamasLive() {
    final live = _canCoachDamasLive;
    if (live == _damasLive) return;
    _damasLive = live;
    if (!live) {
      damasTutor.stopLive();
    } else if (!damasTutor.hasAdvice && !damasTutor.analyzing) {
      damasTutor.scheduleLive();
    }
  }

  void dispose() {
    _starCelebrationTimer?.cancel();
    _closed = true;
    _practiceIntent?.cancel();
    for (final request in _exerciseRequests.values) {
      request.cancel();
    }
    _exerciseRequests.clear();
    for (final session in _sessions.values) {
      session.dispose();
    }
    _chatRequests.clear();
    chess.removeListener(_syncChapterBand);
    chess.removeListener(_recordBoardTarget);
    chess.removeListener(_syncHomeLesson);
    chess.removeListener(_syncDamasLive);
    damasTutor.removeListener(_syncDamasLive);
    damas.removeListener(damasTutor.positionChanged);
    damas.removeListener(_recordDamasActivity);
    damas.removeListener(_recordBoardTarget);
    math.removeListener(mathTutor.positionChanged);
    math.removeListener(_recordMathActivity);
    damasTutor.dispose();
    mathTutor.dispose();
    for (final tutor in _lessonTutors.values) {
      tutor.dispose();
    }
    _lessonChanges.dispose();
    damas.dispose();
    math.dispose();
    chess.dispose();
  }
}

class SubjectTutor extends ChangeNotifier {
  SubjectTutor({
    required this.topic,
    required this.studio,
    required this.revision,
    this.scope,
    required this.context,
    this.candidates = _noMoves,
    this.damas,
    this.play,
    this.live = _noLive,
    this.applyVisual,
    this.applyRequestedVisual,
    this.submitPracticeAnswer,
    this.explainPractice,
    this.showingLab = _noLive,
    this.trailContext,
  }) : _lastRevision = revision(),
       _lastMatchNumber = damas?.matchNumber,
       _wasBoardExercise = damas?.inBoardExercise ?? false;

  final KnowledgeTopic topic;
  final StudioController studio;
  final ValueGetter<int> revision;
  final ValueGetter<Object>? scope;
  final ValueGetter<Map<String, Object?>> context;
  final ValueGetter<Set<String>> candidates;
  final DamasController? damas;
  final bool Function(String move)? play;
  final ValueGetter<bool> live;
  final OpenCoachVisual? applyVisual;
  final OpenCoachVisual? applyRequestedVisual;
  final bool Function(String)? submitPracticeAnswer;
  final String? Function(String input)? explainPractice;
  final ValueGetter<bool> showingLab;
  final ValueGetter<Map<String, Object?>>? trailContext;

  final messages = <StudioMessage>[];
  List<StudioMessage> get _currentExchange => messages.sublist(
    (messages.length - 2).clamp(_chatStart, messages.length),
  );

  String draft = '';
  CoachReply? advice;
  DamasMove? damasAdvice;
  bool asking = false;
  bool analyzing = false;
  bool analysisFailed = false;
  int _lastRevision;
  int? _lastMatchNumber;
  bool _wasBoardExercise;
  List<Map<String, String>> _historyPrefix = [];
  List<Map<String, String>>? _savedRegularHistory;
  final _contextExcludedMessages = <StudioMessage>{};
  int _chatStart = 0;
  Object? _lastScope;
  bool _closed = false;
  Timer? _debounce;
  ({int revision, LabObservation observation})? _queuedActivity;
  InferenceCancellation? _automatic;
  InferenceCancellation? _question;

  static Set<String> _noMoves() => const {};
  static bool _noLive() => false;

  bool get hasAdvice =>
      advice != null || damasAdvice != null || damas?.gameOver == true;

  bool get _isDamasPlayerTurn {
    final game = damas;
    return game != null &&
        (!game.againstComputer || game.turn == DamasSide.white);
  }

  String? get playableDamasAdvice =>
      _isDamasPlayerTurn ? damasAdvice?.notation : null;

  bool canPlay(StudioMessage item) =>
      _isDamasPlayerTurn &&
      item.move != null &&
      item.positionRevision == revision() &&
      candidates().contains(item.move);

  void positionChanged() {
    _syncScope();
    final current = revision();
    if (current == _lastRevision) return;
    _lastRevision = current;
    _removeBoardGuidance();
    final matchNumber = damas?.matchNumber;
    if (matchNumber != _lastMatchNumber) {
      final inExercise = damas?.inBoardExercise ?? false;
      if (!_wasBoardExercise && inExercise) {
        _savedRegularHistory = _history();
      }
      _historyPrefix = _wasBoardExercise && !inExercise
          ? (_savedRegularHistory ?? [])
          : [];
      if (_wasBoardExercise && !inExercise) _savedRegularHistory = null;
      _wasBoardExercise = inExercise;
      _lastMatchNumber = matchNumber;
      _question?.cancel();
      _question = null;
      asking = false;
      _chatStart = messages.length;
      if (messages.isNotEmpty) {
        messages.add(
          StudioMessage(
            notice: ChatNotice.newMatch,
            practiceCard: messages.any((message) => message.practiceCard),
          ),
        );
      }
    }
    advice = null;
    damasAdvice = null;
    analysisFailed = false;
    stopLive();
    if (live()) scheduleLive();
    notifyListeners();
  }

  void scheduleLive() {
    _debounce?.cancel();
    if (!live() ||
        asking ||
        damas?.gameOver == true ||
        (damas == null && _queuedActivity?.revision != revision())) {
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 380), () {
      if (live()) unawaited(analyzeNow());
    });
  }

  void leaveActivity() {
    _queuedActivity = null;
    stopLive();
  }

  void stopLive() {
    _debounce?.cancel();
    _automatic?.cancel();
    _automatic = null;
    analyzing = false;
  }

  Future<void> analyzeNow() async {
    _syncScope();
    final modelReady = studio.connection == CoachConnection.ready;
    if (_closed ||
        asking ||
        analyzing ||
        damas?.gameOver == true ||
        (!modelReady && damas == null)) {
      return;
    }
    stopLive();
    final token = _automatic = InferenceCancellation();
    final requestedRevision = revision();
    final requestedScope = scope?.call();
    final queued = _queuedActivity;
    final activity = queued?.revision == requestedRevision
        ? queued!.observation
        : null;
    _queuedActivity = null;
    analyzing = modelReady;
    analysisFailed = false;
    final game = damas;
    final fallback = game?.suggestedPracticeMove();
    if (fallback != null && game?.recentActivity != null) {
      _showDamasGuidance(game!, fallback, requestedRevision);
    }
    notifyListeners();
    try {
      if (game != null) {
        final moves = game.legalMoves;
        final path = !modelReady
            ? null
            : await studio.coach.recommendDamasMove(
                position: game.coachContext,
                candidateMoves: moves.map((move) => move.notation).toSet(),
                cancellation: token,
              );
        if (_isCurrent(token, requestedRevision, requestedScope)) {
          final move =
              moves.where((move) => move.notation == path).firstOrNull ??
              fallback;
          if (move != null && move.notation != damasAdvice?.notation) {
            _showDamasGuidance(game, move, requestedRevision);
          }
        }
      } else {
        final verified = explainPractice?.call('hint');
        final response = verified != null
            ? CoachReply(verified, null)
            : await _ask(
                activity == null
                    ? 'Give me one useful hint about the current problem. '
                          'Do not reveal its answer.'
                    : 'React to latestActivity. Mention one exact detail from the '
                          'verified action, then suggest one concrete step '
                          'to try next. Keep it to two short sentences. If the learner '
                          'needs a retry, leave the answer for them to work out.',
                token,
                recentChat: const [],
                activity: activity,
              );
        if (_isCurrent(token, requestedRevision, requestedScope) &&
            (activity == null || live())) {
          advice = response;
          if ((activity != null || studio.screen == StudioScreen.board) &&
              response.reply.isNotEmpty) {
            messages.add(
              StudioMessage(text: response.reply, practiceCard: true),
            );
          }
        }
      }
    } catch (_) {
      if (_isCurrent(token, requestedRevision, requestedScope)) {
        if (game != null && fallback != null) {
          if (damasAdvice == null) {
            _showDamasGuidance(game, fallback, requestedRevision);
          }
        } else {
          analysisFailed = true;
        }
      }
    } finally {
      if (!_closed && identical(_automatic, token)) {
        _automatic = null;
        analyzing = false;
        notifyListeners();
      }
    }
  }

  void _showDamasGuidance(DamasController game, DamasMove move, int revision) {
    damasAdvice = move;
    if (studio.screen != StudioScreen.board && !live()) return;
    final s = lookupStrings(Locale(studio.language == 'Spanish' ? 'es' : 'en'));
    final last = game.recentActivity;
    final effect = move.captures.isEmpty
        ? s.damasCoachQuiet(move.path.last)
        : s.damasCoachCapture(move.captures.length);
    final detail = game.promotes(move)
        ? '$effect ${s.damasCoachPromotion}'
        : effect;
    _removeBoardGuidance();
    messages.add(
      StudioMessage(
        text: last == null
            ? detail
            : s.damasAfterMove(last, move.notation, detail),
        move: move.notation,
        positionRevision: revision,
        practiceCard: true,
        boardGuidance: true,
      ),
    );
  }

  bool _isCurrent(
    InferenceCancellation token,
    int requestedRevision,
    Object? requestedScope,
  ) =>
      !_closed &&
      !token.isCancelled &&
      requestedRevision == revision() &&
      requestedScope == scope?.call();

  void addPracticeMessages(Iterable<StudioMessage> items) {
    if (_closed) return;
    messages.addAll(items);
    notifyListeners();
  }

  void addVisibleMessages(Iterable<StudioMessage> items) {
    final visible = items.toList();
    _contextExcludedMessages.addAll(visible);
    addPracticeMessages(visible);
  }

  void recordFeedback(
    String input,
    String response, {
    bool? correct,
    CoachVisual? visual,
    bool guide = false,
  }) {
    _syncScope();
    if (guide && live()) {
      positionChanged();
      _queuedActivity = (
        revision: revision(),
        observation: (input: input, result: response, correct: correct),
      );
      scheduleLive();
    }
    addPracticeMessages([
      StudioMessage(user: true, text: input),
      StudioMessage(
        text: response,
        visual: visual,
        practiceCard: true,
        practiceTone: switch (correct) {
          true => PracticeTone.correct,
          false => PracticeTone.retry,
          null => null,
        },
      ),
    ]);
  }

  void attachPracticeCard() =>
      addPracticeMessages(const [StudioMessage(practiceCard: true)]);

  Future<void> send(String input) async {
    _syncScope();
    final text = input.trim();
    if (text.isEmpty) return;
    final cardRequest = LocalCoach.practiceCardRequest(text);
    final isQuestion =
        text.contains('?') ||
        text.contains('¿') ||
        RegExp(
          r'^(?:why|how|what|when|where|can|could|explain|por qué|cómo|qué|cuándo|dónde|explica)\b',
          caseSensitive: false,
        ).hasMatch(text);
    final inChapter =
        trailContext?.call().containsKey('activeChapter') ?? false;
    final currentQuestion = inChapter ? context()['currentQuestion'] : null;
    final choices = currentQuestion is Map ? currentQuestion['choices'] : null;
    final isExactOption =
        choices is Iterable &&
        choices.whereType<String>().any(
          (option) => option.trim().toLowerCase() == text.toLowerCase(),
        );
    if (cardRequest == PracticeCardRequest.none &&
        (!inChapter || !isQuestion || isExactOption) &&
        (submitPracticeAnswer?.call(text) ?? false)) {
      return;
    }
    if (asking && cardRequest != PracticeCardRequest.cardOnly) return;
    final history = _history();
    messages.add(StudioMessage(user: true, text: text));
    final playMove = play;
    if (playMove != null && text.toLowerCase().startsWith('/move ')) {
      final success = playMove(text.substring(6).trim());
      messages.add(
        StudioMessage(
          notice: success ? ChatNotice.movePlayed : ChatNotice.illegalMove,
        ),
      );
      notifyListeners();
      return;
    }
    if (cardRequest == PracticeCardRequest.cardOnly) {
      attachPracticeCard();
      return;
    }
    if (cardRequest == PracticeCardRequest.withQuestion) {
      messages.add(const StudioMessage(practiceCard: true));
    }
    final verified = explainPractice?.call(text);
    if (verified != null) {
      messages.add(StudioMessage(text: verified, practiceCard: true));
      notifyListeners();
      return;
    }
    final calculation = topic == KnowledgeTopic.math
        ? MathCalculation.tryParse(text)
        : null;
    if (calculation != null) {
      final solution = calculation.solution;
      messages.add(
        solution == null
            ? const StudioMessage(notice: ChatNotice.divisionByZero)
            : StudioMessage(text: solution),
      );
      notifyListeners();
      return;
    }
    final game = damas;
    final legality = game == null ? null : _damasLegality.firstMatch(text);
    if (game != null && legality != null) {
      final notation = _normalizePath((legality[1] ?? legality[2])!);
      final legal = game.candidateMoves.contains(notation);
      messages.add(
        StudioMessage(
          notice: legal ? ChatNotice.legalMove : ChatNotice.illegalMove,
          move: legal ? notation : null,
          positionRevision: game.revision,
        ),
      );
      notifyListeners();
      return;
    }
    if (game != null && StudioController.isMoveChangeQuestion(text)) {
      messages.add(studio.damasMoveChangeMessage(game));
      notifyListeners();
      return;
    }
    final facts = _recordedDamasFacts(text);
    if (facts != null) {
      messages.add(
        facts.isEmpty
            ? const StudioMessage(notice: ChatNotice.unrecordedDamasMove)
            : StudioMessage(damasFacts: facts),
      );
      notifyListeners();
      return;
    }
    if (topic.usesLessonPractice &&
        RegExp(
          r'\b(?:why|explain|por qu[eé]|explica)\b',
          caseSensitive: false,
        ).hasMatch(text) &&
        RegExp(
          r'\b(?:wrong|incorrect|mistake|answer|mal|error|respuesta)\b',
          caseSensitive: false,
        ).hasMatch(text)) {
      final position = context();
      final last = position['lastExercise'];
      final current = position['currentQuestion'];
      if (last is Map &&
          current is Map &&
          last['correct'] == false &&
          last['question'] == current['prompt'] &&
          last['verifiedExplanation'] is String) {
        messages.add(
          StudioMessage(text: last['verifiedExplanation'] as String),
        );
        notifyListeners();
        return;
      }
      final observation = position['lastObservation'];
      final sentence = position['sentenceBuilder'];
      if (position['activity'] == 'interactive lab' &&
          sentence is Map &&
          sentence['lastCheckCorrect'] == false &&
          sentence['assembledChunks'] is List &&
          observation is Map &&
          (sentence['assembledChunks'] as List).join(' ') ==
              observation['learnerAction'] &&
          observation['verifiedResult'] is String) {
        messages.add(
          StudioMessage(text: observation['verifiedResult'] as String),
        );
        notifyListeners();
        return;
      }
    }
    final localHighlight = CoachHighlight.forQuestion(
      topic,
      text,
      active: CoachVisual.parse(topic, context()['visual']),
    );
    final localVisual =
        localHighlight?.visual ?? CoachVisual.forQuestion(topic, text);
    if (studio.connection != CoachConnection.ready) {
      if (localVisual == null) {
        messages.add(const StudioMessage(notice: ChatNotice.needsModel));
      } else {
        _respondWithVisual(localVisual, text, highlight: localHighlight);
      }
      notifyListeners();
      return;
    }
    stopLive();
    final token = _question = InferenceCancellation();
    final requestedRevision = revision();
    final requestedScope = scope?.call();
    asking = true;
    notifyListeners();
    try {
      final reply = await _ask(
        text,
        token,
        recentChat: history,
        includeMatchHistory: true,
      );
      if (_closed || token.isCancelled || requestedScope != scope?.call()) {
        return;
      }
      final currentPosition = requestedRevision == revision();
      final visual = currentPosition ? reply.visual : null;
      final highlight = currentPosition ? reply.highlight : null;
      if (visual != null) _maybeOpenVisual(visual, text, highlight: highlight);
      messages.add(
        StudioMessage(
          text: reply.reply,
          visual: visual,
          highlight: highlight,
          notice: currentPosition
              ? null
              : topic.usesLessonPractice
              ? ChatNotice.lessonActivityChanged
              : ChatNotice.oldPosition,
          move: currentPosition ? reply.move : null,
          positionRevision: requestedRevision,
          practiceCard:
              visual != null ||
              (currentPosition &&
                  cardRequest == PracticeCardRequest.none &&
                  reply.showPractice),
        ),
      );
    } catch (_) {
      if (!_closed && !token.isCancelled && requestedScope == scope?.call()) {
        if (localVisual != null && requestedRevision == revision()) {
          _respondWithVisual(localVisual, text, highlight: localHighlight);
        } else {
          messages.add(const StudioMessage(notice: ChatNotice.unavailable));
        }
      }
    } finally {
      if (!_closed && identical(_question, token)) {
        _question = null;
        asking = false;
        if (!hasAdvice) scheduleLive();
        notifyListeners();
      }
    }
  }

  void _syncScope() {
    final current = scope?.call();
    if (current == _lastScope) return;
    _lastScope = current;
    _chatStart = messages.length;
    _queuedActivity = null;
    _question?.cancel();
    _question = null;
    asking = false;
    stopLive();
  }

  void _removeBoardGuidance() {
    _chatStart -= messages
        .take(_chatStart)
        .where((item) => item.boardGuidance)
        .length;
    messages.removeWhere((item) => item.boardGuidance);
  }

  void _maybeOpenVisual(
    CoachVisual visual,
    String request, {
    CoachHighlight? highlight,
  }) {
    if (visual.topic != topic) return;
    final active = CoachVisual.parse(topic, context()['visual']);
    final requested =
        CoachVisual.forQuestion(topic, request) ??
        CoachHighlight.forQuestion(topic, request, active: active)?.visual;
    if (CoachVisual.explicitlyAsked(request) && requested == visual) {
      (applyRequestedVisual ?? applyVisual)?.call(visual, highlight: highlight);
    } else if (showingLab() && active == visual) {
      applyVisual?.call(visual, highlight: highlight);
    }
  }

  void _respondWithVisual(
    CoachVisual visual,
    String request, {
    CoachHighlight? highlight,
  }) {
    _maybeOpenVisual(visual, request, highlight: highlight);
    final spanish = studio.language == 'Spanish';
    messages.add(
      StudioMessage(
        text:
            highlight?.explanation(spanish: spanish) ??
            visual.explanation(spanish: spanish),
        practiceCard: true,
        visual: visual,
        highlight: highlight,
      ),
    );
  }

  static const _path = r'[a-h][1-8](?:\s*[-–x×]\s*[a-h][1-8])+';
  static final _pathNotation = RegExp(
    r'\b'
    '$_path'
    r'\b',
  );
  static final _damasLegality = RegExp(
    r'^(?:[¿]?(?:can (?:i|we) play|puedo jugar|podemos jugar|es legal(?: jugar)?)\s+'
    '($_path)'
    r'|is\s+'
    '($_path)'
    r'\s+(?:a\s+)?legal(?:\s+move)?)\s*[?.!]?$',
    caseSensitive: false,
  );
  static final _pathSeparator = RegExp(r'\s*[-–x×]\s*');
  static final _location = RegExp(r'\b(?:squares?|where|casillas?|d[oó]nde)\b');
  static final _recordedAction = RegExp(
    r'\b(?:did|was|were|landed|occupied|captured|estaba|estuvo|qued[éoó]|ca[ií]|cay[oó]|captur[éoó]|capturad[ao]s?)\b',
  );
  static final _pieceEffect = RegExp(r'land|occup|captur|pieza|ficha|qued|cay');
  static final _explanationRequest = RegExp(
    r'\b(?:if|would|si|jugara|jugaría|podría|why|por qu[eé]|go wrong|strategy|estrategia)\b',
  );

  static String _normalizePath(String notation) =>
      notation.toLowerCase().replaceAll(_pathSeparator, '-');

  List<DamasMoveFacts>? _recordedDamasFacts(String input) {
    final game = damas;
    if (game == null) return null;
    final question = input.toLowerCase();
    if (_explanationRequest.hasMatch(question) ||
        !_location.hasMatch(question) ||
        !_recordedAction.hasMatch(question) ||
        !_pieceEffect.hasMatch(question)) {
      return null;
    }
    final paths = _pathNotation
        .allMatches(question)
        .map((match) => _normalizePath(match[0]!))
        .toSet();
    return paths.length == 1 ? game.recordedMoveFacts(paths.single) : null;
  }

  Future<CoachReply> _ask(
    String question,
    InferenceCancellation token, {
    List<Map<String, String>>? recentChat,
    bool includeMatchHistory = false,
    LabObservation? activity,
  }) => studio.coach.adviseTopic(
    topic: topic,
    language: studio.language,
    question: question,
    position: {
      ...context(),
      if (studio.trailBand case final band?)
        'coachingStyle': band.coachingStyle,
      if (trailContext?.call() case final guidance? when guidance.isNotEmpty)
        'guidedPractice': guidance,
      if (activity != null)
        'latestActivity': {
          'learnerAction': activity.input,
          'verifiedResult': activity.result,
          if (activity.correct != null) 'correct': activity.correct,
        },
      if (includeMatchHistory && damas != null)
        'matchHistory': damas!.coachHistory,
    },
    recentChat: recentChat ?? _history(),
    candidateMoves: candidates(),
    cancellation: token,
  );

  List<Map<String, String>> _history() => [
    ..._historyPrefix,
    ...messages.reversed
        .take(messages.length - _chatStart)
        .where(
          (message) =>
              message.text.isNotEmpty &&
              !_contextExcludedMessages.contains(message),
        )
        .take(8)
        .toList()
        .reversed
        .map(
          (message) => {
            'role': message.user ? 'user' : 'assistant',
            'content': message.notice == ChatNotice.sessionUndo
                ? 'Undid ${message.text}; use the current board and move history.'
                : message.text,
          },
        ),
  ].reversed.take(8).toList().reversed.toList();

  @override
  void dispose() {
    _closed = true;
    stopLive();
    _question?.cancel();
    super.dispose();
  }
}
