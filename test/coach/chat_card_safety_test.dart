import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import '../support/scripted_inference.dart';

void main() {
  test(
    'recognizes a standalone card request without treating questions as direct opens',
    () {
      expect(
        LocalCoach.practiceCardRequest('Show me a playable board'),
        PracticeCardRequest.cardOnly,
      );
      expect(
        LocalCoach.practiceCardRequest('Daimy, muéstrame el tablero aquí.'),
        PracticeCardRequest.cardOnly,
      );
      expect(
        LocalCoach.practiceCardRequest(
          'Show the board and explain my options.',
        ),
        PracticeCardRequest.withQuestion,
      );
      expect(
        LocalCoach.practiceCardRequest(
          'Which capture is required? Show the board here.',
        ),
        PracticeCardRequest.withQuestion,
      );
      expect(
        LocalCoach.practiceCardRequest('Please do not show the board here.'),
        PracticeCardRequest.none,
      );
    },
  );

  test('recognizes named practice actions without routing mere mentions', () {
    const card = PracticeCardRequest.cardOnly;
    const mixed = PracticeCardRequest.withQuestion;
    const none = PracticeCardRequest.none;
    final cases = {
      'Show me a Damas board': (kind: card, topic: KnowledgeTopic.damas),
      'Can we play chess here?': (kind: card, topic: KnowledgeTopic.chess),
      '¿Podemos jugar a las damas en este chat?': (
        kind: card,
        topic: KnowledgeTopic.damas,
      ),
      'Maithy, abre el ejercicio de matemáticas aquí.': (
        kind: card,
        topic: KnowledgeTopic.math,
      ),
      'Show the Damas board and explain legal captures.': (
        kind: mixed,
        topic: KnowledgeTopic.damas,
      ),
      'Which capture is required? Show the board here.': (
        kind: mixed,
        topic: null,
      ),
      'How do I play Damas?': (kind: none, topic: null),
      'Please do not open the Damas board.': (kind: none, topic: null),
    };
    for (final entry in cases.entries) {
      expect(LocalCoach.parsePracticeCardRequest(entry.key), entry.value);
    }
  });

  test('a direct request attaches the board alongside a rules answer', () async {
    final coach = LocalCoach(
      ScriptedInference(
        (_, _) =>
            '{"reply":"Take the path that captures two pieces.","move":"","practice":"none"}',
      ),
      'chess',
      topicContexts: const {KnowledgeTopic.damas: 'Spanish Damas'},
    );
    Future<CoachReply> ask(String question) => coach.adviseTopic(
      topic: KnowledgeTopic.damas,
      language: 'English',
      question: question,
      position: const {},
      recentChat: const [],
      candidateMoves: const {},
    );
    expect(
      (await ask(
        'Which capture is required? Show the playable board in this chat too.',
      )).showPractice,
      isTrue,
    );
    expect(
      (await ask('Daimy, muéstrame el tablero aquí.')).showPractice,
      isTrue,
    );
    expect(
      (await ask('Please do not show the board here.')).showPractice,
      isFalse,
    );
  });

  test('only the allowlisted practice choice creates a card', () async {
    var choice = 'arbitrary_widget';
    final coach = LocalCoach(
      ScriptedInference(
        (_, _) => '{"reply":"hello","move":"","practice":"$choice"}',
      ),
      'chess',
    );
    Future<CoachReply> ask() => coach.adviseTopic(
      topic: KnowledgeTopic.chess,
      language: 'English',
      question: 'hello',
      position: const {},
      recentChat: const [],
      candidateMoves: const {},
    );
    expect((await ask()).showPractice, isFalse);
    choice = 'show';
    expect((await ask()).showPractice, isTrue);
  });
}
