import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';

void main() {
  test('stars persist, deduplicate, and stop at twelve', () {
    final memory = StudyMemory();
    expect(StudyMemory.starMilestones, [3, 6, 12]);
    expect(memory.earnPracticeStar('  '), isFalse);
    expect(memory.earnPracticeStar('Question 1'), isTrue);
    expect(memory.earnPracticeStar(' question 1 '), isFalse);
    final restored = StudyMemory.deserialize(memory.serialize());
    expect(restored.stars, 1);
    expect(restored.earnPracticeStar('Question 1'), isFalse);
    for (var i = 2; i <= 12; i++) {
      expect(restored.earnPracticeStar('Question $i'), isTrue);
    }
    expect(restored.earnPracticeStar('Question 13'), isFalse);
    expect(StudyMemory.deserialize(restored.serialize()).stars, 12);
  });

  test('migration credits distinct verifiable quiz evidence only', () {
    final memory = StudyMemory();
    void answer(String prompt, {String? family, bool correct = true}) {
      memory.recordAnswer(
        skill: 'grammar',
        prompt: prompt,
        answer: 'yes',
        correct: correct,
        quizFamily: family,
      );
    }

    answer('checked yes', family: 'grammar');
    answer('checked yes', family: 'grammar');
    answer('unchecked yes');
    answer('lab yes', family: 'physics_net_force');
    answer('wrong yes', family: 'grammar', correct: false);
    final legacy = jsonDecode(memory.serialize()) as Map<String, dynamic>;
    legacy.remove('starActivities');
    final migrated = StudyMemory.deserialize(jsonEncode(legacy));
    expect(migrated.stars, 1);
    expect(migrated.earnPracticeStar('checked yes'), isFalse);
    expect(StudyMemory.deserialize(migrated.serialize()).stars, 1);
  });

  test('invalid saved ids cannot create stars or trigger migration', () {
    final memory = StudyMemory();
    memory.recordAnswer(
      skill: 'x',
      prompt: 'p',
      answer: 'a',
      correct: true,
      quizFamily: 'x',
    );
    final data = jsonDecode(memory.serialize()) as Map<String, dynamic>;
    data['starActivities'] = ['invalid', 4, 'abcdef01', 'abcdef01'];
    expect(StudyMemory.deserialize(jsonEncode(data)).stars, 1);
    data['starActivities'] = null;
    expect(StudyMemory.deserialize(jsonEncode(data)).stars, 0);
  });

  test('subjects maintain independent memories', () {
    final english = StudyMemory();
    final maths = StudyMemory();
    expect(english.earnPracticeStar('same challenge'), isTrue);
    expect(maths.stars, 0);
    expect(maths.earnPracticeStar('same challenge'), isTrue);
    expect(english.stars, 1);
  });
}
