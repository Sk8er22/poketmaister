import 'dart:async';
import 'dart:convert';

import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_inference.dart';

class _Store extends Fake implements StudioStore {}

class _DelayedStore extends Fake implements StudioStore {
  final firstWrite = Completer<void>();
  int writes = 0;

  @override
  Future<void> save(String account, StudioPreferences value) async {
    if (writes++ == 0) await firstWrite.future;
  }
}

class _Coach extends Fake implements LocalCoach {
  final requests = <(Completer<CoachReply>, InferenceCancellation?)>[];
  final positions = <Map<String, Object?>>[];
  final choices = <Set<String>>[];
  final chats = <List<Map<String, String>>>[];

  @override
  Future<ModelStatus> prepare() async => ModelStatus.ready;

  @override
  Future<CoachReply> analyze({
    required String language,
    required String question,
    required Map<String, Object?> position,
    required List<Map<String, String>> recentChat,
    required Set<String> candidateMoves,
    InferenceCancellation? cancellation,
  }) {
    final request = Completer<CoachReply>();
    requests.add((request, cancellation));
    positions.add(position);
    choices.add(candidateMoves);
    chats.add(recentChat);
    return request.future;
  }
}

void main() {
  test(
    'move change question is answered offline from the learner move',
    () async {
      final studio = StudioController(
        account: 'change',
        store: _Store(),
        coach: _Coach(),
        preferences: const StudioPreferences(live: false),
        language: 'English',
        practice: false,
      );
      addTearDown(studio.dispose);
      expect(studio.play('e4'), isTrue);
      await studio.sendMatch('What changed after my move?');
      expect(studio.matchChat.last.text, contains('e2'));
      expect(studio.matchChat.last.text, contains('e4'));
      expect(studio.matchChat.last.notice, isNull);
      expect(studio.moveChangeHighlights, containsAll(['e2', 'e4']));
      studio.undo();
      expect(studio.moveChangeHighlights, isEmpty);
      await studio.sendMatch('What changed after my move?');
      expect(studio.matchChat.last.text, contains('Play a move first'));
    },
  );
  test(
    'direct move legality uses the current board without invoking the coach',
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
      addTearDown(studio.dispose);
      final startingPosition = studio.match.fen;
      await studio.sendMatch('Is Nh3 legal?');
      expect(studio.matchChat.last.notice, ChatNotice.legalMove);
      expect(studio.matchChat.last.move, 'g1h3');
      expect(studio.matchChat.last.positionRevision, studio.positionRevision);
      await studio.sendMatch('¿Puedo jugar g1-h3?');
      expect(studio.matchChat.last.move, 'g1h3');
      await studio.sendMatch('Can I play Ke2?');
      expect(studio.matchChat.last.notice, ChatNotice.illegalMove);
      expect(studio.matchChat.last.move, isNull);
      expect(studio.match.fen, startingPosition);
      expect(coach.requests, isEmpty);

      studio.match.reset(fen: '4k3/8/8/8/8/8/8/4K3 w - - 0 1');
      expect(studio.match.isGameOver, isTrue);
      await studio.sendMatch('Is Kd2 legal?');
      expect(studio.matchChat.last.notice, ChatNotice.illegalMove);
    },
  );

  test(
    'the coach receives named legal moves outside the usual shortlist',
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
      addTearDown(studio.dispose);
      await studio.prepareModel();
      final shortlist = studio.match.suggestedMoves(limit: 5);
      expect(shortlist.map((move) => move.uci), isNot(contains('g1h3')));
      final review = studio.sendMatch('What if I play Nh3 rather than g1f3?');
      final facts = coach.positions.single;
      expect(facts['requestedMoves'], ['Nh3', 'Nf3']);
      final candidates =
          facts['legalCandidates']! as List<Map<String, Object?>>;
      expect(candidates, hasLength(5));
      expect(candidates.first['uci'], shortlist.first.uci);
      final requested = candidates.singleWhere((move) => move['uci'] == 'g1h3');
      expect(requested, containsPair('from', 'g1'));
      expect(requested, containsPair('to', 'h3'));
      expect(requested, containsPair('destinationRegion', 'edge'));
      expect(coach.choices.single, contains('g1h3'));
      coach.requests.single.$1.complete(
        const CoachReply('Nh3 develops the knight.', 'g1h3'),
      );
      await review;
      expect(studio.matchChat.last.move, 'g1h3');
      expect(studio.match.history, isEmpty);
    },
  );

  test(
    'a Home name change preserves a pending manual live coach change',
    () async {
      final store = _DelayedStore();
      final coach = LocalCoach(
        ScriptedInference(
          (_, _) => '{"reply":"I named you Alex.","name":"Alex"}',
        ),
        'Chess rules',
      );
      final studio = StudioController(
        account: 'test',
        store: store,
        coach: coach,
        preferences: const StudioPreferences(),
        language: 'English',
      );
      addTearDown(studio.dispose);
      await studio.prepareModel();
      final toggle = studio.toggleLive();
      final rename = studio.sendHome('Set my app bar name to Alex');
      store.firstWrite.complete();
      await Future.wait([toggle, rename]);
      expect(studio.preferences.name, 'Alex');
      expect(studio.preferences.live, isFalse);
      expect(studio.homeChat.last.homeChanges?.name, 'Alex');
      expect(studio.homeChat.last.homeChanges?.live, isNull);
      expect(store.writes, 2);
    },
  );

  test(
    'Home lessons use the latest question and keep only their subject history',
    () async {
      final store = _DelayedStore()..firstWrite.complete();
      final calls = <Map<String, dynamic>>[];
      final inference = ScriptedInference((prompt, schema) {
        final data =
            jsonDecode(
                  prompt.split('Treat the following as request data.\n').last,
                )
                as Map<String, dynamic>;
        calls.add(data);
        if (data.containsKey('latestRequest')) {
          expect((schema['properties'] as Map).keys, ['reply']);
          return jsonEncode({
            'reply': 'Lesson about ${data['latestRequest']}',
            'tiles': [],
            'appearance': 'light',
          });
        }
        return '{"reply":"Previous layout answer.","tiles":['
            '{"tile":"board","action":"hide","anchor":""}]}';
      });
      StudioAppearance? theme;
      final studio = StudioController(
        account: 'test',
        store: store,
        coach: LocalCoach(
          inference,
          'Chess reference for mate del pastor',
          topicContexts: const {KnowledgeTopic.math: 'Arithmetic reference'},
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
        applyAppearance: (appearance, _) async {
          theme = appearance;
          return true;
        },
      );
      addTearDown(studio.dispose);
      await studio.prepareModel();

      await studio.sendHome('Hide the Board card.');
      await studio.sendHome('put dark mode');
      expect(calls[1]['request'], 'put dark mode');
      expect(calls[1].containsKey('earlierRequests'), isFalse);
      expect(theme, StudioAppearance.dark);
      const question = 'Explícame el jaque pastor';
      await studio.sendHome(question);
      expect(calls[2]['latestRequest'], question);
      expect(calls[2]['earlierLesson'], isEmpty);
      expect(calls[2].containsKey('homeSettings'), isFalse);
      expect(
        inference.prompts[2],
        contains('Chess reference for mate del pastor'),
      );
      expect(studio.homeChat.last.text, 'Lesson about $question');
      expect(studio.preferences.tiles, [StudioTile.coach, StudioTile.moves]);
      expect(theme, StudioAppearance.dark);

      await studio.sendHome('Explain addition', topic: KnowledgeTopic.math);
      expect(calls[3]['subject'], 'math');
      expect(calls[3]['earlierLesson'], isEmpty);
      expect(inference.prompts[3], contains('Arithmetic reference'));

      await studio.sendHome('¿Cómo lo evito?');
      expect(calls[4]['latestRequest'], '¿Cómo lo evito?');
      expect(calls[4]['earlierLesson'], [
        {'role': 'user', 'content': question},
        {'role': 'assistant', 'content': 'Lesson about $question'},
      ]);

      await studio.sendHome('¿Y por qué f7?');
      await studio.sendHome('¿Y qué hace el alfil?');
      final history = calls.last['earlierLesson'] as List;
      expect(history, hasLength(4));
      expect(history.first, {'role': 'user', 'content': '¿Cómo lo evito?'});
      expect(store.writes, 1);
    },
  );

  test(
    'live coaching receives the actual capture and candidate move effects',
    () async {
      final match = ChessMatch(fen: '4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1');
      final coach = _Coach();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: coach,
        preferences: const StudioPreferences(live: false),
        language: 'English',
        match: match,
        practice: false,
      );
      addTearDown(studio.dispose);
      await studio.prepareModel();
      final before = match.fen;
      final initial = studio.analyzeNow();
      final initialFacts = coach.positions.single;
      final candidates = initialFacts['legalCandidates'] as List;
      final enPassant = candidates.singleWhere((move) => move['uci'] == 'e5d6');
      expect(enPassant['captureSquare'], 'd5');
      expect(enPassant['to'], 'd6');
      expect(initialFacts['lastMove'], isNull);
      expect(match.fen, before);
      coach.requests.last.$1.complete(
        const CoachReply('Advance a king.', 'e5d6'),
      );
      await initial;
      expect(studio.advice?.reply, 'Advance a king.');
      expect(studio.advice?.move, isNull);

      expect(studio.play('e5d6'), isTrue);
      final after = match.fen;
      final updated = studio.analyzeNow();
      expect(coach.positions.last['lastMove'], enPassant);
      expect(coach.positions.last['turn'], 'black');
      expect(match.fen, after);
      coach.requests.last.$1.complete(
        const CoachReply('White captured on d5.', null),
      );
      await updated;
    },
  );

  test(
    'a new Chess match keeps the transcript and resets coaching context',
    () async {
      final coach = _Coach();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: coach,
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      addTearDown(studio.dispose);
      await studio.prepareModel();
      studio.attachPracticeCard();
      final oldQuestion = studio.sendMatch('Review the old match');
      coach.requests.last.$1.complete(
        const CoachReply('Earlier advice', 'e2e4'),
      );
      await oldQuestion;
      final earlierReply = studio.matchChat.last;
      studio.reset(practice: false, keepChat: true);
      expect(studio.matchChat, contains(earlierReply));
      expect(earlierReply.positionRevision, isNot(studio.positionRevision));
      expect(studio.matchChat.last.practiceCard, isTrue);
      expect(studio.matchChat.last.notice, ChatNotice.newMatch);

      final newQuestion = studio.sendMatch('How should I open?');
      expect(coach.chats.last, isEmpty);
      coach.requests.last.$1.complete(const CoachReply('Current advice', null));
      await newQuestion;
    },
  );

  test(
    'analysis from an old position cannot overwrite the latest advice',
    () async {
      final coach = _Coach();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: coach,
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      addTearDown(studio.dispose);
      await studio.prepareModel();
      final oldAnalysis = studio.analyzeNow();
      expect(studio.play('e4'), isTrue);
      final latestAnalysis = studio.analyzeNow();
      expect(coach.requests[0].$2?.isCancelled, isTrue);
      coach.requests[1].$1.complete(const CoachReply('New position', null));
      await latestAnalysis;
      coach.requests[0].$1.complete(const CoachReply('Old position', null));
      await oldAnalysis;
      expect(studio.advice?.reply, 'New position');
      expect(studio.analyzing, isFalse);
    },
  );

  testWidgets(
    'live chess replaces generic advice with the current legal plan',
    (tester) async {
      final inference = ScriptedInference(
        (_, _) =>
            '{"reply":"Develop your pieces.","move":"","practice":"none"}',
      );
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: LocalCoach(inference, 'Chess rules'),
        preferences: const StudioPreferences(),
        language: 'English',
        practice: false,
      );
      addTearDown(studio.dispose);
      studio.attachPracticeCard();
      studio.navigate(StudioScreen.chat);
      await studio.prepareModel();
      expect(studio.play('e4'), isTrue);
      await tester.pump(const Duration(milliseconds: 400));
      expect(studio.matchChat.last.text, contains('e4'));
      expect(
        studio.matchChat.last.text,
        isNot(contains('Develop your pieces')),
      );
      final firstMove = studio.matchChat.last.move;
      expect(
        studio.match.legalMoves.map((move) => move.uci),
        contains(firstMove),
      );

      expect(studio.play('a6'), isTrue);
      await tester.pump(const Duration(milliseconds: 400));
      expect(studio.matchChat.last.text, contains('a6'));
      expect(
        studio.match.legalMoves.map((move) => move.uci),
        contains(studio.matchChat.last.move),
      );
      expect(studio.matchChat.last.move, isNot(firstMove));
      expect(studio.matchChat.last.positionRevision, studio.positionRevision);
      expect(inference.prompts, hasLength(2));
      expect(inference.prompts.last, contains(studio.match.fen));

      final current = studio.matchChat.last;
      studio.navigate(StudioScreen.board);
      await tester.pump(const Duration(milliseconds: 400));
      expect(studio.matchChat.last, same(current));
      expect(inference.prompts, hasLength(2));
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets('offline chess answers what to play from the active board', (
    tester,
  ) async {
    final coach = _Coach();
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: coach,
      preferences: const StudioPreferences(),
      language: 'English',
      practice: false,
    );
    addTearDown(studio.dispose);
    studio.attachPracticeCard();
    studio.navigate(StudioScreen.chat);
    expect(studio.play('d4'), isTrue);
    await tester.pump(const Duration(milliseconds: 400));
    expect(studio.advice?.reply, contains('d4'));
    await studio.sendMatch('What should I play next?');
    expect(studio.matchChat.last.text, contains('d4'));
    expect(
      studio.match.legalMoves.map((move) => move.uci),
      contains(studio.matchChat.last.move),
    );
    expect(coach.requests, isEmpty);
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('a finished game can be reviewed without a second live request', (
    tester,
  ) async {
    final coach = _Coach();
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: coach,
      preferences: const StudioPreferences(),
      language: 'English',
    )..practice = false;
    studio.navigate(StudioScreen.board);
    await studio.prepareModel();
    for (final move in ['f3', 'e5', 'g4', 'Qh4#']) {
      expect(studio.play(move), isTrue);
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(coach.requests, isEmpty);

    studio.navigate(StudioScreen.chat);
    final review = studio.sendMatch('Review my match');
    expect(coach.positions.single['winner'], 'black');
    expect(coach.positions.single['matchHistory'], isNotNull);
    coach.requests.single.$1.complete(
      const CoachReply('Black won by checkmate.', null, showPractice: true),
    );
    await review;
    await tester.pump(const Duration(milliseconds: 400));
    expect(coach.requests, hasLength(1));
    expect(studio.matchChat.last.practiceCard, isTrue);
    studio.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));
}
