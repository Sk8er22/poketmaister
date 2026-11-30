import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';

import '../support/scripted_inference.dart';

class _Store extends Fake implements StudioStore {}

void main() {
  test(
    'typed geography, physics and logic quiz choices grade the visible exercise',
    () async {
      for (final subject in [
        KnowledgeTopic.geography,
        KnowledgeTopic.physics,
        KnowledgeTopic.logic,
      ]) {
        final model = ScriptedInference((_, _) => '{"reply":"Try again"}');
        final controller = StudioController(
          account: 'student',
          store: _Store(),
          coach: LocalCoach(model, 'rules'),
          language: 'English',
          preferences: const StudioPreferences(live: false),
        );
        final studio = KnowledgeStudio(controller)..openSession(subject);
        final session = studio.lessonSession(subject)..exploring = false;
        final question = session.questions(subject, 'en').first;
        await studio.sendChat(question.options[question.correctIndex]);
        expect(session.selected, question.correctIndex, reason: subject.name);
        expect(session.score, 1);
        expect(model.prompts, isEmpty);
        studio.dispose();
      }
    },
  );
}
