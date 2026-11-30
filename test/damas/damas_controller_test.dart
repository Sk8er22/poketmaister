import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const w = DamasPiece(DamasSide.white);
  const b = DamasPiece(DamasSide.black);
  const bk = DamasPiece(DamasSide.black, king: true);
  const wk = DamasPiece(DamasSide.white, king: true);

  test('learner capture facts survive a reply and undo', () {
    final game = DamasController.position({'b3': w, 'c4': b, 'g6': b});
    expect(game.play('b3-d5'), isTrue);
    final facts = game.lastLearnerMoveFacts!;
    expect(facts['path'], 'b3-d5');
    expect(facts['capturedSquares'], ['c4']);
    expect((facts['before'] as Map)['c4'], 'black man');
    expect((facts['after'] as Map).containsKey('c4'), isFalse);
    expect(game.play(game.candidateMoves.first), isTrue);
    expect(game.lastLearnerMoveFacts!['path'], 'b3-d5');
    expect(game.lastLearnerMoveFacts!['reply'], isNotNull);
    game.undo();
    expect(game.lastLearnerMoveFacts!.containsKey('reply'), isFalse);
    game.undo();
    expect(game.lastLearnerMoveFacts, isNull);
    game.dispose();
  });

  test('initial board, accepted notation, revision, undo and reset', () {
    final game = DamasController();
    expect(game.board, hasLength(24));
    expect(game.turn, DamasSide.white);
    final move = game.candidateMoves.first;
    expect(game.play('invalid'), isFalse);
    expect(game.revision, 0);
    expect(game.play(move), isTrue);
    expect(game.revision, 1);
    expect(game.recentActivity, move);
    expect(game.turn, DamasSide.black);
    expect(game.coachContext['turn'], 'black');
    game.undo();
    expect(game.revision, 2);
    expect(game.board, hasLength(24));
    game.newGame();
    expect(game.revision, 2);
  });

  test('mandatory maximum capture, exact path and undo', () {
    final game = DamasController.position({
      'b3': w,
      'c4': b,
      'e6': b,
      'g2': w,
      'h3': b,
    });
    expect(game.candidateMoves, {'b3-d5-f7'});
    final context = game.coachContext;
    expect(context['captureRequired'], isTrue);
    expect(context['legalMoves'], [
      {
        'path': 'b3-d5-f7',
        'capturedSquares': ['c4', 'e6'],
        'promotes': false,
      },
    ]);
    expect(game.play('b3-d5'), isFalse);
    expect(game.play('b3-d5-f7'), isTrue);
    expect(game.board['c4'], isNull);
    expect(game.board['e6'], isNull);
    expect(game.board['f7']!.side, DamasSide.white);
    final facts = game.recordedMoveFacts('b3-d5-f7').single;
    expect(facts.moveNumber, 1);
    expect(facts.landingSquare, 'f7');
    expect(facts.capturedSquares, ['c4', 'e6']);
    expect(game.coachHistory['events'], [
      {
        'move': '1. white b3-d5-f7',
        'landedOn': 'f7',
        'capturedSquares': ['c4', 'e6'],
      },
    ]);
    game.undo();
    expect(game.coachHistory['moves'], isEmpty);
    expect(game.recordedMoveFacts('b3-d5-f7'), isEmpty);
    expect(game.coachHistory.containsKey('events'), isFalse);
    expect(game.board['b3']!.side, DamasSide.white);
    expect(game.board['e6'], isNotNull);
  });

  test('quality priority prefers capturing a king', () {
    final game = DamasController.position({'d3': w, 'c4': b, 'e4': bk});
    expect(game.candidateMoves, {'d3-f5'});
  });

  test('men cannot capture backward, promote and stop at back rank', () {
    final backward = DamasController.position({'d5': w, 'c4': b});
    expect(backward.candidateMoves.any((m) => m == 'd5-b3'), isFalse);
    final promote = DamasController.position({'b6': w, 'c7': b, 'e7': b});
    expect(promote.candidateMoves, {'b6-d8'});
    expect(promote.play('b6-d8'), isTrue);
    expect(promote.board['d8']!.king, isTrue);
    expect(promote.board['e7'], isNotNull);
    expect(promote.coachHistory['events'], [
      {
        'move': '1. white b6-d8',
        'landedOn': 'd8',
        'capturedSquares': ['c7'],
        'promotedToKing': true,
      },
    ]);
  });

  test('flying king can land past a captured piece and blockers remain', () {
    final game = DamasController.position({'a2': wk, 'c4': b, 'f7': b});
    expect(game.candidateMoves, contains('a2-d5-g8'));
    expect(game.candidateMoves, contains('a2-e6-g8'));
    expect(game.play('a2-e6-g8'), isTrue);
    expect(game.winner, DamasSide.white);
  });

  test('computer chooses a legal move and state reports result', () {
    final game = DamasController();
    final legal = game.candidateMoves;
    expect(game.playComputer(), isTrue);
    expect(legal, contains(game.recentActivity));
    expect(game.revision, 1);
  });
  test('threefold repetition ends the game and undo restores play', () {
    final game = DamasController.position({'a2': wk, 'h7': bk});
    for (var n = 0; n < 2; n++) {
      for (final move in ['a2-b3', 'h7-g6', 'b3-a2', 'g6-h7']) {
        expect(game.play(move), isTrue, reason: move);
      }
    }
    expect(game.isDraw, isTrue);
    expect(game.candidateMoves, isEmpty);
    expect(game.recordedMoveFacts('a2-b3').map((move) => move.moveNumber), [
      1,
      5,
    ]);
    game.undo();
    expect(game.isDraw, isFalse);
  });
}
