import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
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
  @override
  Future<void> save(String account, StudioPreferences preferences) async {}
}

void main() {
  test(
    'first verified example opens a chapter and continue keeps its family',
    () async {
      final controller = StudioController(
        account: 'chapter',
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
      final first = session.questions(subject, 'en').first;
      final wrong = first.options
          .asMap()
          .entries
          .firstWhere((e) => !first.isCorrect(e.key))
          .value;
      await workspace.sendChat(wrong);
      await Future<void>.delayed(Duration.zero);
      expect(workspace.activeChapter, isNull);
      await workspace.sendChat(first.options[first.correctIndex]);
      await Future<void>.delayed(Duration.zero);
      expect(workspace.activeChapter?.family, 'english_colors');
      final memory = await controller.studyMemory(subject);
      final stars = memory.stars;
      workspace.navigate(StudioScreen.chat);
      expect(workspace.activeChapter?.family, 'english_colors');
      workspace.navigate(StudioScreen.board);
      expect(memory.stars, stars);
      await workspace.continueChapter();
      expect(workspace.activeChapter, isNull);
      final next = session.questions(subject, 'en').first;
      expect(next.prompt, isNot(first.prompt));
      await workspace.sendChat(next.options[next.correctIndex]);
      await Future<void>.delayed(Duration.zero);
      expect(memory.skillExamples('english_colors'), 2);
      expect(workspace.activeChapter, isNull);
      workspace.dispose();
    },
  );

  test('topic and age changes invalidate chapter', () async {
    final controller = StudioController(
      account: 'chapter',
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
    final q = workspace.lessonSession(subject).questions(subject, 'en').first;
    await workspace.sendChat(q.options[q.correctIndex]);
    await Future<void>.delayed(Duration.zero);
    expect(workspace.activeChapter, isNotNull);
    await controller.chooseTrailBand(TrailBand.middle);
    await controller.chooseTrailBand(TrailBand.early);
    expect(workspace.activeChapter, isNull);
    workspace.openSession(KnowledgeTopic.physics);
    workspace.openSession(subject);
    expect(workspace.activeChapter, isNull);
    workspace.dispose();
  });
  test(
    'chapter questions do not block complete question-shaped options',
    () async {
      final controller = StudioController(
        account: 'chapter',
        store: _Store(),
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      var chapter = true;
      final submitted = <String>[];
      final tutor = SubjectTutor(
        topic: KnowledgeTopic.english,
        studio: controller,
        revision: () => 0,
        context: () => {
          'currentQuestion': {
            'choices': ['Could you help me?', 'No'],
          },
        },
        trailContext: () => chapter ? {'activeChapter': {}} : {},
        submitPracticeAnswer: (text) {
          submitted.add(text);
          return true;
        },
      );
      await tutor.send('Why is this polite?');
      expect(submitted, isEmpty);
      await tutor.send('Could you help me?');
      expect(submitted, ['Could you help me?']);
      chapter = false;
      await tutor.send('Why is this polite?');
      expect(submitted, ['Could you help me?', 'Why is this polite?']);
      tutor.dispose();
      controller.dispose();
    },
  );
}
