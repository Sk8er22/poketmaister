import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/match_history.dart';

void main() {
  test(
    'long reviews keep opening, middle, ending and chronological events',
    () {
      final moves = List.generate(140, (i) => 'move ${i + 1}');
      final events = List.generate(45, (i) => {'event': i + 1});
      final history = matchHistoryForCoach(moves, events);
      final opening = history['openingMoves']! as List<String>;
      final middle = history['middleMoves']! as List<String>;
      final ending = history['latestMoves']! as List<String>;
      final notable = history['events']! as List<Map<String, Object>>;
      expect(opening.first, 'move 1');
      expect(middle, contains('move 60'));
      expect(ending.last, 'move 140');
      expect({...opening, ...middle, ...ending}, hasLength(64));
      expect(history['omittedPlies'], 76);
      expect(notable, hasLength(12));
      expect(notable.first['event'], 1);
      expect(notable.last['event'], 45);
    },
  );
}
