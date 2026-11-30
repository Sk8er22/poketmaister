import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/presentation/lesson_practice/concept_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';

void main() {
  testWidgets(
    'balance, heat transfer, and latitude have accessible local feedback',
    (tester) async {
      final state = LessonLabState();
      final observations = <LabObservation>[];
      Future<void> open(Widget lab) => tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: SingleChildScrollView(child: lab),
            ),
          ),
        ),
      );

      await open(
        ForceLab(
          spanish: false,
          session: state,
          onObserved: observations.add,
          highlight: CoachHighlight.leftForce,
          highlightLabel: 'Highlighted: Left force arrow',
        ),
      );
      expect(find.textContaining('4 N to the right'), findsOneWidget);
      expect(find.text('Highlighted: Left force arrow'), findsOneWidget);
      final diagram = find
          .descendant(
            of: find.byType(ForceLab),
            matching: find.byWidgetPredicate(
              (widget) => widget is CustomPaint && widget.painter != null,
            ),
          )
          .first;
      final size = tester.getSize(diagram);
      final centre = Offset(size.width / 2, size.height * .39);
      final left = centre.translate(-26, 0);
      final right = centre.translate(26, 0);
      expect(
        diagram,
        paints
          ..line(p1: left, strokeWidth: 9)
          ..line(strokeWidth: 9)
          ..line(strokeWidth: 9)
          ..line(p1: left, strokeWidth: 5)
          ..line(strokeWidth: 5)
          ..line(strokeWidth: 5)
          ..line(p1: right, strokeWidth: 3),
      );
      await tester.tap(find.text('Balance the forces'));
      await tester.pump();
      expect(state.leftForce, state.rightForce);
      expect(observations.last.result, contains('Velocity stays constant'));

      await open(
        HeatFlowLab(
          spanish: false,
          session: state,
          onObserved: observations.add,
        ),
      );
      final total = state.leftTemperature + state.rightTemperature;
      await tester.tap(find.text('Transfer one step'));
      await tester.pump();
      expect((state.leftTemperature, state.rightTemperature), (50, 30));
      expect(state.leftTemperature + state.rightTemperature, total);
      expect(observations.last.result, contains('left to right'));

      await open(
        LatitudeLab(
          spanish: false,
          session: state,
          onObserved: observations.add,
        ),
      );
      var slider = tester.widget<Slider>(find.byType(Slider));
      slider.onChanged!(-20);
      await tester.pump();
      slider = tester.widget<Slider>(find.byType(Slider));
      slider.onChangeEnd!(-20);
      expect(find.text('20° S is south of the equator.'), findsOneWidget);
      expect(observations.last.result, contains('south of the equator'));
      expect(tester.takeException(), isNull);
    },
  );
}
