import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';

import '../support/scripted_inference.dart';
import 'study_memory_test.dart' show MemoryStore;

void main() {
  test(
    'a last-question physics miss in chat records the same final score as the quiz card',
    () async {
      const topic = KnowledgeTopic.physics;
      final studio = StudioController(
        account: 'test',
        store: MemoryStore(),
        coach: LocalCoach(
          ScriptedInference((_, _) => '{}', result: ModelStatus.unavailable),
          'rules',
        ),
        language: 'English',
        preferences: const StudioPreferences(live: false),
      );
      final workspace = KnowledgeStudio(studio)
        ..openSession(topic, focused: false);
      addTearDown(workspace.dispose);
      workspace.setLessonMode(topic, false);
      final q = lessonQuestions(topic, 'en').first;
      final session = workspace.lessonSession(topic)..useRound([q]);
      final wrong = q.options.firstWhere(
        (o) => !q.isCorrect(q.options.indexOf(o)),
      );
      await workspace.sendChat(wrong);
      expect(workspace.lessonTutor(topic).messages.last.roundScore, (
        correct: 0,
        total: 1,
      ));
      await workspace.sendChat(q.options[q.correctIndex]);
      expect(q.options[session.selected!], wrong);
      expect(workspace.lessonActivity(topic).total, 1);
    },
  );

  test('a second miss makes the same skill immediately due again', () {
    const goal = (family: 'alternating', mode: 'pattern');
    final memory = StudyMemory()..noteHelp(goal, 'first example');
    memory.practiceOffered(goal);
    memory.recordAnswer(
      skill: 'logic',
      prompt: 'different example',
      answer: 'wrong step',
      correct: false,
      goal: goal,
    );
    expect(StudyMemory.deserialize(memory.serialize()).nextReview(null), goal);
  });

  test(
    'New exercise follows the missed stock agreement item over an older article preference',
    () async {
      final studio = StudioController(
        account: 'learner',
        store: MemoryStore(),
        coach: LocalCoach(
          ScriptedInference((_, _) => '{}', result: ModelStatus.unavailable),
          'rules',
        ),
        language: 'English',
        preferences: const StudioPreferences(live: false),
      );
      final workspace = KnowledgeStudio(studio)
        ..openSession(KnowledgeTopic.english);
      addTearDown(workspace.dispose);
      final memory = await studio.studyMemory(KnowledgeTopic.english);
      memory.rememberPreference('articles', declared: true);
      workspace.setLessonMode(KnowledgeTopic.english, false);
      final session = workspace.lessonSession(KnowledgeTopic.english);
      final original = session.questions(KnowledgeTopic.english, 'en').first;
      await workspace.sendChat('She go to school every day.');
      await workspace.sendChat('New exercise');
      final followUp = session.questions(KnowledgeTopic.english, 'en').single;
      expect(followUp.options, isNot(contains(original.options.first)));
      expect(
        followUp.options.every((s) => s.trim().split(' ').length > 1),
        isTrue,
        reason: 'A subject–verb mistake needs fresh subject–verb choices.',
      );
      expect(
        followUp.options.any((s) => s.toLowerCase().contains('___')),
        isFalse,
      );
      expect(
        followUp.explanation.toLowerCase(),
        matches(RegExp('singular|subject|third.person|agree|ends in')),
      );
    },
  );

  test(
    'a saved review distinguishes hints, repeats, and independent transfer',
    () {
      const goal = (family: 'past_negative', mode: 'sentence');
      final original = StudyMemory()..noteHelp(goal, 'yesterday A');
      final memory = StudyMemory.deserialize(original.serialize());
      PracticeMilestone? answer(String prompt) => memory.recordAnswer(
        skill: 'English',
        prompt: prompt,
        answer: 'example',
        correct: true,
        goal: goal,
      );
      expect(memory.nextReview('quiz'), isNull);
      expect(memory.nextReview('sentence'), goal);
      expect(answer('yesterday A'), PracticeMilestone.solvedWithHelp);
      expect(answer('yesterday A'), isNull);
      memory.practiceOffered(goal);
      memory.practiceOffered(null);
      expect(memory.nextReview(null), isNull);
      memory.practiceOffered(null);
      expect(memory.nextReview(null), goal);
      expect(answer('yesterday B'), PracticeMilestone.independentReview);
      expect(
        StudyMemory.deserialize(memory.serialize()).nextReview(null),
        isNull,
      );
      expect(answer('yesterday B'), isNull);
    },
  );

  test(
    'an offline hint leads to a fresh independent math check across views',
    () async {
      final inference = ScriptedInference(
        (_, _) => throw StateError('offline'),
        result: ModelStatus.unavailable,
      );
      final studio = StudioController(
        account: 'test',
        store: MemoryStore(),
        coach: LocalCoach(inference, 'rules'),
        language: 'English',
        preferences: const StudioPreferences(live: false),
      );
      final workspace = KnowledgeStudio(studio)
        ..openSession(KnowledgeTopic.math);
      addTearDown(workspace.dispose);
      final original = workspace.math.problem;
      await workspace.sendChat('Give me a hint');
      expect(
        workspace.mathTutor.messages.last.text,
        contains('${original.left}'),
      );
      workspace.navigate(StudioScreen.chat);
      await workspace.sendChat('${original.answer}');
      await Future<void>.delayed(Duration.zero);
      expect(
        workspace.mathTutor.messages.any((m) => m.text.contains('with help')),
        isTrue,
      );
      await workspace.newExercise(KnowledgeTopic.math);
      final fresh = workspace.math.problem;
      expect(fresh.operation, original.operation);
      expect(fresh.expression, isNot(original.expression));
      expect(workspace.screen, StudioScreen.board);
      workspace.math.submit('${fresh.answer}');
      await Future<void>.delayed(Duration.zero);
      expect(
        workspace.mathTutor.messages.any(
          (m) => m.text.contains('independently'),
        ),
        isTrue,
      );
      expect(inference.prompts, isEmpty);
    },
  );
}
