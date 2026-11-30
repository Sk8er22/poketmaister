import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/data/coach/board_practice_variety.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';

void main() {
  test('rotates chess goals and validates every supplied target', () {
    final families = <String>[];
    for (var i = 0; i < 4; i++) {
      final setups = BoardPracticeVariety.plan(
        'chess',
        recentFamilies: families,
      );
      expect(setups, isNotEmpty);
      final family = setups.first['family'] as String;
      expect(families, isNot(contains(family)));
      families.add(family);
      for (final setup in setups) {
        final board = ChessMatch();
        expect((setup['moves'] as List<String>).every(board.play), isTrue);
        final target = board.legalMoves.singleWhere(
          (m) => m.uci == setup['targetMove'],
        );
        expect(chessMoveMatchesFamily(board, target, family), isTrue);
      }
    }
  });

  test('respects requested draughts capture and rotates other goals', () {
    final captures = BoardPracticeVariety.plan('damas', request: 'capture');
    expect(captures, isNotEmpty);
    for (final setup in captures) {
      expect(setup['family'], 'capture');
      final board = DamasController();
      expect((setup['moves'] as List<String>).every(board.play), isTrue);
      final move = board.legalMoves.singleWhere(
        (m) => m.notation == setup['targetMove'],
      );
      expect(damasMoveMatchesFamily(board, move, 'capture'), isTrue);
      board.dispose();
    }
    final next = BoardPracticeVariety.plan(
      'damas',
      recentFamilies: ['capture'],
    );
    expect(next, isNotEmpty);
    expect(next.first['family'], isNot('capture'));
  });
  test('check and evasion offer distinct repeatable positions', () {
    for (final request in ['check', 'escape check']) {
      final setups = BoardPracticeVariety.plan('chess', request: request);
      expect(setups.length, greaterThanOrEqualTo(3));
      expect(
        setups.map((s) => (s['moves'] as List<String>).join(' ')).toSet(),
        hasLength(setups.length),
      );
      for (final setup in setups) {
        final board = ChessMatch();
        expect((setup['moves'] as List<String>).every(board.play), isTrue);
        final move = board.legalMoves.singleWhere(
          (m) => m.uci == setup['targetMove'],
        );
        expect(
          chessMoveMatchesFamily(board, move, setup['family'] as String),
          isTrue,
        );
      }
    }
  });

  test('all legal moves meeting a board goal count', () {
    final setup = BoardPracticeVariety.plan('chess', request: 'develop').first;
    final result = AuthoredExercise.parse(KnowledgeTopic.chess, 'chess', {
      'skill': 'development',
      'instruction': 'Develop a piece',
      'moves': setup['moves'],
      'targetMove': setup['targetMove'],
    }, practiceFamily: 'development')!;
    final board = ChessMatch();
    expect(result.moves.every(board.play), isTrue);
    final expected = board.legalMoves
        .where((m) => chessMoveMatchesFamily(board, m, 'development'))
        .map((m) => m.uci)
        .toSet();
    expect(result.boardAcceptedMoves, expected);
    expect(
      AuthoredExercise.parse(KnowledgeTopic.chess, 'chess', {
        'skill': 'capture',
        'instruction': 'Capture',
        'moves': setup['moves'],
        'targetMove': setup['targetMove'],
      }, practiceFamily: 'capture'),
      isNull,
    );
  });
  test('promotion requests reliably supply varied verified positions', () {
    final allPositions = <String>{};
    for (var attempt = 0; attempt < 30; attempt++) {
      final setups = BoardPracticeVariety.plan('damas', request: 'promote');
      expect(setups, hasLength(3));
      final positions = <String>{};
      for (final setup in setups) {
        expect(setup['family'], 'promotion');
        final board = DamasController();
        final moves = setup['moves'] as List<String>;
        expect(moves.length, lessThanOrEqualTo(20));
        expect(moves.every(board.play), isTrue);
        expect(board.turn, DamasSide.white);
        final target = board.legalMoves.singleWhere(
          (m) => m.notation == setup['targetMove'],
        );
        expect(board.promotes(target), isTrue);
        final position =
            board.board.entries
                .map((e) => '${e.key}:${e.value.side}:${e.value.king}')
                .toList()
              ..sort();
        expect(positions.add(position.join(',')), isTrue);
        allPositions.add(position.join(','));
        board.dispose();
      }
    }
    expect(allPositions.length, greaterThan(3));
  });
}
