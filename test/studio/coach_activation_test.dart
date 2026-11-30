import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/coach_activation.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';

class _Store extends Fake implements StudioStore {}

class _Model extends Fake implements InferenceClient {
  _Model(this.availability);

  ModelStatus availability;
  final preparation = Completer<ModelStatus>();
  int preparationCount = 0;

  @override
  Future<ModelStatus> status() async => availability;

  @override
  Future<ModelStatus> prepare() {
    preparationCount++;
    return preparation.future;
  }
}

StudioController _studio(_Model model) => StudioController(
  account: 'test',
  store: _Store(),
  coach: LocalCoach(model, 'Chess rules'),
  preferences: const StudioPreferences(live: false),
  language: 'English',
);

Widget _settings(StudioController studio) => MaterialApp(
  localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
  supportedLocales: Strings.supportedLocales,
  home: Scaffold(
    body: ListenableBuilder(
      listenable: studio,
      builder: (context, _) =>
          CoachActivation(studio: studio, inSettings: true),
    ),
  ),
);

void main() {
  testWidgets('offers an explicit download and shows its active state', (
    tester,
  ) async {
    final model = _Model(ModelStatus.downloadable);
    final studio = _studio(model);
    await studio.checkConnection();
    await tester.pumpWidget(_settings(studio));

    expect(model.preparationCount, 0);
    await tester.tap(find.text('Download on-device AI'));
    await tester.pumpAndSettle();
    expect(model.preparationCount, 1);
    expect(
      find.textContaining('The on-device model is downloading.'),
      findsOneWidget,
    );
    expect(find.text('Check model status'), findsNothing);

    model.preparation.complete(ModelStatus.ready);
    await tester.pumpAndSettle();
    expect(find.text('The on-device coach is ready.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    studio.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('Apple settings guidance refreshes without starting a download', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final model = _Model(ModelStatus.disabled);
    final studio = _studio(model);
    await studio.checkConnection();
    await tester.pumpWidget(_settings(studio));

    expect(
      find.textContaining('Turn on Apple Intelligence in Settings'),
      findsOneWidget,
    );
    model.availability = ModelStatus.downloadable;
    await tester.tap(find.text('Check model status'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Apple Intelligence is preparing its model.'),
      findsOneWidget,
    );
    expect(find.text('Download on-device AI'), findsNothing);
    expect(model.preparationCount, 0);

    model.availability = ModelStatus.ready;
    await tester.tap(find.text('Check model status'));
    await tester.pumpAndSettle();
    expect(find.text('Enable on-device AI'), findsOneWidget);
    expect(model.preparationCount, 0);
    await tester.pumpWidget(const SizedBox());
    studio.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));
}
