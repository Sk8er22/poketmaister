import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/data/coach/board_exercises.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';

void main() {
  test(
    'board exercises replay legally and yield varied playable positions',
    () {
      for (final topic in [KnowledgeTopic.chess, KnowledgeTopic.damas]) {
        final families = boardExerciseFamilies(topic);
        expect(families, isNotEmpty);
        for (final family in families) {
          final positions = <String>{};
          for (var seed = 0; seed < 20; seed++) {
            final moves = buildBoardExercise(topic, family, seed);
            expect(moves, buildBoardExercise(topic, family, seed));
            expect(moves.length, inInclusiveRange(2, 20));
            expect(moves.length.isEven, isTrue);
            if (topic == KnowledgeTopic.chess) {
              final game = ChessMatch();
              for (final move in moves) {
                expect(game.play(move), isTrue, reason: '$family $seed $move');
              }
              expect(game.turn, ChessColor.white);
              expect(game.isGameOver, isFalse);
              expect(game.legalMoves, isNotEmpty);
              positions.add(game.fen.split(' ').first);
            } else {
              final game = DamasController();
              for (final move in moves) {
                expect(game.candidateMoves, contains(move));
                expect(game.play(move), isTrue, reason: '$family $seed $move');
              }
              expect(game.turn, DamasSide.white);
              expect(game.gameOver, isFalse);
              expect(game.legalMoves, isNotEmpty);
              if (family == 'capture') {
                expect(
                  game.legalMoves.every((m) => m.captures.isNotEmpty),
                  isTrue,
                );
              }
              positions.add(
                game.board.entries
                    .map((e) => '${e.key}:${e.value.side}:${e.value.king}')
                    .join(','),
              );
              game.dispose();
            }
          }
          expect(positions.length, greaterThanOrEqualTo(3), reason: family);
        }
      }
    },
  );

  test('unsupported topics and families are rejected', () {
    expect(boardExerciseFamilies(KnowledgeTopic.math), isEmpty);
    expect(
      () => buildBoardExercise(KnowledgeTopic.math, 'opening', 0),
      throwsArgumentError,
    );
    expect(
      () => buildBoardExercise(KnowledgeTopic.chess, 'unknown', 0),
      throwsArgumentError,
    );
  });
}
