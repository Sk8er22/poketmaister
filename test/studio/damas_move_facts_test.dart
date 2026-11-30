import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';
import 'package:poketmaister/presentation/studio/subject_views.dart';

import '../support/scripted_inference.dart';

class _Store extends Fake implements StudioStore {}

void main() {
  testWidgets('Damas chat checks a full capture path without the model', (
    tester,
  ) async {
    final inference = ScriptedInference((_, _) => '');
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(inference, 'Chess rules'),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    const white = DamasPiece(DamasSide.white);
    const black = DamasPiece(DamasSide.black);
    final game = DamasController.position({
      'b3': white,
      'c4': black,
      'e6': black,
      'g2': white,
      'h3': black,
    })..againstComputer = false;
    final workspace = KnowledgeStudio(studio, initialDamas: game)
      ..select(KnowledgeTopic.damas)
      ..navigate(StudioScreen.chat);
    final tutor = workspace.damasTutor;
    final play = find.text('Play b3-d5-f7');

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: AnimatedBuilder(
            animation: workspace.changes,
            builder: (context, _) => SubjectChat(tutor: tutor, damas: game),
          ),
        ),
      ),
    );
    await workspace.sendChat('Is b3-d5 a legal move?');
    await tester.pumpAndSettle();
    expect(tutor.messages.last.notice, ChatNotice.illegalMove);
    expect(find.text('Play b3-d5'), findsNothing);

    await workspace.sendChat('¿Puedo jugar B3 × D5 × F7?');
    await tester.pumpAndSettle();
    expect(tutor.messages.last.notice, ChatNotice.legalMove);
    expect(find.text('That move is legal in this position.'), findsOneWidget);
    expect(play, findsOneWidget);
    expect(game.playedPaths, isEmpty);

    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(game.playedPaths, ['b3-d5-f7']);
    expect(play, findsNothing);
    expect(inference.prompts, isEmpty);

    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('Damas chat reads completed move facts directly from the board', (
    tester,
  ) async {
    final inference = ScriptedInference(
      (_, _) =>
          '{"move":"","reply":"A future move is hypothetical.","practice":"none"}',
    );
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Chess rules',
        topicContexts: {KnowledgeTopic.damas: 'Damas rules'},
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    final game = workspace.damas..againstComputer = false;
    workspace.select(KnowledgeTopic.damas);
    workspace.navigate(StudioScreen.chat);
    for (final move in ['b3-c4', 'e6-d5', 'c4-e6']) {
      expect(game.play(move), isTrue);
    }

    Widget view(String languageCode) => MaterialApp(
      locale: Locale(languageCode),
      localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
      supportedLocales: Strings.supportedLocales,
      home: Scaffold(
        body: AnimatedBuilder(
          animation: workspace.changes,
          builder: (context, _) =>
              SubjectChat(tutor: workspace.damasTutor, damas: game),
        ),
      ),
    );

    Future<void> ask(String question, {String send = 'Send message'}) async {
      await tester.enterText(
        find.byKey(const ValueKey('damas-prompt')),
        question,
      );
      await tester.tap(find.byTooltip(send));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(view('en'));
    await ask(
      'On c4-e6, what square did the black piece occupy and where did my piece land?',
    );
    expect(find.text('Move 3 · c4-e6'), findsOneWidget);
    expect(find.text('Captured on d5.'), findsOneWidget);
    expect(find.text('Landed on e6.'), findsOneWidget);
    expect(inference.prompts, isEmpty);

    await ask('Where did my piece land on b3-c4?');
    expect(find.text('No pieces were captured.'), findsOneWidget);
    expect(find.text('Landed on c4.'), findsOneWidget);

    await tester.pumpWidget(view('es'));
    await tester.pumpAndSettle();
    await ask(
      '¿En qué casilla estaba la pieza capturada al jugar C4–E6?',
      send: 'Enviar mensaje',
    );
    expect(find.text('Captura en d5.'), findsWidgets);
    expect(find.text('La ficha terminó en e6.'), findsWidgets);
    expect(inference.prompts, isEmpty);

    game.undo();
    await tester.pumpWidget(view('en'));
    await tester.pumpAndSettle();
    await ask('Where did my piece land on c4-e6?');
    expect(
      find.text("That move isn't in the current match record."),
      findsOneWidget,
    );
    expect(inference.prompts, isEmpty);

    await studio.prepareModel();
    await tester.pumpAndSettle();
    await ask('If I play c4-e6, where would my piece land?');
    expect(inference.prompts, hasLength(1));
    expect(find.text('A future move is hypothetical.'), findsOneWidget);
    await ask('Where did I go wrong after capturing on c4-e6?');
    expect(inference.prompts, hasLength(2));

    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));
}
