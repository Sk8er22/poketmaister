// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';
import 'package:poketmaister/presentation/lesson_practice/concept_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';

void main() {
  testWidgets('force changes update both mounted practice views', (
    tester,
  ) async {
    final session = LessonLabState();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                ForceLab(
                  key: const ValueKey('main'),
                  spanish: false,
                  session: session,
                  onObserved: (_) {},
                ),
                ForceLab(
                  key: const ValueKey('chat'),
                  spanish: false,
                  session: session,
                  onObserved: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final mainSlider = find
        .descendant(
          of: find.byKey(const ValueKey('main')),
          matching: find.byType(Slider),
        )
        .first;
    tester.widget<Slider>(mainSlider).onChanged!(7);
    await tester.pump();
    final chatSlider = find
        .descendant(
          of: find.byKey(const ValueKey('chat')),
          matching: find.byType(Slider),
        )
        .first;
    expect(tester.widget<Slider>(chatSlider).value, 7);
  });
  testWidgets('answers and next question update both quiz views', (
    tester,
  ) async {
    final session = LessonSession();
    final labels = LessonPracticeLabels(
      correct: 'Correct',
      incorrect: 'Incorrect',
      next: 'Next',
      restart: 'Again',
      progress: (n, total) => '$n/$total',
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                LessonPractice(
                  key: const ValueKey('main-quiz'),
                  topic: KnowledgeTopic.logic,
                  labels: labels,
                  session: session,
                ),
                LessonPractice(
                  key: const ValueKey('chat-quiz'),
                  topic: KnowledgeTopic.logic,
                  labels: labels,
                  session: session,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Finder inView(String key, String text) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.text(text),
    );
    await tester.tap(inView('main-quiz', '9'));
    await tester.pump();
    expect(session.prediction, 0);
    expect(session.selected, isNull);
    expect(inView('chat-quiz', 'Next'), findsNothing);
    final check = find.descendant(
      of: find.byKey(const ValueKey('main-quiz')),
      matching: find.byKey(const ValueKey('lesson-check-answer')),
    );
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pump();
    expect(inView('chat-quiz', 'Next'), findsOneWidget);
    await tester.tap(inView('main-quiz', 'Next'));
    await tester.pump();
    expect(inView('main-quiz', '2/4'), findsOneWidget);
    expect(inView('chat-quiz', '2/4'), findsOneWidget);
  });
}
