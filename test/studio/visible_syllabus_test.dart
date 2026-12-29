// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/studio_page.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';

import '../support/scripted_inference.dart';

class _Store extends Fake implements StudioStore {
  @override
  Future<String?> loadStudyMemory(String account, KnowledgeTopic topic) async =>
      null;
}

void main() {
  testWidgets(
    'Home and every practice and conversation show the subject syllabus',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1060, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final controller = StudioController(
        account: 'learner',
        store: _Store(),
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
        preferences: const StudioPreferences(
          live: false,
          trailBand: TrailBand.older,
        ),
        language: 'English',
      );
      final workspace = KnowledgeStudio(controller);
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
      final s = lookupStrings(const Locale('en'));
      String first(KnowledgeTopic subject) =>
          learningPath(subject, TrailBand.older).first.label(s);
      expect(find.text('My syllabus'), findsOneWidget);
      expect(find.textContaining(first(workspace.topic)), findsWidgets);
      final select = find.byKey(const ValueKey('home-syllabus-subject'));
      await tester.ensureVisible(select);
      await tester.tap(select);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('syllabus-select-physics')));
      await tester.pumpAndSettle();
      expect(find.textContaining(first(KnowledgeTopic.physics)), findsWidgets);
      expect(workspace.topic, KnowledgeTopic.chess);
      for (final subject in KnowledgeTopic.values) {
        workspace.openSession(subject);
        for (final screen in [StudioScreen.board, StudioScreen.chat]) {
          workspace.navigate(screen);
          await tester.pumpAndSettle();
          final entry = find.byKey(const ValueKey('session-syllabus'));
          expect(entry, findsOneWidget);
          await tester.tap(entry);
          await tester.pumpAndSettle();
          expect(find.textContaining(first(subject)), findsWidgets);
          expect(
            find.byKey(const ValueKey('syllabus-details')),
            findsOneWidget,
          );
          await tester.tap(find.byKey(const ValueKey('close-syllabus')));
          await tester.pumpAndSettle();
          expect(workspace.topic, subject);
          expect(workspace.screen, screen);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      workspace.dispose();
    },
    timeout: const Timeout(Duration(seconds: 40)),
  );
  testWidgets('resumed lesson survives live resize and view changes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final workspace = KnowledgeStudio(
      StudioController(
        account: 'learner',
        store: _Store(),
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
        preferences: const StudioPreferences(
          live: false,
          trailBand: TrailBand.early,
        ),
        language: 'English',
      ),
    );
    workspace.select(KnowledgeTopic.math);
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
    for (final subject in KnowledgeTopic.values) {
      expect(
        find.byKey(ValueKey('start-${subject.name}-session')),
        findsOneWidget,
      );
    }
    final strings = lookupStrings(const Locale('en'));
    for (final subject in KnowledgeTopic.values) {
      final progress = find.byKey(ValueKey('home-progress-${subject.name}'));
      expect(progress, findsOneWidget);
      expect(
        tester.widget<Text>(progress).data,
        strings.skillTrailProgress(
          0,
          learningPath(subject, TrailBand.early).length,
        ),
      );
    }
    final resume = find.byKey(const ValueKey('home-continue-practice'));
    expect(resume.hitTestable(), findsOneWidget);
    await tester.tap(resume);
    await tester.pumpAndSettle();
    expect(workspace.topic, KnowledgeTopic.math);
    final problem = workspace.math.problem.expression;
    final home = find.byKey(const ValueKey('session-home'));
    final switchView = find.byKey(const ValueKey('session-presentation'));
    double rowGap() => tester.getCenter(switchView).dy - tester.getCenter(home).dy;
    expect(rowGap(), greaterThan(20));
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(workspace.screen, StudioScreen.board);
    expect(workspace.math.problem.expression, problem);
    expect(rowGap(), closeTo(0, 1));
    await tester.tap(switchView);
    await tester.pumpAndSettle();
    expect(workspace.screen, StudioScreen.chat);
    expect(workspace.math.problem.expression, problem);
    await tester.binding.setSurfaceSize(const Size(360, 740));
    await tester.pumpAndSettle();
    expect(rowGap(), greaterThan(20));
    expect(tester.takeException(), isNull);
    expect(workspace.topic, KnowledgeTopic.math);
    expect(workspace.screen, StudioScreen.chat);
    expect(workspace.math.problem.expression, problem);
    await tester.tap(switchView);
    await tester.pumpAndSettle();
    expect(workspace.screen, StudioScreen.board);
    expect(workspace.math.problem.expression, problem);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));
  testWidgets('a checked math exercise appears in both syllabuses', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1060, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final workspace = KnowledgeStudio(
      StudioController(
        account: 'learner',
        store: _Store(),
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
        preferences: const StudioPreferences(
          live: false,
          trailBand: TrailBand.early,
        ),
        language: 'English',
      ),
    );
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
    await tester.tap(find.byKey(const ValueKey('start-math-session')));
    await tester.pumpAndSettle();
    final progress = find.byKey(const ValueKey('session-learning-progress'));
    final problem = workspace.math.problem;
    expect(
      find.byKey(const ValueKey('session-syllabus')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.getRect(progress).bottom, lessThan(900));
    expect(
      find.descendant(of: progress, matching: find.textContaining('0 of 2')),
      findsOneWidget,
    );
    await workspace.sendChat((problem.answer + 1).toString());
    await tester.pump();
    expect(
      find.descendant(of: progress, matching: find.textContaining('0 of 2')),
      findsOneWidget,
    );
    final chapterAction = find.byKey(const ValueKey('chapter-continue'));
    expect(chapterAction, findsNothing);
    await workspace.sendChat(problem.answer.toString());
    await tester.pumpAndSettle();
    expect(chapterAction, findsOneWidget);
    expect(find.text('Worked example'), findsOneWidget);
    expect(
      find.descendant(of: progress, matching: find.textContaining('1 of 2')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('session-presentation')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('session-syllabus')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.getRect(progress).bottom, lessThan(900));
    expect(
      find.descendant(of: progress, matching: find.textContaining('1 of 2')),
      findsOneWidget,
    );
    expect(find.text('Worked example'), findsOneWidget);
    await tester.ensureVisible(chapterAction);
    await tester.tap(chapterAction);
    await tester.pumpAndSettle();
    expect(chapterAction, findsNothing);
    expect(workspace.math.problem.expression, isNot(problem.expression));
    expect(workspace.screen, StudioScreen.chat);
    expect(
      find.descendant(of: progress, matching: find.textContaining('1 of 2')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('session-syllabus')));
    await tester.pumpAndSettle();
    final caption = find.text('Exercise 1 done: ${problem.expression}');
    expect(caption, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('close-syllabus')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('session-home')));
    await tester.pumpAndSettle();
    expect(find.text('My syllabus'), findsOneWidget);
    expect(caption, findsOneWidget);
    final meter = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('home-meter-math')),
    );
    expect(
      meter.value,
      closeTo(
        1 / (learningPath(KnowledgeTopic.math, TrailBand.early).length * 2),
        0.001,
      ),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));
}
