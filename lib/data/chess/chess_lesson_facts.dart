import 'dart:ui';

import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/chess/chess_match.dart';

String? answerChessLesson(
  String question, {
  required bool spanish,
  String? fen,
}) {
  final text = question.toLowerCase();
  if (!RegExp(
    r'\b(move|moves|moving|go|reach|destination|legal|mueve|mover|movimiento|moverse|llegar|destino|legales?)\b',
  ).hasMatch(text)) {
    return null;
  }
  final names = <ChessPieceType, RegExp>{
    ChessPieceType.knight: RegExp(r'\b(knight|caballo)\b'),
    ChessPieceType.bishop: RegExp(r'\b(bishop|alfil)\b'),
    ChessPieceType.rook: RegExp(r'\b(rook|torre)\b'),
    ChessPieceType.queen: RegExp(r'\b(queen|reina|dama)\b'),
    ChessPieceType.king: RegExp(r'\b(king|rey)\b'),
  };
  final pieces = names.entries.where((e) => e.value.hasMatch(text)).toList();
  if (pieces.length != 1) return null;
  final starts = RegExp(
    r'\b(?:from|on|starting (?:on|at|from)|desde|en)\s+([a-h][1-8])\b',
  ).allMatches(text).toList();
  if (starts.length != 1) return null;
  final source = starts.single.group(1)!;
  final targets = RegExp(
    r'\b(?:to|hasta|a)\s+([a-h][1-8])\b',
  ).allMatches(text).toList();
  if (targets.length > 1) return null;
  final target = targets.isEmpty ? null : targets.single.group(1)!;
  final s = lookupStrings(Locale(spanish ? 'es' : 'en'));
  final piece = pieces.single.key;
  final legal = RegExp(
    r'\b(legal|legally|legales?|posici[oó]n|position)\b',
  ).hasMatch(text);
  if (legal) {
    final starting = RegExp(
      r'\b(starting position|initial position|posici[oó]n inicial)\b',
    ).hasMatch(text);
    if (fen == null && !starting) return s.chessLegalNeedPosition;
    ChessMatch game;
    try {
      game = ChessMatch(fen: starting ? null : fen);
    } on FormatException {
      return s.chessLegalNeedPosition;
    }
    final current = game.board[source];
    if (current == null ||
        current.type != piece ||
        current.color != game.turn) {
      return s.chessLegalWrongPiece(source);
    }
    final moves =
        game.legalMoves
            .where((m) => m.from == source)
            .map((m) => m.to)
            .toSet()
            .toList()
          ..sort();
    if (target != null) {
      return moves.contains(target)
          ? s.chessLegalTargetYes(source, target)
          : s.chessLegalTargetNo(source, target);
    }
    if (moves.isEmpty) return s.chessLegalNone(source);
    return s.chessLegalDestinations(source, moves.join(', '));
  }
  final file = source.codeUnitAt(0) - 97;
  final rank = int.parse(source[1]) - 1;
  final squares = <String>[];
  for (var y = 0; y < 8; y++) {
    for (var x = 0; x < 8; x++) {
      final dx = (x - file).abs();
      final dy = (y - rank).abs();
      if (dx == 0 && dy == 0) continue;
      final valid = switch (piece) {
        ChessPieceType.knight => dx * dy == 2,
        ChessPieceType.bishop => dx == dy,
        ChessPieceType.rook => dx == 0 || dy == 0,
        ChessPieceType.queen => dx == 0 || dy == 0 || dx == dy,
        ChessPieceType.king => dx <= 1 && dy <= 1,
        ChessPieceType.pawn => false,
      };
      if (valid) squares.add('${String.fromCharCode(97 + x)}${y + 1}');
    }
  }
  squares.sort();
  final rule = switch (piece) {
    ChessPieceType.knight => s.chessGeometryKnight,
    ChessPieceType.bishop => s.chessGeometryBishop,
    ChessPieceType.rook => s.chessGeometryRook,
    ChessPieceType.queen => s.chessGeometryQueen,
    ChessPieceType.king => s.chessGeometryKing,
    ChessPieceType.pawn => '',
  };
  final answer = target == null
      ? s.chessGeometrySquares(source, squares.join(', '))
      : '${squares.contains(target) ? s.chessGeometryTargetYes(source, target) : s.chessGeometryTargetNo(source, target)} ${s.chessGeometrySquares(source, squares.join(', '))}';
  return '$rule $answer';
}
