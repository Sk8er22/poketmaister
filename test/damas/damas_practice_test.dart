import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/presentation/damas/damas_practice.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('selects a legal move and the computer responds', (tester) async {
    final game = DamasController();
    addTearDown(game.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: DamasPractice(controller: game),
              ),
            ),
          ),
        ),
      ),
    );
    final move = game.legalMoves.first;
    await tester.tap(find.bySemanticsLabel(RegExp('^${move.path.first},')));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(RegExp('^${move.path.last},')));
    await tester.pumpAndSettle();
    expect(game.turn, DamasSide.white);
    expect(game.revision, 2);
    expect(find.text('White to move'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(game.revision, 4);
    expect(game.board, hasLength(24));
  });

  testWidgets('plays back both moves when the opponent answers in one frame', (
    tester,
  ) async {
    final game = DamasController();
    addTearDown(game.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 320, child: DamasBoard(controller: game)),
          ),
        ),
      ),
    );
    final move = game.legalMoves.first;
    // The chat action commits both moves before the next frame.
    expect(game.play(move.notation), isTrue);
    expect(game.playComputer(), isTrue);
    expect(game.revision, 2);
    await tester.pump();

    final moving = find.byKey(const ValueKey('damas-moving-piece'));
    final center = tester.getCenter(find.byType(AspectRatio)).dy;
    expect(tester.getTopLeft(moving).dy, greaterThan(center));
    final whiteStart = tester.getTopLeft(moving).dy;
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(moving).dy, lessThan(whiteStart));
    await tester.pump(const Duration(milliseconds: 130));

    final blackStart = tester.getTopLeft(moving).dy;
    expect(blackStart, lessThan(center));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(moving).dy, greaterThan(blackStart));
    await tester.pumpAndSettle();
    expect(moving, findsNothing);
    expect(game.board[move.path.last]?.side, DamasSide.white);
  });

  testWidgets('capture follows its full path and undo cancels motion', (
    tester,
  ) async {
    // Use a legal two-jump position with a king to exercise both segments.
    final multi = DamasController.position({
      'b2': const DamasPiece(DamasSide.white, king: true),
      'c3': const DamasPiece(DamasSide.black),
      'e5': const DamasPiece(DamasSide.black),
      'h8': const DamasPiece(DamasSide.black),
    })..againstComputer = false;
    addTearDown(multi.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 320, child: DamasBoard(controller: multi)),
          ),
        ),
      ),
    );
    final move = multi.legalMoves.firstWhere((move) => move.path.length == 3);
    expect(multi.play(move.notation), isTrue);
    await tester.pump();
    final moving = find.byKey(const ValueKey('damas-moving-piece'));
    expect(moving, findsOneWidget);
    final start = tester.getTopLeft(moving);
    await tester.pump(const Duration(milliseconds: 220));
    final middle = tester.getTopLeft(moving);
    expect(middle, isNot(start));
    multi.undo();
    await tester.pump();
    expect(moving, findsNothing);
    expect(multi.board, contains(move.path.first));
  });

  testWidgets('reduced motion applies moves immediately', (tester) async {
    final game = DamasController()..againstComputer = false;
    addTearDown(game.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Center(
              child: SizedBox(width: 320, child: DamasBoard(controller: game)),
            ),
          ),
        ),
      ),
    );
    final move = game.legalMoves.first;
    game.play(move.notation);
    await tester.pump();
    expect(find.byKey(const ValueKey('damas-moving-piece')), findsNothing);
    expect(game.board, contains(move.path.last));
    expect(
      find.bySemanticsLabel(RegExp('^${move.path.last}, white')),
      findsOneWidget,
    );
  });
}
