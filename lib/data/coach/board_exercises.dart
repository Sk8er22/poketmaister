import 'dart:math';

import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';

const _chessOpenings = <List<String>>[
  ['e4', 'e5', 'Nf3', 'Nc6', 'Bc4', 'Bc5'],
  ['d4', 'd5', 'c4', 'e6', 'Nc3', 'Nf6'],
  ['e4', 'c5', 'Nf3', 'd6', 'd4', 'cxd4'],
  ['e4', 'e6', 'd4', 'd5', 'Nc3', 'Nf6'],
  ['d4', 'Nf6', 'c4', 'g6', 'Nc3', 'Bg7'],
];

const _chessTactics = <List<String>>[
  ['e4', 'e5', 'Qh5', 'Nc6', 'Bc4', 'Nf6'],
  ['e4', 'e5', 'Nf3', 'Nc6', 'Bc4', 'Nf6', 'Ng5', 'd5', 'exd5', 'Nxd5'],
  ['e4', 'd5', 'exd5', 'Qxd5', 'Nc3', 'Qa5'],
  ['e4', 'e5', 'Nf3', 'Nc6', 'Bc4', 'Bc5', 'b4', 'Bxb4', 'c3', 'Ba5'],
];

List<String> boardExerciseFamilies(KnowledgeTopic topic) => switch (topic) {
  KnowledgeTopic.chess => const ['opening', 'tactics'],
  KnowledgeTopic.damas => const ['opening', 'capture'],
  _ => const [],
};

/// Returns full moves from the initial position, with White to play.
List<String> buildBoardExercise(KnowledgeTopic topic, String family, int seed) {
  if (!boardExerciseFamilies(topic).contains(family)) {
    throw ArgumentError('Unsupported board exercise: ${topic.name}/$family');
  }
  if (topic == KnowledgeTopic.chess) {
    final positions = family == 'opening' ? _chessOpenings : _chessTactics;
    final startingMoves = positions[seed % positions.length];
    if (family == 'tactics') return List.unmodifiable(startingMoves);
    final position = ChessMatch();
    if (!startingMoves.every(position.play)) {
      throw StateError('Illegal opening');
    }
    final rng = Random(seed);
    final continuation = <String>[];
    for (var ply = 0; ply < 2 && !position.isGameOver; ply++) {
      final legal = position.legalMoves;
      final useful = legal
          .where(
            (move) =>
                move.captured != null ||
                move.destinationRegion == 'center' ||
                (move.piece == ChessPieceType.knight &&
                    (move.from.endsWith('1') || move.from.endsWith('8'))),
          )
          .toList();
      final candidates = useful.isEmpty ? legal : useful;
      final move = candidates[rng.nextInt(candidates.length)];
      position.play(move.san);
      continuation.add(move.san);
    }
    return List.unmodifiable(
      position.isGameOver || continuation.length != 2
          ? startingMoves
          : [...startingMoves, ...continuation],
    );
  }
  final random = Random(seed);
  for (var attempt = 0; attempt < 100; attempt++) {
    final game = DamasController();
    final history = <String>[];
    for (var ply = 0; ply < 20 && !game.gameOver; ply++) {
      final moves = game.legalMoves.toList()
        ..sort((a, b) => a.notation.compareTo(b.notation));
      final move = moves[random.nextInt(moves.length)];
      game.play(move.notation);
      history.add(move.notation);
      if (history.length >= 6 && history.length.isEven && !game.gameOver) {
        final capture = game.legalMoves.first.captures.isNotEmpty;
        if ((family == 'capture' && capture) ||
            (family == 'opening' && !capture && history.length >= 8)) {
          game.dispose();
          return List.unmodifiable(history);
        }
      }
    }
    game.dispose();
  }
  throw StateError('Unable to construct a playable $family exercise');
}
