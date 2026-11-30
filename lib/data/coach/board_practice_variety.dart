import 'dart:math';

import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';

bool chessMoveMatchesFamily(ChessMatch board, ChessMove move, String family) =>
    switch (family) {
      'capture' => move.captured != null,
      'check' => move.san.endsWith('+') || move.san.endsWith('#'),
      'development' =>
        (move.piece == ChessPieceType.knight ||
                move.piece == ChessPieceType.bishop) &&
            move.from[1] == '1',
      'evasion' => board.isCheck,
      _ => false,
    };

bool damasMoveMatchesFamily(
  DamasController board,
  DamasMove move,
  String family,
) => switch (family) {
  'capture' => move.captures.isNotEmpty,
  'quiet' => move.captures.isEmpty,
  'central' =>
    move.captures.isEmpty &&
        const {'c', 'd', 'e', 'f'}.contains(move.path.last[0]) &&
        const {'3', '4', '5', '6'}.contains(move.path.last[1]),
  'promotion' => board.promotes(move),
  _ => false,
};

class BoardPracticeVariety {
  static const _promotionReplays = [
    'd3-e4 e6-f5 b3-c4 f5-d3 c2-e4 g6-h5 a2-b3 f7-e6 b1-c2 g8-f7 e4-d5 c6-e4 f3-d5 h7-g6 c2-d3 e6-f5 d5-c6 b7-d5',
    'f3-e4 e6-f5 g2-f3 f7-e6 d3-c4 f5-d3 c2-e4 c6-d5 e4-c6 d7-b5-d3 e2-c4 c8-d7 f1-e2 g6-f5 f3-g4 e6-d5',
    'd3-e4 e6-f5 b3-c4 f5-d3 c2-e4 d7-e6 b1-c2 e8-d7 f3-g4 c6-d5',
    'f3-g4 c6-b5 d3-e4 e6-f5 g4-e6 f7-d5-f3 g2-e4 g6-h5 e4-d5 h5-g4 h3-f5 b5-c4 f1-g2 h7-g6 f5-h7 g8-f7',
    'h3-g4 e6-d5 b3-c4 d5-b3 a2-c4 d7-e6 g4-h5 e8-d7 f3-e4 c6-d5',
    'f3-g4 c6-b5 g4-f5 e6-g4 h3-f5 g6-e4 d3-f5 h7-g6 f5-h7 f7-g6 e2-f3 d7-e6 b3-a4 e6-d5 a4-c6 e8-d7',
    'f3-g4 a6-b5 b3-a4 b7-a6 g4-f5 e6-g4 h3-f5 g6-e4 d3-f5 c8-b7 c2-b3 d7-e6 f5-d7 f7-e6',
    'f3-e4 e6-f5 e2-f3 f7-e6 e4-d5 e6-c4-e2 f1-d3 f5-g4 f3-h5-f7 g8-e6 h3-g4 e8-f7 d3-c4 c6-d5 b3-a4 d5-b3 a2-c4 e6-f5',
    'd3-e4 c6-b5 e4-f5 g6-e4 f3-d5 e6-c4 b3-d5 b5-a4 e2-f3 h7-g6 d5-e6 f7-d5 c2-b3 a4-c2 b1-d3 d5-e4 d3-f5-h7 g8-f7',
    'h3-g4 e6-f5 g4-e6 d7-f5 g2-h3 f5-e4 f3-d5 c6-e4 d3-f5 g6-e4 b3-a4 e8-d7 f1-g2 a6-b5',
    'h3-g4 e6-d5 g4-h5 d7-e6 d3-e4 a6-b5 f3-g4 d5-f3 g2-e4 b7-a6 e2-f3 c6-d5 e4-c6 a8-b7',
    'd3-e4 c6-b5 h3-g4 b5-c4 b3-d5 e6-c4 c2-b3 b7-c6 b3-d5-b7 a8-c6 e4-f5 g6-e4 f3-d5-b7 h7-g6',
  ];
  static List<Map<String, Object>> plan(
    String mode, {
    String request = '',
    List<String> recentFamilies = const [],
  }) {
    if (mode != 'chess' && mode != 'damas') return [];
    final families = mode == 'chess'
        ? ['capture', 'check', 'development', 'evasion']
        : ['capture', 'quiet', 'central'];
    final text = request.toLowerCase();
    final requested = <String, RegExp>{
      'capture': RegExp(r'captur|comer|comerse|take a piece'),
      if (mode == 'chess') ...{
        'check': RegExp(r'\bcheck\b|jaque'),
        'development': RegExp(r'develop|desarroll'),
        'evasion': RegExp(r'escap|evad|evasion|salir del jaque|defend.*check'),
      } else ...{
        'quiet': RegExp(r'quiet|sin captur|sin comer'),
        'central': RegExp(r'cent(?:er|re|ral|ro)'),
        'promotion': RegExp(r'promot|coronar|coronaci'),
      },
    };
    String? explicit;
    // Negated capture and check evasion must take precedence over their nouns.
    for (final family in [
      'evasion',
      'quiet',
      'promotion',
      'capture',
      'check',
      'development',
      'central',
    ]) {
      if (requested[family]?.hasMatch(text) ?? false) {
        explicit = family;
        break;
      }
    }
    final ordered = explicit == null ? [...families] : [explicit];
    if (explicit == null) {
      ordered.sort((a, b) {
        final ai = recentFamilies.lastIndexOf(a);
        final bi = recentFamilies.lastIndexOf(b);
        return ai.compareTo(bi);
      });
    }
    for (final family in ordered) {
      final results = _generate(mode, family);
      if (results.isNotEmpty) return results;
    }
    return [];
  }

  static List<Map<String, Object>> _generate(String mode, String family) {
    final random = Random();
    final results = <Map<String, Object>>[];
    final seen = <String>{};
    final promotionReplays = [..._promotionReplays]..shuffle(random);
    final prefixes = <List<String>>[
      <String>[],
      for (final white in ['Nf3', 'Nh3', 'Nc3', 'Na3'])
        for (final black in ['Nc6', 'Na6', 'Nh6']) [white, black],
    ]..shuffle(random);
    for (var attempt = 0; attempt < 100 && results.length < 3; attempt++) {
      final moves = <String>[];
      if (mode == 'chess') {
        final board = ChessMatch();
        final prefix = prefixes[attempt % prefixes.length];
        final preset = family == 'evasion'
            ? [...prefix, 'e4', 'e5', 'f4', 'Qh4+']
            : family == 'check'
            ? [...prefix, 'e4', 'f6', 'd4', 'g5']
            : <String>[];
        if (preset.isNotEmpty) {
          for (final move in preset) {
            if (!board.play(move)) break;
            moves.add(move);
          }
        } else {
          final depth = 4 + (attempt % 7) * 2;
          for (var ply = 0; ply < depth && !board.isGameOver; ply++) {
            final legal = board.legalMoves;
            if (legal.isEmpty) break;
            final move = legal[random.nextInt(legal.length)];
            board.play(move.san);
            moves.add(move.san);
          }
        }
        if ((preset.isNotEmpty && moves.length != preset.length) ||
            board.isGameOver ||
            board.turn != ChessColor.white) {
          continue;
        }
        final legal = board.legalMoves
            .where((m) => chessMoveMatchesFamily(board, m, family))
            .toList();
        if (legal.isEmpty ||
            !seen.add(board.fen.split(' ').take(4).join(' '))) {
          continue;
        }
        final target = legal[random.nextInt(legal.length)];
        results.add({
          'moves': moves,
          'targetMove': target.uci,
          'family': family,
          'targetFacts': {
            'capture': target.captured != null,
            'check': target.san.endsWith('+') || target.san.endsWith('#'),
            'evasion': board.isCheck,
            'development': chessMoveMatchesFamily(board, target, 'development'),
            'promotion': target.promotion != null,
            'piece': target.piece.name,
            'from': target.from,
            'to': target.to,
          },
        });
      } else {
        final board = DamasController();
        try {
          if (family == 'promotion') {
            final replay = promotionReplays[attempt % promotionReplays.length]
                .split(' ');
            for (final move in replay) {
              if (!board.play(move)) break;
              moves.add(move);
            }
            if (moves.length != replay.length) continue;
          } else {
            final depth = 4 + (attempt % 9) * 2;
            for (var ply = 0; ply < depth && !board.gameOver; ply++) {
              final legal = board.legalMoves;
              if (legal.isEmpty) break;
              final move = legal[random.nextInt(legal.length)];
              board.play(move.notation);
              moves.add(move.notation);
            }
          }
          if (board.gameOver || board.turn != DamasSide.white) continue;
          final legal = board.legalMoves
              .where((m) => damasMoveMatchesFamily(board, m, family))
              .toList();
          final key =
              board.board.entries
                  .map((e) => '${e.key}:${e.value.side.name}:${e.value.king}')
                  .toList()
                ..sort();
          if (legal.isEmpty || !seen.add(key.join(','))) continue;
          final target = legal[random.nextInt(legal.length)];
          results.add({
            'moves': moves,
            'targetMove': target.notation,
            'family': family,
            'targetFacts': {
              'capture': target.captures.isNotEmpty,
              'mandatoryCapture': board.legalMoves.any(
                (m) => m.captures.isNotEmpty,
              ),
              'capturedCount': target.captures.length,
              'promotion': board.promotes(target),
              'from': target.path.first,
              'to': target.path.last,
            },
          });
        } finally {
          board.dispose();
        }
      }
    }
    return results;
  }
}
