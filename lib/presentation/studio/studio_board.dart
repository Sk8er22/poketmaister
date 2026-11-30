import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:material_ui/material_ui.dart';

String squarePieceLabel(Strings s, ChessPieceType type) => switch (type) {
  ChessPieceType.king => s.pieceKing,
  ChessPieceType.queen => s.pieceQueen,
  ChessPieceType.rook => s.pieceRook,
  ChessPieceType.bishop => s.pieceBishop,
  ChessPieceType.knight => s.pieceKnight,
  ChessPieceType.pawn => s.piecePawn,
};

class StudioMatchBoard extends StatelessWidget {
  const StudioMatchBoard({
    super.key,
    required this.studio,
    this.inChat = false,
  });

  final StudioController studio;
  final bool inChat;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final match = studio.match;
    final whiteToMove = match.turn == ChessColor.white;
    final turn = whiteToMove ? s.sideWhite : s.sideBlack;
    final winner = whiteToMove ? s.sideBlack : s.sideWhite;
    final status = match.isCheckmate
        ? s.boardWinner(winner)
        : match.isDraw
        ? s.boardDraw
        : match.isCheck
        ? s.boardCheck(turn)
        : s.boardTurn(turn);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                status,
                style: inChat ? textTheme.titleMedium : textTheme.titleLarge,
              ),
            ),
            IconButton(
              tooltip: s.boardUndo,
              onPressed: match.history.isEmpty ? null : studio.undo,
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              tooltip: s.boardFlip,
              onPressed: studio.flip,
              icon: const Icon(Icons.flip_camera_android_outlined),
            ),
            IconButton(
              tooltip: s.boardNew,
              onPressed: () => _newGame(context),
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          ],
        ),
        const SizedBox(height: 6),
        StudioBoard(studio: studio),
      ],
    );
  }

  Future<void> _newGame(BuildContext context) async {
    final practice = await showDialog<bool>(
      context: context,
      builder: (context) {
        final s = context.l10n;
        return ChessDialog(
          title: s.boardNew,
          children: [
            ListTile(
              onTap: () => Navigator.pop(context, true),
              leading: const KingMark(size: 33),
              title: Text(s.practiceMode),
              subtitle: Text(s.practiceModeBody),
            ),
            ListTile(
              onTap: () => Navigator.pop(context, false),
              leading: const Icon(Icons.people_outline),
              title: Text(s.twoPlayerMode),
              subtitle: Text(s.twoPlayerModeBody),
            ),
          ],
        );
      },
    );
    if (practice != null && context.mounted) {
      studio.reset(practice: practice, keepChat: true);
    }
  }
}

class StudioBoard extends StatefulWidget {
  const StudioBoard({super.key, required this.studio});

  final StudioController studio;

  @override
  State<StudioBoard> createState() => _StudioBoardState();
}

class _Motion {
  const _Motion(this.from, this.to, this.piece, {this.origin});
  final String from;
  final String to;
  final ChessPiece piece;
  final Offset? origin;
}

class _StudioBoardState extends State<StudioBoard>
    with SingleTickerProviderStateMixin {
  StudioController get studio => widget.studio;
  late final AnimationController _animation;
  late Map<String, ChessPiece> _board;
  late List<ChessMove> _history;
  late String _fen;
  late bool _flipped;
  bool _reduceMotion = false;
  List<_Motion> _motions = [];
  Map<String, ChessPiece>? _motionBoard;

  double get _progress => Curves.easeOutCubic.transform(_animation.value);

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: StudioController.pieceAnimationDuration,
    );
    _animation.addStatusListener((status) {
      if (status == AnimationStatus.completed &&
          mounted &&
          _motions.isNotEmpty) {
        setState(_clearMotion);
      }
    });
    _snapshot();
    studio.addListener(_changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion && _motions.isNotEmpty) {
      _clearMotion();
    }
  }

  @override
  void didUpdateWidget(covariant StudioBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studio != studio) {
      oldWidget.studio.removeListener(_changed);
      _clearMotion();
      _snapshot();
      studio.addListener(_changed);
    }
  }

  @override
  void dispose() {
    studio.removeListener(_changed);
    _animation.dispose();
    super.dispose();
  }

  void _snapshot() {
    _board = studio.match.board;
    _history = studio.match.history;
    _fen = studio.match.fen;
    _flipped = studio.flipped;
  }

  void _changed() {
    final nextHistory = studio.match.history;
    final nextFen = studio.match.fen;
    final orientationChanged = _flipped != studio.flipped;
    if (nextFen == _fen && !orientationChanged) {
      setState(() {});
      return;
    }
    final oldCount = _history.length;
    final newCount = nextHistory.length;
    final common = oldCount < newCount ? oldCount : newCount;
    var samePrefix = true;
    for (var i = 0; i < common && samePrefix; i++) {
      samePrefix = _history[i].uci == nextHistory[i].uci;
    }
    final next = <_Motion>[];
    if (!orientationChanged &&
        !_reduceMotion &&
        samePrefix &&
        oldCount != newCount &&
        (oldCount - newCount).abs() <= 2) {
      final forward = newCount > oldCount;
      final moves = forward
          ? nextHistory.sublist(oldCount)
          : _history.sublist(newCount).reversed;
      void addMotion(String start, String end) {
        final from = forward ? start : end;
        final to = forward ? end : start;
        final piece = _board[from];
        if (piece == null) return;
        final reverse = _motions
            .where((motion) => motion.from == to && motion.to == from)
            .firstOrNull;
        next.add(
          _Motion(
            from,
            to,
            reverse?.piece ?? piece,
            origin: _paintedAt(reverse),
          ),
        );
      }

      for (final move in moves) {
        addMotion(move.from, move.to);
        if (move.castlingRook case final rook?) addMotion(rook.from, rook.to);
      }
    }
    final Map<String, ChessPiece>? drawnBoard;
    if (next.isEmpty) {
      drawnBoard = null;
    } else if (next.every((move) => move.origin != null)) {
      drawnBoard = _motionBoard;
    } else {
      drawnBoard = Map.of(_board);
      for (final motion in next) {
        drawnBoard.remove(motion.from);
      }
    }
    _snapshot();
    _animation.stop();
    setState(() {
      _motions = next;
      _motionBoard = drawnBoard;
    });
    if (next.isNotEmpty) _animation.forward(from: 0);
  }

  void _clearMotion() {
    _animation.stop();
    _motions = [];
    _motionBoard = null;
  }

  Offset _position(String square) {
    final file = 'abcdefgh'.indexOf(square[0]);
    final rank = int.parse(square[1]);
    return Offset(
      (studio.flipped ? 7 - file : file).toDouble(),
      (studio.flipped ? rank - 1 : 8 - rank).toDouble(),
    );
  }

  Offset? _paintedAt(_Motion? motion) => motion == null
      ? null
      : Offset.lerp(
          motion.origin ?? _position(motion.from),
          _position(motion.to),
          _progress,
        );

  Widget _movingPiece(_Motion motion, double cell) {
    final start = motion.origin ?? _position(motion.from);
    final travel = (_position(motion.to) - start) * cell;
    return Positioned(
      left: start.dx * cell,
      top: start.dy * cell,
      width: cell,
      height: cell,
      child: AnimatedBuilder(
        animation: _animation,
        child: Center(
          key: ValueKey('chess-moving-${motion.from}-${motion.to}'),
          child: _PieceGlyph(motion.piece, size: cell * 0.82),
        ),
        builder: (context, child) => Transform.translate(
          offset: travel * _progress,
          transformHitTests: false,
          child: child,
        ),
      ),
    );
  }

  Future<void> _tap(BuildContext context, String square) async {
    final options = studio.selectSquare(square);
    if (options.isEmpty) return;
    if (options.length == 1) {
      studio.play(options.single.uci);
      return;
    }

    final original = studio.match.fen;
    final move = await showDialog<ChessMove>(
      context: context,
      builder: (context) => ChessDialog(
        title: context.l10n.boardPromote,
        children: [
          for (final option in options)
            ListTile(
              onTap: () => Navigator.pop(context, option),
              leading: _PieceGlyph(
                ChessPiece(color: studio.match.turn, type: option.promotion!),
                size: 32,
              ),
              title: Text(squarePieceLabel(context.l10n, option.promotion!)),
            ),
        ],
      ),
    );
    if (context.mounted && move != null && studio.match.fen == original) {
      studio.play(move.uci);
    }
  }

  @override
  Widget build(BuildContext context) {
    final match = studio.match;
    final s = context.l10n;
    final board = match.board;
    final drawnBoard = _motionBoard ?? board;
    final targets = studio.selected == null
        ? const <String>{}
        : {
            for (final move in match.legalMoves)
              if (move.from == studio.selected) move.to,
          };
    final previous = match.history.lastOrNull;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ChessGlass(
      padding: const EdgeInsets.all(8),
      radius: 20,
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, bounds) {
            final cell = bounds.maxWidth / 8;
            return ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Stack(
                children: [
                  Column(
                    children: [
                      for (var row = 0; row < 8; row++)
                        Expanded(
                          child: Row(
                            children: [
                              for (var column = 0; column < 8; column++)
                                Expanded(
                                  child: Builder(
                                    builder: (context) {
                                      final file =
                                          'abcdefgh'[studio.flipped
                                              ? 7 - column
                                              : column];
                                      final rank = studio.flipped
                                          ? row + 1
                                          : 8 - row;
                                      final square = '$file$rank';
                                      final piece = board[square];
                                      final drawnPiece = drawnBoard[square];
                                      final light = (row + column).isEven;
                                      final selected =
                                          studio.selected == square;
                                      final marked = targets.contains(square);
                                      final played =
                                          previous?.from == square ||
                                          previous?.to == square ||
                                          studio.moveChangeHighlights.contains(
                                            square,
                                          );
                                      final original = light
                                          ? (dark
                                                ? const Color(0xFFBEC1DA)
                                                : const Color(0xFFEAE4FA))
                                          : (dark
                                                ? const Color(0xFF656C94)
                                                : const Color(0xFF8987B6));
                                      final tileColor = Color.lerp(
                                        original,
                                        studioLavender,
                                        selected ? 0.76 : (played ? 0.42 : 0),
                                      )!;
                                      final showRank = column == 0;
                                      final showFile = row == 7;
                                      return Semantics(
                                        label: piece == null
                                            ? square
                                            : s.boardSquare(
                                                square,
                                                piece.color == ChessColor.white
                                                    ? s.sideWhite
                                                    : s.sideBlack,
                                                squarePieceLabel(s, piece.type),
                                              ),
                                        selected: selected,
                                        button: true,
                                        child: Material(
                                          color: tileColor,
                                          child: InkWell(
                                            onTap: () => _tap(context, square),
                                            child: Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                if (showRank || showFile)
                                                  ExcludeSemantics(
                                                    child: Stack(
                                                      children: [
                                                        if (showRank)
                                                          Positioned(
                                                            top: 3,
                                                            left: 3,
                                                            child: _Coordinate(
                                                              '$rank',
                                                              light,
                                                            ),
                                                          ),
                                                        if (showFile)
                                                          Positioned(
                                                            bottom: 2,
                                                            right: 3,
                                                            child: _Coordinate(
                                                              file,
                                                              light,
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                if (drawnPiece != null)
                                                  Center(
                                                    key: ValueKey(
                                                      'chess-piece-$square',
                                                    ),
                                                    child: _PieceGlyph(
                                                      drawnPiece,
                                                      size: cell * 0.82,
                                                    ),
                                                  ),
                                                if (marked)
                                                  IgnorePointer(
                                                    child: TweenAnimationBuilder<double>(
                                                      key: ValueKey(
                                                        'chess-target-${studio.selected}-$square',
                                                      ),
                                                      tween: Tween(
                                                        begin: _reduceMotion
                                                            ? 1
                                                            : 0,
                                                        end: 1,
                                                      ),
                                                      duration: _reduceMotion
                                                          ? Duration.zero
                                                          : const Duration(
                                                              milliseconds: 260,
                                                            ),
                                                      curve: Curves.easeOutBack,
                                                      builder:
                                                          (
                                                            context,
                                                            value,
                                                            child,
                                                          ) => Center(
                                                            child:
                                                                Transform.scale(
                                                                  scale: value,
                                                                  child: child,
                                                                ),
                                                          ),
                                                      child: DecoratedBox(
                                                        decoration: BoxDecoration(
                                                          shape:
                                                              BoxShape.circle,
                                                          color: piece == null
                                                              ? studioInk
                                                                    .withValues(
                                                                      alpha:
                                                                          0.42,
                                                                    )
                                                              : null,
                                                          border: piece != null
                                                              ? Border.all(
                                                                  color:
                                                                      studioGrape,
                                                                  width: 3,
                                                                )
                                                              : null,
                                                        ),
                                                        child: SizedBox.square(
                                                          dimension:
                                                              cell *
                                                              (piece == null
                                                                  ? 0.23
                                                                  : 0.94),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (_motions.isNotEmpty)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: Stack(
                            children: [
                              for (final motion in _motions)
                                _movingPiece(motion, cell),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Coordinate extends StatelessWidget {
  const _Coordinate(this.label, this.light);
  final String label;
  final bool light;

  @override
  Widget build(BuildContext context) => Text(
    label,
    textScaler: TextScaler.noScaling,
    style: TextStyle(
      fontSize: 10,
      height: 1,
      fontWeight: FontWeight.w600,
      color: light ? studioInk : Colors.white,
    ),
  );
}

class _PieceGlyph extends StatelessWidget {
  const _PieceGlyph(this.piece, {required this.size});
  final ChessPiece piece;
  final double size;

  @override
  Widget build(BuildContext context) {
    const glyphs = ['♟︎', '♞︎', '♝︎', '♜︎', '♛︎', '♚︎'];
    final white = piece.color == ChessColor.white;
    return ExcludeSemantics(
      child: Text(
        glyphs[piece.type.index],
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: 'ChessSymbols',
          fontSize: size,
          height: 1,
          color: white ? const Color(0xFFFFFCF1) : const Color(0xFF202440),
          shadows: [
            Shadow(
              color: white ? const Color(0xFF343A61) : const Color(0x598C89A3),
              offset: const Offset(0, 1.5),
              blurRadius: 2.5,
            ),
          ],
        ),
      ),
    );
  }
}
