import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/numeric_practice_variety.dart';

import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';

import '../support/scripted_inference.dart';

void main() {
  test('a checked miss earns one review before switching activity', () async {
    final model = ScriptedInference((_, schema) {
      final properties = schema['properties'] as Map;
      final choices = (properties['choice'] as Map)['enum'] as List;
      return jsonEncode({'choice': choices.first});
    });
    final coach = LocalCoach(model, 'rules');
    for (final (topic, mode, family) in [
      (KnowledgeTopic.math, 'math', 'addition'),
      (KnowledgeTopic.logic, 'pattern', 'ascending'),
      (KnowledgeTopic.chess, 'chess', 'capture'),
      (KnowledgeTopic.damas, 'damas', 'capture'),
    ]) {
      for (final count in [1, 2]) {
        final item = await coach.generateExercise(
          topic: topic,
          mode: mode,
          language: 'English',
          activity: {},
          learning: {
            'practiceFamilies': List.filled(count, family),
            'recentEvidence': [
              {'skill': family, 'correct': false},
            ],
          },
          request: 'New exercise',
          cancellation: InferenceCancellation(),
          retryReason: 'Choose another valid exercise',
        );
        expect(item, isNotNull, reason: mode);
        expect(
          item!.practiceFamily,
          count == 1 ? equals(family) : isNot(family),
          reason: mode,
        );
      }
    }
  });

  test('accepts a verified geometric pattern', () {
    final exercise = AuthoredExercise.parse(KnowledgeTopic.logic, 'pattern', {
      'skill': 'geometric pattern',
      'instruction': 'Find the next number',
      'terms': [2, 4, 8, 16],
      'options': [24, 32, 34],
      'step': 16,
    });
    expect(exercise, isNotNull);
    expect(exercise!.pattern!.terms.last + exercise.pattern!.step, 32);
  });
  test('rotates families and honors an explicit focus', () {
    expect(plannedNumericFamily('pattern', '', []), 'ascending');
    expect(plannedNumericFamily('pattern', '', ['ascending']), 'descending');
    expect(
      plannedNumericFamily('pattern', 'geometric', ['geometric']),
      'geometric',
    );
    expect(plannedNumericFamily('math', 'borrowing', []), 'subtraction_borrow');
    expect(
      plannedNumericFamily('math', '', [
        'addition',
        'subtraction',
        'multiplication',
        'division',
      ]),
      'addition',
    );
  });

  test('validates the selected pattern and the actual next answer', () {
    final examples = <String, Map<String, dynamic>>{
      'ascending': {
        'terms': [2, 5, 8, 11],
        'options': [14, 15, 16],
        'step': 3,
      },
      'descending': {
        'terms': [20, 16, 12, 8],
        'options': [3, 4, 5],
        'step': -4,
      },
      'geometric': {
        'terms': [2, 4, 8, 16],
        'options': [30, 32, 34],
        'step': 16,
      },
      'alternating': {
        'terms': [1, 3, 6, 8],
        'options': [9, 10, 11],
        'step': 3,
      },
    };
    for (final entry in examples.entries) {
      expect(numericFamilyMatches('pattern', entry.key, entry.value), isTrue);
      expect(
        numericFamilyMatches('pattern', entry.key, {
          ...entry.value,
          'step': 999,
        }),
        isFalse,
      );
      expect(
        numericFamilyMatches('pattern', entry.key, {
          ...entry.value,
          'options': [1, 1, 1],
        }),
        isFalse,
      );
      final result = AuthoredExercise.parse(KnowledgeTopic.logic, 'pattern', {
        'skill': 'pattern',
        'instruction': 'Continue',
        ...entry.value,
      });
      expect(result, isNotNull);
    }
    expect(
      numericFamilyMatches('pattern', 'geometric', {
        'terms': [0, 0, 0, 0],
        'options': [0, 1, 2],
        'step': 0,
      }),
      isFalse,
    );
    expect(
      numericFamilyMatches('pattern', 'geometric', {
        'terms': ['x'],
      }),
      isFalse,
    );
  });

  test('math validates strategies and normalizes commutative identities', () {
    expect(
      numericFamilyMatches('math', 'addition_carry', {
        'operation': 'addition',
        'left': 27,
        'right': 5,
      }),
      isTrue,
    );
    expect(
      numericFamilyMatches('math', 'addition_carry', {
        'operation': 'addition',
        'left': 21,
        'right': 5,
      }),
      isFalse,
    );
    expect(
      numericFamilyMatches('math', 'subtraction_borrow', {
        'operation': 'subtraction',
        'left': 31,
        'right': 5,
      }),
      isTrue,
    );
    expect(
      numericFamilyMatches('math', 'division', {
        'operation': 'division',
        'left': 5,
        'right': 0,
      }),
      isFalse,
    );
    AuthoredExercise? math(int left, int right, String operation) =>
        AuthoredExercise.parse(KnowledgeTopic.math, 'math', {
          'skill': 'arithmetic',
          'instruction': 'Solve',
          'left': left,
          'right': right,
          'operation': operation,
        });
    expect(
      math(2, 4, 'addition')!.fingerprint,
      math(4, 2, 'addition')!.fingerprint,
    );
    expect(
      math(2, 4, 'multiplication')!.fingerprint,
      math(4, 2, 'multiplication')!.fingerprint,
    );
    expect(
      math(2, 4, 'subtraction')!.fingerprint,
      isNot(math(4, 2, 'subtraction')!.fingerprint),
    );
  });
  test('compact parameters deterministically produce valid puzzles', () {
    for (final family in [
      'ascending',
      'descending',
      'geometric',
      'alternating',
    ]) {
      for (var a = 1; a <= (family == 'geometric' ? 8 : 20); a++) {
        for (var b = 2; b <= (family == 'geometric' ? 3 : 6); b++) {
          final roles = {'scenario': family, 'a': a, 'b': b};
          final first = expandPatternParameters(family, roles);
          expect(first, isNotNull, reason: '$family $a $b');
          expect(numericFamilyMatches('pattern', family, first!), isTrue);
          expect(expandPatternParameters(family, roles), first);
        }
      }
      expect(
        expandPatternParameters(family, {'scenario': family, 'a': '2', 'b': 3}),
        isNull,
      );
      expect(
        expandPatternParameters(family, {'scenario': 'other', 'a': 2, 'b': 3}),
        isNull,
      );
    }
  });
}
