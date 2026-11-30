// Match the app's Material widgets on the pinned Flutter SDK.
// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:poketmaister/presentation/studio/star_trail.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('star trail fits at 320px in $brightness with large text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      KnowledgeTopic? selected;
      KnowledgeTopic? played;
      await tester.pumpWidget(
        MaterialApp(
          theme: chessTheme(brightness),
          localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
          supportedLocales: Strings.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 800),
              textScaler: TextScaler.linear(1.4),
              disableAnimations: true,
            ),
            child: Scaffold(
              body: StarTrailView(
                topic: KnowledgeTopic.chess,
                stars: const {KnowledgeTopic.chess: 6, KnowledgeTopic.math: 2},
                onSelect: (value) => selected = value,
                onPlay: (value) => played = value,
              ),
            ),
          ),
        ),
      );
      expect(find.text('6 stars'), findsWidgets);
      expect(
        tester.getRect(find.byKey(const ValueKey('star-trail-play'))).bottom,
        lessThanOrEqualTo(800),
      );
      await tester.ensureVisible(find.text('Next badge at 12 stars'));
      expect(find.text('Next badge at 12 stars'), findsOneWidget);
      final math = find.byKey(const ValueKey('star-trail-subject-math'));
      await tester.ensureVisible(math);
      await tester.tap(math);
      expect(selected, KnowledgeTopic.math);
      await tester.ensureVisible(find.text('Badge at 3 stars'));
      expect(find.text('Earned'), findsNWidgets(2));
      expect(find.text('Not yet earned'), findsOneWidget);
      final play = find.byKey(const ValueKey('star-trail-play'));
      await tester.ensureVisible(play);
      await tester.tap(play);
      expect(played, KnowledgeTopic.chess);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('age groups select and skill progress follows the subject', (
    tester,
  ) async {
    TrailBand? selected;
    final skills = learningPath(KnowledgeTopic.chess, TrailBand.early);
    final memory = _TrailMemory({skills.first.family}, {skills[1].family: 1});
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StarTrailView(
            topic: KnowledgeTopic.chess,
            stars: const {KnowledgeTopic.chess: 3},
            band: TrailBand.early,
            onBand: (value) => selected = value,
            memories: {KnowledgeTopic.chess: memory},
            onSelect: (_) {},
            onPlay: (_) {},
          ),
        ),
      ),
    );
    final strings = tester.element(find.byType(StarTrailView)).l10n;
    final learning = find.text(
      '${strings.skillTrailLearningNow}: ${skills[1].label(strings)}',
    );
    final next = find.text(
      '${strings.skillTrailNext}: ${skills[2].label(strings)}',
    );
    await tester.ensureVisible(learning);
    expect(learning, findsOneWidget);
    expect(next, findsOneWidget);
    expect(find.text(strings.skillTrailExamples(1)), findsOneWidget);
    final chess = find.byKey(const ValueKey('star-trail-subject-chess'));
    await tester.ensureVisible(chess);
    expect(
      find.descendant(
        of: chess,
        matching: find.textContaining(
          strings.skillTrailProgress(1, skills.length),
        ),
      ),
      findsOneWidget,
    );
    final math = find.byKey(const ValueKey('star-trail-subject-math'));
    expect(
      find.descendant(
        of: math,
        matching: find.textContaining(
          strings.skillTrailProgress(
            0,
            learningPath(KnowledgeTopic.math, TrailBand.early).length,
          ),
        ),
      ),
      findsOneWidget,
    );
    final middle = find.byKey(const ValueKey('skill-trail-band-middle'));
    await tester.ensureVisible(middle);
    await tester.tap(middle);
    expect(selected, TrailBand.middle);
    expect(tester.takeException(), isNull);
  });

  testWidgets('completed age group shows completion', (tester) async {
    final families = learningPath(
      KnowledgeTopic.chess,
      TrailBand.early,
    ).map((skill) => skill.family).toSet();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StarTrailView(
            topic: KnowledgeTopic.chess,
            stars: const {},
            band: TrailBand.early,
            onBand: (_) {},
            memories: {KnowledgeTopic.chess: _TrailMemory(families, {})},
            onSelect: (_) {},
            onPlay: (_) {},
          ),
        ),
      ),
    );
    await tester.ensureVisible(
      find.text('You learned every skill on this path!'),
    );
    expect(find.text('You learned every skill on this path!'), findsOneWidget);
    expect(find.textContaining('Learning now:'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('completion is announced in text', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StarTrailView(
            topic: KnowledgeTopic.chess,
            stars: const {KnowledgeTopic.chess: 12},
            onSelect: (_) {},
            onPlay: (_) {},
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Amazing! You reached every badge!'));
    expect(find.text('Amazing! You reached every badge!'), findsOneWidget);
    expect(find.bySemanticsLabel('Star 1: Earned'), findsOneWidget);
    expect(find.bySemanticsLabel('Star 12: Earned'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Amazing! You reached every badge!'),
      findsOneWidget,
    );
    semantics.dispose();
  });
}

class _TrailMemory extends StudyMemory {
  _TrailMemory(this.learned, this.examples);
  final Set<String> learned;
  final Map<String, int> examples;

  @override
  bool hasLearned(String family) => learned.contains(family);

  @override
  int skillExamples(String family) => examples[family] ?? 0;
}
