import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';

class _Store extends Fake implements StudioStore {}

class _Coach extends Fake implements LocalCoach {
  final chats = <List<Map<String, String>>>[];
  final positions = <Map<String, Object?>>[];
  Completer<CoachReply>? pending;
  @override
  Future<CoachReply> analyze({
    required String language,
    required String question,
    required Map<String, Object?> position,
    required List<Map<String, String>> recentChat,
    required Set<String> candidateMoves,
    InferenceCancellation? cancellation,
  }) {
    chats.add(recentChat);
    positions.add(position);
    return Future.value(const CoachReply('Helpful reply', null));
  }

  @override
  Future<CoachReply> adviseTopic({
    required KnowledgeTopic topic,
    required String language,
    required String question,
    required Map<String, Object?> position,
    required List<Map<String, String>> recentChat,
    required Set<String> candidateMoves,
    InferenceCancellation? cancellation,
  }) {
    chats.add(recentChat);
    positions.add(position);
    return pending?.future ??
        Future.value(const CoachReply('Helpful reply', null));
  }
}

void main() {
  test(
    'tutor sees both the map experiment and the unanswered scale question',
    () async {
      final coach = _Coach();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: coach,
        preferences: const StudioPreferences(live: false),
        language: 'English',
      )..connection = CoachConnection.ready;
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      const topic = KnowledgeTopic.geography;
      workspace.openSession(topic);
      final session = workspace.lessonSession(topic)..next(newRound: true);
      final question = session.questions(topic, 'en').first;
      expect(workspace.activeVisual(topic)?.name, 'mapScale');
      workspace.recordLabObservation(topic, (
        input: 'I predicted a longer route.',
        result: 'The example route doubled.',
        correct: true,
      ));
      workspace.navigate(StudioScreen.chat);
      await workspace.lessonTutor(topic).send('Explain my observation');
      final position = coach.positions.last;
      expect((position['currentQuestion'] as Map)['prompt'], question.prompt);
      expect(
        (position['lastObservation'] as Map)['verifiedResult'],
        'The example route doubled.',
      );
      expect(session.selected, isNull);
      expect(session.score, 0);
    },
  );

  test(
    'automatic activity hint excludes chat while manual follow-up keeps it',
    () async {
      final coach = _Coach();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: coach,
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      studio.connection = CoachConnection.ready;
      final tutor = SubjectTutor(
        topic: KnowledgeTopic.math,
        studio: studio,
        revision: () => 0,
        scope: () => 0,
        context: () => const {'expression': '2+2'},
        live: () => true,
      );
      addTearDown(() {
        tutor.dispose();
        studio.dispose();
      });
      await tutor.send('Explain this exercise');
      tutor.recordFeedback('3', 'Try higher', correct: false, guide: true);
      await tutor.analyzeNow();
      expect(coach.chats.last, isEmpty);
      expect(coach.positions.last, contains('latestActivity'));
      await tutor.send('Explain why');
      expect(
        coach.chats.last.map((m) => m['content']),
        contains('Explain this exercise'),
      );
      expect(coach.chats.last.map((m) => m['content']), contains('Try higher'));
    },
  );
  test('visible home turns stay outside activity context', () async {
    final coach = _Coach();
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: coach,
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    studio.connection = CoachConnection.ready;
    final knowledge = KnowledgeStudio(studio);
    addTearDown(knowledge.dispose);
    final tutor = knowledge.lessonTutor(KnowledgeTopic.english);
    tutor.addVisibleMessages([
      const StudioMessage(user: true, text: 'Home lesson'),
    ]);
    await tutor.send('Explain this question');
    expect(coach.chats.last, isEmpty);
    expect(tutor.messages.first.text, 'Home lesson');
    studio.addVisibleMatchMessages([
      const StudioMessage(user: true, text: 'Home chess lesson'),
    ]);
    await studio.sendMatch('Explain this board');
    expect(coach.chats.last, isEmpty);
  });
  test(
    'chess context follows moves but resets for puzzle and resumed game',
    () async {
      final coach = _Coach();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: coach,
        preferences: const StudioPreferences(live: false),
        language: 'English',
        practice: false,
      );
      studio.connection = CoachConnection.ready;
      addTearDown(studio.dispose);
      await studio.sendMatch('Explain the opening');
      expect(studio.play('e4'), isTrue);
      await studio.sendMatch('Explain that move');
      expect(
        coach.chats.last.map((m) => m['content']),
        contains('Explain the opening'),
      );
      expect(studio.startBoardExercise(['e4', 'e5']), isTrue);
      await studio.sendMatch('Explain this puzzle');
      expect(coach.chats.last, isEmpty);
      studio.reset(keepChat: true);
      studio.resumeBoardMatch();
      await studio.sendMatch('Explain the resumed board');
      expect(
        coach.chats.last.map((m) => m['content']),
        contains('Explain the opening'),
      );
      expect(
        coach.chats.last.map((m) => m['content']),
        isNot(contains('Explain this puzzle')),
      );
      expect(
        studio.matchChat.any((m) => m.text == 'Explain the opening'),
        isTrue,
      );
    },
  );

  test('damas context follows moves and resets for a new game', () async {
    final coach = _Coach();
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: coach,
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    studio.connection = CoachConnection.ready;
    final knowledge = KnowledgeStudio(studio);
    addTearDown(knowledge.dispose);
    final tutor = knowledge.damasTutor;
    await tutor.send('Explain this position');
    final move = knowledge.damas.legalMoves.first;
    knowledge.damas.play(move.notation);
    await tutor.send('Explain that move');
    expect(
      coach.chats.last.map((m) => m['content']),
      contains('Explain this position'),
    );
    final preview = DamasController();
    final first = preview.legalMoves.first.notation;
    preview.play(first);
    final second = preview.legalMoves.first.notation;
    preview.dispose();
    expect(knowledge.damas.startBoardExercise([first, second]), isTrue);
    await tutor.send('Explain the puzzle');
    expect(coach.chats.last, isEmpty);
    knowledge.damas.newGame(force: true);
    knowledge.damas.resumeBoardMatch();
    await tutor.send('Explain the resumed game');
    expect(
      coach.chats.last.map((m) => m['content']),
      contains('Explain this position'),
    );
    expect(
      coach.chats.last.map((m) => m['content']),
      isNot(contains('Explain the puzzle')),
    );
    knowledge.damas.newGame(force: true);
    await tutor.send('Explain the new game');
    expect(coach.chats.last, isEmpty);
    expect(
      tutor.messages.any((m) => m.text == 'Explain this position'),
      isTrue,
    );
  });
  test(
    'lesson question history resets while visible transcript remains',
    () async {
      final coach = _Coach();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: coach,
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      studio.connection = CoachConnection.ready;
      final knowledge = KnowledgeStudio(studio);
      addTearDown(knowledge.dispose);
      final tutor = knowledge.lessonTutor(KnowledgeTopic.english);
      await tutor.send('Explain this grammar');
      await tutor.send('Explain more');
      expect(
        coach.chats.last.map((m) => m['content']),
        contains('Explain this grammar'),
      );
      knowledge.lessonSession(KnowledgeTopic.english).next(newRound: false);
      await tutor.send('Explain the next one');
      expect(coach.chats.last, isEmpty);
      expect(
        tutor.messages.any((m) => m.text == 'Explain this grammar'),
        isTrue,
      );
    },
  );

  test('new math question excludes stale attempt and history', () async {
    final coach = _Coach();
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: coach,
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    studio.connection = CoachConnection.ready;
    final knowledge = KnowledgeStudio(studio);
    addTearDown(knowledge.dispose);
    await knowledge.mathTutor.send('Help me understand');
    knowledge.math.submit('${knowledge.math.problem.answer}');
    knowledge.math.nextQuestion();
    await knowledge.mathTutor.send('Help with this one');
    expect(coach.chats.last, isEmpty);
    expect(coach.positions.last, isNot(contains('latestAttempt')));
  });

  test('late reply is discarded after lesson question changes', () async {
    final coach = _Coach()..pending = Completer<CoachReply>();
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: coach,
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    studio.connection = CoachConnection.ready;
    final knowledge = KnowledgeStudio(studio);
    addTearDown(knowledge.dispose);
    final tutor = knowledge.lessonTutor(KnowledgeTopic.english);
    final request = tutor.send('Help with grammar');
    knowledge.lessonSession(KnowledgeTopic.english).next(newRound: false);
    coach.pending!.complete(const CoachReply('Old answer', null));
    await request;
    expect(tutor.messages.any((m) => m.text == 'Old answer'), isFalse);
  });

  test('new lab exercise drops prior observation and conversation', () async {
    final coach = _Coach();
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: coach,
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    studio.connection = CoachConnection.ready;
    final knowledge = KnowledgeStudio(studio);
    addTearDown(knowledge.dispose);
    knowledge.setLessonMode(KnowledgeTopic.english, true);
    knowledge.recordLabObservation(KnowledgeTopic.english, (
      input: 'First action',
      result: 'First result',
      correct: null,
    ));
    final tutor = knowledge.lessonTutor(KnowledgeTopic.english);
    await tutor.send('Explain this activity');
    expect(coach.positions.last, contains('lastObservation'));
    knowledge.lessonSession(KnowledgeTopic.english).lab.prepareExercise(2);
    await tutor.send('Explain this new activity');
    expect(coach.chats.last, isEmpty);
    expect(coach.positions.last, isNot(contains('lastObservation')));
  });
}
