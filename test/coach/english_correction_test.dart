import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/english_correction.dart';

void main() {
  test('derives distinction from checked wrong answer', () {
    expect(
      deriveEnglishCorrection(selected: 'I saw dog', accepted: ['I saw a dog']),
      EnglishCorrectionGoal.indefiniteA,
    );
    expect(
      deriveEnglishCorrection(
        selected: 'a',
        accepted: ['an'],
        prompt: 'I saw ___ elephant',
      ),
      EnglishCorrectionGoal.indefiniteAn,
    );
    expect(
      deriveEnglishCorrection(
        selected: 'Did she went home?',
        accepted: ['Did she go home?'],
      ),
      EnglishCorrectionGoal.didBase,
    );
    expect(
      deriveEnglishCorrection(
        selected: 'She the book reads today',
        accepted: ['She reads the book today'],
      ),
      EnglishCorrectionGoal.objectOrder,
    );
    expect(
      deriveEnglishCorrection(
        selected: 'She go to school every day.',
        accepted: ['She goes to school every day.'],
      ),
      EnglishCorrectionGoal.thirdPerson,
    );
    expect(
      deriveEnglishCorrection(
        selected: 'They play yesterday.',
        accepted: ['They played yesterday.'],
      ),
      EnglishCorrectionGoal.pastTense,
    );
    expect(
      deriveEnglishCorrection(
        selected: 'She reads book',
        accepted: ['She reads the book'],
      ),
      EnglishCorrectionGoal.definite,
    );
    expect(
      deriveEnglishCorrection(
        selected: 'He saw a elephant',
        accepted: ['He saw an elephant'],
      ),
      EnglishCorrectionGoal.indefiniteAn,
    );
    expect(
      deriveEnglishCorrection(
        selected: 'bread bakes every morning The baker',
        accepted: ['The baker bakes bread every morning'],
      ),
      EnglishCorrectionGoal.objectOrder,
    );
    expect(
      deriveEnglishCorrection(selected: 'Cold', accepted: ['Hot']),
      isNull,
    );
  });

  test('builds fresh targeted questions and respects candidate rejection', () {
    for (final goal in EnglishCorrectionGoal.values) {
      final first = buildEnglishCorrection(goal, language: 'en')!;
      final next = buildEnglishCorrection(
        goal,
        language: 'es',
        canOffer: (e) => e.fingerprint != first.fingerprint,
      )!;
      expect(next.fingerprint, isNot(first.fingerprint));
      expect(
        next.questions.single.options
            .asMap()
            .keys
            .where(next.questions.single.isCorrect)
            .length,
        1,
      );
      expect(englishCorrectionGoalFromKey(goal.key), goal);
      expect(
        buildEnglishCorrection(goal, language: 'en', canOffer: (_) => false),
        isNull,
      );
      expect(first.practiceFamily, goal.key);
      final q = first.questions.single;
      final fresh = buildEnglishCorrection(
        goal,
        language: 'en',
        originalPrompt: q.prompt,
        originalAnswers: q.options,
      )!;
      expect(fresh.fingerprint, isNot(first.fingerprint));
    }
    expect(englishCorrectionGoalFromKey('unknown'), isNull);
  });

  test('does not infer a distinction from unsupported answers', () {
    expect(deriveEnglishCorrection(selected: 'a', accepted: ['an']), isNull);
    expect(
      deriveEnglishCorrection(
        selected: 'Did she go home?',
        accepted: ['Did she go home?'],
      ),
      isNull,
    );
    expect(
      deriveEnglishCorrection(
        selected: 'They went home.',
        accepted: ['They go home.'],
      ),
      isNull,
    );
  });

  test('six corrections vary content before changing only names', () {
    for (final goal in EnglishCorrectionGoal.values) {
      final seen = <String>{};
      final content = <String>{};
      for (var i = 0; i < 6; i++) {
        final exercise = buildEnglishCorrection(
          goal,
          language: 'en',
          canOffer: (e) => !seen.contains(e.fingerprint),
        );
        expect(exercise, isNotNull, reason: goal.name);
        seen.add(exercise!.fingerprint);
        final question = exercise.questions.single;
        final text =
            '${question.prompt} ${question.options[question.correctIndex]}'
                .replaceAll(
                  RegExp(r'\b(Maya|Leo|Nora|Ada|Sam|Iris|Elias|Noah)\b'),
                  'NAME',
                );
        expect(content.add(text), isTrue, reason: '${goal.name}: $text');
        if (goal == EnglishCorrectionGoal.thirdPerson) {
          expect(question.prompt.toLowerCase(), contains('present'));
        }
      }
    }
  });
}
