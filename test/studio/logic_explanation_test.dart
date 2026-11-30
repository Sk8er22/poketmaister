import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';

import '../support/scripted_inference.dart';
import 'study_memory_test.dart' show MemoryStore;

void main() {
  const logic = KnowledgeTopic.logic;
  test(
    'a supplied sequence uses all supplied terms without modifying the active exercise',
    () async {
      final model = ScriptedInference(
        (_, _) => '{}',
        result: ModelStatus.unavailable,
      );
      final studio = StudioController(
        account: 'logic',
        store: MemoryStore(),
        coach: LocalCoach(model, 'rules'),
        language: 'English',
        preferences: const StudioPreferences(live: false),
      );
      final workspace = KnowledgeStudio(studio)
        ..openSession(logic)
        ..openStandaloneVisual(CoachVisual.pattern);
      addTearDown(workspace.dispose);
      final lab = workspace.lessonSession(logic).lab;
      final original = [...lab.currentPattern.terms];
      await workspace.sendChat('Explain 4, 7, 6, 9, 8');
      expect(
        workspace.lessonTutor(logic).messages.last.text,
        contains('8 + 3 = 11'),
      );
      await workspace.sendChat('Explain 3, 6, 12, 18');
      expect(
        workspace.lessonTutor(logic).messages.last.text,
        contains('can’t verify'),
      );
      await workspace.sendChat('Explain 1.5, 3, 6, 12');
      expect(
        workspace.lessonTutor(logic).messages.last.text,
        contains('can’t verify'),
      );
      expect(lab.currentPattern.terms, original);
      expect(lab.sequenceChoice, isNull);
    },
  );
  for (final status in [ModelStatus.ready, ModelStatus.unavailable]) {
    test(
      'Logic explains the actual alternating rule across views ($status)',
      () async {
        final model = ScriptedInference(
          (_, _) => '{"reply":"Double each number.","move":"","visual":"none"}',
          result: status,
        );
        final studio = StudioController(
          account: 'logic',
          store: MemoryStore(),
          coach: LocalCoach(model, 'rules'),
          language: 'English',
          preferences: const StudioPreferences(live: false),
        );
        final workspace = KnowledgeStudio(studio)
          ..openSession(logic)
          ..openStandaloneVisual(CoachVisual.pattern);
        addTearDown(workspace.dispose);
        await studio.prepareModel();
        final session = workspace.lessonSession(logic);
        session.lab.usePattern((
          terms: [9, 13, 11, 15],
          options: [13, 17, 19],
          step: -2,
        ));
        await workspace.sendChat('19');
        workspace.navigate(StudioScreen.chat);
        await workspace.sendChat('Why is my answer wrong?');
        final reply = workspace.lessonTutor(logic).messages.last.text;
        expect(reply, contains('19'));
        expect(reply, matches(RegExp(r'15\s*[−-]\s*2\s*=\s*13')));
        expect(session.lab.sequenceChoice, 19);
        await workspace.sendChat('Could it be 11?');
        expect(
          workspace.lessonTutor(logic).messages.last.text,
          contains('11 ≠ 13'),
        );
        expect(session.lab.sequenceChoice, 19);
        await workspace.sendChat('Give me a hint');
        expect(
          workspace.lessonTutor(logic).messages.last.text,
          matches(RegExp(r'15\s*[−-]\s*2\s*=\s*\?')),
        );

        session.lab.usePattern((
          terms: [2, 6, 18, 54],
          options: [57, 108, 162],
          step: 108,
        ));
        await workspace.sendChat('Explain this pattern');
        expect(
          workspace.lessonTutor(logic).messages.last.text,
          contains('54 × 3 = 162'),
        );
        expect(model.prompts, isEmpty);
      },
    );
  }

  test(
    'Logic explains the active quiz instead of the previous pattern',
    () async {
      final model = ScriptedInference(
        (_, _) => '{}',
        result: ModelStatus.unavailable,
      );
      final studio = StudioController(
        account: 'logic',
        store: MemoryStore(),
        coach: LocalCoach(model, 'rules'),
        language: 'English',
        preferences: const StudioPreferences(live: false),
      );
      final workspace = KnowledgeStudio(studio)
        ..openSession(logic)
        ..setLessonMode(logic, false);
      addTearDown(workspace.dispose);
      await workspace.sendChat('Explain the pattern');
      expect(
        workspace.lessonTutor(logic).messages.last.text,
        contains('8 + 2 = 10'),
      );
      expect(workspace.lessonSession(logic).exploring, isFalse);
    },
  );
}
