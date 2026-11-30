import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';

class MemoryStore extends Fake implements StudioStore {
  final values = <String, String>{};
  final gate = Completer<void>();
  bool delayFirstWrite = false;
  bool failWrite = false;
  int writes = 0;

  @override
  Future<String?> loadStudyMemory(String account, KnowledgeTopic topic) async =>
      values['$account:${topic.name}'];

  @override
  Future<void> saveStudyMemory(
    String account,
    KnowledgeTopic topic,
    String json,
  ) async {
    if (delayFirstWrite && writes++ == 0) await gate.future;
    if (failWrite) throw StateError('storage unavailable');
    values['$account:${topic.name}'] = json;
  }
}

class FakeCoach extends Fake implements LocalCoach {}

class DelayedCoach extends Fake implements LocalCoach {
  final checkResult = Completer<ModelStatus>();
  int preparations = 0;
  @override
  Future<ModelStatus> check() => checkResult.future;
  @override
  Future<ModelStatus> prepare() async {
    preparations++;
    return ModelStatus.ready;
  }
}

StudioController controller(
  MemoryStore store,
  String account, {
  String? storage,
}) => StudioController(
  account: account,
  historyAccount: storage,
  store: store,
  coach: FakeCoach(),
  preferences: const StudioPreferences(),
  language: 'English',
);

void main() {
  test(
    'quiz progression uses independent answers for the same grammar family',
    () {
      final memory = StudyMemory();
      const family = 'past_simple';
      void answer(String id, bool correct, {String skill = family}) {
        memory.recordAnswer(
          skill: 'grammar',
          prompt: id,
          answer: 'example',
          correct: correct,
          goal: (family: skill, mode: 'quiz'),
        );
      }

      expect(memory.grammarStartingStep(family), 0);
      answer('first', true);
      answer('first', true);
      answer('unrelated', false, skill: 'present_simple');
      expect(memory.grammarStartingStep(family), 1);
      answer('second', true);
      expect(
        StudyMemory.deserialize(memory.serialize()).grammarStartingStep(family),
        2,
      );
      answer('third', false);
      answer('third', true);
      expect(memory.grammarStartingStep(family), 0);
    },
  );
  test('prepare waits for an initial check and then runs once', () async {
    final coach = DelayedCoach();
    final studio = StudioController(
      account: 'account',
      store: MemoryStore(),
      coach: coach,
      preferences: const StudioPreferences(),
      language: 'English',
    );
    final check = studio.checkConnection();
    final first = studio.prepareModel();
    final second = studio.prepareModel();
    coach.checkResult.complete(ModelStatus.downloadable);
    await Future.wait([check, first, second]);
    expect(coach.preparations, 1);
    expect(studio.connection, CoachConnection.ready);
    studio.dispose();
  });

  test(
    'retains evidence by storage account and topic across reopens',
    () async {
      final store = MemoryStore();
      final first = controller(store, 'display', storage: 'account-a');
      final memory = await first.studyMemory(KnowledgeTopic.english);
      memory.recordAnswer(
        skill: 'verbs',
        prompt: 'Choose a verb',
        answer: 'run',
        correct: false,
      );
      memory.recordAnswer(
        skill: 'verbs',
        prompt: 'Choose a verb',
        answer: 'runs',
        correct: true,
      );
      memory.rememberExercise(['question-1']);
      memory.rememberPreference('short exercises');
      await first.saveStudyMemory(KnowledgeTopic.english);
      final reopened = controller(store, 'other display', storage: 'account-a');
      final loaded = await reopened.studyMemory(KnowledgeTopic.english);
      expect(loaded.hasSeen('question-1'), isTrue);
      expect(loaded.toPrompt()['preferences'], contains('short exercises'));
      expect(loaded.toPrompt()['skills'], contains('verbs'));
      expect(
        (await reopened.studyMemory(KnowledgeTopic.math)).hasSeen('question-1'),
        isFalse,
      );
      final other = controller(store, 'account-b');
      expect(
        (await other.studyMemory(KnowledgeTopic.english)).hasSeen('question-1'),
        isFalse,
      );
      first.dispose();
      reopened.dispose();
      other.dispose();
    },
  );

  test(
    'concurrent saves preserve latest snapshot and share lazy load',
    () async {
      final store = MemoryStore()..delayFirstWrite = true;
      final studio = controller(store, 'account');
      final loads = await Future.wait([
        studio.studyMemory(KnowledgeTopic.english),
        studio.studyMemory(KnowledgeTopic.english),
      ]);
      expect(identical(loads.first, loads.last), isTrue);
      loads.first.rememberExercise(['first']);
      final first = studio.saveStudyMemory(KnowledgeTopic.english);
      await Future<void>.delayed(Duration.zero);
      loads.first.rememberExercise(['second']);
      final second = studio.saveStudyMemory(KnowledgeTopic.english);
      store.gate.complete();
      await Future.wait([first, second]);
      final reopened = controller(store, 'account');
      final loaded = await reopened.studyMemory(KnowledgeTopic.english);
      expect(loaded.hasSeen('first'), isTrue);
      expect(loaded.hasSeen('second'), isTrue);
      studio.dispose();
      reopened.dispose();
    },
  );
  test(
    'preserves readable learning evidence while redacting identifiers',
    () async {
      final store = MemoryStore();
      final studio = controller(store, 'account');
      final memory = await studio.studyMemory(KnowledgeTopic.english);
      memory.rememberPreference('examples about cycling');
      memory.rememberPreference('fractions with denominator 12');
      memory.rememberPreference('Email learner@example.com');
      memory.recordAnswer(
        skill: 'irregular verbs',
        prompt: 'Past tense of go?',
        answer: 'goed',
        correct: false,
      );
      memory.recordAnswer(
        skill: 'irregular verbs',
        prompt: 'Past tense of go?',
        answer: 'went',
        correct: true,
      );
      await studio.saveStudyMemory(KnowledgeTopic.english);
      final stored = store.values.values.single;
      expect(stored, isNot(contains('learner@example.com')));
      final reopened = controller(store, 'account');
      final result = (await reopened.studyMemory(
        KnowledgeTopic.english,
      )).toPrompt();
      expect(result['preferences'], contains('examples about cycling'));
      expect(result['preferences'], contains('fractions with denominator 12'));
      expect(result['weakSkills'], contains('irregular verbs'));
      final evidence = result['recentEvidence']! as List;
      expect(evidence.first, containsPair('prompt', 'Past tense of go?'));
      expect(evidence.first, containsPair('answer', 'goed'));
      expect(evidence.last, containsPair('retry', true));
      final skills = result['skills']! as Map;
      expect(skills['irregular verbs'], {
        'correct': 0,
        'wrong': 1,
        'retries': 1,
      });
      studio.dispose();
      reopened.dispose();
    },
  );
  test('storage failure does not block a later snapshot', () async {
    final store = MemoryStore()..failWrite = true;
    final studio = controller(store, 'account');
    final memory = await studio.studyMemory(KnowledgeTopic.english);
    memory.rememberExercise(['first']);
    await studio.saveStudyMemory(KnowledgeTopic.english);
    store.failWrite = false;
    memory.rememberExercise(['second']);
    await studio.saveStudyMemory(KnowledgeTopic.english);
    final reopened = controller(store, 'account');
    final loaded = await reopened.studyMemory(KnowledgeTopic.english);
    expect(loaded.hasSeen('first'), isTrue);
    expect(loaded.hasSeen('second'), isTrue);
    studio.dispose();
    reopened.dispose();
  });
  test(
    'bounded prompt keeps both outcomes, feedback and readable exercises after reopen',
    () {
      final memory = StudyMemory();
      memory.rememberExercise([
        'a',
      ], description: 'Past tense practice about cycling');
      memory.recordAnswer(
        skill: 'verbs',
        prompt: 'Past of go?',
        answer: 'goed',
        correct: false,
        feedback: 'The past is went.',
      );
      memory.recordAnswer(
        skill: 'verbs',
        prompt: 'Past of go?',
        answer: 'went',
        correct: true,
        feedback: 'Correct after retry.',
      );
      for (var i = 0; i < 10; i++) {
        memory.recordAnswer(
          skill: 'verbs',
          prompt: 'Question $i',
          answer: 'yes',
          correct: true,
        );
      }
      final reopened = StudyMemory.deserialize(memory.serialize());
      expect(reopened.hasSeen('a'), isTrue);
      final prompt = reopened.toPrompt();
      expect(prompt.containsKey('seenKeys'), isFalse);
      expect(
        prompt['recentExercises'],
        contains('Past tense practice about cycling'),
      );
      final evidence = prompt['recentEvidence']! as List;
      expect(evidence.length, lessThanOrEqualTo(6));
      expect(evidence.any((e) => e['feedback'] == 'The past is went.'), isTrue);
      expect(evidence.any((e) => e['correct'] == true), isTrue);
      expect(evidence.every((e) => !e.containsKey('question')), isTrue);
      expect(jsonEncode(prompt).length, lessThan(5000));
    },
  );

  test('inactive skill is evicted and new evidence remains writable', () {
    final memory = StudyMemory();
    for (var i = 0; i < 40; i++) {
      memory.recordAnswer(
        skill: 'skill $i',
        prompt: 'question $i',
        answer: 'yes',
        correct: true,
      );
    }
    memory.recordAnswer(
      skill: 'skill 0',
      prompt: 'again',
      answer: 'yes',
      correct: true,
    );
    memory.recordAnswer(
      skill: 'new skill',
      prompt: 'new question',
      answer: 'no',
      correct: false,
    );
    final reopened = StudyMemory.deserialize(memory.serialize());
    final skills = jsonDecode(reopened.serialize())['skills'] as Map;
    expect(skills, contains('skill 0'));
    expect(skills, isNot(contains('skill 1')));
    expect(skills, contains('new skill'));
  });

  test('older snapshots migrate without exercise descriptions or feedback', () {
    const old =
        '{"skills":{"verbs":{"correct":0,"wrong":1,"retries":0}},"recentEvidence":[{"skill":"verbs","question":"1234abcd","prompt":"Go?","answer":"goed","correct":false,"retry":false}],"seenKeys":["1234abcd"],"preferences":["short exercises"]}';
    final memory = StudyMemory.deserialize(old);
    expect(memory.toPrompt()['weakSkills'], contains('verbs'));
    expect(
      (memory.toPrompt()['recentEvidence'] as List).single['answer'],
      'goed',
    );
    expect(jsonDecode(memory.serialize())['seenKeys'], contains('1234abcd'));
  });

  test('dispose during pending check prevents deferred preparation', () async {
    final coach = DelayedCoach();
    final studio = StudioController(
      account: 'account',
      store: MemoryStore(),
      coach: coach,
      preferences: const StudioPreferences(),
      language: 'English',
    );
    final check = studio.checkConnection();
    final prepare = studio.prepareModel();
    studio.dispose();
    coach.checkResult.complete(ModelStatus.downloadable);
    await Future.wait([check, prepare]);
    expect(coach.preparations, 0);
  });
  test('skill evidence is distinct, isolated and survives serialization', () {
    final memory = StudyMemory();
    for (var i = 0; i < 12; i++) {
      memory.earnPracticeStar('star $i');
    }
    expect(memory.stars, 12);
    expect(memory.recordSkillDemonstration('addition', '2 + 3'), isTrue);
    expect(memory.recordSkillDemonstration('addition', '2 + 3'), isFalse);
    expect(memory.skillExamples('addition'), 1);
    expect(memory.hasLearned('addition'), isFalse);
    expect(memory.hasLearned('subtraction'), isFalse);
    final restored = StudyMemory.deserialize(memory.serialize());
    expect(restored.recordSkillDemonstration('addition', '2 + 3'), isFalse);
    expect(restored.recordSkillDemonstration('addition', '4 + 5'), isTrue);
    expect(restored.hasLearned('addition'), isTrue);
    expect(restored.skillExamples('subtraction'), 0);
    expect(
      StudyMemory.deserialize(restored.serialize()).hasLearned('addition'),
      isTrue,
    );
  });

  test('legacy skill evidence requires a matching verified star hash', () {
    final memory = StudyMemory();
    memory.earnPracticeStar('checked');
    memory.recordAnswer(
      skill: 'a',
      prompt: 'checked',
      answer: 'yes',
      correct: true,
      goal: (family: 'english_colors', mode: 'quiz'),
    );
    memory.recordAnswer(
      skill: 'a',
      prompt: 'unchecked',
      answer: 'yes',
      correct: true,
      goal: (family: 'english_colors', mode: 'quiz'),
    );
    final raw = jsonDecode(memory.serialize()) as Map<String, dynamic>;
    raw.remove('demonstratedSkills');
    final migrated = StudyMemory.deserialize(jsonEncode(raw));
    expect(migrated.skillExamples('english_colors'), 1);
    raw.remove('starActivities');
    expect(
      StudyMemory.deserialize(jsonEncode(raw)).skillExamples('english_colors'),
      0,
    );
  });
}
