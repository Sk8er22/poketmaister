import 'package:chess/chess.dart' as rules;
import 'package:poketmaister/data/coach/match_history.dart';

enum ChessColor { white, black }

enum ChessPieceType { pawn, knight, bishop, rook, queen, king }

class ChessPiece {
  const ChessPiece({required this.color, required this.type});

  final ChessColor color;
  final ChessPieceType type;
}

class ChessMove {
  const ChessMove({
    required this.from,
    required this.to,
    required this.san,
    required this.number,
    required this.color,
    required this.piece,
    this.captured,
    this.captureSquare,
    this.promotion,
    this.castlingRook,
  });

  final String from;
  final String to;
  final String san;
  final int number;
  final ChessColor color;
  final ChessPieceType piece;
  final ChessPieceType? captured;
  final String? captureSquare;
  final ChessPieceType? promotion;
  final ({String from, String to})? castlingRook;

  String get numberedSan =>
      '$number${color == ChessColor.white ? '.' : '...'} $san';

  String get uci =>
      '$from$to${promotion == null ? '' : _pieceLetter(promotion!)}';

  String get destinationRegion {
    if (to[0] == 'a' || to[0] == 'h' || to[1] == '1' || to[1] == '8') {
      return 'edge';
    }
    return const {'d4', 'd5', 'e4', 'e5'}.contains(to) ? 'center' : 'interior';
  }

  Map<String, Object?> get coachFacts => {
    'uci': uci,
    'san': san,
    'side': color.name,
    'piece': piece.name,
    'from': from,
    'to': to,
    ..._coachEffects,
  };

  Map<String, Object> get _coachEffects => {
    if (captured case final captured?) 'captured': captured.name,
    'captureSquare': ?captureSquare,
    if (promotion case final promotion?) 'promotedTo': promotion.name,
    if (castlingRook case final rook?) ...{
      'castled': true,
      'castlingRook': {'from': rook.from, 'to': rook.to},
    },
    if (san.endsWith('+') || san.endsWith('#')) 'givesCheck': true,
    if (san.endsWith('#')) 'checkmate': true,
  };
}

String _pieceLetter(ChessPieceType piece) => switch (piece) {
  ChessPieceType.pawn => 'p',
  ChessPieceType.knight => 'n',
  ChessPieceType.bishop => 'b',
  ChessPieceType.rook => 'r',
  ChessPieceType.queen => 'q',
  ChessPieceType.king => 'k',
};

ChessPieceType _pieceType(rules.PieceType type) => switch (type.name) {
  'p' => ChessPieceType.pawn,
  'n' => ChessPieceType.knight,
  'b' => ChessPieceType.bishop,
  'r' => ChessPieceType.rook,
  'q' => ChessPieceType.queen,
  'k' => ChessPieceType.king,
  _ => throw StateError('Unknown chess piece: $type'),
};

/// A local game. The engine always accepts only legal moves.
class ChessMatch {
  ChessMatch({String? fen}) : _game = _newGame(fen);

  rules.Chess _game;
  final List<ChessMove> _history = [];
  final List<String> _beforePositions = [];

  static rules.Chess _newGame(String? fen) {
    if (fen == null) return rules.Chess();
    final game = rules.Chess();
    if (!game.load(fen)) throw FormatException('Invalid FEN: $fen');
    return game;
  }

  String get fen => _game.fen;
  ChessColor get turn =>
      _game.turn == rules.Color.WHITE ? ChessColor.white : ChessColor.black;
  bool get isCheck => _game.in_check;
  bool get isCheckmate => _game.in_checkmate;
  bool get isDraw => _game.in_draw;
  bool get isGameOver => _game.game_over;
  List<ChessMove> get history => List.unmodifiable(_history);

  Map<String, Object?>? lastLearnerMoveFacts({
    bool againstComputer = false,
    int historyStart = 0,
  }) {
    final index = againstComputer
        ? _history.lastIndexWhere((move) => move.color == ChessColor.white)
        : _history.length - 1;
    if (index < historyStart) return null;
    return {
      'move': _history[index].coachFacts,
      'beforeFen': _beforePositions[index],
      'afterFen': index + 1 < _beforePositions.length
          ? _beforePositions[index + 1]
          : fen,
      if (index + 1 < _history.length) 'reply': _history[index + 1].coachFacts,
    };
  }

  Map<String, Object?> get coachHistory {
    final events = <Map<String, Object>>[];
    for (final move in _history) {
      final effects = move._coachEffects;
      if (effects.isNotEmpty) {
        events.add({
          'move': move.numberedSan,
          'piece': move.piece.name,
          ...effects,
        });
      }
    }
    return matchHistoryForCoach(
      _history.map((move) => move.numberedSan).toList(),
      events,
    );
  }

  /// Occupied squares, keyed by algebraic coordinates (for example `e4`).
  Map<String, ChessPiece> get board {
    final result = <String, ChessPiece>{};
    for (final key in rules.Chess.SQUARES.keys) {
      final square = key as String;
      final piece = _game.get(square);
      if (piece != null) {
        result[square] = ChessPiece(
          color: piece.color == rules.Color.WHITE
              ? ChessColor.white
              : ChessColor.black,
          type: _pieceType(piece.type),
        );
      }
    }
    return Map.unmodifiable(result);
  }

  ChessMove _describe(rules.Move move) {
    final from = move.fromAlgebraic;
    final to = move.toAlgebraic;
    final isEnPassant = (move.flags & rules.Chess.BITS_EP_CAPTURE) != 0;
    final castlingRook = switch (move.flags) {
      rules.Chess.BITS_KSIDE_CASTLE => (from: 'h${to[1]}', to: 'f${to[1]}'),
      rules.Chess.BITS_QSIDE_CASTLE => (from: 'a${to[1]}', to: 'd${to[1]}'),
      _ => null,
    };
    return ChessMove(
      from: from,
      to: to,
      san: _game.move_to_san(move),
      number: _game.move_number,
      color: move.color == rules.Color.WHITE
          ? ChessColor.white
          : ChessColor.black,
      piece: _pieceType(move.piece),
      captured: move.captured == null ? null : _pieceType(move.captured!),
      captureSquare: move.captured == null
          ? null
          : isEnPassant
          ? '${to[0]}${from[1]}'
          : to,
      promotion: move.promotion == null ? null : _pieceType(move.promotion!),
      castlingRook: castlingRook,
    );
  }

  List<ChessMove> get legalMoves =>
      List.unmodifiable(_game.generate_moves().map(_describe));

  /// Applies a case-sensitive SAN or lowercase UCI move. Invalid moves return false.
  bool play(String notation) {
    if (isGameOver) return false;
    final input = notation.trim();
    for (final raw in _game.generate_moves()) {
      final move = _describe(raw);
      if (input == move.san || input == move.uci) {
        _beforePositions.add(fen);
        _game.make_move(raw);
        _history.add(move);
        return true;
      }
    }
    return false;
  }

  ChessMove? undo() {
    if (_history.isEmpty) return null;
    _game.undo_move();
    _beforePositions.removeLast();
    return _history.removeLast();
  }

  void reset({String? fen}) {
    final game = _newGame(fen);
    _game = game;
    _history.clear();
    _beforePositions.clear();
  }

  /// A deterministic, two-ply search with material and development weights for casual practice, not a
  /// professional engine or an authoritative analysis of a position.
  List<ChessMove> suggestedMoves({int limit = 3}) {
    if (limit <= 0 || isGameOver) return const [];
    final color = _game.turn;
    final scored = <(ChessMove, int)>[];
    for (final raw in _game.generate_moves()) {
      final described = _describe(raw);
      _game.make_move(raw);
      int score;
      if (_game.in_checkmate) {
        score = 100000;
      } else if (_game.in_draw) {
        score = 0;
      } else {
        score = 100000;
        for (final reply in _game.generate_moves()) {
          _game.make_move(reply);
          final value = _game.in_checkmate
              ? -100000
              : (_game.in_draw ? 0 : _evaluate(color));
          if (value < score) score = value;
          _game.undo_move();
        }
      }
      _game.undo_move();
      scored.add((described, score));
    }
    scored.sort((a, b) {
      final byScore = b.$2.compareTo(a.$2);
      return byScore != 0 ? byScore : a.$1.uci.compareTo(b.$1.uci);
    });
    return List.unmodifiable(scored.take(limit).map((entry) => entry.$1));
  }

  int _evaluate(rules.Color player) {
    const values = {'p': 100, 'n': 320, 'b': 330, 'r': 500, 'q': 900, 'k': 0};
    var score = 0;
    for (final key in rules.Chess.SQUARES.keys) {
      final square = key as String;
      final piece = _game.get(square);
      if (piece == null) continue;
      final type = piece.type.name;
      final file = square.codeUnitAt(0) - 97;
      final rank = square.codeUnitAt(1) - 49;
      final fileCenter = file <= 3 ? file : 7 - file;
      final rankCenter = rank <= 3 ? rank : 7 - rank;
      final relativeRank = piece.color == rules.Color.WHITE ? rank : 7 - rank;
      final development = switch (type) {
        'p' => (relativeRank - 1) * (fileCenter + 1) * 2,
        'n' => (fileCenter + rankCenter) * 5,
        'b' => (fileCenter + rankCenter) * 2,
        _ => 0,
      };
      score += (piece.color == player ? 1 : -1) * (values[type]! + development);
    }
    return score;
  }

  ChessMove? playPracticeMove() {
    final moves = suggestedMoves(limit: 1);
    if (moves.isEmpty) return null;
    final move = moves.first;
    return play(move.uci) ? move : null;
  }
}
