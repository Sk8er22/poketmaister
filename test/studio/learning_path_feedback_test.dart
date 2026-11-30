import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';

import '../support/scripted_inference.dart';

class _Store extends Fake implements StudioStore {
  @override
  Future<String?> loadStudyMemory(String account, KnowledgeTopic topic) async =>
      null;

  @override
  Future<void> saveStudyMemory(
    String account,
    KnowledgeTopic topic,
    String json,
  ) async {}
}

void main() {
  test(
    'a checked wrong force prediction gives a retry without path credit',
    () async {
      final controller = StudioController(
        account: 'feedback',
        store: _Store(),
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
        preferences: const StudioPreferences(
          live: false,
          trailBand: TrailBand.older,
        ),
        language: 'English',
      );
      final workspace = KnowledgeStudio(controller);
      const subject = KnowledgeTopic.physics;
      workspace.openSession(subject);
      workspace.setLessonMode(subject, true);
      workspace.openStandaloneVisual(CoachVisual.forces);
      final lab = workspace.lessonSession(subject).lab;
      lab.leftForce = 2;
      lab.rightForce = 8;
      lab.predictForce(-1);
      expect(lab.checkForcePrediction(), isFalse);
      workspace.recordLabObservation(subject, (
        input: 'Left',
        result: 'The stronger force points right.',
        correct: false,
      ));
      await Future<void>.delayed(Duration.zero);
      expect(
        workspace.lessonTutor(subject).messages.last.text,
        contains('Keep practicing how to'),
      );
      final memory = await controller.studyMemory(subject);
      expect(memory.skillExamples('physics_net_force'), 0);
      expect(memory.stars, 0);
      workspace.dispose();
    },
  );
  test(
    'feedback follows each graded attempt and credits distinct examples',
    () async {
      final controller = StudioController(
        account: 'feedback',
        store: _Store(),
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
        preferences: const StudioPreferences(
          live: false,
          trailBand: TrailBand.early,
        ),
        language: 'English',
      );
      final workspace = KnowledgeStudio(controller);
      const subject = KnowledgeTopic.english;
      await workspace.startTrailPractice(subject);
      final session = workspace.lessonSession(subject);
      final q = session.questions(subject, 'en').first;
      final wrong = q.options
          .asMap()
          .entries
          .firstWhere((e) => !q.isCorrect(e.key))
          .value;
      void record(String selected, bool correct) =>
          workspace.recordLessonAnswer(subject, (
            question: q.prompt,
            selected: selected,
            correct: correct,
            explanation: correct ? 'Correct response' : 'Wrong response',
          ));

      // All three writes wait for async work; each must update its own response.
      record(wrong, false);
      record(q.options[q.correctIndex], true);
      record(q.options[q.correctIndex], true);
      await Future<void>.delayed(Duration.zero);
      final responses = workspace
          .lessonTutor(subject)
          .messages
          .where(
            (m) =>
                m.text.startsWith('Wrong response') ||
                m.text.startsWith('Correct response'),
          )
          .toList();
      expect(responses, hasLength(3));
      expect(responses[0].text, contains('Keep practicing'));
      expect(responses[0].text, isNot(contains('one more example to learn')));
      expect(responses[1].text, contains('one more example to learn'));
      expect(responses[2].text, contains('already used this example'));

      await workspace.newExercise(subject);
      final next = session.questions(subject, 'en').first;
      await workspace.sendChat(next.options[next.correctIndex]);
      await Future<void>.delayed(Duration.zero);
      final messages = workspace.lessonTutor(subject).messages;
      expect(
        messages.any(
          (m) => m.text.contains('You learned') && m.text.contains('Next'),
        ),
        isTrue,
      );
      expect(
        (await controller.studyMemory(subject)).hasLearned('english_colors'),
        isTrue,
      );
      workspace.dispose();
    },
  );
}
