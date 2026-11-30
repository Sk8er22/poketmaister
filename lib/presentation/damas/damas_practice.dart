import 'dart:collection';

import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:material_ui/material_ui.dart';

enum DamasLayout { full, compact, boardOnly }

class DamasPractice extends StatefulWidget {
  const DamasPractice({
    super.key,
    required this.controller,
    this.coachingPanel,
    this.layout = DamasLayout.full,
  });
  final DamasController controller;
  final Widget? coachingPanel;
  final DamasLayout layout;
  @override
  State<DamasPractice> createState() => _DamasPracticeState();
}

/// A compact, interactive board for embedding with an existing controller.
class DamasBoard extends StatelessWidget {
  const DamasBoard({
    super.key,
    required this.controller,
    this.showMatchControls = false,
  });
  final DamasController controller;
  final bool showMatchControls;

  @override
  Widget build(BuildContext context) => DamasPractice(
    controller: controller,
    layout: showMatchControls ? DamasLayout.compact : DamasLayout.boardOnly,
  );
}

typedef _DamasAnimation = ({DamasMove move, Map<String, DamasPiece> board});

class _DamasPracticeState extends State<DamasPractice>
    with SingleTickerProviderStateMixin {
  List<String> path = [];
  late final AnimationController _motion;
  late Map<String, DamasPiece> _lastBoard;
  late List<DamasMove> _lastLegalMoves;
  late DamasSide _lastTurn;
  late int _lastRevision;
  final _queuedMoves = Queue<_DamasAnimation>();
  Map<String, DamasPiece>? _animationBoard;
  DamasMove? _animatedMove;
  bool _reduceMotion = false;

  bool scheduled = false;
  bool get es => Localizations.localeOf(context).languageCode == 'es';
  String t(String en, String spanish) => es ? spanish : en;
  DamasController get game => widget.controller;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this);
    _motion.addStatusListener((status) {
      if (status != AnimationStatus.completed || !mounted) return;
      if (_queuedMoves.isNotEmpty) {
        _animate(_queuedMoves.removeFirst());
      } else {
        setState(_clearMotion);
        _schedule();
      }
    });
    _remember();
    game.addListener(_changed);
    _schedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion && _animatedMove != null) {
      _clearMotion();
      _schedule();
    }
  }

  @override
  void didUpdateWidget(covariant DamasPractice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != game) {
      oldWidget.controller.removeListener(_changed);
      _clearMotion();
      _remember();
      game.addListener(_changed);
      path = [];
      _schedule();
    }
  }

  @override
  void dispose() {
    game.removeListener(_changed);
    _motion.dispose();
    super.dispose();
  }

  void _remember() {
    _lastBoard = game.board;
    _lastLegalMoves = game.legalMoves;
    _lastTurn = game.turn;
    _lastRevision = game.revision;
  }

  // Only animate a transition that exactly matches a previously legal move.
  // Undo, reset and changes from another owner snap to their actual state.
  DamasMove? _transition() {
    if (game.turn == _lastTurn || game.recentActivity == null) return null;
    for (final move in _lastLegalMoves) {
      if (move.notation != game.recentActivity) continue;
      final beforePiece = _lastBoard[move.path.first];
      final afterPiece = game.board[move.path.last];
      if (beforePiece == null ||
          afterPiece == null ||
          beforePiece.side != afterPiece.side) {
        continue;
      }
      final expected = Map<String, DamasPiece>.of(_lastBoard)
        ..remove(move.path.first);
      for (final capture in move.captures) {
        expected.remove(capture);
      }
      expected[move.path.last] = afterPiece;
      final actual = game.board;
      if (expected.length == actual.length &&
          expected.entries.every((entry) {
            final piece = actual[entry.key];
            return piece != null &&
                piece.side == entry.value.side &&
                piece.king == entry.value.king;
          })) {
        return move;
      }
    }
    return null;
  }

  void _changed() {
    if (!mounted) return;
    if (game.revision == _lastRevision) {
      setState(() => path = []);
      _schedule();
      return;
    }
    final transition = _reduceMotion ? null : _transition();
    final before = _lastBoard;
    _remember();
    if (transition == null) {
      setState(() {
        path = [];
        _clearMotion();
      });
      _schedule();
      return;
    }

    final animation = (move: transition, board: before);
    if (_animatedMove == null) {
      _animate(animation);
    } else {
      _queuedMoves.addLast(animation);
    }
  }

  void _animate(_DamasAnimation animation) {
    setState(() {
      path = [];
      _animatedMove = animation.move;
      _animationBoard = animation.board;
    });
    _motion
      ..duration = Duration(
        milliseconds: 220 * (animation.move.path.length - 1),
      )
      ..forward(from: 0);
  }

  void _clearMotion() {
    _motion.stop();
    _queuedMoves.clear();
    _animationBoard = null;
    _animatedMove = null;
  }

  void _schedule() {
    if (_animatedMove != null ||
        scheduled ||
        !game.againstComputer ||
        game.turn != DamasSide.black ||
        game.gameOver) {
      return;
    }
    scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scheduled = false;
      if (mounted &&
          _animatedMove == null &&
          game.againstComputer &&
          game.turn == DamasSide.black &&
          !game.gameOver) {
        game.playComputer();
      }
    });
  }

  void _tap(String square) {
    if (_animatedMove != null ||
        game.gameOver ||
        (game.againstComputer && game.turn == DamasSide.black)) {
      return;
    }
    final moves = game.legalMoves;
    final next = [...path, square];
    final matching = moves
        .where((m) => m.path.length >= next.length && _prefix(m.path, next))
        .toList();
    if (matching.isNotEmpty) {
      final exact = matching
          .where((m) => m.path.length == next.length)
          .toList();
      if (exact.isNotEmpty) {
        game.play(exact.first.notation);
      } else {
        setState(() => path = next);
      }
    } else {
      setState(
        () => path = moves.any((m) => m.path.first == square) ? [square] : [],
      );
    }
  }

  bool _prefix(List<String> whole, List<String> prefix) {
    for (var i = 0; i < prefix.length; i++) {
      if (whole[i] != prefix[i]) return false;
    }
    return true;
  }

  Offset _coordinates(String square) => Offset(
    'abcdefgh'.indexOf(square[0]).toDouble(),
    (8 - int.parse(square[1])).toDouble(),
  );

  Widget _piece(DamasPiece piece, {bool movable = false}) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: piece.side == DamasSide.white
          ? const Color(0xFFFFFAEF)
          : const Color(0xFF252941),
      border: Border.all(
        color: movable
            ? const Color(0xFFFFD97C)
            : piece.side == DamasSide.white
            ? const Color(0xFF575276)
            : const Color(0xFFCDC3E8),
        width: movable ? 3 : 1.5,
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x55000000),
          blurRadius: 2,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: piece.king
        ? Icon(
            Icons.star_rounded,
            size: 22,
            color: piece.side == DamasSide.white
                ? const Color(0xFF67528F)
                : const Color(0xFFFFE6A5),
          )
        : null,
  );

  Widget _movingPiece(DamasMove move, DamasPiece piece, double cell) =>
      Positioned(
        left: cell * .14,
        top: cell * .14,
        width: cell * .72,
        height: cell * .72,
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: AnimatedBuilder(
              animation: _motion,
              child: SizedBox.expand(
                key: const ValueKey('damas-moving-piece'),
                child: _piece(piece),
              ),
              builder: (context, child) {
                final progress =
                    Curves.easeInOut.transform(_motion.value) *
                    (move.path.length - 1);
                final segment = progress.floor().clamp(0, move.path.length - 2);
                final fraction = (progress - segment).clamp(0.0, 1.0);
                final from = _coordinates(move.path[segment]);
                final to = _coordinates(move.path[segment + 1]);
                return Transform.translate(
                  offset: Offset.lerp(from, to, fraction)! * cell,
                  transformHitTests: false,
                  child: child,
                );
              },
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: game,
    builder: (context, _) {
      final showControls = widget.layout != DamasLayout.boardOnly;
      final moves = game.legalMoves;
      final targets = path.isEmpty
          ? <String>{}
          : {
              for (final m in moves)
                if (m.path.length > path.length && _prefix(m.path, path))
                  m.path[path.length],
            };
      final available = {for (final m in moves) m.path.first};
      final captureRoutes = path.isEmpty || _animatedMove != null
          ? <DamasMove>[]
          : moves
                .where((m) => m.captures.isNotEmpty && _prefix(m.path, path))
                .toList();
      final status = game.isDraw
          ? t('Draw', 'Tablas')
          : game.winner != null
          ? (game.winner == DamasSide.white
                ? t('White wins', 'Ganan las blancas')
                : t('Black wins', 'Ganan las negras'))
          : (game.turn == DamasSide.white
                ? t('White to move', 'Turno de blancas')
                : t('Black to move', 'Turno de negras'));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showControls) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text(status, style: Theme.of(context).textTheme.titleMedium),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: true,
                      label: Text(t('Computer', 'Ordenador')),
                    ),
                    ButtonSegment(
                      value: false,
                      label: Text(t('Two players', 'Dos jugadores')),
                    ),
                  ],
                  selected: {game.againstComputer},
                  onSelectionChanged: (v) {
                    game.againstComputer = v.first;
                    _schedule();
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (widget.layout == DamasLayout.full) ...[
            Text(
              moves.any((m) => m.captures.isNotEmpty)
                  ? t(
                      'Capture required · choose the longest capture',
                      'Captura obligatoria · elige la captura más larga',
                    )
                  : t(
                      'Select a piece, then a highlighted square',
                      'Selecciona una ficha y después una casilla marcada',
                    ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
          ],
          ChessGlass(
            padding: const EdgeInsets.all(8),
            radius: 20,
            child: AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cell = constraints.maxWidth / 8;
                    final board = game.board;
                    final drawnBoard = _animationBoard ?? board;
                    final moving = _animatedMove;
                    final movingPiece = moving == null
                        ? null
                        : drawnBoard[moving.path.first];
                    return Stack(
                      children: [
                        Column(
                          children: [
                            for (var row = 0; row < 8; row++)
                              Expanded(
                                child: Row(
                                  children: [
                                    for (var col = 0; col < 8; col++)
                                      Expanded(
                                        child: Builder(
                                          builder: (context) {
                                            final square =
                                                '${'abcdefgh'[col]}${8 - row}';
                                            final piece = board[square];
                                            final drawnPiece =
                                                moving?.path.first == square
                                                ? null
                                                : drawnBoard[square];
                                            final dark = (row + col).isEven;
                                            final selected = path.contains(
                                              square,
                                            );
                                            final target = targets.contains(
                                              square,
                                            );
                                            final movable =
                                                path.isEmpty &&
                                                available.contains(square);
                                            final label = piece == null
                                                ? t(
                                                    '$square, empty',
                                                    '$square, vacía',
                                                  )
                                                : '$square, ${piece.side == DamasSide.white ? t('white', 'blanca') : t('black', 'negra')}, ${piece.king ? t('king', 'dama') : t('man', 'ficha')}';
                                            return Semantics(
                                              button: true,
                                              selected: selected,
                                              label:
                                                  '$label${target
                                                      ? t(', legal destination', ', destino válido')
                                                      : movable
                                                      ? t(', can move', ', puede mover')
                                                      : ''}',
                                              child: Material(
                                                color:
                                                    selected ||
                                                        game.moveChangeHighlights
                                                            .contains(square)
                                                    ? const Color(0xFFA69BE9)
                                                    : dark
                                                    ? const Color(0xFF8987B6)
                                                    : const Color(0xFFEAE4FA),
                                                child: InkWell(
                                                  onTap: _animatedMove == null
                                                      ? () => _tap(square)
                                                      : null,
                                                  child: Stack(
                                                    alignment: Alignment.center,
                                                    children: [
                                                      if (drawnPiece != null)
                                                        FractionallySizedBox(
                                                          widthFactor: .72,
                                                          heightFactor: .72,
                                                          child: _piece(
                                                            drawnPiece,
                                                            movable: movable,
                                                          ),
                                                        ),
                                                      if (target)
                                                        Container(
                                                          width: 13,
                                                          height: 13,
                                                          decoration:
                                                              const BoxDecoration(
                                                                shape: BoxShape
                                                                    .circle,
                                                                color: Color(
                                                                  0xFF292544,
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
                        if (captureRoutes.isNotEmpty)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ExcludeSemantics(
                                child: TweenAnimationBuilder<double>(
                                  key: ValueKey(
                                    'damas-routes-${path.join('-')}-${captureRoutes.map((m) => m.notation).join(',')}',
                                  ),
                                  tween: Tween(
                                    begin: _reduceMotion ? 1 : 0,
                                    end: 1,
                                  ),
                                  duration: _reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 420),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, progress, _) =>
                                      CustomPaint(
                                        painter: _CaptureRoutePainter(
                                          captureRoutes,
                                          progress,
                                        ),
                                      ),
                                ),
                              ),
                            ),
                          ),
                        if (moving != null && movingPiece != null)
                          _movingPiece(moving, movingPiece, cell),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          if (showControls) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: game.canUndo
                      ? () {
                          game.undo();
                          if (game.againstComputer &&
                              game.turn == DamasSide.black &&
                              game.canUndo) {
                            game.undo();
                          }
                        }
                      : null,
                  icon: const Icon(Icons.undo),
                  label: Text(t('Undo', 'Deshacer')),
                ),
                TextButton.icon(
                  onPressed: () =>
                      game.newGame(force: widget.layout == DamasLayout.compact),
                  icon: const Icon(Icons.refresh),
                  label: Text(t('New game', 'Nueva partida')),
                ),
              ],
            ),
          ],
          if (widget.coachingPanel != null) widget.coachingPanel!,
        ],
      );
    },
  );
}

class _CaptureRoutePainter extends CustomPainter {
  _CaptureRoutePainter(this.routes, this.progress);

  final List<DamasMove> routes;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 8;
    Offset center(String square) => Offset(
      ('abcdefgh'.indexOf(square[0]) + .5) * cell,
      (8 - int.parse(square[1]) + .5) * cell,
    );
    final outline = Paint()
      ..color = const Color(0xCC292544)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final line = Paint()
      ..color = const Color(0xFFF4E7FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final route in routes) {
      final start = center(route.path.first);
      final path = Path()..moveTo(start.dx, start.dy);
      for (final square in route.path.skip(1)) {
        final point = center(square);
        path.lineTo(point.dx, point.dy);
      }
      for (final metric in path.computeMetrics()) {
        final visible = metric.extractPath(0, metric.length * progress);
        canvas.drawPath(visible, outline);
        canvas.drawPath(visible, line);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CaptureRoutePainter oldDelegate) => true;
}
