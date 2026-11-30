import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/math_practice/math_practice.dart';
import 'package:poketmaister/presentation/math_practice/math_practice_controller.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/studio_page.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';
import 'package:poketmaister/presentation/studio/subject_views.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_inference.dart';

class _Store extends Fake implements StudioStore {}

void main() {
  testWidgets('Math chat calculates offline and uses Maithy for hints', (
    tester,
  ) async {
    final inference = ScriptedInference(
      (_, _) => '{"reply":"Try grouping.","move":""}',
    );
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Chess rules',
        topicContexts: {KnowledgeTopic.math: 'Math rules'},
      ),
      preferences: const StudioPreferences(live: false),
      language: 'Spanish',
    );
    final workspace = KnowledgeStudio(studio);
    workspace.select(KnowledgeTopic.math);
    workspace.navigate(StudioScreen.chat);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: AnimatedBuilder(
            animation: workspace.changes,
            builder: (context, _) =>
                SubjectChat(tutor: workspace.mathTutor, math: workspace.math),
          ),
        ),
      ),
    );

    Future<void> send(String text) async {
      await tester.enterText(find.byKey(const ValueKey('math-prompt')), text);
      await tester.tap(find.byTooltip('Enviar mensaje'));
      await tester.pumpAndSettle();
    }

    await send('What is seven times six? Explain in one short sentence.');
    expect(find.text('7 × 6 = 42\n42 ÷ 6 = 7'), findsOneWidget);
    await send('¿Cuánto es ocho dividido entre cero?');
    expect(
      find.text('La división entre cero no está definida.'),
      findsOneWidget,
    );
    expect(inference.prompts, isEmpty);

    await studio.prepareModel();
    final expression = workspace.math.problem.expression;
    await send('Dame una pista sobre el ejercicio sin decir la respuesta.');
    expect(inference.prompts.single, contains(expression));
    expect(find.text('Try grouping.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('Math answers advance one shared exercise from Chat and Practice', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final inference = ScriptedInference(
      (_, _) =>
          '{"reply":"Let’s review your last answer.","move":"","practice":"none"}',
    );
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Rules',
        topicContexts: const {KnowledgeTopic.math: 'Grade whole-number maths.'},
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    workspace.openSession(KnowledgeTopic.math, focused: false);
    final math = workspace.math;
    final first = math.problem;
    final transcript = workspace.mathTutor.messages;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StudioPage(
            workspace: workspace,
            toggleTheme: () {},
            signOut: () async => true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chat = find.byKey(const ValueKey('math-prompt'));
    Future<void> send(String text) async {
      await tester.enterText(chat, text);
      await tester.tap(find.byTooltip('Send message'));
      await tester.pump();
    }

    await send('${first.answer + 1}');
    await tester.pump(MathPracticeController.advanceDelay);
    await tester.pumpAndSettle();
    expect(math.feedback, MathFeedback.incorrect);
    expect(math.problem.expression, first.expression);
    expect(transcript.last.text, contains('again'));
    expect(
      transcript.last.text,
      contains(
        '${first.answer + 1} − ${first.right} should equal ${first.left}',
      ),
    );
    expect(inference.prompts, isEmpty);

    await send('My answer is ${first.answer}.');
    await tester.pump(const Duration(milliseconds: 100));
    expect(math.feedback, MathFeedback.correct);
    expect(
      transcript.where(
        (item) =>
            item.user && item.text == '${first.expression} = ${first.answer}',
      ),
      hasLength(1),
    );
    expect(transcript.last.practiceTone, PracticeTone.correct);
    expect(inference.prompts, isEmpty);

    final presentation = find.byKey(const ValueKey('session-presentation'));
    await tester.tap(presentation);
    await tester.pump(MathPracticeController.advanceDelay);
    await tester.pumpAndSettle();
    expect(math.progress.questionIndex, 1);
    expect(math.solvedCount, 1);
    final second = math.problem;
    expect(find.text('${second.expression} = ?'), findsOneWidget);
    final answer = find.byKey(const ValueKey('math-answer'));
    expect(tester.widget<TextField>(answer).controller!.text, isEmpty);

    await tester.enterText(answer, '${second.answer}');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(math.feedback, MathFeedback.correct);
    await tester.pump(MathPracticeController.advanceDelay);
    await tester.pumpAndSettle();
    expect(math.progress.questionIndex, 2);
    expect(tester.widget<TextField>(answer).controller!.text, isEmpty);

    final third = math.problem;
    await tester.enterText(answer, '${third.answer}');
    await tester.ensureVisible(find.text('Check'));
    await tester.tap(find.text('Check'));
    await tester.pump();
    await tester.ensureVisible(find.text('Next question'));
    await tester.tap(find.text('Next question'));
    await tester.pump(MathPracticeController.advanceDelay);
    await tester.pumpAndSettle();
    expect(math.progress.questionIndex, 3);
    expect(math.solvedCount, 3);
    expect(math.totalAttempts, 4);

    await studio.prepareModel();
    await tester.tap(presentation);
    await tester.pumpAndSettle();
    await send('Can you explain my last answer?');
    await tester.pumpAndSettle();
    final prompt = inference.prompts.single;
    expect(prompt, contains('"expression":"${math.problem.expression}"'));
    expect(prompt, isNot(contains('"latestAttempt"')));
    expect(prompt, isNot(contains('${third.expression} = ${third.answer}')));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('narrow layout accepts keyboard submission and advances', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = MathPracticeController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MathPractice(controller: controller)),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.enterText(
      find.byType(TextField),
      '${controller.problem.answer}',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('That’s right!'), findsOneWidget);
    expect(controller.solvedCount, 1);
    await tester.ensureVisible(find.text('Next question'));
    await tester.tap(find.text('Next question'));
    await tester.pump();
    expect(controller.solved, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));
}
