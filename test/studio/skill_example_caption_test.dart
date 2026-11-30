import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';

void main() {
  test('captions follow bounded distinct examples across reloads', () {
    final memory = StudyMemory();
    expect(
      memory.recordSkillDemonstration('addition', 'one', caption: '  2 + 3  '),
      isTrue,
    );
    expect(
      memory.recordSkillDemonstration('addition', 'one', caption: 'duplicate'),
      isFalse,
    );
    expect(
      memory.recordSkillDemonstration('addition', 'two', caption: '4 + 5'),
      isTrue,
    );
    expect(
      memory.recordSkillDemonstration('addition', 'three', caption: '6 + 7'),
      isFalse,
    );
    final restored = StudyMemory.deserialize(memory.serialize());
    expect(restored.skillExampleCaption('addition', 0), '2 + 3');
    expect(restored.skillExampleCaption('addition', 1), '4 + 5');
    expect(restored.skillExampleCaption('addition', -1), isNull);
    expect(restored.skillExampleCaption('addition', 2), isNull);
  });

  test('legacy and unsafe captions remain absent without losing examples', () {
    final legacy = StudyMemory.deserialize(
      jsonEncode({
        'demonstratedSkills': {
          'addition': ['12345678'],
        },
      }),
    );
    expect(legacy.skillExamples('addition'), 1);
    expect(legacy.skillExampleCaption('addition', 0), isNull);
    expect(
      legacy.recordSkillDemonstration(
        'addition',
        'second',
        caption: 'Email pupil@example.com',
      ),
      isTrue,
    );
    final restored = StudyMemory.deserialize(legacy.serialize());
    expect(restored.skillExamples('addition'), 2);
    expect(restored.skillExampleCaption('addition', 0), isNull);
    expect(restored.skillExampleCaption('addition', 1), isNull);
  });
}
