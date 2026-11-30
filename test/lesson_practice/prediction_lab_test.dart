// ignore_for_file: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/presentation/lesson_practice/concept_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';
import 'package:poketmaister/presentation/lesson_practice/scale_motion_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/word_pattern_labs.dart';

void main() {
  testWidgets(
    'scale prediction is checked against changed distance and shared',
    (tester) async {
      final state = LessonLabState();
      final observations = <LabObservation>[];
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: MapScaleLab(
                spanish: false,
                session: state,
                onObserved: observations.add,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Increase'));
      await tester.pump();
      expect(state.mapPrediction, 1);
      final slider = tester.widget<Slider>(find.byType(Slider));
      slider.onChanged!(5);
      await tester.pump();
      slider.onChangeEnd!(5);
      await tester.pump();
      expect(observations.single.correct, isTrue);
      expect(observations.single.result, contains('20 km'));
      expect(state.mapPredictionCorrect, isTrue);
      state.predictMap(-1);
      final current = tester.widget<Slider>(find.byType(Slider));
      current.onChanged!(6);
      await tester.pump();
      current.onChangeEnd!(6);
      await tester.pump();
      expect(observations.last.correct, isFalse);
      expect(observations.last.result, contains('24 km'));
    },
  );

  testWidgets('force prediction checks balance and explains actual result', (
    tester,
  ) async {
    final state = LessonLabState();
    final observations = <LabObservation>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ForceLab(
              spanish: false,
              session: state,
              onObserved: observations.add,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Right'));
    await tester.pump();
    await tester.ensureVisible(find.text('Balance the forces'));
    await tester.tap(find.text('Balance the forces'));
    await tester.pump();
    expect(observations.single.correct, isFalse);
    expect(observations.single.result, contains('forces cancel'));
    expect(state.forcePredictionCorrect, isFalse);
  });

  testWidgets('alternating rule highlights wrong last transition', (
    tester,
  ) async {
    final state = LessonLabState()
      ..usePattern((terms: [1, 3, 8, 10], options: [12, 15, 17], step: 5));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(body: PatternLab(spanish: false, session: state)),
      ),
    );
    expect(find.text('Rule: alternate +2, then +5.'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '12'));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('wrong-pattern-transition')),
      findsOneWidget,
    );
    expect(
      find.text('The last transition is +2; the rule requires +5.'),
      findsOneWidget,
    );
  });
  testWidgets(
    'geometric transitions use multiplication and reject stale step',
    (tester) async {
      final state = LessonLabState()
        ..usePattern((terms: [2, 4, 8, 16], options: [24, 30, 32], step: 8));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(body: PatternLab(spanish: false, session: state)),
        ),
      );
      expect(find.text('× 2'), findsNWidgets(3));
      await tester.tap(find.widgetWithText(ChoiceChip, '24'));
      await tester.pump();
      expect(
        find.text('The last transition is 16 → 24; the rule requires × 2.'),
        findsOneWidget,
      );
      expect(find.textContaining('16 × 2 = 32'), findsOneWidget);
    },
  );

  testWidgets('unrecognized pattern choices are disabled', (tester) async {
    final state = LessonLabState()
      ..usePattern((terms: [1, 2, 5, 13], options: [14, 15, 16], step: 1));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(body: PatternLab(spanish: false, session: state)),
      ),
    );
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '14'),
    );
    expect(chip.onSelected, isNull);
  });
}
