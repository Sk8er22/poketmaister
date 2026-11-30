// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';

void main() {
  testWidgets(
    'tentative word and sequence choices update the prompt without grading',
    (tester) async {
      Future<void> tapText(String text) async {
        final target = find.text(text);
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pump();
      }

      final cases = [
        (
          topic: KnowledgeTopic.english,
          question: const LessonQuestion(
            'I saw ___ elephant.',
            ['a', 'an', 'No article', 'A full sentence.'],
            1,
            'Use an.',
          ),
          original: 'I saw ___ elephant.',
          first: 'I saw a elephant.',
          second: 'I saw an elephant.',
        ),
        (
          topic: KnowledgeTopic.logic,
          question: const LessonQuestion(
            'What comes next: 2, 4, …?',
            ['6', '8'],
            0,
            'Add two.',
          ),
          original: 'What comes next: 2, 4, …?',
          first: 'What comes next: 2, 4, 6?',
          second: 'What comes next: 2, 4, 8?',
        ),
      ];
      for (final compact in [false, true]) {
        for (final item in cases) {
          final session = LessonSession()..useRound([item.question]);
          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
              supportedLocales: Strings.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: LessonPractice(
                    topic: item.topic,
                    session: session,
                    compact: compact,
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
          expect(find.text(item.original), findsOneWidget);
          await tapText(item.question.options[0]);
          expect(find.text(item.first), findsOneWidget);
          expect(session.score, 0);
          expect(session.selected, isNull);
          await tapText(item.question.options[1]);
          expect(find.text(item.second), findsOneWidget);
          expect(session.score, 0);
          if (item.topic == KnowledgeTopic.english) {
            await tapText('No article');
            expect(find.text('I saw elephant.'), findsOneWidget);
            await tapText('A full sentence.');
            expect(find.text(item.original), findsOneWidget);
          }
          await tapText(item.question.options[item.question.correctIndex]);
          expect(session.score, 0);
          final check = find.byKey(const ValueKey('lesson-check-answer'));
          await tester.ensureVisible(check);
          await tester.tap(check);
          await tester.pump();
          expect(session.score, 1);
          await tester.pumpWidget(const SizedBox.shrink());
          session.dispose();
        }
      }
    },
  );
}
