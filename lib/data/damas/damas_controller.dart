import 'package:flutter/foundation.dart';
import 'package:poketmaister/data/coach/match_history.dart';

enum DamasSide { white, black }

class DamasPiece {
  const DamasPiece(this.side, {this.king = false});
  final DamasSide side;
  final bool king;
}

class DamasMove {
  const DamasMove(this.path, this.captures, this.kingCaptures);
  final List<String> path;
  final List<String> captures;
  final int kingCaptures;
  String get notation => path.join('-');
}

class DamasMoveFacts {
  DamasMoveFacts(this.moveNumber, DamasMove move)
    : path = move.notation,
      landingSquare = move.path.last,
      capturedSquares = List.unmodifiable(move.captures);

  final int moveNumber;
  final String path;
  final String landingSquare;
  final List<String> capturedSquares;
}

class _Snapshot {
  _Snapshot(this.board, this.turn, this.positions, this.quiet, this.forced);
  final Map<String, DamasPiece> board;
  final DamasSide turn;
  final List<String> positions;
  final int quiet;
  final int forced;
}

/// Spanish/Portuguese draughts. Paths include every capture landing.
class DamasController extends ChangeNotifier {
  DamasController() {
    _init();
  }

  /// Creates a position for rule exercises and tests.
  DamasController.position(
    Map<String, DamasPiece> pieces, {
    DamasSide turn = DamasSide.white,
  }) {
    _board = Map.of(pieces);
    _turn = turn;
    _positions = [_key];
  }

  Map<String, DamasPiece> _board = {};
  DamasSide _turn = DamasSide.white;
  final _history = <DamasMove>[];
  List<String> _positions = [];
  final List<_Snapshot> _undo = [];
  int _quiet = 0;
  int _forced = 0;
  int _revision = 0;
  int _matchNumber = 0;
  bool _againstComputer = true;

  ({_Snapshot position, List<DamasMove> moves, List<_Snapshot> undo})?
  _regularGame;

  bool? _regularAgainstComputer;
  int _exerciseHistoryStart = 0;

  bool get inBoardExercise => _regularGame != null;
  Set<String> moveChangeHighlights = const {};

  void highlightLastLearnerMove() {
    final facts = lastLearnerMoveFacts;
    moveChangeHighlights = facts == null
        ? const {}
        : {
            facts['from']! as String,
            facts['to']! as String,
            ...(facts['capturedSquares']! as List<String>),
          };
    notifyListeners();
  }

  ({_Snapshot position, List<DamasMove> moves, List<_Snapshot> undo})
  _captureGame() => (
    position: _Snapshot(
      Map.of(_board),
      _turn,
      List.of(_positions),
      _quiet,
      _forced,
    ),
    moves: List.of(_history),
    undo: List.of(_undo),
  );

  void _restoreGame(
    ({_Snapshot position, List<DamasMove> moves, List<_Snapshot> undo}) state,
  ) {
    moveChangeHighlights = const {};
    final board = state.position;
    _board = board.board;
    _turn = board.turn;
    _positions = board.positions;
    _quiet = board.quiet;
    _forced = board.forced;
    _history
      ..clear()
      ..addAll(state.moves);
    _undo
      ..clear()
      ..addAll(state.undo);
    _matchNumber++;
    _revision++;
    notifyListeners();
  }

  bool startBoardExercise(List<String> moves) {
    final preview = DamasController();
    try {
      if (!moves.every(preview.play) ||
          preview.turn != DamasSide.white ||
          preview.gameOver) {
        return false;
      }
      _regularGame ??= _captureGame();
      _regularAgainstComputer ??= againstComputer;
      _restoreGame(preview._captureGame());
      _exerciseHistoryStart = _history.length;
      return true;
    } finally {
      preview.dispose();
    }
  }

  void resumeBoardMatch() {
    final saved = _regularGame;
    if (saved == null) return;
    _regularGame = null;
    _exerciseHistoryStart = 0;
    _againstComputer = _regularAgainstComputer ?? true;
    _regularAgainstComputer = null;
    _restoreGame(saved);
  }

  int get revision => _revision;
  int get matchNumber => _matchNumber;
  DamasSide get turn => _turn;
  Map<String, DamasPiece> get board => Map.unmodifiable(_board);
  bool get againstComputer => _againstComputer;
  set againstComputer(bool value) {
    if (_againstComputer == value) return;
    _againstComputer = value;
    notifyListeners();
  }

  String? get recentActivity => _history.lastOrNull?.notation;
  List<String> get playedPaths =>
      List.unmodifiable(_history.map((move) => move.notation));

  Map<String, Object?>? get lastLearnerMoveFacts {
    final index = againstComputer
        ? _undo.lastIndexWhere((snapshot) => snapshot.turn == DamasSide.white)
        : _history.length - 1;
    if (index < _exerciseHistoryStart) return null;
    final move = _history[index];
    final before = _undo[index].board;
    final after = index + 1 < _undo.length ? _undo[index + 1].board : _board;
    Map<String, String> describe(Map<String, DamasPiece> board) => {
      for (final entry in board.entries)
        entry.key:
            '${entry.value.side.name} ${entry.value.king ? 'king' : 'man'}',
    };
    return {
      'path': move.notation,
      'from': move.path.first,
      'to': move.path.last,
      'capturedSquares': List<String>.unmodifiable(move.captures),
      'promoted': !before[move.path.first]!.king && after[move.path.last]!.king,
      'before': describe(before),
      'after': describe(after),
      if (index + 1 < _history.length)
        'reply': {
          'path': _history[index + 1].notation,
          'capturedSquares': List<String>.unmodifiable(
            _history[index + 1].captures,
          ),
        },
    };
  }

  List<DamasMoveFacts> recordedMoveFacts(String path) => [
    for (var i = 0; i < _history.length; i++)
      if (_history[i].notation == path) DamasMoveFacts(i + 1, _history[i]),
  ];
  bool get canUndo => _undo.isNotEmpty;
  bool get isDraw =>
      (_positions.where((p) => p == _key).length >= 3 ||
          _quiet >= 40 ||
          _forced >= 12) &&
      _generate().isNotEmpty;
  DamasSide? get winner =>
      !isDraw && _generate().isEmpty ? _other(_turn) : null;
  bool get gameOver => isDraw || winner != null;
  List<DamasMove> get legalMoves =>
      gameOver ? const [] : List.unmodifiable(_generate());
  Set<String> get candidateMoves => legalMoves.map((m) => m.notation).toSet();

  bool promotes(DamasMove move) {
    final piece = _board[move.path.first];
    return piece != null &&
        !piece.king &&
        _isBackRank(move.path.last, piece.side);
  }

  bool _isBackRank(String square, DamasSide side) =>
      _row(square) == (side == DamasSide.white ? 0 : 7);

  Map<String, Object?> get coachContext {
    final moves = legalMoves;
    final canCapture = moves.any((move) => move.captures.isNotEmpty);
    return {
      'game': 'Spanish draughts',
      'turn': _turn.name,
      'board': {
        for (final e in _board.entries)
          e.key: '${e.value.side.name} ${e.value.king ? 'king' : 'man'}',
      },
      'turnRule': moves.isEmpty
          ? 'Game over. No legal move.'
          : canCapture
          ? 'A capture is mandatory. Use an available capture path.'
          : 'No capture is possible. Every listed move is a quiet move.',
      'legalMoves': [
        for (final move in moves)
          {
            'path': move.notation,
            'capturedSquares': move.captures,
            'promotes': promotes(move),
          },
      ],
      'recentMoves': _history.reversed
          .take(12)
          .toList()
          .reversed
          .map((move) => move.notation)
          .toList(),
      'captureRequired': canCapture,
      'result': isDraw ? 'draw' : winner?.name,
    };
  }

  Map<String, Object?> get coachHistory {
    final moves = <String>[];
    final events = <Map<String, Object>>[];
    for (var i = 0; i < _history.length; i++) {
      final before = _undo[i];
      final after = i + 1 < _undo.length ? _undo[i + 1].board : _board;
      final move = _history[i];
      final name = '${i + 1}. ${before.turn.name} ${move.notation}';
      moves.add(name);
      final promoted =
          !before.board[move.path.first]!.king && after[move.path.last]!.king;
      if (move.captures.isNotEmpty || promoted) {
        events.add({
          'move': name,
          'landedOn': move.path.last,
          if (move.captures.isNotEmpty)
            'capturedSquares': List<String>.unmodifiable(move.captures),
          if (promoted) 'promotedToKing': true,
        });
      }
    }
    return matchHistoryForCoach(moves, events);
  }

  void _init() {
    _board = {};
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        if ((r + c).isEven && (r < 3 || r > 4)) {
          _board[_sq(r, c)] = DamasPiece(
            r < 3 ? DamasSide.black : DamasSide.white,
          );
        }
      }
    }
    _turn = DamasSide.white;
    _history.clear();
    _positions = [_key];
    _quiet = 0;
    _forced = 0;
  }

  String get _key {
    final keys = _board.keys.toList()..sort();
    return '${_turn.name}:${keys.map((s) {
      final p = _board[s]!;
      return '$s${p.side.name}${p.king}';
    }).join(',')}';
  }

  static DamasSide _other(DamasSide side) =>
      side == DamasSide.white ? DamasSide.black : DamasSide.white;
  static String _sq(int row, int col) => '${'abcdefgh'[col]}${8 - row}';
  static int _row(String s) => 8 - int.parse(s[1]);
  static int _col(String s) => 'abcdefgh'.indexOf(s[0]);
  static bool _inside(int r, int c) => r >= 0 && r < 8 && c >= 0 && c < 8;
  static const _dirs = [(-1, -1), (-1, 1), (1, -1), (1, 1)];

  List<DamasMove> _generate() {
    final captures = <DamasMove>[];
    for (final e in _board.entries) {
      if (e.value.side == _turn) {
        _capture(e.key, e.value, Map.of(_board), [e.key], [], 0, captures);
      }
    }
    if (captures.isNotEmpty) {
      final max = captures
          .map((m) => m.captures.length)
          .reduce((a, b) => a > b ? a : b);
      final most = captures.where((m) => m.captures.length == max).toList();
      final kings = most
          .map((m) => m.kingCaptures)
          .reduce((a, b) => a > b ? a : b);
      return most.where((m) => m.kingCaptures == kings).toList();
    }
    final moves = <DamasMove>[];
    for (final e in _board.entries) {
      final p = e.value;
      if (p.side != _turn) continue;
      for (final (dr, dc) in _dirs) {
        if (!p.king && dr != (p.side == DamasSide.white ? -1 : 1)) continue;
        var r = _row(e.key) + dr, c = _col(e.key) + dc;
        while (_inside(r, c) && !_board.containsKey(_sq(r, c))) {
          moves.add(DamasMove([e.key, _sq(r, c)], const [], 0));
          if (!p.king) break;
          r += dr;
          c += dc;
        }
      }
    }
    return moves;
  }

  void _capture(
    String at,
    DamasPiece piece,
    Map<String, DamasPiece> board,
    List<String> path,
    List<String> captured,
    int kings,
    List<DamasMove> out,
  ) {
    var found = false;
    for (final (dr, dc) in _dirs) {
      if (!piece.king && dr != (piece.side == DamasSide.white ? -1 : 1)) {
        continue;
      }
      var r = _row(at) + dr, c = _col(at) + dc;
      while (piece.king && _inside(r, c) && !board.containsKey(_sq(r, c))) {
        r += dr;
        c += dc;
      }
      if (!_inside(r, c)) continue;
      final target = _sq(r, c), victim = board[target];
      if (victim == null ||
          victim.side == piece.side ||
          captured.contains(target)) {
        continue;
      }
      r += dr;
      c += dc;
      while (_inside(r, c) && !board.containsKey(_sq(r, c))) {
        found = true;
        final landing = _sq(r, c);
        final next = Map<String, DamasPiece>.of(board)
          ..remove(at)
          ..[landing] = piece;
        final nextPath = [...path, landing],
            nextCaptured = [...captured, target];
        final nextKings = kings + (victim.king ? 1 : 0);
        if (!piece.king && (r == 0 || r == 7)) {
          out.add(DamasMove(nextPath, nextCaptured, nextKings));
        } else {
          _capture(
            landing,
            piece,
            next,
            nextPath,
            nextCaptured,
            nextKings,
            out,
          );
        }
        if (!piece.king) break;
        r += dr;
        c += dc;
      }
    }
    if (!found && captured.isNotEmpty) {
      out.add(DamasMove(path, captured, kings));
    }
  }

  bool play(String move) {
    final matches = legalMoves.where(
      (m) => m.notation == move.trim().toLowerCase(),
    );
    if (matches.isEmpty) return false;
    _apply(matches.first);
    return true;
  }

  void _apply(DamasMove move) {
    moveChangeHighlights = const {};
    _undo.add(
      _Snapshot(Map.of(_board), _turn, List.of(_positions), _quiet, _forced),
    );
    final wasEligible = _eligible(_board);
    final wasForced = _forcedSide(_board);
    final piece = _board.remove(move.path.first)!;
    for (final square in move.captures) {
      _board.remove(square);
    }
    final end = move.path.last;
    _board[end] = DamasPiece(
      piece.side,
      king: piece.king || _isBackRank(end, piece.side),
    );
    _turn = _other(_turn);
    _history.add(move);
    final forcedSide = _forcedSide(_board);
    _quiet =
        wasEligible && _eligible(_board) && piece.king && move.captures.isEmpty
        ? _quiet + 1
        : 0;
    if (forcedSide == null ||
        forcedSide != wasForced ||
        move.captures.isNotEmpty) {
      _forced = 0;
    } else if (piece.side == forcedSide) {
      _forced++;
    }
    _positions.add(_key);
    _revision++;
    notifyListeners();
  }

  bool _eligible(Map<String, DamasPiece> board) {
    final white = board.values.where((p) => p.side == DamasSide.white).toList();
    final black = board.values.where((p) => p.side == DamasSide.black).toList();
    return white.length <= 4 &&
        black.length <= 4 &&
        white.any((p) => p.king) &&
        black.any((p) => p.king);
  }

  DamasSide? _forcedSide(Map<String, DamasPiece> board) {
    final white = board.values.where((p) => p.side == DamasSide.white).length;
    final black = board.length - white;
    if (!board.values.every((p) => p.king)) return null;
    final side = white == 3 && black == 1
        ? DamasSide.white
        : white == 1 && black == 3
        ? DamasSide.black
        : null;
    return side != null &&
            board.entries.any(
              (e) => e.value.side == side && _row(e.key) == _col(e.key),
            )
        ? side
        : null;
  }

  /// Picks a legal capture/promotion first, with stable tie-breaking.
  DamasMove? suggestedPracticeMove() {
    final moves = legalMoves.toList();
    moves.sort((a, b) {
      int score(DamasMove m) =>
          m.captures.length * 100 +
          m.kingCaptures * 20 +
          (promotes(m) ? 30 : 0);
      final comparison = score(b).compareTo(score(a));
      return comparison != 0 ? comparison : a.notation.compareTo(b.notation);
    });
    return moves.firstOrNull;
  }

  bool playComputer() {
    final move = suggestedPracticeMove();
    if (move == null) return false;
    _apply(move);
    return true;
  }

  void undo() {
    if (_undo.isEmpty) return;
    moveChangeHighlights = const {};
    final s = _undo.removeLast();
    _board = s.board;
    _turn = s.turn;
    _history.removeLast();
    _positions = s.positions;
    _quiet = s.quiet;
    _forced = s.forced;
    _revision++;
    notifyListeners();
  }

  void newGame({bool force = false}) {
    if (!force && _history.isEmpty && _key == DamasController()._key) return;
    moveChangeHighlights = const {};
    _init();
    _exerciseHistoryStart = 0;
    _undo.clear();
    _matchNumber++;
    _revision++;
    notifyListeners();
  }
}
