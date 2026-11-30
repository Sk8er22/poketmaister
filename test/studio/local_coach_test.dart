import 'dart:async';

import 'package:flutter/services.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_inference.dart';

class _CancelableInference extends Fake implements InferenceClient {
  final firstRequest = Completer<void>();
  final prompts = <String>[];

  @override
  Future<String> generate(
    String prompt,
    Map<String, Object?> schema, {
    InferenceCancellation? cancellation,
  }) async {
    prompts.add(prompt);
    if (prompts.length == 1) {
      final done = Completer<void>();
      cancellation!.addListener(done.complete);
      firstRequest.complete();
      await done.future;
      cancellation.removeListener(done.complete);
      cancellation.throwIfCancelled();
    }
    return '{"reply":"Current position","move":""}';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a question about a completed Chess move offers no repeat action',
    () async {
      final moveChoices = <Object?>[];
      final coach = LocalCoach(
        ScriptedInference((_, schema) {
          final properties = schema['properties'] as Map;
          moveChoices.add((properties['move'] as Map)['enum']);
          return '{"reply":"White captured a pawn on d5 with exd6.","move":"e7d6"}';
        }),
        'Chess rules',
      );
      Future<CoachReply> ask(String question) => coach.analyze(
        language: 'English',
        position: const {},
        question: question,
        recentChat: const [],
        candidateMoves: {'e7d6'},
      );
      expect(
        (await ask('What did White capture on the last move?')).move,
        isNull,
      );
      expect((await ask('¿Qué capturaron en la última jugada?')).move, isNull);
      expect(
        (await ask(
          'What did White capture on the last move and what should I play next?',
        )).move,
        'e7d6',
      );
      expect(moveChoices, [
        [''],
        [''],
        ['', 'e7d6'],
      ]);
    },
  );

  test(
    'cancelling inference sends the ID of the active native request',
    () async {
      const channel = MethodChannel('org.example.poketmaister/on_device_ai');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final started = Completer<String>();
      final firstReply = Completer<String>();
      final cancellations = <String>[];
      String? latestId;
      messenger.setMockMethodCallHandler(channel, (call) {
        if (call.method == 'cancel') {
          cancellations.add(call.arguments as String);
          firstReply.completeError(PlatformException(code: 'cancelled'));
          return Future<void>.value();
        }
        final id = call.arguments['requestId'] as String;
        if (!started.isCompleted) {
          started.complete(id);
          return firstReply.future;
        }
        latestId = id;
        return Future.value('{"reply":"Current position"}');
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final model = DeviceInference();
      final first = InferenceCancellation();
      final cancelled = expectLater(
        model.generate('Old position', const {}, cancellation: first),
        throwsA(isA<PlatformException>()),
      );
      final firstId = await started.future;
      first.cancel();
      await cancelled;
      expect(cancellations, [firstId]);

      final latest = InferenceCancellation();
      expect(
        await model.generate('Latest position', const {}, cancellation: latest),
        '{"reply":"Current position"}',
      );
      latest.cancel();
      expect(latestId, isNot(firstId));
      expect(cancellations, [firstId]);
    },
  );

  test(
    'superseded inference is cancelled before the latest request runs',
    () async {
      final inference = _CancelableInference();
      final coach = LocalCoach(inference, 'Chess rules');
      Future<CoachReply> ask(String question, InferenceCancellation token) =>
          coach.analyze(
            language: 'English',
            question: question,
            position: const {},
            recentChat: const [],
            candidateMoves: const {},
            cancellation: token,
          );

      final active = InferenceCancellation();
      final queued = InferenceCancellation();
      final first = expectLater(ask('Old position', active), throwsStateError);
      await inference.firstRequest.future;
      final second = expectLater(
        ask('Intermediate position', queued),
        throwsStateError,
      );
      final newest = ask('Latest position', InferenceCancellation());
      queued.cancel();
      active.cancel();
      await Future.wait([first, second]);
      expect((await newest).reply, 'Current position');
      expect(inference.prompts, hasLength(2));
      expect(inference.prompts.last, contains('Latest position'));
    },
  );

  test(
    'model moves are checked and unknown UI components are rejected',
    () async {
      var reply = '{"reply":"Try the knight.","move":"z9z7"}';
      final coach = LocalCoach(
        ScriptedInference((_, _) => reply),
        'Chess rules',
      );
      final advice = await coach.analyze(
        language: 'English',
        position: const {},
        question: 'What now?',
        recentChat: const [],
        candidateMoves: {'b1c3'},
      );
      expect(advice.move, isNull);
      reply =
          '{"reply":"Done.","tiles":[{"tile":"arbitrary","action":"first","anchor":""}]}';
      await expectLater(
        coach.personalize(
          language: 'English',
          request: 'Put the board first.',
          current: const StudioPreferences(),
          recentChat: const [],
        ),
        throwsFormatException,
      );
    },
  );

  test('accepts fenced JSON from a model that lacks structured output', () async {
    final inference = ScriptedInference(
      (_, _) =>
          '\x60\x60\x60json\n{"reply":"Develop a knight.","move":"b1c3"}\n\x60\x60\x60',
    );
    final coach = LocalCoach(inference, 'Chess rules');
    final result = await coach.analyze(
      language: 'English',
      question: 'What now?',
      position: const {},
      recentChat: const [],
      candidateMoves: {'b1c3'},
    );
    expect(result.move, 'b1c3');
  });

  test('appearance-only requests cannot alter the name or tiles', () async {
    final coach = LocalCoach(
      ScriptedInference(
        (_, _) =>
            '{"reply":"Claro.","name":"Unexpected","tiles":[],"live":false,"appearance":"dark"}',
      ),
      'Chess rules',
    );
    const current = StudioPreferences(name: 'Alex', tiles: [StudioTile.coach]);
    final result = await coach.personalize(
      language: 'Spanish',
      request: 'Usa el modo claro',
      current: current,
      currentAppearance: StudioAppearance.dark,
      recentChat: const [],
    );
    expect(result.appearance, StudioAppearance.light);
    expect(result.preferences, same(current));
  });

  test('Home constraints cover only the requested settings', () async {
    Set<String>? fields;
    final coach = LocalCoach(
      ScriptedInference((_, schema) {
        final properties = schema['properties'] as Map;
        fields = properties.keys.cast<String>().toSet();
        return '{"reply":"Done.","name":"Casey","tiles":[],'
            '"live":false,"appearance":"unchanged"}';
      }),
      'Chess rules',
    );
    const current = StudioPreferences(name: 'Alex');
    final cases = <String, Set<String>>{
      'Set my app bar name to Casey': {'name'},
      'Change my name to Casey': {'name'},
      'Do you remember my name?': {},
      'Pon Casey en la barra superior': {'name'},
      'Can you move the Board card first?': {'tiles'},
      '¿Puedes ocultar la tarjeta de Coach?': {'tiles'},
      'Turn off live coaching': {'live'},
      'Turn off live coaching and put the Moves card first.': {'live', 'tiles'},
      'What does Board do and how do I hide the Coach tile?': {},
      'Do not rename me or hide the board.': {},
      '¿Cómo puedo ocultar la tarjeta de jugadas?': {},
      'Apply those changes.': {'tiles'},
    };
    for (final entry in cases.entries) {
      final result = await coach.personalize(
        language: 'English',
        request: entry.key,
        current: current,
        recentChat: const [
          {'role': 'user', 'content': 'Move the Moves card first.'},
          {'role': 'assistant', 'content': 'I can put Moves first.'},
        ],
      );
      expect(fields, {'reply', ...entry.value}, reason: entry.key);
      expect(
        result.preferences.name,
        entry.value.contains('name') ? 'Casey' : current.name,
        reason: entry.key,
      );
      expect(result.preferences.tiles, current.tiles, reason: entry.key);
      expect(
        result.preferences.live,
        !entry.value.contains('live'),
        reason: entry.key,
      );
    }
  });

  test('Home card operations preserve unmentioned widgets', () async {
    var reply =
        '{"reply":"Done.","tiles":['
        '{"tile":"coach","action":"hide","anchor":""},'
        '{"tile":"moves","action":"first","anchor":""}]}';
    final coach = LocalCoach(ScriptedInference((_, _) => reply), 'Chess rules');
    Future<HomeReply> edit() => coach.personalize(
      language: 'English',
      request: 'Hide Coach and put Moves first.',
      current: const StudioPreferences(),
      recentChat: const [],
    );
    expect((await edit()).preferences.tiles, [
      StudioTile.moves,
      StudioTile.board,
    ]);
    reply =
        '{"reply":"Done.","tiles":[{"tile":"board","action":"hide","anchor":""}]}';
    await expectLater(edit(), throwsFormatException);
    reply =
        '{"reply":"Done.","tiles":[{"tile":"moves","action":"hide","anchor":""}]}';
    await expectLater(edit(), throwsFormatException);

    reply =
        '{"reply":"Done.","tiles":['
        '{"tile":"coach","action":"hide","anchor":""},'
        '{"tile":"board","action":"hide","anchor":""}]}';
    final group = await coach.personalize(
      language: 'English',
      request: 'Hide Coach and the Board card.',
      current: const StudioPreferences(),
      recentChat: const [],
    );
    expect(group.preferences.tiles, [StudioTile.moves]);
  });

  test(
    'Home relative placement permits only the named card and reference',
    () async {
      String replyWith(String tile, String action, String anchor) =>
          '{"reply":"Done.","tiles":[{"tile":"$tile","action":"$action",'
          '"anchor":"$anchor"}],"appearance":"dark"}';
      var reply = replyWith('board', 'after', 'coach');
      late Map<String, Object?> schema;
      final inference = ScriptedInference((_, responseSchema) {
        schema = responseSchema;
        return reply;
      });
      final coach = LocalCoach(inference, 'Chess rules');
      Future<HomeReply> edit({
        String request = 'Move the Board card after Coach.',
        String language = 'English',
      }) => coach.personalize(
        language: language,
        request: request,
        current: const StudioPreferences(),
        recentChat: const [],
      );

      final result = await edit();
      expect(result.appearance, isNull);
      expect(result.preferences.tiles, [
        StudioTile.coach,
        StudioTile.board,
        StudioTile.moves,
      ]);
      final tilesSchema = (schema['properties'] as Map)['tiles'] as Map;
      final fields = (tilesSchema['items'] as Map)['properties'] as Map;
      expect((fields['anchor'] as Map)['enum'], ['coach']);
      expect(
        inference.prompts.single,
        contains(
          '"cardActions":{"board":["after"]},"cardReferences":{"board.after":["coach"]}',
        ),
      );

      reply = replyWith('coach', 'after', 'board');
      await expectLater(edit(), throwsFormatException);
      reply = replyWith('board', 'after', 'moves');
      await expectLater(edit(), throwsFormatException);
      reply = replyWith('board', 'before', 'coach');
      await expectLater(edit(), throwsFormatException);

      reply = replyWith('moves', 'before', 'board');
      final spanish = await edit(
        request: 'Pon Movimientos antes del Tablero.',
        language: 'Spanish',
      );
      expect(spanish.preferences.tiles, [
        StudioTile.moves,
        StudioTile.board,
        StudioTile.coach,
      ]);
      expect(
        inference.prompts.last,
        contains(
          '"cardActions":{"moves":["before"]},"cardReferences":{"moves.before":["board"]}',
        ),
      );
    },
  );

  test(
    'a question or negation cannot authorize model appearance changes',
    () async {
      final coach = LocalCoach(
        ScriptedInference(
          (_, _) =>
              '{"reply":"Done.","name":"","tiles":[],"live":true,"appearance":"dark"}',
        ),
        'Chess rules',
      );
      const current = StudioPreferences(name: 'Alex', live: false);
      for (final request in [
        'How do I use dark mode?',
        'Do not use dark mode.',
        'Put the board first.',
      ]) {
        final result = await coach.personalize(
          language: 'English',
          request: request,
          current: current,
          recentChat: const [],
        );
        expect(result.appearance, isNull, reason: request);
        expect(result.preferences.name, current.name);
        expect(result.preferences.tiles, current.tiles);
        expect(result.preferences.live, current.live);
      }
    },
  );
}
