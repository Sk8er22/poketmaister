import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';

import '../support/scripted_inference.dart';

class _Store extends Fake implements StudioStore {
  String? saved;

  @override
  Future<String?> loadStudyMemory(String account, KnowledgeTopic topic) async =>
      saved;

  @override
  Future<void> saveStudyMemory(
    String account,
    KnowledgeTopic topic,
    String json,
  ) async {
    saved = json;
  }
}

ScriptedInference _firstAllowed() => ScriptedInference((_, schema) {
  final fields = schema['properties'] as Map;
  if (!fields.containsKey('verb')) return '{"reply":"OK"}';
  return jsonEncode({
    for (final e in fields.entries) e.key: (e.value['enum'] as List).first,
  });
});

void main() {
  test(
    'chat, New exercise and a reopened studio rotate real actions and forms',
    () async {
      final store = _Store();
      final model = _firstAllowed();
      KnowledgeStudio open() => KnowledgeStudio(
        StudioController(
          account: 'student',
          language: 'English',
          store: store,
          preferences: const StudioPreferences(live: false),
          coach: LocalCoach(model, 'English'),
        ),
      )..openSession(KnowledgeTopic.english);
      var studio = open();
      final forms = <String>{};
      final verbs = <String>{};
      for (var i = 0; i < 6; i++) {
        if (i == 3) {
          await studio.chess.saveStudyMemory(KnowledgeTopic.english);
          studio.dispose();
          studio = open();
        }
        if (i.isEven) {
          await studio.sendChat('new sentence');
        } else {
          await studio.newExercise(KnowledgeTopic.english);
        }
        expect(studio.exerciseError, isNull);
        final memory = await studio.chess.studyMemory(KnowledgeTopic.english);
        final pattern =
            (memory.toPrompt()['englishPatterns'] as List).last as Map;
        expect(verbs.add(pattern['verb'] as String), isTrue);
        expect(forms.add(pattern['structure'] as String), isTrue);
        final board = studio
            .lessonSession(KnowledgeTopic.english)
            .lab
            .currentSentence;
        expect(board.chunks.length, 4);
      }
      expect(
        forms,
        containsAll([
          'simple',
          'negative',
          'question',
          'progressive',
          'modal',
          'future',
        ]),
      );
      studio.dispose();
    },
  );

  test(
    'one missed form earns a different example before rotation resumes',
    () async {
      final memory = StudyMemory();
      memory.rememberExercise(
        [],
        englishPattern: (verb: 'drive', structure: 'simple'),
      );
      memory.recordAnswer(
        skill: 'grammar',
        prompt: 'Example',
        answer: 'Attempt',
        correct: false,
        structure: 'simple',
      );
      final coach = LocalCoach(_firstAllowed(), 'English');
      for (final expected in ['simple', 'negative']) {
        final result = await coach.generateExercise(
          topic: KnowledgeTopic.english,
          mode: 'sentence',
          language: 'English',
          activity: {},
          learning: memory.toPrompt(),
          request: 'New exercise',
          cancellation: InferenceCancellation(),
        );
        expect(result?.englishPattern?.structure, expected);
        expect(result?.englishPattern?.verb, isNot('drive'));
        memory.rememberExercise([], englishPattern: result!.englishPattern);
      }
    },
  );

  test(
    'one-off old car preference expires while declared action practice continues',
    () async {
      for (final declared in [false, true]) {
        final memory = StudyMemory();
        memory.rememberPreference('the old car', declared: declared);
        memory.rememberExercise(
          [],
          englishPattern: (verb: 'drive', structure: 'simple'),
        );
        final next = await LocalCoach(_firstAllowed(), 'English')
            .generateExercise(
              topic: KnowledgeTopic.english,
              mode: 'sentence',
              language: 'English',
              activity: {},
              learning: StudyMemory.deserialize(memory.serialize()).toPrompt(),
              request: 'New exercise',
              cancellation: InferenceCancellation(),
            );
        expect(next, isNotNull);
        expect(next!.englishPattern!.verb, declared ? 'drive' : isNot('drive'));
      }
    },
  );

  test(
    'changing just the person does not create a fresh English activity',
    () async {
      final coach = LocalCoach(
        ScriptedInference(
          (_, _) => jsonEncode({
            'skill': 'English grammar',
            'instruction': 'Build the exercise.',
            'subject': 'Sofia',
            'verb': 'drive',
            'object': 'old_car',
            'time': 'yesterday',
          }),
        ),
        'English',
      );
      final memory = StudyMemory.deserialize(
        jsonEncode({
          'englishPatterns': [
            {'verb': 'drive', 'structure': 'simple'},
          ],
        }),
      );
      for (final mode in ['sentence', 'quiz']) {
        final next = await coach.generateExercise(
          topic: KnowledgeTopic.english,
          mode: mode,
          language: 'en',
          activity: {},
          learning: memory.toPrompt(),
          request: 'New exercise',
          cancellation: InferenceCancellation(),
        );
        expect(
          next,
          isNull,
          reason: 'A repeated driving action slipped into $mode.',
        );
      }
    },
  );
}
