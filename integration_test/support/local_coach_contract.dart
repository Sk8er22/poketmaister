import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';

Future<void> verifyLocalCoach(LocalCoach coach) async {
  final math = await coach.adviseTopic(
    topic: KnowledgeTopic.math,
    language: 'English',
    question: 'What is two plus two? Give the answer in one short sentence.',
    position: const {'operation': 'addition', 'expression': '2 + 2'},
    recentChat: const [],
    candidateMoves: const {},
  );
  expect(
    math.reply,
    matches(RegExp(r'\b(?:4|four)\b', caseSensitive: false)),
    reason: 'Maithy should answer the arithmetic question.',
  );
  expect(math.move, isNull);

  final chess = ChessMatch(fen: '4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1');
  expect(chess.play('e5d6'), isTrue);
  final candidates = chess.suggestedMoves();
  final reviewedMove = chess.history.single;
  final chessReply = await coach.analyze(
    language: 'English',
    question:
        'What did White capture on the last move? Name the square where '
        'the captured pawn stood and the square where White landed.',
    position: {
      'fen': chess.fen,
      'turn': chess.turn.name,
      'lastMove': reviewedMove.coachFacts,
      'matchHistory': chess.coachHistory,
      'legalCandidates': [for (final move in candidates) move.coachFacts],
    },
    recentChat: const [],
    candidateMoves: candidates.map((move) => move.uci).toSet(),
  );
  expect(
    chessReply.reply,
    allOf(contains('d5'), contains('d6')),
    reason: 'Chaissy should distinguish the capture and landing squares.',
  );
  expect(chessReply.move, isNull);

  final damas = DamasController();
  try {
    expect(damas.play('b3-c4'), isTrue);
    expect(damas.play('e6-d5'), isTrue);
    final moves = damas.candidateMoves;
    expect(moves, contains('c4-e6'));
    final path = await coach.recommendDamasMove(
      position: damas.coachContext,
      candidateMoves: moves,
    );
    expect(moves, contains(path), reason: 'Daimy should choose a legal path.');
    expect(
      damas.legalMoves.singleWhere((move) => move.notation == path).captures,
      isNotEmpty,
    );
  } finally {
    damas.dispose();
  }

  final home = await coach.personalize(
    language: 'English',
    request: 'Set my app bar name to Alex. Hide Coach and put Moves first.',
    current: const StudioPreferences(),
    recentChat: const [],
  );
  expect(home.preferences.name, 'Alex');
  expect(home.preferences.tiles, [StudioTile.moves, StudioTile.board]);
  expect(home.appearance, isNull);

  final relativeHome = await coach.personalize(
    language: 'English',
    request: 'Move the Board card after Coach.',
    current: const StudioPreferences(name: 'Alex', live: false),
    recentChat: const [],
  );
  expect(relativeHome.preferences.tiles, [
    StudioTile.coach,
    StudioTile.board,
    StudioTile.moves,
  ]);
  expect(relativeHome.preferences.name, 'Alex');
  expect(relativeHome.preferences.live, isFalse);
  expect(relativeHome.appearance, isNull);

  const lessonPreferences = StudioPreferences(name: 'Alex');
  final homeLesson = await coach.personalize(
    language: 'English',
    request: 'Explícame el jaque pastor en pocas palabras.',
    current: lessonPreferences,
    recentChat: const [
      {'role': 'user', 'content': 'Move the Board card after Coach.'},
      {'role': 'assistant', 'content': 'Board is after Coach.'},
    ],
  );
  expect(
    homeLesson.reply.toLowerCase(),
    allOf(contains('f7'), contains('alfil')),
  );
  expect(homeLesson.preferences, same(lessonPreferences));
  expect(homeLesson.requestedEdit, isFalse);
}
