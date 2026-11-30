import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/authored_exercise.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/coach/controlled_grammar_quiz.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import '../support/scripted_inference.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';

void main() {
  test('accepts every marked answer and its own explanation', () {
    final exercise = AuthoredExercise.parse(KnowledgeTopic.geography, 'quiz', {
      'skill': 'continents',
      'instruction': 'Choose',
      'prompt': 'Which is a continent?',
      'options': ['Asia', 'Africa', 'Atlantic'],
      'correctIndices': [0, 1],
      'optionFeedback': [
        'Asia is a continent.',
        'Africa is a continent.',
        'Atlantic is an ocean.',
      ],
    })!;
    final question = exercise.questions.single;
    expect(question.isCorrect(0), isTrue);
    expect(question.isCorrect(1), isTrue);
    expect(question.isCorrect(2), isFalse);
    expect(
      lessonAnswerExplanation(null, KnowledgeTopic.geography, question, 1),
      'Africa is a continent.',
    );
  });

  test('rejects ambiguous generated English grammar', () {
    expect(
      AuthoredExercise.parse(KnowledgeTopic.english, 'quiz', {
        'skill': 'grammar',
        'instruction': 'Choose',
        'prompt': 'Choose the correct sentence.',
        'options': [
          'The chef chopped onions.',
          'The chef is chopping onions.',
          'The chef chopping onions.',
        ],
        'correctIndex': 0,
        'optionFeedback': ['Correct.', 'Wrong.', 'Wrong.'],
      }),
      isNull,
    );
  });

  test('fixed legacy question still accepts its answer', () {
    const question = LessonQuestion('Prompt', ['A', 'B'], 1, 'Reason');
    expect(question.isCorrect(0), isFalse);
    expect(question.isCorrect(1), isTrue);
  });
  test('rejects model subject-verb agreement with all wrong answers', () {
    expect(
      AuthoredExercise.parse(KnowledgeTopic.english, 'quiz', {
        'skill': 'agreement',
        'instruction': 'Choose',
        'prompt':
            'Which of the following sentences demonstrates correct subject-verb agreement?',
        'options': [
          'They is going to the park.',
          'He have a dog.',
          'She are reading a book.',
        ],
        'correctIndex': 2,
        'optionFeedback': ['Wrong', 'Wrong', 'Use is'],
      }),
      isNull,
    );
  });

  test('grammar quizzes are constructed without trusting model labels', () async {
    final coach = LocalCoach(
      ScriptedInference((prompt, schema) {
        expect(
          (schema['properties'] as Map).keys,
          containsAll(['subject', 'verb', 'object', 'time']),
        );
        if (prompt.contains('practice be agreement')) {
          return '{"skill":"grammar","instruction":"Choose","subject":"she","verb":"be","object":"reading_book","time":"now"}';
        }
        if (prompt.contains('practice have agreement')) {
          return '{"skill":"grammar","instruction":"Choose","subject":"he","verb":"have","object":"dog","time":"every_day"}';
        }
        return '{"skill":"grammar","instruction":"Choose","subject":"baker","verb":"bake","object":"bread","time":"every_morning"}';
      }),
      '',
    );
    for (final request in [
      '',
      'practice be agreement',
      'practice have agreement',
      'practice ordinary verb agreement',
      'time placement',
    ]) {
      for (final compact in [false, true]) {
        final result = await coach.generateExercise(
          topic: KnowledgeTopic.english,
          mode: 'quiz',
          language: 'English',
          activity: {},
          learning: {},
          request: request,
          cancellation: InferenceCancellation(),
          compactQuiz: compact,
        );
        expect(result, isNotNull);
        final q = result!.questions.single;
        expect(
          List.generate(q.options.length, q.isCorrect).where((v) => v),
          hasLength(request == 'time placement' ? 2 : 1),
        );
        expect(q.optionFeedback, hasLength(q.options.length));
      }
    }
  });
  test('inflects be, have and past tense and explains selected answers', () {
    for (final entry in [
      (
        {
          'subject': 'she',
          'verb': 'be',
          'object': 'reading_book',
          'time': 'now',
        },
        'She is reading a book now.',
      ),
      (
        {'subject': 'he', 'verb': 'have', 'object': 'dog', 'time': 'today'},
        'He has a dog today.',
      ),
      (
        {
          'subject': 'he',
          'verb': 'drive',
          'object': 'old_car',
          'time': 'yesterday',
        },
        'He drove the old car yesterday.',
      ),
    ]) {
      final q = controlledGrammarQuiz(
        entry.$1,
        'English',
        timePlacement: false,
        skill: 'test',
      )!.questions.single;
      final right = q.options.indexOf(entry.$2);
      expect(right, greaterThanOrEqualTo(0));
      expect(q.isCorrect(right), isTrue);
      for (var i = 0; i < q.options.length; i++) {
        expect(q.isCorrect(i), i == right);
        expect(q.optionFeedback![i], isNotEmpty);
      }
    }
  });

  test('both front and final time placements are accepted', () {
    final q = controlledGrammarQuiz(
      {
        'subject': 'baker',
        'verb': 'bake',
        'object': 'bread',
        'time': 'every_morning',
      },
      'English',
      timePlacement: true,
      skill: 'time placement',
    )!.questions.single;
    for (final answer in [
      'The baker bakes bread every morning.',
      'Every morning, the baker bakes bread.',
    ]) {
      final index = q.options.indexOf(answer);
      expect(index, greaterThanOrEqualTo(0));
      expect(q.isCorrect(index), isTrue);
      expect(q.optionFeedback![index], contains('correct'));
    }
  });
  test(
    'past placement uses an incomplete distractor and read stays gradable',
    () {
      for (final roles in [
        {
          'subject': 'she',
          'verb': 'drive',
          'object': 'old_car',
          'time': 'yesterday',
        },
        {
          'subject': 'they',
          'verb': 'read',
          'object': 'book',
          'time': 'yesterday',
        },
      ]) {
        final placement = controlledGrammarQuiz(
          roles,
          'English',
          timePlacement: true,
          skill: 'time placement',
        )!.questions.single;
        final wrong = List.generate(
          placement.options.length,
          (i) => i,
        ).singleWhere((i) => !placement.isCorrect(i));
        expect(placement.optionFeedback![wrong], contains('finite verb'));
        expect(placement.options[wrong], isNot(contains('drove')));
        expect(placement.options[wrong], isNot(contains('read')));
        expect(
          controlledGrammarQuiz(
            roles,
            'English',
            timePlacement: false,
            skill: 'past tense',
          ),
          isNotNull,
        );
      }
    },
  );
}
