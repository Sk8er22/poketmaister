import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_board.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';

class _Store extends Fake implements StudioStore {}

class _Coach extends Fake implements LocalCoach {}

void main() {
  StudioController makeStudio() => StudioController(
    account: 'test',
    store: _Store(),
    coach: _Coach(),
    preferences: const StudioPreferences(live: false),
    language: 'English',
  )..practice = false;

  Widget board(StudioController studio, {bool reduced = false}) => MaterialApp(
    localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
    supportedLocales: Strings.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: Scaffold(
        body: Center(
          child: SizedBox(width: 400, child: StudioBoard(studio: studio)),
        ),
      ),
    ),
  );

  testWidgets('moves animate in space and rapid undo cancels stale motion', (
    tester,
  ) async {
    final studio = makeStudio();
    addTearDown(studio.dispose);
    await tester.pumpWidget(board(studio));
    expect(studio.play('e4'), isTrue);
    await tester.pump();
    final moving = find.byKey(const ValueKey('chess-moving-e2-e4'));
    expect(moving, findsOneWidget);
    final start = tester.getTopLeft(moving);
    await tester.pump(const Duration(milliseconds: 90));
    final interrupted = tester.getTopLeft(moving);
    expect(interrupted.dy, lessThan(start.dy));
    studio.undo();
    await tester.pump();
    expect(moving, findsNothing);
    final returning = find.byKey(const ValueKey('chess-moving-e4-e2'));
    expect(returning, findsOneWidget);
    expect(tester.getTopLeft(returning).dy, closeTo(interrupted.dy, 0.01));
    await tester.pump(const Duration(milliseconds: 200));
    expect(returning, findsNothing);
    expect(studio.match.board['e2'], isNotNull);
  });

  testWidgets('capture updates the drawn board when the moving piece lands', (
    tester,
  ) async {
    final studio = makeStudio();
    addTearDown(studio.dispose);
    studio.match.reset(fen: '4k3/8/8/3r4/4P3/8/8/4K3 w - - 0 1');
    await tester.pumpWidget(board(studio));

    final target = find.byKey(const ValueKey('chess-piece-d5'));
    Finder targetGlyph(String piece) =>
        find.descendant(of: target, matching: find.text(piece));
    expect(targetGlyph('♜︎'), findsOneWidget);
    expect(studio.play('e4d5'), isTrue);
    await tester.pump();
    expect(studio.match.board['d5']!.type.name, 'pawn');
    expect(targetGlyph('♜︎'), findsOneWidget);
    expect(targetGlyph('♟︎'), findsNothing);
    await tester.pump(const Duration(milliseconds: 90));
    expect(targetGlyph('♜︎'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(targetGlyph('♜︎'), findsNothing);
    expect(targetGlyph('♟︎'), findsOneWidget);

    studio.undo();
    await tester.pump();
    expect(targetGlyph('♜︎'), findsNothing);
    await tester.pumpAndSettle();
    expect(targetGlyph('♜︎'), findsOneWidget);
  });

  testWidgets('practice animates the player before the opponent', (
    tester,
  ) async {
    final studio = makeStudio()..practice = true;
    addTearDown(studio.dispose);
    await tester.pumpWidget(board(studio));

    expect(studio.play('e4'), isTrue);
    await tester.pump();
    final whiteMove = find.byKey(const ValueKey('chess-moving-e2-e4'));
    expect(whiteMove, findsOneWidget);
    expect(studio.match.history, hasLength(1));
    expect(studio.playerTurn, isFalse);
    await tester.pump(const Duration(milliseconds: 190));
    expect(whiteMove, findsNothing);
    expect(studio.match.history, hasLength(1));

    await tester.pump(const Duration(milliseconds: 40));
    expect(studio.match.history, hasLength(2));
    final reply = studio.match.history.last;
    final blackMove = find.byKey(
      ValueKey('chess-moving-${reply.from}-${reply.to}'),
    );
    expect(blackMove, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(blackMove, findsNothing);
    expect(studio.playerTurn, isTrue);

    expect(studio.play('Nf3'), isTrue);
    await tester.pump(const Duration(milliseconds: 80));
    studio.undo();
    await tester.pump(const Duration(milliseconds: 280));
    expect(studio.match.history.map((move) => move.uci), ['e2e4', reply.uci]);
    expect(studio.playerTurn, isTrue);
  });

  testWidgets('reduced motion snaps and flip interrupts motion', (
    tester,
  ) async {
    final studio = makeStudio();
    addTearDown(studio.dispose);
    await tester.pumpWidget(board(studio, reduced: true));
    studio.play('e4');
    await tester.pump();
    expect(find.byKey(const ValueKey('chess-moving-e2-e4')), findsNothing);
    await tester.pumpWidget(board(studio));
    studio.play('e5');
    await tester.pump();
    expect(find.byKey(const ValueKey('chess-moving-e7-e5')), findsOneWidget);
    studio.flip();
    await tester.pump();
    expect(find.byKey(const ValueKey('chess-moving-e7-e5')), findsNothing);
    expect(studio.match.board['e5'], isNotNull);
  });

  testWidgets('castling moves king and rook without blocking taps', (
    tester,
  ) async {
    final studio = makeStudio();
    addTearDown(studio.dispose);
    for (final m in ['e4', 'e5', 'Nf3', 'Nc6', 'Bc4', 'Nf6']) {
      expect(studio.play(m), isTrue);
    }
    await tester.pumpWidget(board(studio));
    expect(studio.play('O-O'), isTrue);
    await tester.pump();
    expect(find.byKey(const ValueKey('chess-moving-e1-g1')), findsOneWidget);
    expect(find.byKey(const ValueKey('chess-moving-h1-f1')), findsOneWidget);
    expect(find.byType(IgnorePointer), findsWidgets);
    await tester.pump(const Duration(milliseconds: 200));
    expect(studio.match.board['f1'], isNotNull);
  });
  testWidgets('en passant and promotion reflect the current position', (
    tester,
  ) async {
    final studio = makeStudio();
    addTearDown(studio.dispose);
    studio.match.reset(fen: '4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1');
    await tester.pumpWidget(board(studio));
    expect(studio.play('e5d6'), isTrue);
    await tester.pump();
    expect(find.byKey(const ValueKey('chess-moving-e5-d6')), findsOneWidget);
    expect(studio.match.board['d5'], isNull);
    await tester.pump(const Duration(milliseconds: 200));
    studio.match.reset(fen: '4k3/P7/8/8/8/8/8/4K3 w - - 0 1');
    // A controller notification lets the board snapshot the replacement position.
    studio.flip();
    await tester.pump();
    expect(studio.play('a7a8q'), isTrue);
    await tester.pump();
    final moving = find.byKey(const ValueKey('chess-moving-a7-a8'));
    expect(moving, findsOneWidget);
    expect(
      find.descendant(of: moving, matching: find.text('♟︎')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('chess-moving-a7-a8')), findsNothing);
    expect(studio.match.board['a8']!.type.name, 'queen');
  });
}
