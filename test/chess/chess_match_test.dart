import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('learner change survives reply and follows undo and reset', () {
    final game = ChessMatch();
    expect(game.lastLearnerMoveFacts(againstComputer: true), isNull);
    final before = game.fen;
    expect(game.play('e4'), isTrue);
    final after = game.fen;
    expect(game.play('d5'), isTrue);
    final facts = game.lastLearnerMoveFacts(againstComputer: true)!;
    expect(facts['beforeFen'], before);
    expect(facts['afterFen'], after);
    expect((facts['move'] as Map)['to'], 'e4');
    expect((facts['reply'] as Map)['to'], 'd5');
    game.undo();
    expect(
      game.lastLearnerMoveFacts(againstComputer: true)!.containsKey('reply'),
      isFalse,
    );
    game.undo();
    expect(game.lastLearnerMoveFacts(againstComputer: true), isNull);
    game.play('d4');
    game.reset();
    expect(game.lastLearnerMoveFacts(againstComputer: true), isNull);
  });
  test('initial position, legal SAN and UCI, invalid moves and undo', () {
    final game = ChessMatch();
    final start = game.fen;
    expect(game.board, hasLength(32));
    expect(game.board['e2']!.type, ChessPieceType.pawn);
    expect(game.board['e2']!.color, ChessColor.white);
    expect(game.legalMoves, hasLength(20));
    expect(game.play('e2e5'), isFalse);
    expect(game.fen, start);
    expect(game.play('e4'), isTrue);
    expect(game.play('e7e5'), isTrue);
    expect(game.history.map((move) => move.san), ['e4', 'e5']);
    expect(game.undo()!.uci, 'e7e5');
    expect(game.undo()!.uci, 'e2e4');
    expect(game.undo(), isNull);
    expect(game.fen, start);
  });

  test('review records actual numbering and drops undone events', () {
    final game = ChessMatch(fen: '4k3/8/8/8/3pP3/8/8/4K3 b - e3 0 42');
    expect(game.play('d4e3'), isTrue);
    expect(game.coachHistory['moves'], ['42... dxe3']);
    expect(game.coachHistory['events'], [
      {
        'move': '42... dxe3',
        'piece': 'pawn',
        'captured': 'pawn',
        'captureSquare': 'e4',
      },
    ]);
    game.undo();
    expect(game.coachHistory['pliesPlayed'], 0);
    expect(game.coachHistory.containsKey('events'), isFalse);
    game.reset();
    expect(game.coachHistory['moves'], isEmpty);
  });

  test('castling, en passant and underpromotion are legal and reversible', () {
    final castle = ChessMatch(fen: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1');
    final before = castle.fen;
    expect(castle.play('O-O'), isTrue);
    expect(castle.board['g1']!.type, ChessPieceType.king);
    expect(castle.board['f1']!.type, ChessPieceType.rook);
    expect(castle.history.single.coachFacts['castlingRook'], {
      'from': 'h1',
      'to': 'f1',
    });
    castle.undo();
    expect(castle.fen, before);

    final passant = ChessMatch(fen: '4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1');
    expect(passant.play('e5d6'), isTrue);
    expect(passant.board['d5'], isNull);
    expect(passant.board['d6']!.type, ChessPieceType.pawn);
    expect(passant.history.single.coachFacts, {
      'uci': 'e5d6',
      'san': 'exd6',
      'side': 'white',
      'piece': 'pawn',
      'from': 'e5',
      'to': 'd6',
      'captured': 'pawn',
      'captureSquare': 'd5',
    });

    final promotion = ChessMatch(fen: '4k3/P7/8/8/8/8/8/4K3 w - - 0 1');
    expect(
      promotion.legalMoves.where((move) => move.from == 'a7'),
      hasLength(4),
    );
    expect(promotion.play('a7a8'), isFalse);
    expect(promotion.play('a7a8n'), isTrue);
    expect(promotion.board['a8']!.type, ChessPieceType.knight);
    expect(promotion.history.single.promotion, ChessPieceType.knight);
    expect(promotion.history.single.coachFacts['piece'], 'pawn');
    expect(promotion.history.single.coachFacts['promotedTo'], 'knight');
  });

  test('checkmate and draws stop play; reset starts a fresh game', () {
    final game = ChessMatch();
    for (final move in ['f3', 'e5', 'g4', 'Qh4#']) {
      expect(game.play(move), isTrue);
    }
    expect(game.isCheck, isTrue);
    expect(game.isCheckmate, isTrue);
    expect(game.isGameOver, isTrue);
    expect(game.playPracticeMove(), isNull);
    game.reset(fen: '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1');
    expect(game.isDraw, isTrue);
    expect(game.history, isEmpty);
    game.reset();
    expect(game.legalMoves, hasLength(20));
    expect(() => game.reset(fen: 'invalid'), throwsFormatException);
    expect(game.legalMoves, hasLength(20));
  });

  test('search finds mate, is deterministic, and does not mutate the game', () {
    final game = ChessMatch(fen: '7k/5Q2/6K1/8/8/8/8/8 w - - 0 1');
    final before = game.fen;
    final suggestions = game.suggestedMoves();
    expect(suggestions, hasLength(3));
    expect(suggestions.first.san, endsWith('#'));
    expect(suggestions.first.coachFacts['givesCheck'], true);
    expect(suggestions.first.coachFacts['checkmate'], true);
    expect(
      game.suggestedMoves().map((move) => move.uci),
      suggestions.map((move) => move.uci),
    );
    expect(game.fen, before);
    expect(game.history, isEmpty);
    expect(game.playPracticeMove()!.san, endsWith('#'));
    expect(game.isCheckmate, isTrue);
  });
}
