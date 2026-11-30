// ignore_for_file: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/lesson_practice/generated_lesson.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';

void main() {
  Future<void> checkAnswer(WidgetTester tester) async {
    final check = find.byKey(const ValueKey('lesson-check-answer'));
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pumpAndSettle();
  }

  const subjects = [
    KnowledgeTopic.english,
    KnowledgeTopic.logic,
    KnowledgeTopic.geography,
    KnowledgeTopic.physics,
  ];
  test('each subject has complete English and Spanish questions', () {
    for (final topic in subjects) {
      for (final locale in ['en', 'es']) {
        final questions = lessonQuestions(topic, locale);
        expect(questions.length, greaterThanOrEqualTo(4));
        for (final question in questions) {
          expect(question.prompt, isNotEmpty);
          expect(question.options.length, greaterThanOrEqualTo(3));
          expect(question.options.toSet().length, question.options.length);
          expect(
            question.correctIndex,
            inInclusiveRange(0, question.options.length - 1),
          );
          expect(question.explanation, isNotEmpty);
        }
      }
    }
  });

  testWidgets(
    'English wrong answers explain the selected mistake and correction',
    (tester) async {
      for (final generated in [false, true]) {
        final session = LessonSession();
        if (generated) {
          session.useRound(
            buildLessonRound(KnowledgeTopic.english, 'en', 'grammar', 0),
          );
        }
        final answers = <LessonPracticeAnswer>[];
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
            supportedLocales: Strings.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: LessonPractice(
                  key: ValueKey(generated),
                  topic: KnowledgeTopic.english,
                  session: session,
                  labels: LessonPracticeLabels(
                    correct: 'Correct',
                    incorrect: 'Incorrect',
                    next: 'Next',
                    restart: 'Again',
                    progress: (n, total) => '$n/$total',
                  ),
                  onAnswered: answers.add,
                ),
              ),
            ),
          ),
        );
        final question = session.questions(KnowledgeTopic.english, 'en').first;
        final wrong = question.options.firstWhere(
          (option) => option != question.options[question.correctIndex],
        );
        await tester.tap(find.text(wrong));
        await tester.pump();
        await checkAnswer(tester);
        await tester.pump();
        expect(answers.single.explanation, contains(wrong));
        expect(
          answers.single.explanation,
          contains(question.options[question.correctIndex]),
        );
        expect(answers.single.explanation, contains(question.explanation));
        expect(find.textContaining(answers.single.explanation), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        session.dispose();
      }
    },
  );

  testWidgets(
    'English gives distractor-specific guidance and permits retry without earning first-try credit',
    (tester) async {
      final session = LessonSession();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: LessonPractice(
                topic: KnowledgeTopic.english,
                session: session,
                labels: LessonPracticeLabels(
                  correct: 'Correct',
                  incorrect: 'Incorrect',
                  next: 'Next',
                  restart: 'Again',
                  progress: (n, total) => '$n/$total',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('She going to school every day.'));
      await tester.pump();
      await checkAnswer(tester);
      await tester.pump();
      expect(find.textContaining('requires a form of “be”'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(session.questionIndex, 0);
      await tester.tap(find.text('She goes to school every day.'));
      await tester.pump();
      await checkAnswer(tester);
      await tester.pump();
      expect(session.score, 0);
      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(session.questionIndex, 1);
    },
  );

  testWidgets('every English distractor has specific guidance', (tester) async {
    final questions = [
      ...lessonQuestions(KnowledgeTopic.english, 'en'),
      ...lessonQuestions(KnowledgeTopic.english, 'en', round: 1),
      for (final family in ['grammar', 'vocabulary'])
        for (var seed = 0; seed < 8; seed++)
          ...buildLessonRound(KnowledgeTopic.english, 'en', family, seed),
    ];
    for (final question in questions) {
      for (var i = 0; i < question.options.length; i++) {
        if (i == question.correctIndex) continue;
        final session = LessonSession()..useRound([question]);
        LessonPracticeAnswer? result;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
            supportedLocales: Strings.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: LessonPractice(
                  key: UniqueKey(),
                  topic: KnowledgeTopic.english,
                  session: session,
                  labels: LessonPracticeLabels(
                    correct: 'Correct',
                    incorrect: 'Incorrect',
                    next: 'Next',
                    restart: 'Again',
                    progress: (n, total) => '$n/$total',
                  ),
                  onAnswered: (answer) => result = answer,
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text(question.options[i]));
        await tester.pump();
        await checkAnswer(tester);
        await tester.pump();
        final generic =
            'You chose “${question.options[i]}”. ${question.explanation} Choose “${question.options[question.correctIndex]}” instead.';
        expect(
          result!.explanation,
          isNot(generic),
          reason: '${question.prompt}: ${question.options[i]}',
        );
        await tester.pumpWidget(const SizedBox.shrink());
        session.dispose();
      }
    }
  });

  testWidgets('a finished quiz waits for the learner and starts a new set', (
    tester,
  ) async {
    final session = LessonSession();
    final finished = <(int, int)>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: LessonPractice(
              topic: KnowledgeTopic.geography,
              session: session,
              labels: LessonPracticeLabels(
                correct: 'Correct',
                incorrect: 'Incorrect',
                next: 'Next',
                restart: 'Start next quiz',
                progress: (n, total) => '$n/$total',
                roundComplete: 'Quiz complete',
                score: (correct, total) => '$correct of $total correct',
              ),
              onRoundComplete: (correct, total) =>
                  finished.add((correct, total)),
            ),
          ),
        ),
      ),
    );
    for (final answer in [
      'Indian Ocean',
      'Kyoto',
      'Northern and Southern Hemispheres',
      'Africa',
    ]) {
      await tester.tap(find.text(answer));
      await tester.pump();
      await checkAnswer(tester);
      await tester.pumpAndSettle();
      if (answer != 'Africa') {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }
    }

    expect(finished, [(3, 4)]);
    expect(find.text('Quiz complete'), findsOneWidget);
    expect(find.text('3 of 4 correct'), findsOneWidget);
    expect(session.round, 0);
    await tester.tap(find.text('Start next quiz'));
    await tester.pumpAndSettle();
    expect(session.round, 1);
    expect(session.selected, isNull);
    expect(find.textContaining('1:100,000 map'), findsOneWidget);
    expect(finished, hasLength(1));
  });

  testWidgets('answer feedback, callback and next question', (tester) async {
    final answers = <LessonPracticeAnswer>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: LessonPractice(
              topic: KnowledgeTopic.logic,
              labels: LessonPracticeLabels(
                correct: 'Correct',
                incorrect: 'Incorrect',
                next: 'Next',
                restart: 'Again',
                progress: (n, total) => '$n/$total',
              ),
              compact: true,
              onAnswered: answers.add,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('9'));
    await tester.pump();
    await checkAnswer(tester);
    await tester.pump();
    expect(
      find.textContaining('Incorrect Each number increases by 2'),
      findsOneWidget,
    );
    expect(answers, hasLength(1));
    expect(answers.single.correct, isFalse);
    expect(answers.single.selected, '9');
    expect(answers.single.question, contains('2, 4, 6'));
    await tester.tap(find.text('10'), warnIfMissed: false);
    expect(answers, hasLength(1));
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.textContaining('All cats are animals'), findsOneWidget);
    expect(find.text('2/4'), findsOneWidget);
  });
}
