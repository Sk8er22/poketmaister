import 'dart:io';

import 'package:poketmaister/data/chess/chess_lesson_facts.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_inference.dart';

void main() {
  test('piece geometry distinguishes patterns and off-board edges', () {
    String answer(String q) => answerChessLesson(q, spanish: false)!;
    expect(
      answer('Can the knight move from b1 to d4?'),
      contains('does not match'),
    );
    expect(answer('Can the knight move from b1 to c3?'), contains('matches'));
    expect(answer('Can the bishop move from c1 to h6?'), contains('matches'));
    expect(
      answer('Can the rook move from a1 to h8?'),
      contains('does not match'),
    );
    expect(answer('Can the queen move from d4 to a1?'), contains('matches'));
    expect(
      answer('Can the king move from a1 to c1?'),
      contains('does not match'),
    );
    expect(
      answer('What legal moves can the rook make from a1?'),
      contains('need the board'),
    );
    expect(
      answerChessLesson('How does a knight move?', spanish: false),
      isNull,
    );
  });

  test('both chat paths ground explicit chess move examples', () async {
    final inference = ScriptedInference(
      (_, _) => '{"reply":"A knight moves in an L, from b1 to d4."}',
    );
    final coach = LocalCoach(inference, 'Chess context');
    const question = 'How does a knight move? Give one example starting on b1.';
    final home = await coach.personalize(
      language: 'English',
      request: question,
      current: const StudioPreferences(),
      recentChat: const [],
      topic: KnowledgeTopic.chess,
    );
    final subject = await coach.adviseTopic(
      topic: KnowledgeTopic.chess,
      language: 'English',
      question: question,
      position: const {},
      recentChat: const [],
      candidateMoves: const {},
    );
    expect(home.reply, isNot(contains('d4')));
    expect(home.reply, contains('a3'));
    expect(home.reply, contains('c3'));
    expect(subject.reply, home.reply);
    expect(inference.prompts, isEmpty);
  });

  test('position legality respects the actual board and blockers', () async {
    final inference = ScriptedInference((_, _) => throw StateError('model'));
    final coach = LocalCoach(inference, 'Chess context');
    final result = await coach.adviseTopic(
      topic: KnowledgeTopic.chess,
      language: 'English',
      question: 'What legal moves can the rook make from a1?',
      position: const {
        'fen': 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
      },
      recentChat: const [],
      candidateMoves: const {},
    );
    expect(result.reply.toLowerCase(), contains('no legal'));
    expect(result.reply, isNot(contains('a2')));
    expect(inference.prompts, isEmpty);
  });

  test(
    'both chat paths use verified answers to supported lesson questions',
    () async {
      final inference = ScriptedInference(
        (_, _) => throw StateError('Unexpected model call'),
      );
      final coach = LocalCoach(inference, 'Chess context');
      const preferences = StudioPreferences();
      const cases = [
        (
          KnowledgeTopic.english,
          'Traduce: Tengo 12 años.',
          'I am 12 years old',
        ),
        (
          KnowledgeTopic.logic,
          'If a shop is open, its lights are on. Its lights are on. Must the shop be open?',
          'closed',
        ),
        (
          KnowledgeTopic.geography,
          'A map has scale 1:50,000. How many km does 4 cm represent?',
          '2 km',
        ),
        (
          KnowledgeTopic.physics,
          'A cyclist travels 60 m in 10 s. What is their average speed?',
          '6 m/s',
        ),
      ];
      for (final (topic, question, expected) in cases) {
        final home = await coach.personalize(
          language: 'English',
          request: question,
          current: preferences,
          recentChat: const [],
          topic: topic,
        );
        expect(home.reply, contains(expected), reason: topic.name);
        expect(home.preferences, same(preferences));
        expect(home.requestedEdit, isFalse);
        final subject = await coach.adviseTopic(
          topic: topic,
          language: 'English',
          question: question,
          position: const {},
          recentChat: const [],
          candidateMoves: const {},
        );
        expect(subject.reply, home.reply);
        expect(subject.move, isNull);
        expect(subject.showPractice, isFalse);
      }
      final next = await coach.personalize(
        language: 'Spanish',
        request: '¿Y 3 cm?',
        current: preferences,
        recentChat: const [],
        lessonHistory: const [
          {
            'role': 'user',
            'content': 'Escala 1:50.000: ¿qué representan 4 cm?',
          },
          {'role': 'assistant', 'content': '4 cm representan 2 km.'},
        ],
        topic: KnowledgeTopic.geography,
      );
      expect(next.reply, contains('1,5 km'));
      expect(inference.prompts, isEmpty);
    },
  );

  test('new practice cards follow the subject and need a request', () async {
    const requests = {
      'Open an English practice card in this chat.': KnowledgeTopic.english,
      'Abre un ejercicio de lógica.': KnowledgeTopic.logic,
      'Open a practice card for Geography.': KnowledgeTopic.geography,
      'Practicar física.': KnowledgeTopic.physics,
      'ClAIre, open a practice card.': KnowledgeTopic.english,
      'BlAIse, abre un ejercicio.': KnowledgeTopic.logic,
      'AtlAIs, open a practice card.': KnowledgeTopic.geography,
      'NovAI, abre un ejercicio.': KnowledgeTopic.physics,
      'Penny, open a practice card.': KnowledgeTopic.english,
    };
    for (final entry in requests.entries) {
      final parsed = LocalCoach.parsePracticeCardRequest(entry.key);
      expect(parsed.kind, PracticeCardRequest.cardOnly, reason: entry.key);
      expect(parsed.topic, entry.value);
    }
    final inference = ScriptedInference(
      (_, _) => '{"reply":"Weather changes day to day.","practice":"show"}',
    );
    final coach = LocalCoach(
      inference,
      'Chess context',
      topicContexts: const {KnowledgeTopic.geography: 'Weather and climate'},
    );
    final reply = await coach.adviseTopic(
      topic: KnowledgeTopic.geography,
      language: 'English',
      question: 'What is weather?',
      position: const {},
      recentChat: const [],
      candidateMoves: const {},
    );
    expect(reply.showPractice, isFalse);
    expect(inference.prompts, hasLength(1));
  });

  test('a lesson reply drops leaked dashboard metadata', () async {
    final inference = ScriptedInference(
      (_, _) =>
          '{"reply":"A library lends books. Tiles: [board, show, before]"}',
    );
    final coach = LocalCoach(
      inference,
      'Chess rules',
      topicContexts: const {KnowledgeTopic.english: 'Everyday English'},
    );
    final reply = await coach.personalize(
      language: 'English',
      request: 'What is the difference between a library and a bookshop?',
      current: const StudioPreferences(),
      recentChat: const [],
      topic: KnowledgeTopic.english,
    );
    expect(reply.reply, 'A library lends books.');
    expect(inference.prompts.single, isNot(contains('homeSettings')));
  });

  test('each topic receives its own context and conversation', () async {
    final contexts = <KnowledgeTopic, String>{
      for (final topic in KnowledgeTopic.values)
        topic: await File(topic.contextAsset).readAsString(),
    };
    final inference = ScriptedInference(
      (_, _) => '{"reply":"A hint","move":"b6-d4-f2"}',
    );
    final coach = LocalCoach(
      inference,
      'legacy chess',
      topicContexts: contexts,
    );
    for (final topic in KnowledgeTopic.values) {
      final reply = await coach.adviseTopic(
        topic: topic,
        language: 'Spanish',
        question: 'Help',
        position: const {'turn': 'white'},
        recentChat: [
          {'role': 'user', 'content': '${topic.name} history'},
        ],
        candidateMoves: topic == KnowledgeTopic.damas ? {'b6-d4-f2'} : {},
      );
      expect(reply.move, topic == KnowledgeTopic.damas ? 'b6-d4-f2' : isNull);
    }
    for (var i = 0; i < KnowledgeTopic.values.length; i++) {
      final topic = KnowledgeTopic.values[i];
      final prompt = inference.prompts[i];
      expect(prompt, contains(contexts[topic]!));
      expect(prompt, contains('${topic.name} history'));
      for (final other in KnowledgeTopic.values.where(
        (other) => other != topic,
      )) {
        expect(prompt, isNot(contains(contexts[other]!)));
        expect(prompt, isNot(contains('${other.name} history')));
      }
    }
  });

  test('missing topic context fails before inference', () async {
    final inference = ScriptedInference((_, _) => '{}');
    final coach = LocalCoach(inference, 'Chess context');
    await expectLater(
      coach.adviseTopic(
        topic: KnowledgeTopic.math,
        language: 'English',
        question: '2 + 2?',
        position: const {},
        recentChat: const [],
        candidateMoves: const {},
      ),
      throwsStateError,
    );
    expect(inference.prompts, isEmpty);
  });

  test('Damas recommendations reject moves outside the legal paths', () async {
    final inference = ScriptedInference((_, _) => '{"move":"d3-f5"}');
    final coach = LocalCoach(
      inference,
      'Chess context',
      topicContexts: {KnowledgeTopic.damas: 'Damas rules'},
    );
    await expectLater(
      coach.recommendDamasMove(
        position: const {'turn': 'white'},
        candidateMoves: {'b3-a4', 'b3-c4'},
      ),
      throwsFormatException,
    );
  });
}
