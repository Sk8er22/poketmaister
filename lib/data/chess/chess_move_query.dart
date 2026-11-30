import 'package:poketmaister/data/chess/chess_match.dart';

/// Reads standard SAN and coordinate notation used in a coach question.
abstract final class ChessMoveQuery {
  static const _notation =
      r'(?:[a-h][1-8]-?[a-h][1-8][qrbn]?|[o0]-[o0](?:-[o0])?|'
      r'[kqrbn](?:[a-h][1-8]?|[1-8])?x?[a-h][1-8]|'
      r'(?:[a-h]x)?[a-h][1-8](?:=?[qrbn])?)[+#]?';
  static final _legality = RegExp(
    r'^(?:[¿]?(?:can (?:i|we) play|puedo jugar|podemos jugar|es legal(?: jugar)?)\s+'
    '($_notation)'
    r'|is\s+'
    '($_notation)'
    r'\s+(?:a\s+)?legal(?:\s+move)?)\s*[?.!]?$',
    caseSensitive: false,
  );
  static final _mentioned = RegExp(
    r'(?<![A-Za-z0-9-])'
    '$_notation'
    r'(?![A-Za-z0-9+#=/\-])',
    caseSensitive: false,
  );
  static final _ignored = RegExp(r'[-=]');
  static final _check = RegExp(r'[+#]$');

  static String? legalityQuestion(String question) {
    final match = _legality.firstMatch(question.trim());
    return match?[1] ?? match?[2];
  }

  static Iterable<String> mentions(String question) =>
      _mentioned.allMatches(question).take(12).map((match) => match[0]!);

  static ChessMove? resolve(String notation, Iterable<ChessMove> moves) {
    final token = _normalize(notation);
    final folded = token.toLowerCase();
    ChessMove? fallback;
    var ambiguous = false;
    for (final move in moves) {
      final san = _normalize(move.san);
      final bareSan = san.replaceFirst(_check, '');
      if (_normalize(move.uci) == folded || san == token || bareSan == token) {
        return move;
      }
      if (san.toLowerCase() == folded || bareSan.toLowerCase() == folded) {
        ambiguous = fallback != null;
        fallback = move;
      }
    }
    return ambiguous ? null : fallback;
  }

  static String _normalize(String notation) =>
      notation.replaceAll('0', 'O').replaceAll(_ignored, '');
}
