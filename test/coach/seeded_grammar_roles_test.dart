import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/controlled_grammar_quiz.dart';
import 'package:poketmaister/data/lesson_practice/controlled_sentence.dart';

void main() {
  test('seeded grammar roles are repeatable and vary across seeds', () {
    Map<String, Object?> roles(int seed) =>
        sentenceRoleFields('present', retry: true, random: Random(seed));
    expect(roles(42), equals(roles(42)));
    final actions = {
      for (var seed = 0; seed < 20; seed++)
        ((roles(seed)['verb'] as Map)['enum'] as List).single,
    };
    expect(actions.length, greaterThan(1));
  });

  test('seeded article roles are repeatable and vary across seeds', () {
    Map<String, Object?> roles(int seed) =>
        articleRoleFields('articles', retry: true, random: Random(seed));
    expect(roles(42), equals(roles(42)));
    final actions = {
      for (var seed = 0; seed < 20; seed++)
        ((roles(seed)['verb'] as Map)['enum'] as List).single,
    };
    expect(actions.length, greaterThan(1));
  });
}
