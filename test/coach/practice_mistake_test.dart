import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/practice_mistake.dart';
import 'package:poketmaister/data/coach/stock_quiz_review.dart';
import 'package:poketmaister/data/coach/verified_practice.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/math_practice/math_problem.dart';

void main() {
  test('maps only supported stock questions in both languages and rounds', () {
    for (final lang in ['en', 'es']) {
      expect(
        stockQuizPracticeFamily(
          KnowledgeTopic.logic,
          lessonQuestions(KnowledgeTopic.logic, lang)[0],
        ),
        'logic_pattern',
      );
      expect(
        stockQuizPracticeFamily(
          KnowledgeTopic.geography,
          lessonQuestions(KnowledgeTopic.geography, lang)[2],
        ),
        'geography_hemisphere',
      );
      expect(
        stockQuizPracticeFamily(
          KnowledgeTopic.physics,
          lessonQuestions(KnowledgeTopic.physics, lang)[2],
        ),
        'physics_speed',
      );
      expect(
        stockQuizPracticeFamily(
          KnowledgeTopic.geography,
          lessonQuestions(KnowledgeTopic.geography, lang, round: 1)[0],
        ),
        'geography_scale',
      );
      expect(
        stockQuizPracticeFamily(
          KnowledgeTopic.physics,
          lessonQuestions(KnowledgeTopic.physics, lang, round: 1)[0],
        ),
        'physics_distance',
      );
      expect(
        stockQuizPracticeFamily(
          KnowledgeTopic.logic,
          lessonQuestions(KnowledgeTopic.logic, lang, round: 1)[0],
        ),
        'logic_converse',
      );
    }
    expect(
      stockQuizPracticeFamily(
        KnowledgeTopic.geography,
        const LessonQuestion('equator', ['north', 'south'], 0, ''),
      ),
      isNull,
    );
  });
  test('every stock question has a supported fresh corrective exercise', () {
    for (final topic in [
      KnowledgeTopic.logic,
      KnowledgeTopic.geography,
      KnowledgeTopic.physics,
    ]) {
      for (final language in ['en', 'es']) {
        for (var round = 0; round < 2; round++) {
          for (final question in lessonQuestions(
            topic,
            language,
            round: round,
          )) {
            final family = stockQuizPracticeFamily(topic, question);
            expect(family, isNotNull, reason: question.prompt);
            expect(
              supportsVerifiedPractice(topic, 'quiz', family!),
              isTrue,
              reason: family,
            );
            final first = verifiedPracticeExercise(
              topic: topic,
              mode: 'quiz',
              focus: family,
              recentFamilies: [],
              language: language,
              canOffer: (_) => true,
            );
            expect(first, isNotNull, reason: family);
            expect(
              first!.questions.single.options[first
                  .questions
                  .single
                  .correctIndex],
              isNotEmpty,
            );
            expect(first.questions.single.prompt, isNot(question.prompt));
            final second = verifiedPracticeExercise(
              topic: topic,
              mode: 'quiz',
              focus: family,
              recentFamilies: [],
              language: language,
              canOffer: (exercise) => exercise.fingerprint != first.fingerprint,
            );
            expect(second, isNotNull, reason: 'fresh $family');
          }
        }
      }
    }
  });
  test('all English stock questions have specific fresh review', () {
    const expectedFamilies = [
      'english_agreement',
      'english_opposites',
      'english_article',
      'english_past',
      'english_polite',
      'english_library',
      'english_price',
      'english_age',
    ];
    for (final language in ['en', 'es']) {
      for (var round = 0; round < 2; round++) {
        final questions = lessonQuestions(
          KnowledgeTopic.english,
          language,
          round: round,
        );
        for (var i = 0; i < questions.length; i++) {
          final family = stockQuizPracticeFamily(
            KnowledgeTopic.english,
            questions[i],
          );
          expect(family, expectedFamilies[round * 4 + i]);
          expect(
            supportsVerifiedPractice(KnowledgeTopic.english, 'quiz', family!),
            isTrue,
          );
          final first = verifiedPracticeExercise(
            topic: KnowledgeTopic.english,
            mode: 'quiz',
            focus: family,
            recentFamilies: [],
            language: language,
            canOffer: (_) => true,
          );
          expect(first, isNotNull);
          final second = verifiedPracticeExercise(
            topic: KnowledgeTopic.english,
            mode: 'quiz',
            focus: family,
            recentFamilies: [],
            language: language,
            canOffer: (e) => e.fingerprint != first!.fingerprint,
          );
          expect(second, isNotNull);
        }
      }
    }
    expect(
      supportsVerifiedPractice(KnowledgeTopic.english, 'quiz', ''),
      isFalse,
    );
  });
  test('stock review answers are checked and exhaust freshness', () {
    const expected = <String, List<String>>{
      'english_agreement': ['walks', 'eats'],
      'english_opposites': ['Small', 'Late'],
      'english_article': ['an', 'a'],
      'english_past': ['played', 'visited'],
      'english_polite': [
        'Could I borrow a pen, please?',
        'Could you help me, please?',
      ],
      'english_library': ['A library', 'A bookshop'],
      'english_price': [
        'How much is the ticket?',
        'How much does the bag cost?',
      ],
      'english_age': ['is', 'are'],
      'logic_disjunction': ['It is red', 'It is off'],
      'logic_letters': ['J', 'K'],
      'logic_doubling': ['80', '64'],
      'logic_shape': ['Four', 'Five'],
      'logic_order': ['Ava', 'C'],
      'geography_ocean': ['Pacific Ocean', 'Indian Ocean'],
      'geography_capital': ['Paris', 'Rome'],
      'geography_continent': ['Asia', 'South America'],
      'geography_contours': ['A gentle slope', 'Closely spaced contour lines'],
      'geography_climate': [
        'The region usually has cold winters',
        'It is windy this afternoon',
      ],
      'physics_gravity': ['Gravity', 'Gravity'],
      'physics_force_unit': ['Force', 'Force'],
      'physics_elastic': [
        'Elastic potential energy',
        'Elastic potential energy',
      ],
      'physics_velocity': ['Its velocity direction', 'Direction of velocity'],
      'physics_conduction': [
        'The metal handle',
        'Metal draws heat from your hand faster',
      ],
      'physics_inertia': ['Zero', 'It stays constant'],
    };
    for (final entry in stockQuizReviewFamilies.entries) {
      for (final family in entry.value) {
        if (!expected.containsKey(family)) continue;
        final offered = <String>{};
        final actual = <String>[];
        for (var i = 0; i < 2; i++) {
          final exercise = stockQuizReview(
            topic: entry.key,
            family: family,
            language: 'en',
            canOffer: (e) => !offered.contains(e.fingerprint),
          );
          expect(exercise, isNotNull, reason: family);
          offered.add(exercise!.fingerprint);
          final question = exercise.questions.single;
          actual.add(question.options[question.correctIndex]);
          expect(question.optionFeedback, hasLength(question.options.length));
          expect(question.options.toSet(), hasLength(3));
        }
        expect(actual, expected[family], reason: family);
        expect(
          stockQuizReview(
            topic: entry.key,
            family: family,
            language: 'en',
            canOffer: (e) => !offered.contains(e.fingerprint),
          ),
          isNull,
        );
        final other = entry.key == KnowledgeTopic.logic
            ? KnowledgeTopic.physics
            : KnowledgeTopic.logic;
        expect(supportsVerifiedPractice(other, 'quiz', family), isFalse);
      }
    }
  });
  test('derives actual arithmetic family', () {
    expect(
      mathMistakeFamily(const MathProblem(MathOperation.addition, 27, 15, 42)),
      'addition_carry',
    );
    expect(
      mathMistakeFamily(const MathProblem(MathOperation.addition, 12, 13, 25)),
      'addition',
    );
    expect(
      mathMistakeFamily(
        const MathProblem(MathOperation.subtraction, 42, 15, 27),
      ),
      'subtraction_borrow',
    );
    expect(
      mathMistakeFamily(
        const MathProblem(MathOperation.multiplication, 3, 4, 12),
      ),
      'multiplication',
    );
    expect(
      mathMistakeFamily(const MathProblem(MathOperation.addition, 2, 2, 5)),
      isNull,
    );
  });
  test('validates pattern rather than assuming ascending', () {
    expect(
      patternMistakeFamily((
        terms: [16, 13, 10, 7],
        options: [4, 5, 6],
        step: -3,
      )),
      'descending',
    );
    expect(
      patternMistakeFamily((
        terms: [2, 4, 8, 16],
        options: [30, 32, 34],
        step: 16,
      )),
      'geometric',
    );
    expect(
      patternMistakeFamily((
        terms: [1, 3, 6, 8],
        options: [10, 11, 12],
        step: 3,
      )),
      'alternating',
    );
    expect(
      patternMistakeFamily((
        terms: [2, 5, 8, 11],
        options: [12, 14, 16],
        step: 3,
      )),
      'ascending',
    );
    expect(
      patternMistakeFamily((terms: [1, 2, 4, 7], options: [8, 9, 10], step: 1)),
      isNull,
    );
  });
}
