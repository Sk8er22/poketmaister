import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/coach/board_practice_variety.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/presentation/lesson_practice/concept_labs.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/presentation/lesson_practice/scale_motion_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/word_pattern_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';
import 'package:poketmaister/presentation/studio/chat_practice_surface.dart';
import 'package:poketmaister/presentation/damas/damas_practice.dart';
import 'package:poketmaister/presentation/math_practice/math_practice.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';
import 'package:poketmaister/presentation/studio/subject_views.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_board.dart';
import 'package:poketmaister/presentation/studio/studio_chat.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/studio_page.dart';

import '../support/scripted_inference.dart';

class _Store extends Fake implements StudioStore {}

class _Coach extends Fake implements LocalCoach {}

class _HeldReply extends Fake implements InferenceClient {
  final first = Completer<String>();
  final started = Completer<void>();
  final prompts = <String>[];

  @override
  Future<ModelStatus> prepare() async => ModelStatus.ready;

  @override
  Future<String> generate(
    String prompt,
    Map<String, Object?> schema, {
    InferenceCancellation? cancellation,
  }) async {
    prompts.add(prompt);
    if (prompts.length == 1) {
      started.complete();
      return first.future;
    }
    return '{"reply":"Capture if you can.","move":"","practice":"show"}';
  }
}

ScriptedInference _suggestingCoach() {
  var reply = 0;
  return ScriptedInference((_, schema) {
    final properties = schema['properties']! as Map<String, Object?>;
    final move = properties['move']! as Map<String, Object?>;
    final choices = move['enum']! as List<String>;
    final choice = choices.skip(1).firstOrNull ?? '';
    return jsonEncode({
      'reply': 'Position advice ${++reply}: play $choice.',
      'move': choice,
      'practice': 'none',
    });
  });
}

Map<String, Object?> _novelQuiz(int n) => {
  'skill': 'speed from distance and time',
  'instruction': 'Compare the times of two moon rovers.',
  'questions': [
    {
      'prompt': 'Rover $n travels ${n * 7} km in $n hours. What is its speed?',
      'options': ['7 km/h', '14 km/h', '2 km/h'],
      'correctIndex': 0,
      'optionFeedback': [
        'Divide distance by time.',
        'You doubled the speed.',
        'Use hours as the divisor.',
      ],
    },
  ],
};

Map<String, dynamic> _requestData(String prompt) =>
    jsonDecode(prompt.substring(prompt.lastIndexOf('\n') + 1))
        as Map<String, dynamic>;

ScriptedInference _authoringCoach() {
  var n = 0;
  return ScriptedInference((prompt, schema) {
    n++;
    final fields = schema['properties'] as Map;
    if (fields.containsKey('targetMove')) {
      final setup = (_requestData(prompt)['legalSetups'] as List).first as Map;
      return jsonEncode({
        'skill': 'board tactics',
        'instruction': 'Find the target move.',
        ...setup,
      });
    }
    if (fields.containsKey('subject')) {
      return jsonEncode({
        'skill': 'sentence order',
        'instruction': 'Build this sentence.',
        for (final role in ['subject', 'verb', 'object', 'time'])
          role: (fields[role]['enum'] as List).first,
      });
    }
    if (fields.containsKey('choice')) {
      return jsonEncode({'choice': (fields['choice']['enum'] as List).first});
    }
    if (fields.containsKey('scenario')) {
      final scenario = (fields['scenario']['enum'] as List).first;
      final a = fields['a']['minimum'] ?? (2 + n % 7);
      final b = fields['b']['minimum'] ?? (2 + (n + 2) % 7);
      return jsonEncode({'scenario': scenario, 'a': a, 'b': b});
    }
    if (fields.containsKey('left')) {
      final operation = (fields['operation']['enum'] as List).first;
      return jsonEncode({
        'skill': operation,
        'instruction': 'Calculate the result.',
        'operation': operation,
        'left': operation == 'division' ? n * 4 : n,
        'right': 4,
      });
    }
    return jsonEncode(_novelQuiz(n));
  });
}

class _MemoryStore extends Fake implements StudioStore {
  final data = <String, String>{};
  @override
  Future<String?> loadStudyMemory(String account, KnowledgeTopic topic) async =>
      data['$account:${topic.name}'];
  @override
  Future<void> saveStudyMemory(
    String account,
    KnowledgeTopic topic,
    String json,
  ) async {
    data['$account:${topic.name}'] = json;
  }
}

class _SlowStudyStore extends _MemoryStore {
  final pending = Completer<void>();

  @override
  Future<void> saveStudyMemory(
    String account,
    KnowledgeTopic topic,
    String json,
  ) async {
    await pending.future;
    await super.saveStudyMemory(account, topic, json);
  }
}

void main() {
  test(
    'invalid custom quiz stays in Practice and reports the requested topic',
    () async {
      final model = ScriptedInference((_, schema) {
        if (!(schema['properties'] as Map).containsKey('correctAnswer')) {
          return '{}';
        }
        return jsonEncode({
          'prompt': 'Which word means a painting of a person?',
          'correctAnswer': 'portrait',
          'wrongAnswer': 'landscape',
          'explanation':
              'A portrait depicts a person. A landscape depicts scenery.',
        });
      });
      final studio = StudioController(
        account: 'test',
        store: _MemoryStore(),
        coach: LocalCoach(model, 'Chess'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(KnowledgeTopic.english);
      workspace.setLessonMode(KnowledgeTopic.english, false);
      await workspace.sendChat('new quiz on vocabulary');
      final round = workspace.lessonSession(KnowledgeTopic.english);
      expect(round.round, 0);
      expect(workspace.exerciseError, isNotNull);
      expect(workspace.screen, StudioScreen.board);
      expect(workspace.exerciseError, contains('vocabulary'));
      expect(model.prompts, hasLength(1));
      expect(
        workspace.lessonTutor(KnowledgeTopic.english).messages.last.text,
        workspace.exerciseError,
      );
    },
  );

  test(
    'standalone detours return to the exercise and assignments reset them',
    () async {
      final studio = StudioController(
        account: 'test',
        store: _MemoryStore(),
        coach: LocalCoach(_authoringCoach(), 'rules'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      for (final entry in {
        KnowledgeTopic.english: (
          CoachVisual.sentence,
          'Give me a new sentence',
        ),
        KnowledgeTopic.logic: (CoachVisual.pattern, 'Give me a new pattern'),
      }.entries) {
        final topic = entry.key;
        workspace.openSession(topic);
        final session = workspace.lessonSession(topic);
        final question = session.questions(topic, 'en').first;
        session.selectAnswer(question.correctIndex, correct: true);
        workspace.openStandaloneVisual(entry.value.$1);
        expect(
          workspace.canReturnToExercise(topic),
          isTrue,
          reason: topic.name,
        );
        expect(session.exploring, isTrue, reason: topic.name);
        workspace.returnToExercise(topic);
        expect(session.exploring, isFalse, reason: topic.name);
        expect(session.selected, question.correctIndex, reason: topic.name);
        expect(
          workspace.canReturnToExercise(topic),
          isFalse,
          reason: topic.name,
        );

        workspace.openStandaloneVisual(entry.value.$1);
        expect(
          workspace.canReturnToExercise(topic),
          isTrue,
          reason: topic.name,
        );
        await workspace.sendChat(entry.value.$2);
        expect(session.exploring, isTrue, reason: topic.name);
        expect(
          workspace.activeVisual(topic),
          entry.value.$1,
          reason: topic.name,
        );
        expect(
          workspace.canReturnToExercise(topic),
          isFalse,
          reason: topic.name,
        );
      }
    },
  );

  test('a new starter sentence uses fresh app-planned content', () async {
    var count = 0;
    final model = ScriptedInference(
      (_, _) => jsonEncode({
        'skill': 'word order',
        'instruction': 'Put the words in order.',
        'subject': ++count == 1 ? 'she' : 'he',
        'verb': count == 1 ? 'go' : 'climb',
        'object': count == 1 ? 'to_school' : 'hill',
        'time': count == 1 ? 'every_day' : 'yesterday',
      }),
    );
    final studio = StudioController(
      account: 'test',
      store: _MemoryStore(),
      coach: LocalCoach(model, 'Chess'),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    addTearDown(workspace.dispose);
    workspace.openSession(KnowledgeTopic.english);
    workspace.openStandaloneVisual(CoachVisual.sentence);
    await workspace.newExercise(KnowledgeTopic.english);
    final sentence = workspace
        .lessonSession(KnowledgeTopic.english)
        .lab
        .currentSentence;
    final answer = sentence.order.map((i) => sentence.chunks[i]).join(' ');
    expect(answer, isNot('She goes to school every day.'));
    expect(answer, isNotEmpty);
    expect(sentence.order.toSet(), hasLength(sentence.chunks.length));
    expect(model.prompts, isEmpty);
  });

  test(
    'starting the next quiz uses the latest answer while saving is pending',
    () async {
      final store = _SlowStudyStore();
      final model = _authoringCoach();
      final studio = StudioController(
        account: 'test',
        store: store,
        coach: LocalCoach(model, 'Chess'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(KnowledgeTopic.english);
      workspace.setLessonMode(KnowledgeTopic.english, false);
      await studio.prepareModel();
      workspace.recordLessonAnswer(KnowledgeTopic.english, (
        question: 'Last Monday, I ___ home.',
        selected: 'go',
        correct: false,
        explanation: 'Use went for a completed trip.',
      ));
      workspace.startNextRound(KnowledgeTopic.english);
      await Future<void>.delayed(Duration.zero);
      try {
        expect(workspace.lessonSession(KnowledgeTopic.english).round, 1);
        expect(workspace.generatingExercise(KnowledgeTopic.english), isFalse);
        final learning = (await studio.studyMemory(
          KnowledgeTopic.english,
        )).toPrompt();
        final evidence = learning['recentEvidence'] as List;
        expect(evidence.last['answer'], 'go');
        expect(evidence.last['correct'], isFalse);
        expect(model.prompts, isEmpty);
      } finally {
        store.pending.complete();
        await Future<void>.delayed(Duration.zero);
      }
    },
  );

  test('a structured exercise does not require device inference', () async {
    final model = ScriptedInference(
      (_, _) => throw TimeoutException('device timed out'),
    );
    final studio = StudioController(
      account: 'test',
      store: _MemoryStore(),
      coach: LocalCoach(model, 'Chess'),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    addTearDown(workspace.dispose);
    workspace.openSession(KnowledgeTopic.english);
    await studio.prepareModel();
    await workspace.newExercise(KnowledgeTopic.english);
    expect(model.prompts, isEmpty);
    expect(workspace.generatingExercise(KnowledgeTopic.english), isFalse);
    expect(workspace.exerciseError, isNull);
    expect(workspace.lessonSession(KnowledgeTopic.english).round, 1);
    expect(
      workspace
          .lessonSession(KnowledgeTopic.english)
          .questions(KnowledgeTopic.english, 'en'),
      isNotEmpty,
    );
  });

  test(
    'asking for another sentence after finishing a quiz opens the word tiles',
    () async {
      final model = _authoringCoach();
      final studio = StudioController(
        account: 'test',
        store: _MemoryStore(),
        coach: LocalCoach(model, 'Chess'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(KnowledgeTopic.english);
      workspace.setLessonMode(KnowledgeTopic.english, false);
      await studio.prepareModel();
      await workspace.sendChat('Give me a new sentence about cycling');
      expect(workspace.lessonSession(KnowledgeTopic.english).exploring, isTrue);
      expect(workspace.lessonSession(KnowledgeTopic.english).round, 1);
    },
  );
  testWidgets('unmatched tutor visuals leave the question across views', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1050, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var selection = 'forces';
    final inference = ScriptedInference(
      (_, _) => jsonEncode({
        'reply': 'Let’s compare the two directions.',
        'move': '',
        'practice': 'none',
        'visual': selection,
        'highlight': 'none',
      }),
    );
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Chess',
        topicContexts: const {
          KnowledgeTopic.physics: 'Motion, force, and heat',
        },
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    workspace.openSession(KnowledgeTopic.physics);
    await studio.prepareModel();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StudioPage(
            workspace: workspace,
            toggleTheme: () {},
            signOut: () async => true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final session = workspace.lessonSession(KnowledgeTopic.physics);
    final question = session.questions(KnowledgeTopic.physics, 'en').first;
    await workspace.sendChat('What is going on with this cart?');
    await tester.pumpAndSettle();
    expect(session.exploring, isFalse);
    expect(find.text(question.prompt), findsOneWidget);
    expect(find.byType(ForceLab), findsNothing);
    await tester.tap(find.byKey(const ValueKey('session-presentation')));
    await tester.pumpAndSettle();
    expect(find.text(question.prompt), findsOneWidget);
    expect(find.byType(ForceLab), findsNothing);
    selection = 'heatFlow';
    await workspace.sendChat('Can you give a related example?');
    await tester.pumpAndSettle();
    expect(session.exploring, isFalse);
    expect(workspace.questionVisual(KnowledgeTopic.physics), isNull);
    expect(find.byType(ForceLab), findsNothing);
    expect(find.byType(HeatFlowLab), findsNothing);
    expect(find.text(question.prompt), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  test(
    'typed English tile arrangements share the verdict and feedback with practice',
    () async {
      final model = _authoringCoach();
      final studio = StudioController(
        account: 'test',
        store: _MemoryStore(),
        coach: LocalCoach(model, 'Chess'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(KnowledgeTopic.english, focused: false);
      workspace.openStandaloneVisual(CoachVisual.sentence);
      final lab = workspace.lessonSession(KnowledgeTopic.english).lab;
      lab.useSentence((
        chunks: ['the old car', 'He', 'yesterday', 'drove'],
        order: [1, 3, 0, 2],
      ));
      await workspace.sendChat('He drove yesterday the old car');
      expect(lab.sentenceCorrect, isFalse);
      expect(
        workspace.lessonTutor(KnowledgeTopic.english).messages.last.text,
        contains('the old car'),
      );
      await workspace.sendChat('Yesterday, he drove the old car.');
      expect(lab.sentenceCorrect, isTrue);
      expect(lab.sentence, [2, 1, 3, 0]);
      workspace.navigate(StudioScreen.board);
      expect(
        workspace.lessonTutor(KnowledgeTopic.english).messages.last.text,
        contains('Yesterday'),
      );
      await workspace.sendChat('He drove the old car yesterday.');
      expect(lab.sentenceCorrect, isTrue);
      expect(lab.sentence, [1, 3, 0, 2]);
      expect(model.prompts, isEmpty);
    },
  );

  test(
    'typed missing article gives focused feedback without completing tiles',
    () async {
      final model = _authoringCoach();
      final studio = StudioController(
        account: 'test',
        store: _MemoryStore(),
        coach: LocalCoach(model, 'Chess'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(KnowledgeTopic.english, focused: false);
      workspace.openStandaloneVisual(CoachVisual.sentence);
      final lab = workspace.lessonSession(KnowledgeTopic.english).lab;
      lab.useSentence((
        chunks: ['the old car', 'He', 'yesterday', 'drove'],
        order: [1, 3, 0, 2],
      ));
      await workspace.sendChat('He drove the old car yesterday.');
      expect(lab.sentenceCorrect, isTrue);
      await workspace.sendChat('he drove old car yesterday');
      expect(lab.sentence, isEmpty);
      expect(lab.sentenceCorrect, isFalse);
      final messages = workspace.lessonTutor(KnowledgeTopic.english).messages;
      expect(
        messages.any((m) => m.user && m.text == 'he drove old car yesterday'),
        isTrue,
      );
      expect(messages.last.text, contains('the old car'));
      expect(lab.sentenceCorrect, isFalse);
      expect(lab.sentence, isEmpty);
      expect(model.prompts, isEmpty);
      await workspace.sendChat('Yesterday, he drove old car.');
      expect(
        workspace.lessonTutor(KnowledgeTopic.english).messages.last.text,
        contains('the old car'),
      );
      expect(lab.sentenceCorrect, isFalse);
      expect(model.prompts, isEmpty);
      lab.changeSentence(1, add: true);
      expect(lab.sentenceCorrect, isNull);
      await workspace.sendChat('He drove the old car yesterday.');
      expect(lab.sentenceCorrect, isTrue);
    },
  );

  test(
    'typed second valid option earns credit without terminal punctuation',
    () async {
      final model = _authoringCoach();
      final studio = StudioController(
        account: 'test',
        store: _MemoryStore(),
        coach: LocalCoach(model, 'Chess'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(KnowledgeTopic.english);
      workspace.setLessonMode(KnowledgeTopic.english, false);
      final session = workspace.lessonSession(KnowledgeTopic.english);
      session.useRound(const [
        LessonQuestion(
          'Which sentence places the time phrase correctly?',
          [
            'He drove the old car yesterday.',
            'He the old car yesterday.',
            'Yesterday, he drove the old car.',
          ],
          0,
          'The time phrase can come first or last.',
          correctIndices: [0, 2],
          optionFeedback: [
            'The time phrase comes last.',
            'The verb is missing.',
            'The time phrase comes first.',
          ],
        ),
      ]);
      await workspace.sendChat('Yesterday he drove the old car');
      expect(session.selected, 2);
      expect(session.score, 1);
      expect(
        workspace
            .lessonTutor(KnowledgeTopic.english)
            .messages
            .any((m) => m.text.contains('comes first')),
        isTrue,
      );
      expect(model.prompts, isEmpty);
    },
  );

  test('quiz evidence distinguishes sentences and keeps retries', () async {
    final studio = StudioController(
      account: 'test',
      store: _MemoryStore(),
      coach: _Coach(),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    addTearDown(workspace.dispose);
    workspace.openSession(KnowledgeTopic.english);
    workspace.setLessonMode(KnowledgeTopic.english, false);
    final session = workspace.lessonSession(KnowledgeTopic.english);
    session.useRound(const [
      LessonQuestion(
        'Choose the correct sentence.',
        ['She go home.', 'She goes home.', 'Today, she goes home.'],
        1,
        'correct',
        correctIndices: [1, 2],
      ),
      LessonQuestion(
        'Choose the correct sentence.',
        ['He drive.', 'He drives.', 'Today, he drives.'],
        1,
        'correct',
        correctIndices: [1, 2],
      ),
    ]);
    void answer(String selected, bool correct) =>
        workspace.recordLessonAnswer(KnowledgeTopic.english, (
          question: 'Choose the correct sentence.',
          selected: selected,
          correct: correct,
          explanation: 'Feedback',
        ));
    answer('She go home.', false);
    await Future<void>.delayed(Duration.zero);
    answer('She goes home.', true);
    await Future<void>.delayed(Duration.zero);
    session.next(newRound: false);
    answer('He drives.', true);
    await Future<void>.delayed(Duration.zero);
    final memory = (await studio.studyMemory(
      KnowledgeTopic.english,
    )).toPrompt();
    expect((memory['skills'] as Map)['english'], {
      'correct': 1,
      'wrong': 1,
      'retries': 1,
    });
    final evidence = memory['recentEvidence'] as List;
    expect(evidence[0]['prompt'], contains('She goes home.'));
    expect(evidence[0]['prompt'], contains('Today, she goes home.'));
    expect(evidence[1]['retry'], isTrue);
    expect(evidence[2]['retry'], isFalse);
    expect(evidence[2]['prompt'], contains('He drives.'));
  });

  test('typed English options grade and retry on the same quiz', () async {
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: _Coach(),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    addTearDown(workspace.dispose);
    workspace.openSession(KnowledgeTopic.english);
    workspace.setLessonMode(KnowledgeTopic.english, false);
    final session = workspace.lessonSession(KnowledgeTopic.english);
    final question = session.questions(KnowledgeTopic.english, 'en').first;
    await workspace.sendChat(question.options[2]);
    expect(session.selected, 2);
    expect(
      workspace.lessonTutor(KnowledgeTopic.english).messages.last.text,
      contains('requires a form of “be”'),
    );
    await workspace.sendChat(question.options[question.correctIndex]);
    expect(session.selected, question.correctIndex);
    expect(session.score, 0);
    expect(session.questionIndex, 0);
  });

  test(
    'offline English follow-ups use only the current checked attempt',
    () async {
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: _Coach(),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(KnowledgeTopic.english);
      workspace.setLessonMode(KnowledgeTopic.english, false);
      final session = workspace.lessonSession(KnowledgeTopic.english);
      final question = session.questions(KnowledgeTopic.english, 'en').first;
      session.selectAnswer(2, correct: false);
      const feedback = '“Going” needs a form of be; use goes for this routine.';
      workspace.recordLessonAnswer(KnowledgeTopic.english, (
        correct: false,
        question: question.prompt,
        selected: question.options[2],
        explanation: feedback,
      ));
      await workspace.sendChat('Why was my answer wrong?');
      expect(
        workspace.lessonTutor(KnowledgeTopic.english).messages.last.text,
        feedback,
      );
      session.next(newRound: false);
      await workspace.sendChat('Why was my answer wrong?');
      expect(
        workspace.lessonTutor(KnowledgeTopic.english).messages.last.text,
        isNot(feedback),
      );
    },
  );

  test(
    'explicit diagram requests work offline and keep the current quiz',
    () async {
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: _Coach(),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(KnowledgeTopic.physics);
      final session = workspace.lessonSession(KnowledgeTopic.physics);
      workspace.setLessonMode(KnowledgeTopic.physics, false);
      session.selectAnswer(0, correct: true);
      await workspace.sendChat('Show me a force diagram.');
      expect(
        workspace.activeVisual(KnowledgeTopic.physics),
        CoachVisual.forces,
      );
      final reply = workspace.lessonTutor(KnowledgeTopic.physics).messages.last;
      expect(reply.visual, CoachVisual.forces);
      expect(reply.text, contains('Opposing forces subtract'));
      await workspace.sendChat('Highlight the net force arrow.');
      final highlighted = workspace
          .lessonTutor(KnowledgeTopic.physics)
          .messages
          .last;
      expect(highlighted.highlight, CoachHighlight.netForce);
      expect(
        workspace.activeHighlight(KnowledgeTopic.physics),
        CoachHighlight.netForce,
      );
      expect(highlighted.text, contains('net force'));
      workspace.setLessonMode(KnowledgeTopic.physics, false);
      expect((session.selected, session.score), (0, 1));
    },
  );

  test(
    'an older model reply cannot replace a visual chosen while it was pending',
    () async {
      final inference = _HeldReply();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: LocalCoach(
          inference,
          'Chess',
          topicContexts: const {
            KnowledgeTopic.physics: 'Motion, force, and heat',
          },
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(KnowledgeTopic.physics);
      await studio.prepareModel();
      final question = workspace.sendChat(
        'How does the cart change direction?',
      );
      await inference.started.future;
      workspace.showVisual(
        CoachVisual.heatFlow,
        highlight: CoachHighlight.heatTransfer,
      );
      inference.first.complete(
        '{"reply":"Think about opposing forces.","visual":"forces","highlight":"leftForce"}',
      );
      await question;
      expect(
        workspace.activeVisual(KnowledgeTopic.physics),
        CoachVisual.heatFlow,
      );
      expect(
        workspace
            .lessonTutor(KnowledgeTopic.physics)
            .messages
            .any((message) => message.text == 'Think about opposing forces.'),
        isFalse,
      );
      expect(
        workspace.activeHighlight(KnowledgeTopic.physics),
        CoachHighlight.heatTransfer,
      );
    },
  );

  test(
    'both match tutors reconcile undo in the transcript and model context',
    () async {
      final inference = ScriptedInference(
        (_, _) =>
            '{"reply":"Use the current position.","move":"","practice":"none"}',
      );
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: LocalCoach(
          inference,
          'Chess',
          topicContexts: const {KnowledgeTopic.damas: 'Draughts'},
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
        practice: false,
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      await studio.prepareModel();

      workspace.openSession(KnowledgeTopic.chess);
      expect(studio.play('e4'), isTrue);
      studio.undo();
      expect(studio.match.history, isEmpty);
      expect(studio.matchChat.last.notice, ChatNotice.sessionUndo);
      await workspace.sendChat('What should I aim to do now?');
      expect(inference.prompts.last, contains('Undid e4'));

      workspace.openSession(KnowledgeTopic.damas);
      workspace.damas.againstComputer = false;
      final path = workspace.damas.legalMoves.first.notation;
      expect(workspace.damas.play(path), isTrue);
      workspace.damas.undo();
      expect(workspace.damas.playedPaths, isEmpty);
      expect(workspace.damasTutor.messages.last.notice, ChatNotice.sessionUndo);
      await workspace.sendChat('What should I aim to do now?');
      expect(inference.prompts.last, contains('Undid $path'));
      expect(inference.prompts.last, isNot(contains('Undid e4')));
    },
  );

  testWidgets(
    'Home opens a visible professor and activity for all seven tutors',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 790));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: StudioPage(
              workspace: workspace,
              toggleTheme: () {},
              signOut: () async => true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      const openings = <KnowledgeTopic, (String, String, Type)>{
        KnowledgeTopic.chess: ('Look at the position', 'Chaissy', StudioBoard),
        KnowledgeTopic.damas: (
          'Select a piece and look for a capture',
          'Daimy',
          DamasPractice,
        ),
        KnowledgeTopic.math: (
          'Try the problem on the card',
          'Maithy',
          MathPractice,
        ),
        KnowledgeTopic.english: (
          'Choose an answer on the card',
          'ClAIre',
          LessonPractice,
        ),
        KnowledgeTopic.logic: (
          'Choose an answer on the card',
          'BlAIse',
          LessonPractice,
        ),
        KnowledgeTopic.geography: (
          'Choose an answer on the card',
          'AtlAIs',
          LessonPractice,
        ),
        KnowledgeTopic.physics: (
          'Choose an answer on the card',
          'NovAI',
          LessonPractice,
        ),
      };

      final toggle = find.byKey(const ValueKey('session-presentation'));
      for (final entry in openings.entries) {
        final topic = entry.key;
        final (opening, name, activity) = entry.value;
        final launch = find.byKey(ValueKey('start-${topic.name}-session'));
        await Scrollable.ensureVisible(tester.element(launch), alignment: .55);
        await tester.pump();
        await tester.tap(launch);
        await tester.pumpAndSettle();
        expect(workspace.screen, StudioScreen.board, reason: topic.name);
        expect(find.text(name).hitTestable(), findsOneWidget);
        final voice = find.textContaining(opening);
        expect(voice.hitTestable(), findsOneWidget, reason: topic.name);
        expect(
          find.byKey(ValueKey('practice-${topic.name}-prompt')).hitTestable(),
          findsOneWidget,
        );
        expect(find.byType(activity), findsOneWidget);
        expect(
          find.byTooltip('Enable on-device AI').hitTestable(),
          findsWidgets,
        );
        expect(find.text('Chat'), findsNothing);
        expect(find.text('Practice'), findsNothing);

        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(workspace.screen, StudioScreen.chat);
        expect(voice.hitTestable(), findsOneWidget);
        final card = tester.widget<ChatPracticeSurface>(
          find.byType(ChatPracticeSurface),
        );
        expect(card.topic, topic);
        expect(tester.takeException(), isNull, reason: topic.name);

        if (topic == KnowledgeTopic.geography) {
          tester.view.viewInsets = const FakeViewPadding(bottom: 310);
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('geography-prompt')).hitTestable(),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
        }

        await tester.tap(find.byKey(const ValueKey('session-home')));
        await tester.pumpAndSettle();
        expect(workspace.screen, StudioScreen.home);
      }
      await tester.pumpWidget(const SizedBox());
      workspace.dispose();
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'a late Home lesson joins the already-open subject session once',
    () async {
      final inference = _HeldReply();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: LocalCoach(
          inference,
          'Chess',
          topicContexts: const {KnowledgeTopic.geography: 'Mapping skills'},
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      await studio.prepareModel();
      workspace.select(KnowledgeTopic.geography);
      const question = 'Why do seasons differ between hemispheres?';
      final pending = studio.sendHome(
        question,
        topic: KnowledgeTopic.geography,
      );
      await inference.started.future;
      workspace.openSession(KnowledgeTopic.geography);
      inference.first.complete(
        '{"reply":"Earth’s tilted axis changes the angle of sunlight."}',
      );
      await pending;
      workspace.navigate(StudioScreen.chat);
      final transcript = workspace
          .lessonTutor(KnowledgeTopic.geography)
          .messages;
      expect(transcript.where((item) => item.text == question), hasLength(1));
      expect(
        transcript.where((item) => item.text.contains('tilted axis')),
        hasLength(1),
      );
      expect(workspace.lessonTutor(KnowledgeTopic.physics).messages, isEmpty);
    },
  );
  testWidgets('all seven tutors select a registered A2UI component in chat', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(410, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: _Coach(),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StudioPage(
            workspace: workspace,
            toggleTheme: () {},
            signOut: () async => true,
          ),
        ),
      ),
    );

    const expected = {
      KnowledgeTopic.chess: ('Can we play chess?', StudioBoard),
      KnowledgeTopic.damas: ('Can we play Damas?', DamasBoard),
      KnowledgeTopic.math: ('Open a math practice card.', MathPractice),
      KnowledgeTopic.english: ('Open an English practice card.', SentenceLab),
      KnowledgeTopic.logic: ('Open a logic practice card.', PatternLab),
      KnowledgeTopic.geography: (
        'Open a geography practice card.',
        MapScaleLab,
      ),
      KnowledgeTopic.physics: ('Open a physics practice card.', MotionLab),
    };

    final components = <String>{};
    for (final entry in expected.entries) {
      workspace.select(entry.key);
      workspace.navigate(StudioScreen.chat);
      await workspace.sendChat(entry.value.$1);
      await tester.pumpAndSettle();

      final surface = tester.widget<ChatPracticeSurface>(
        find.byType(ChatPracticeSurface),
      );
      expect(surface.topic, entry.key);
      components.add(ChatPracticeSurface.componentFor(surface.topic));

      if (entry.key.usesLessonPractice) {
        workspace.setLessonMode(entry.key, true);
        workspace.openStandaloneVisual(CoachVisual.defaultFor(entry.key)!);
        await tester.pumpAndSettle();
      }
      expect(
        find.byType(entry.value.$2),
        findsOneWidget,
        reason: entry.key.name,
      );
      expect(tester.takeException(), isNull, reason: entry.key.name);
    }
    expect(components, hasLength(KnowledgeTopic.values.length));
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('quiz presents each choice once with no exploration toggle', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1080, 880));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        ScriptedInference((_, _) => '{"reply":"Try again"}'),
        'rules',
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    workspace.openSession(KnowledgeTopic.geography);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StudioPage(
            workspace: workspace,
            toggleTheme: () {},
            signOut: () async => true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final question = workspace
        .lessonSession(KnowledgeTopic.geography)
        .questions(KnowledgeTopic.geography, 'en')
        .first;
    final choice = question.options[question.correctIndex];
    expect(find.byKey(const ValueKey('lesson-explore-toggle')), findsNothing);
    expect(find.text(choice), findsOneWidget);
    final check = find.byKey(const ValueKey('lesson-check-answer'));
    expect(tester.widget<FilledButton>(check).onPressed, isNull);
    await tester.ensureVisible(find.text(choice));
    await tester.tap(find.text(choice));
    await tester.pumpAndSettle();
    expect(find.text(choice), findsOneWidget);
    expect(find.byKey(const ValueKey('lesson-explore-toggle')), findsNothing);
    expect(tester.widget<FilledButton>(check).onPressed, isNotNull);
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, choice), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets(
    'predictions follow the learner across views and reset on next question',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 880));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: LocalCoach(
          ScriptedInference((_, _) => '{"reply":"Try again"}'),
          'rules',
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: StudioPage(
              workspace: workspace,
              toggleTheme: () {},
              signOut: () async => true,
            ),
          ),
        ),
      );
      Future<void> tapVisible(Finder finder) async {
        await tester.ensureVisible(finder.first);
        await tester.pumpAndSettle();
        await tester.tap(finder.first);
        await tester.pumpAndSettle();
      }

      for (final topic in [
        KnowledgeTopic.english,
        KnowledgeTopic.logic,
        KnowledgeTopic.geography,
        KnowledgeTopic.physics,
      ]) {
        workspace.openSession(topic);
        await tester.pumpAndSettle();
        final session = workspace.lessonSession(topic);
        final question = session.questions(topic, 'en').first;
        expect(
          find.byKey(const ValueKey('lesson-question-exploration')),
          findsOneWidget,
        );
        await tapVisible(find.text(question.options[question.correctIndex]));
        expect(session.prediction, question.correctIndex, reason: topic.name);
        expect(session.selected, isNull, reason: topic.name);
        expect(session.score, 0, reason: topic.name);
        await tapVisible(find.byKey(const ValueKey('session-presentation')));
        expect(session.prediction, question.correctIndex, reason: topic.name);
        final expectedPrompt = topic == KnowledgeTopic.logic
            ? question.prompt.replaceFirst(
                '…',
                question.options[question.correctIndex],
              )
            : question.prompt;
        expect(find.text(expectedPrompt), findsOneWidget, reason: topic.name);
        expect(session.questions(topic, 'en').first, same(question));
        await tapVisible(find.byKey(const ValueKey('lesson-check-answer')));
        expect(session.selected, question.correctIndex, reason: topic.name);
        expect(session.score, 1, reason: topic.name);
        await tapVisible(find.text('Next question'));
        expect(session.prediction, isNull, reason: topic.name);
        expect(session.selected, isNull, reason: topic.name);
        expect(session.questionIndex, 1, reason: topic.name);
      }
      await tester.pumpWidget(const SizedBox());
      workspace.dispose();
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets('Geography carries answers and drafts between views', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1080, 880));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final inference = ScriptedInference(
      (_, _) =>
          '{"reply":"Use a scale bar to compare measurements.","practice":"none"}',
    );
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Chess',
        topicContexts: const {KnowledgeTopic.geography: 'Map scales'},
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    workspace.select(KnowledgeTopic.geography);
    workspace.navigate(StudioScreen.board);
    await studio.prepareModel();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StudioPage(
            workspace: workspace,
            toggleTheme: () {},
            signOut: () async => true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tapText(String value) async {
      final target = find.text(value).first;
      await Scrollable.ensureVisible(tester.element(target), alignment: .5);
      await tester.pump();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    const oceanExplanation =
        'The Indian Ocean lies between eastern Africa and western Australia.';
    await tapText('Indian Ocean');
    await tapText('Check answer');
    expect(find.text(oceanExplanation), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('practice-geography-prompt')),
      'How does this apply to a navigation app?',
    );
    await tapText('Conversation');
    expect(find.text(oceanExplanation), findsOneWidget);
    final composer = find.byKey(const ValueKey('geography-prompt'));
    expect(
      tester.widget<TextField>(composer).controller!.text,
      'How does this apply to a navigation app?',
    );
    await tapText('Next question');
    expect(workspace.lessonSession(KnowledgeTopic.geography).questionIndex, 1);
    await tapText('Kyoto');
    await tapText('Check answer');
    expect(
      find.text(
        'Tokyo is Japan’s capital; Kyoto and Osaka are other Japanese cities.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('lesson-question-exploration')),
      findsOneWidget,
    );
    await tester.binding.setSurfaceSize(const Size(430, 830));
    await tester.pumpAndSettle();
    workspace.navigate(StudioScreen.board);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('lesson-question-exploration')),
      findsOneWidget,
    );
    expect(workspace.lessonSession(KnowledgeTopic.geography).selected, 0);
    expect(find.text('Next question'), findsOneWidget);
    workspace.openStandaloneVisual(CoachVisual.mapScale);
    await tester.pumpAndSettle();
    expect(workspace.lessonSession(KnowledgeTopic.geography).selected, 0);
    expect(find.text('Next question'), findsOneWidget);
    expect(tester.takeException(), isNull);

    workspace.select(KnowledgeTopic.physics);
    expect(workspace.lessonTutor(KnowledgeTopic.physics).messages, isEmpty);
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  test(
    'a late lesson reply is identified after the learner changes activities',
    () async {
      final inference = _HeldReply();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: LocalCoach(
          inference,
          'Chess',
          topicContexts: const {KnowledgeTopic.geography: 'Map scales'},
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      await studio.prepareModel();
      workspace.select(KnowledgeTopic.geography);
      workspace.navigate(StudioScreen.board);

      final request = workspace.sendChat('Can you give me a hint?');
      await inference.started.future;
      workspace.setLessonMode(KnowledgeTopic.geography, true);
      inference.first.complete(
        '{"reply":"Think about the position of the two continents."}',
      );
      await request;

      final tutor = workspace.lessonTutor(KnowledgeTopic.geography);
      expect(
        tutor.messages.any(
          (message) =>
              message.text == 'Think about the position of the two continents.',
        ),
        isFalse,
      );
      expect(
        workspace.lessonSession(KnowledgeTopic.geography).exploring,
        isTrue,
      );
    },
  );

  testWidgets('named practice opens the right live card from another chat', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(850, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: _Coach(),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    )..practice = false;
    expect(studio.play('e4'), isTrue);
    final workspace = KnowledgeStudio(studio);
    final damas = workspace.damas..againstComputer = false;
    workspace.navigate(StudioScreen.chat);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StudioPage(
            workspace: workspace,
            toggleTheme: () {},
            signOut: () async => true,
          ),
        ),
      ),
    );

    Future<void> send(String composer, String message) async {
      await tester.enterText(find.byKey(ValueKey(composer)), message);
      await tester.tap(find.byTooltip('Send message'));
      await tester.pumpAndSettle();
    }

    await send('match-prompt', 'Could we play Damas in this chat?');
    expect(workspace.topic, KnowledgeTopic.damas);
    expect(find.byType(DamasBoard), findsOneWidget);
    expect(find.byType(StudioBoard), findsNothing);
    expect(studio.matchChat.single.notice, ChatNotice.sessionOpening);
    final move = damas.legalMoves.first;
    await tester.tap(find.bySemanticsLabel(RegExp('^${move.path.first},')));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(RegExp('^${move.path.last},')));
    await tester.pumpAndSettle();
    expect(damas.playedPaths, [move.notation]);

    await send(
      'damas-prompt',
      'Maithy, abre el ejercicio de matemáticas aquí.',
    );
    expect(workspace.topic, KnowledgeTopic.math);
    expect(find.byType(MathPractice), findsOneWidget);
    expect(
      workspace.damasTutor.messages
          .where((item) => item.user)
          .map((item) => item.text),
      ['Could we play Damas in this chat?', 'Played ${move.notation}.'],
    );

    await send('math-prompt', 'Can we play chess here?');
    expect(workspace.topic, KnowledgeTopic.chess);
    expect(find.byType(StudioBoard), findsOneWidget);
    expect(studio.match.history.single.san, 'e4');

    await send('match-prompt', 'Show the Damas board.');
    expect(find.byType(DamasBoard), findsOneWidget);
    expect(damas.playedPaths, [move.notation]);
    expect(
      workspace.damasTutor.messages
          .where((item) => item.user)
          .map((item) => item.text),
      [
        'Could we play Damas in this chat?',
        'Played ${move.notation}.',
        'Show the Damas board.',
      ],
    );

    await send('damas-prompt', 'Switch to Physics.');
    expect(workspace.topic, KnowledgeTopic.physics);
    expect(find.byType(LessonPractice), findsOneWidget);
    expect(
      workspace
          .lessonTutor(KnowledgeTopic.physics)
          .messages
          .where((item) => item.user)
          .single
          .text,
      'Switch to Physics.',
    );
    expect(damas.playedPaths, [move.notation]);
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  test(
    'mixed practice waits for the destination reply and uses its context',
    () async {
      final inference = _HeldReply();
      final studio = StudioController(
        account: 'test',
        store: _Store(),
        coach: LocalCoach(
          inference,
          'Chess rules',
          topicContexts: {KnowledgeTopic.damas: 'Damas rules'},
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      await studio.prepareModel();
      workspace.select(KnowledgeTopic.damas);
      workspace.navigate(StudioScreen.chat);
      final first = workspace.sendChat('How does a dama move?');
      await inference.started.future;

      workspace.select(KnowledgeTopic.chess);
      workspace.navigate(StudioScreen.chat);
      final second = workspace.sendChat(
        'Show the Damas board and explain forced captures.',
      );
      expect(workspace.topic, KnowledgeTopic.damas);
      expect(inference.prompts, hasLength(1));
      await workspace.sendChat('Can we play Damas here?');
      expect(
        workspace.damasTutor.messages.any((item) => item.practiceCard),
        isTrue,
      );
      expect(inference.prompts, hasLength(1));
      inference.first.complete(
        '{"reply":"A dama moves diagonally.","move":"","practice":"none"}',
      );
      await Future.wait([first, second]);
      expect(inference.prompts, hasLength(2));
      expect(inference.prompts.last, contains('Damas rules'));
      expect(inference.prompts.last, contains('"game":"Spanish draughts"'));
      expect(inference.prompts.last, contains('How does a dama move?'));
      expect(inference.prompts.last, isNot(contains('Chess rules')));
      expect(studio.matchChat.single.notice, ChatNotice.sessionOpening);
    },
  );

  testWidgets('Chess opens a live A2UI chat board without a model', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: _Coach(),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    )..practice = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: AnimatedBuilder(
            animation: studio,
            builder: (context, _) => StudioChat(studio: studio),
          ),
        ),
      ),
    );
    expect(find.byType(StudioBoard), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('match-prompt')),
      'Show me a playable board',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(find.byType(StudioBoard), findsOneWidget);
    expect(studio.matchChat, hasLength(2));
    expect(
      studio.matchChat.any((item) => item.notice == ChatNotice.needsModel),
      isFalse,
    );
    final board = find.byType(StudioBoard);
    final rect = tester.getRect(board);
    final left = rect.left + 8;
    final top = rect.top + 8;
    final cell = (rect.width - 16) / 8;
    await tester.tapAt(Offset(left + cell * 4.5, top + cell * 6.5));
    await tester.pump();
    await tester.tapAt(Offset(left + cell * 4.5, top + cell * 4.5));
    await tester.pumpAndSettle();
    expect(studio.match.history.last.uci, 'e2e4');
    expect(find.text('Black to move'), findsOneWidget);
    await tester.tap(find.byTooltip('Flip board'));
    await tester.pumpAndSettle();
    expect(studio.flipped, isTrue);
    await tester.tap(find.byTooltip('Undo move'));
    await tester.pumpAndSettle();
    expect(studio.match.history, isEmpty);
    expect(find.text('White to move'), findsOneWidget);
    await tester.tap(find.byTooltip('New game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play the practice engine'));
    await tester.pumpAndSettle();
    expect(studio.practice, isTrue);
    expect(find.text('Show me a playable board'), findsOneWidget);
    expect(find.text('A new match has started.'), findsOneWidget);
    await tester.tap(find.byTooltip('Add practice to chat'));
    await tester.pumpAndSettle();
    expect(find.byType(StudioBoard), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    studio.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));
  testWidgets('Damas card stays playable after a mixed request fails', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final inference = ScriptedInference(
      (_, _) => throw StateError('Model declined'),
    );
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Chess rules',
        topicContexts: {KnowledgeTopic.damas: 'Damas rules'},
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final game = DamasController()..againstComputer = false;
    final tutor = SubjectTutor(
      topic: KnowledgeTopic.damas,
      studio: studio,
      damas: game,
      revision: () => game.revision,
      context: () => game.coachContext,
    );
    game.addListener(tutor.positionChanged);
    await studio.prepareModel();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: AnimatedBuilder(
            animation: Listenable.merge([game, tutor]),
            builder: (context, _) => SubjectChat(tutor: tutor, damas: game),
          ),
        ),
      ),
    );
    await tester.enterText(
      find.byKey(const ValueKey('damas-prompt')),
      'Which capture is required? Show the board here.',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(find.byType(DamasBoard), findsOneWidget);
    expect(inference.prompts, hasLength(1));
    expect(
      tutor.messages.where((message) => message.practiceCard),
      hasLength(1),
    );
    expect(tutor.messages.last.notice, ChatNotice.unavailable);
    final move = game.legalMoves.first;
    await tester.tap(find.bySemanticsLabel(RegExp('^${move.path.first},')));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(RegExp('^${move.path.last},')));
    await tester.pumpAndSettle();
    expect(game.revision, 1);
    expect(find.text('Black to move'), findsOneWidget);
    await tester.ensureVisible(find.text('Undo'));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(game.playedPaths, isEmpty);
    expect(find.text('White to move'), findsOneWidget);
    await tester.ensureVisible(find.text('Computer'));
    await tester.tap(find.text('Computer'));
    await tester.pumpAndSettle();
    expect(game.againstComputer, isTrue);
    expect(game.play(move.notation), isTrue);
    await tester.pumpAndSettle();
    expect(game.playedPaths, hasLength(2));
    await tester.ensureVisible(find.text('New game'));
    await tester.tap(find.text('New game'));
    await tester.pumpAndSettle();
    expect(game.playedPaths, isEmpty);
    expect(find.text('A new match has started.'), findsOneWidget);
    expect(find.byType(DamasBoard), findsOneWidget);
    await tutor.send('How can I develop my pieces?');
    expect(inference.prompts.last, contains('"recentChat":[]'));
    expect(
      inference.prompts.last,
      isNot(contains('Which capture is required?')),
    );
    await tester.pumpWidget(const SizedBox());
    game.removeListener(tutor.positionChanged);
    tutor.dispose();
    game.dispose();
    studio.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  test(
    'exercise commands respect explicit subjects and leave questions alone',
    () {
      const current = KnowledgeTopic.math;
      for (final command in [
        'Generate an English exercise.',
        'Can you create a new exercise in English?',
        'Dame otro ejercicio de inglés.',
        'New English exercise',
      ]) {
        expect(
          LocalCoach.newExerciseTopic(command, current),
          KnowledgeTopic.english,
          reason: command,
        );
      }
      for (final topic in KnowledgeTopic.values) {
        for (final request in [
          'put a practice question',
          'ask me a practice question',
          'Can I try a practice question?',
          'a practice question please',
          'Dame una pregunta de práctica',
        ]) {
          expect(
            LocalCoach.newExerciseTopic(request, topic),
            topic,
            reason: request,
          );
        }
        expect(
          LocalCoach.newExerciseTopic('Explain this practice question', topic),
          isNull,
        );
      }
      expect(
        LocalCoach.newExerciseTopic('Why is my English answer wrong?', current),
        isNull,
      );
      expect(
        LocalCoach.newExerciseTopic('Explain the next question', current),
        isNull,
      );
    },
  );

  test('repeated speed practice produces fresh verified exercises', () async {
    String? repeatedChoice;
    final inference = ScriptedInference((_, schema) {
      final fields = schema['properties'] as Map;
      final options = fields['choice']['enum'] as List;
      repeatedChoice ??= options.first as String;
      return jsonEncode({'choice': repeatedChoice});
    });
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Chess rules',
        topicContexts: const {KnowledgeTopic.physics: 'Speed and motion'},
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    addTearDown(workspace.dispose);
    workspace.openSession(KnowledgeTopic.physics);
    await studio.prepareModel();
    await workspace.sendChat('new quiz on speed');
    final lesson = workspace.lessonSession(KnowledgeTopic.physics);
    final firstPrompt = lesson
        .questions(KnowledgeTopic.physics, 'en')
        .first
        .prompt;
    expect(lesson.round, 1);
    await workspace.sendChat('new quiz on speed');
    expect(
      lesson.questions(KnowledgeTopic.physics, 'en').first.prompt,
      isNot(firstPrompt),
    );
    expect(lesson.round, 2);
    expect(inference.prompts, isEmpty);
    final set = lesson.questions(KnowledgeTopic.physics, 'en');
    expect(set, hasLength(3));
    final next = set.first;
    expect(next.prompt.toLowerCase(), matches(r'speed|kilometres per hour'));
    final quantities = RegExp(
      r'\d+',
    ).allMatches(next.prompt).map((m) => int.parse(m.group(0)!)).toList();
    expect(quantities, hasLength(2));
    expect(
      next.options[next.correctIndex],
      '${quantities[0] ~/ quantities[1]} km/h',
    );
  });

  testWidgets(
    'a missed quiz answer in Chat opens a targeted main exercise and both views retain its answer',
    (tester) async {
      const subject = KnowledgeTopic.english;
      final studio = StudioController(
        account: 'sync-test',
        store: _MemoryStore(),
        coach: LocalCoach(
          ScriptedInference((_, _) => '{}', result: ModelStatus.unavailable),
          'rules',
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio)
        ..openSession(subject, focused: false);
      workspace.setLessonMode(subject, false);
      await tester.binding.setSurfaceSize(const Size(1100, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: StudioPage(
              workspace: workspace,
              toggleTheme: () {},
              signOut: () async => true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final card = find.byType(LessonPractice);
      Finder choice(String text) =>
          find.descendant(of: card, matching: find.text(text));
      await tester.ensureVisible(choice('She go to school every day.'));
      await tester.tap(choice('She go to school every day.'));
      await tester.pumpAndSettle();
      final check = find.byKey(const ValueKey('lesson-check-answer'));
      await tester.ensureVisible(check);
      await tester.tap(check);
      await tester.pumpAndSettle();
      expect(find.text('Practise this mistake'), findsOneWidget);
      await tester.tap(find.text('Practise this mistake'));
      await tester.pumpAndSettle();
      final session = workspace.lessonSession(subject);
      final followup = session.questions(subject, 'en').single;
      final accepted = followup.options[followup.correctIndex];
      expect(studio.screen, StudioScreen.board);
      expect(accepted, isNot('She goes to school every day.'));
      expect(followup.explanation.toLowerCase(), contains('subject'));
      expect(choice(accepted), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('session-presentation')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(choice(accepted));
      await tester.tap(choice(accepted));
      await tester.pumpAndSettle();
      final followupCheck = find.byKey(const ValueKey('lesson-check-answer'));
      await Scrollable.ensureVisible(
        tester.element(followupCheck),
        alignment: .3,
      );
      await tester.pumpAndSettle();
      await tester.tap(followupCheck);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('session-presentation')));
      await tester.pumpAndSettle();
      expect(session.selected, followup.correctIndex);
      expect(
        find.descendant(of: card, matching: find.text('Quiz complete')),
        findsOneWidget,
      );
      expect(
        workspace
            .lessonTutor(subject)
            .messages
            .any((m) => m.text.contains('independently')),
        isTrue,
      );
      await tester.pumpWidget(const SizedBox());
      workspace.dispose();
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  test(
    'practice requests install the discussed question and reveal it again',
    () async {
      const topic = KnowledgeTopic.english;
      const examples =
          'Here are a few more examples: **Dog** - **Dogs**, '
          '**Cat** - **Cats**. Do you want more examples or want to try a practice question?';
      final studio = StudioController(
        account: 'test',
        store: _MemoryStore(),
        coach: LocalCoach(
          _authoringCoach(),
          'Chess',
          topicContexts: const {topic: 'English'},
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      await studio.prepareModel();
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(topic);
      final tutor = workspace.lessonTutor(topic);
      final session = workspace.lessonSession(topic);
      await workspace.sendChat('new quiz');
      final old = session.questions(topic, 'en').single;
      tutor.addPracticeMessages(const [
        StudioMessage(user: true, text: 'Give me more examples'),
        StudioMessage(text: examples),
      ]);
      await workspace.sendChat('put a practice question');
      expect(workspace.exerciseVersion, 2, reason: tutor.messages.last.text);
      final question = session.questions(topic, 'en').single;
      expect(question.options, isNot(old.options));
      expect(question.prompt.toLowerCase(), contains('plural'));
      expect(tutor.messages.last.text, contains(question.prompt));
      expect(tutor.messages.last.practiceCard, isTrue);
      expect(session.exploring, isFalse);
      workspace.navigate(StudioScreen.chat);
      await workspace.sendChat('where is the question');
      expect(workspace.exerciseVersion, 2);
      expect(tutor.messages.last.text, contains(question.prompt));
      expect(tutor.messages.last.practiceCard, isTrue);
      expect(session.questions(topic, 'en').single.options, question.options);
      final recentPrompts = [question.prompt];
      tutor.addPracticeMessages(const [StudioMessage(text: examples)]);
      for (var i = 0; i < 13; i++) {
        await workspace.sendChat(
          i == 0 ? 'Yes please' : 'Put a practice question',
        );
        expect(
          workspace.exerciseVersion,
          3 + i,
          reason: tutor.messages.last.text,
        );
        final next = session.questions(topic, 'en').single.prompt;
        expect(next, contains('plural'));
        expect(recentPrompts.reversed.take(5), isNot(contains(next)));
        recentPrompts.add(next);
      }
    },
  );

  test(
    'a topical set follows the current discussion outside the built-in curriculum',
    () async {
      const topic = KnowledgeTopic.geography;
      final model = ScriptedInference((prompt, schema) {
        expect(prompt, contains('volcanoes'));
        expect(prompt, isNot(contains('old directions question')));
        return jsonEncode({
          'statement1': 'Volcanoes release molten rock called lava.',
          'statement2': 'Volcanoes can produce a cloud of ash.',
          'statement3': 'Some volcanoes have a summit crater.',
        });
      });
      final workspace = KnowledgeStudio(
        StudioController(
          account: 'custom',
          store: _MemoryStore(),
          coach: LocalCoach(model, ''),
          preferences: const StudioPreferences(live: false),
          language: 'English',
        ),
      )..openSession(topic, focused: false);
      addTearDown(workspace.dispose);
      workspace.lessonTutor(topic).addPracticeMessages(const [
        StudioMessage(text: 'old directions question'),
        StudioMessage(user: true, text: 'Could you explain volcanoes?'),
        StudioMessage(text: 'A volcano is an opening in the crust.'),
      ]);
      await workspace.sendChat('quiz me on the topic we just discussed');
      expect(workspace.screen, StudioScreen.board);
      final session = workspace.lessonSession(topic);
      expect(session.exploring, isFalse);
      final set = session.questions(topic, 'en');
      expect(set, hasLength(3));
      expect(
        set.every((q) => q.prompt.toLowerCase().contains('volcanoes')),
        isTrue,
      );
      expect(
        workspace.lessonTutor(topic).messages.last.text,
        contains(set.first.prompt),
      );
      await workspace.sendChat(set.first.options[set.first.correctIndex]);
      expect(session.score, 1);
      await workspace.sendChat('next question');
      expect(session.questionIndex, 1);
      expect(model.prompts, hasLength(1));
    },
  );
  test(
    'the app owns grammar progression and the tutor answers about the visible step',
    () async {
      final model = ScriptedInference(
        (_, schema) => jsonEncode({
          'reply': 'Look at the time phrase in the displayed sentence.',
          'move': '',
          'showPractice': false,
          'visual': 'none',
          'highlight': 'none',
        }),
      );
      final controller = StudioController(
        account: 'steps-test',
        store: _MemoryStore(),
        coach: LocalCoach(
          model,
          '',
          topicContexts: const {
            KnowledgeTopic.english: 'English grammar tutor',
          },
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(controller)
        ..openSession(KnowledgeTopic.english);
      addTearDown(workspace.dispose);
      await workspace.sendChat('give me three exercises about simple past');
      final session = workspace.lessonSession(KnowledgeTopic.english);
      final questions = session.questions(KnowledgeTopic.english, 'en');
      expect(model.prompts, isEmpty);
      expect(questions, hasLength(3));
      final current = questions.first;
      await workspace.sendChat('help me with this step');
      expect(
        workspace.lessonTutor(KnowledgeTopic.english).messages.last.text,
        current.hint,
      );
      expect(session.selected, isNull);
      await workspace.sendChat('What does the time phrase mean here?');
      final last = workspace.lessonTutor(KnowledgeTopic.english).messages.last;
      expect(
        model.prompts,
        hasLength(1),
        reason: '${controller.connection} ${last.notice} ${last.text}',
      );
      final context = _requestData(model.prompts.single)['position'] as Map;
      expect(context['currentQuestion']['prompt'], current.prompt);
      expect(context['currentQuestion']['verifiedHint'], current.hint);
      expect(
        workspace.lessonTutor(KnowledgeTopic.english).messages.last.text,
        contains('time phrase'),
      );
      expect(session.questionIndex, 0);
      expect(session.score, 0);
      await workspace.sendChat(current.options[current.correctIndex]);
      await workspace.sendChat('next question');
      expect(session.questionIndex, 1);
      expect(session.score, 1);
      expect(session.questions(KnowledgeTopic.english, 'en'), questions);
    },
  );
  testWidgets(
    'sidebar replaces completed article quiz with fresh topical sets',
    (tester) async {
      const topic = KnowledgeTopic.english;
      final studio = StudioController(
        account: 'topic-switch',
        store: _MemoryStore(),
        coach: LocalCoach(
          ScriptedInference((_, _) => '{}', result: ModelStatus.unavailable),
          'English',
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio)..openSession(topic);
      await workspace.sendChat('new question about articles');
      final session = workspace.lessonSession(topic);
      final article = session.questions(topic, 'en').first;
      await workspace.sendChat(article.options[article.correctIndex]);
      await tester.binding.setSurfaceSize(const Size(1240, 860));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: StudioPage(
              workspace: workspace,
              toggleTheme: () {},
              signOut: () async => true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final priorAnswers = <String>{};
      for (final request in [
        'and now an exercise about past tense',
        'no, give me a nex exercise about past tenses',
      ]) {
        await tester.enterText(
          find.byKey(const ValueKey('practice-english-prompt')),
          request,
        );
        await tester.tap(find.byTooltip('Send message'));
        await tester.pumpAndSettle();
        final items = session.questions(topic, 'en');
        expect(items, hasLength(3), reason: request);
        expect(session.questionIndex, 0);
        expect(session.selected, isNull);
        expect(
          items.map((q) => q.prompt).toSet(),
          hasLength(3),
          reason: 'Recognize, complete, and transform the target structure',
        );
        final answers = items.map((q) => q.options[q.correctIndex]).toSet();
        expect(answers, hasLength(3));
        for (final answer in answers) {
          final q = items.firstWhere(
            (q) => q.options[q.correctIndex] == answer,
          );
          expect(
            '${q.prompt} $answer'.toLowerCase(),
            matches(r'yesterday|last week'),
          );
          expect(
            priorAnswers.add('${q.prompt}|$answer'),
            isTrue,
            reason: answer,
          );
        }
        expect(
          find
              .descendant(
                of: find.byType(LessonPractice),
                matching: find.text(items.first.prompt),
              )
              .hitTestable(),
          findsOneWidget,
        );
        await workspace.sendChat(items.first.options[items.first.correctIndex]);
        await workspace.sendChat('next question');
        await tester.pumpAndSettle();
        expect(session.questionIndex, 1);
        expect(
          find
              .descendant(
                of: find.byType(LessonPractice),
                matching: find.text(items[1].options[items[1].correctIndex]),
              )
              .hitTestable(),
          findsOneWidget,
        );
      }
      await workspace.newExercise(topic);
      final next = session.questions(topic, 'en');
      expect(next, hasLength(3));
      for (final question in next) {
        final answer = question.options[question.correctIndex];
        expect(
          '${question.prompt} $answer'.toLowerCase(),
          matches(r'yesterday|last week'),
        );
        expect(priorAnswers, isNot(contains('${question.prompt}|$answer')));
      }
      await tester.pumpWidget(const SizedBox());
      workspace.dispose();
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets('New exercise is labeled and playable in the main window', (
    tester,
  ) async {
    final studio = StudioController(
      account: 'test',
      store: _MemoryStore(),
      coach: LocalCoach(
        _authoringCoach(),
        'Chess rules',
        topicContexts: const {
          KnowledgeTopic.physics: 'Physics',
          KnowledgeTopic.english: 'English',
        },
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    await studio.prepareModel();
    final workspace = KnowledgeStudio(studio);
    workspace.openSession(KnowledgeTopic.physics, focused: false);
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StudioPage(
            workspace: workspace,
            toggleTheme: () {},
            signOut: () async => true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('new-exercise'));
    expect(
      find
          .descendant(of: button, matching: find.text('New exercise'))
          .hitTestable(),
      findsOneWidget,
    );
    await tester.tap(button);
    await tester.pumpAndSettle();
    final lesson = workspace.lessonSession(KnowledgeTopic.physics);
    final question = lesson.questions(KnowledgeTopic.physics, 'en').first;
    expect(studio.screen, StudioScreen.board);
    expect(
      find
          .descendant(
            of: find.byType(LessonPractice),
            matching: find.text(question.prompt),
          )
          .hitTestable(),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('session-presentation')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('physics-prompt')),
      'Give me another exercise',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(lesson.round, 2);
    expect(studio.screen, StudioScreen.board);
    expect(
      find
          .descendant(
            of: find.byType(LessonPractice),
            matching: find.text(
              lesson.questions(KnowledgeTopic.physics, 'en').first.prompt,
            ),
          )
          .hitTestable(),
      findsOneWidget,
    );
    final completed = lesson.questions(KnowledgeTopic.physics, 'en').single;
    final answer = find.widgetWithText(
      OutlinedButton,
      completed.options[completed.correctIndex],
    );
    await tester.ensureVisible(answer);
    await tester.tap(answer);
    await tester.pumpAndSettle();
    final check = find.byKey(const ValueKey('lesson-check-answer'));
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pumpAndSettle();
    final restart = find.widgetWithText(FilledButton, 'Start next quiz');
    await tester.ensureVisible(restart);
    await tester.tap(restart);
    await tester.pumpAndSettle();
    final next = lesson.questions(KnowledgeTopic.physics, 'en').single;
    expect(next.prompt, isNot(completed.prompt));
    expect(lesson.selected, isNull);
    expect(lesson.round, 3);
    expect(
      find
          .descendant(
            of: find.byType(LessonPractice),
            matching: find.text(next.prompt),
          )
          .hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  });

  testWidgets('Home chat opens the requested subject exercise in practice', (
    tester,
  ) async {
    final studio = StudioController(
      account: 'test',
      store: _MemoryStore(),
      coach: LocalCoach(
        _authoringCoach(),
        'Chess rules',
        topicContexts: const {
          KnowledgeTopic.physics: 'Physics',
          KnowledgeTopic.english: 'English',
        },
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    await studio.prepareModel();
    final workspace = KnowledgeStudio(studio);
    await tester.binding.setSurfaceSize(const Size(1100, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StudioPage(
            workspace: workspace,
            toggleTheme: () {},
            signOut: () async => true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('home-prompt')),
      'Give me a new English exercise',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(studio.screen, StudioScreen.board);
    expect(workspace.topic, KnowledgeTopic.english);
    expect(find.byType(LessonPractice), findsOneWidget);
    expect(workspace.lessonSession(KnowledgeTopic.english).round, 1);
    await tester.tap(find.byKey(const ValueKey('session-home')));
    await tester.pumpAndSettle();
    final homeButton = find.widgetWithText(FilledButton, 'New exercise');
    await tester.tap(homeButton);
    await tester.pumpAndSettle();
    expect(studio.screen, StudioScreen.board);
    expect(workspace.lessonSession(KnowledgeTopic.english).round, 2);
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  });

  test(
    'the tutor can start a fresh exercise through the conversation',
    () async {
      final inference = _authoringCoach();
      final studio = StudioController(
        account: 'test',
        store: _MemoryStore(),
        coach: LocalCoach(
          inference,
          'Chess rules',
          topicContexts: const {KnowledgeTopic.physics: 'Forces and motion'},
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      addTearDown(workspace.dispose);
      workspace.openSession(KnowledgeTopic.physics);
      await studio.prepareModel();
      await workspace.sendChat('Give me a new exercise.');
      final lesson = workspace.lessonSession(KnowledgeTopic.physics);
      expect(lesson.round, 1);
      expect(lesson.exploring, isFalse);
      expect(inference.prompts, isEmpty);
      expect(
        workspace
            .lessonTutor(KnowledgeTopic.physics)
            .messages
            .last
            .practiceCard,
        isTrue,
      );
    },
  );

  test('all seven subjects install fresh app-planned exercises', () async {
    final model = _authoringCoach();
    final studio = StudioController(
      account: 'test',
      store: _MemoryStore(),
      coach: LocalCoach(
        model,
        'Chess rules',
        topicContexts: {
          for (final subject in KnowledgeTopic.values)
            subject: '${subject.name} rules',
        },
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
      practice: false,
    );
    final workspace = KnowledgeStudio(studio);
    addTearDown(workspace.dispose);
    workspace.damas.againstComputer = false;
    studio.play('e4');
    workspace.damas.play(workspace.damas.legalMoves.first.notation);
    final originalChess = studio.match.fen;
    final originalDamas = workspace.damas.playedPaths;
    await studio.prepareModel();

    Object content(KnowledgeTopic subject) => switch (subject) {
      KnowledgeTopic.chess => studio.match.fen,
      KnowledgeTopic.damas => workspace.damas.playedPaths.join(','),
      KnowledgeTopic.math => workspace.math.problem.expression,
      _ =>
        workspace
            .lessonSession(subject)
            .questions(subject, 'en')
            .map((question) => question.prompt)
            .join('|'),
    };

    for (final subject in KnowledgeTopic.values) {
      workspace.openSession(subject, focused: false);
      final original = content(subject);
      await workspace.sendChat('Give me a new exercise.');
      expect(workspace.screen, StudioScreen.board, reason: subject.name);
      expect(content(subject), isNot(original), reason: subject.name);
      final first = content(subject);
      await workspace.newExercise(subject);
      expect(content(subject), isNot(first), reason: subject.name);
      if (subject.isBoardGame) {
        expect(workspace.isBoardExercise, isTrue);
        workspace.resumeMatch();
        expect(workspace.isBoardExercise, isFalse);
      }
    }
    expect(model.prompts, isEmpty);
    expect(studio.match.fen, originalChess);
    expect(workspace.damas.playedPaths, originalDamas);
  });

  test('verified geography practice does not depend on model output', () async {
    final model = ScriptedInference(
      (_, _) => '{"family":"unregistered","seed":-19}',
    );
    final studio = StudioController(
      account: 'test',
      store: _MemoryStore(),
      coach: LocalCoach(
        model,
        'Chess rules',
        topicContexts: const {
          KnowledgeTopic.geography: 'Map scale and geography',
        },
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    addTearDown(workspace.dispose);
    workspace.openSession(KnowledgeTopic.geography);
    final lesson = workspace.lessonSession(KnowledgeTopic.geography);
    final first = lesson.questions(KnowledgeTopic.geography, 'en').first.prompt;
    await studio.prepareModel();
    await workspace.newExercise(KnowledgeTopic.geography);
    final questions = lesson.questions(KnowledgeTopic.geography, 'en');
    expect(questions.first.prompt, isNot(first));
    expect(lesson.round, 1);
    expect(model.prompts, isEmpty);
    expect(questions.single.prompt.toLowerCase(), contains('map'));
    final quantities = RegExp(r'\d+')
        .allMatches(questions.single.prompt)
        .map((m) => int.parse(m.group(0)!))
        .toList();
    expect(quantities, hasLength(3));
    expect(quantities.first, 1);
    expect(
      questions.single.options[questions.single.correctIndex],
      '${quantities[1] * quantities[2] ~/ 100000} km',
    );
    expect(workspace.exerciseError, isNull);
  });

  test(
    'unavailable model installs a fresh verified physics exercise',
    () async {
      final model = ScriptedInference(
        (_, _) => '{}',
        result: ModelStatus.unavailable,
      );
      final studio = StudioController(
        account: 'test',
        store: _MemoryStore(),
        coach: LocalCoach(
          model,
          'Chess',
          topicContexts: const {KnowledgeTopic.physics: 'Physics'},
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final workspace = KnowledgeStudio(studio);
      workspace.openSession(KnowledgeTopic.physics);
      final lesson = workspace.lessonSession(KnowledgeTopic.physics);
      final original = lesson
          .questions(KnowledgeTopic.physics, 'en')
          .first
          .prompt;
      await workspace.newExercise(KnowledgeTopic.physics);
      expect(
        lesson.questions(KnowledgeTopic.physics, 'en').first.prompt,
        isNot(original),
      );
      expect(lesson.round, 1);
      expect(model.prompts, isEmpty);
      final question = lesson.questions(KnowledgeTopic.physics, 'en').single;
      expect(question.options[question.correctIndex], isNotEmpty);
      expect(workspace.exerciseError, isNull);
      workspace.dispose();
    },
  );

  test('a model exercise is discarded after changing subjects', () async {
    final inference = _HeldReply();
    final studio = StudioController(
      account: 'test',
      store: _MemoryStore(),
      coach: LocalCoach(
        inference,
        'Chess rules',
        topicContexts: const {KnowledgeTopic.physics: 'Forces'},
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    addTearDown(workspace.dispose);
    workspace.openSession(KnowledgeTopic.physics);
    await studio.prepareModel();
    final generation = workspace.newExercise(
      KnowledgeTopic.physics,
      request: 'new quiz on volcanoes',
    );
    await inference.started.future;
    workspace.openSession(KnowledgeTopic.math);
    inference.first.complete(jsonEncode(_novelQuiz(47)));
    await generation;
    expect(workspace.lessonSession(KnowledgeTopic.physics).round, 0);
    expect(workspace.generatingExercise(KnowledgeTopic.physics), isFalse);
    expect(workspace.math.totalAttempts, 0);
  });

  testWidgets('a fresh English lab keeps the current word tiles across views', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 920));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final model = _authoringCoach();
    final studio = StudioController(
      account: 'test',
      store: _MemoryStore(),
      coach: LocalCoach(
        model,
        'Chess rules',
        topicContexts: const {KnowledgeTopic.english: 'Sentence order'},
      ),
      preferences: const StudioPreferences(live: false),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    workspace.openSession(KnowledgeTopic.english);
    workspace.openStandaloneVisual(CoachVisual.sentence);
    await studio.prepareModel();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StudioPage(
            workspace: workspace,
            toggleTheme: () {},
            signOut: () async => true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('to school'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('new-exercise')));
    await tester.pumpAndSettle();
    expect(model.prompts, isEmpty);
    expect(workspace.exerciseVersion, 1);
    final word = tester.widget<ActionChip>(
      find.byKey(const ValueKey('word-0')),
    );
    final tileText = (word.label as Text).data!;
    await tester.tap(find.byKey(const ValueKey('word-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('placed-0')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('session-presentation')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ActionChip, tileText), findsOneWidget);
    expect(find.byKey(const ValueKey('placed-0')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  test(
    'focused chat generation learns wrong and correct answers and keeps account memory isolated',
    () async {
      var n = 0;
      final model = ScriptedInference((prompt, schema) {
        final fields = schema['properties'] as Map;
        if (!fields.containsKey('subject')) {
          return '{"reply":"Understood.","move":"","practice":"none"}';
        }
        n++;
        return jsonEncode({
          'skill': 'past tense',
          'instruction': 'Choose the past tense.',
          'subject': n == 1 ? 'Maya' : 'Nora',
          'verb': n == 1 ? 'drive' : 'climb',
          'object': n == 1 ? 'old_car' : 'hill',
          'time': n.isOdd ? 'yesterday' : 'last_week',
        });
      });
      final store = _MemoryStore();
      StudioController makeStudio(String account) => StudioController(
        account: account,
        store: store,
        coach: LocalCoach(
          model,
          'Chess',
          topicContexts: const {KnowledgeTopic.english: 'English grammar'},
        ),
        preferences: const StudioPreferences(live: false),
        language: 'English',
      );
      final studio = makeStudio('alice');
      final workspace = KnowledgeStudio(studio);
      workspace.openSession(KnowledgeTopic.english);
      await studio.prepareModel();
      await workspace.sendChat('new exercise on past tense');
      final session = workspace.lessonSession(KnowledgeTopic.english);
      expect(session.exploring, isFalse);
      final set = session.questions(KnowledgeTopic.english, 'en');
      expect(set, hasLength(3));
      final first = set.first;
      final right = first.options[first.correctIndex];
      final wrong = first.options
          .asMap()
          .entries
          .firstWhere((entry) => !first.isCorrect(entry.key))
          .value;
      expect(right, isNotEmpty);
      expect(model.prompts, isEmpty);
      await workspace.sendChat(wrong);
      await workspace.sendChat(right);
      await workspace.newExercise(KnowledgeTopic.english);
      final learning = (await studio.studyMemory(
        KnowledgeTopic.english,
      )).toPrompt();
      expect(learning['preferences'], contains('past tense'));
      final evidence = learning['recentEvidence'] as List;
      expect(evidence.map((e) => e['answer']), containsAll([wrong, right]));
      expect(evidence.map((e) => e['correct']), containsAll([false, true]));
      final wrongEvidence = evidence.firstWhere((e) => e['answer'] == wrong);
      final rightEvidence = evidence.firstWhere((e) => e['answer'] == right);
      expect(wrongEvidence['correct'], isFalse);
      expect(rightEvidence['correct'], isTrue);
      expect(
        (learning['skills'] as Map).keys,
        contains(wrongEvidence['skill']),
      );
      final second = session.questions(KnowledgeTopic.english, 'en').single;
      expect(second.options, isNot(first.options));
      final secondRight = second.options[second.correctIndex];
      expect(secondRight, isNot(right));
      expect(model.prompts, isEmpty);
      await workspace.sendChat(secondRight);
      final afterReview = (await studio.studyMemory(
        KnowledgeTopic.english,
      )).toPrompt();
      expect(
        (afterReview['recentEvidence'] as List).last['answer'],
        secondRight,
      );
      expect((afterReview['recentEvidence'] as List).last['correct'], isTrue);
      await studio.saveStudyMemory(KnowledgeTopic.english);
      final saved = jsonDecode(store.data['alice:english']!) as Map;
      expect(
        (saved['recentEvidence'] as List).map((e) => e['answer']),
        containsAll([wrong, right, secondRight]),
      );
      workspace.dispose();

      final other = makeStudio('bob');
      final otherWorkspace = KnowledgeStudio(other);
      otherWorkspace.openSession(KnowledgeTopic.english);
      await other.prepareModel();
      await otherWorkspace.newExercise(KnowledgeTopic.english);
      final otherLearning = (await other.studyMemory(
        KnowledgeTopic.english,
      )).toPrompt();
      expect(otherLearning['recentEvidence'], isEmpty);
      expect(otherLearning['preferences'], isEmpty);
      otherWorkspace.dispose();
    },
  );

  test(
    'board exercise evaluates target mismatch and match from played moves',
    () async {
      final model = _authoringCoach();
      final studio = StudioController(
        account: 'board-user',
        store: _MemoryStore(),
        coach: LocalCoach(model, 'Chess rules'),
        preferences: const StudioPreferences(live: false),
        language: 'English',
        practice: false,
      );
      final workspace = KnowledgeStudio(studio);
      workspace.openSession(KnowledgeTopic.chess);
      await studio.prepareModel();
      await workspace.newExercise(KnowledgeTopic.chess);
      final firstLearning = (await studio.studyMemory(
        KnowledgeTopic.chess,
      )).toPrompt();
      final family = (firstLearning['practiceFamilies'] as List).last as String;
      expect(model.prompts, isEmpty);
      final wrong = studio.match.legalMoves.firstWhere(
        (m) => !chessMoveMatchesFamily(studio.match, m, family),
      );
      expect(studio.play(wrong.san), isTrue);
      expect(studio.matchChat.last.practiceTone, PracticeTone.retry);
      var learning = (await studio.studyMemory(
        KnowledgeTopic.chess,
      )).toPrompt();
      var evidence = learning['recentEvidence'] as List;
      expect(evidence.last['answer'], wrong.uci);
      expect(evidence.last['correct'], isFalse);
      final firstPosition = studio.match.fen;
      await workspace.newExercise(KnowledgeTopic.chess);
      learning = (await studio.studyMemory(KnowledgeTopic.chess)).toPrompt();
      expect((learning['practiceFamilies'] as List).last, family);
      expect(studio.match.fen, isNot(firstPosition));
      final correct = studio.match.legalMoves.firstWhere(
        (m) => chessMoveMatchesFamily(studio.match, m, family),
      );
      final before = studio.match.fen;
      expect(studio.play(correct.san), isTrue);
      expect(studio.match.fen, isNot(before));
      expect(studio.match.board[correct.to], isNotNull);
      expect(studio.match.history.last.uci, correct.uci);
      expect(studio.matchChat.last.practiceTone, PracticeTone.correct);
      learning = (await studio.studyMemory(KnowledgeTopic.chess)).toPrompt();
      evidence = learning['recentEvidence'] as List;
      expect(evidence.last['answer'], correct.uci);
      expect(evidence.last['correct'], isTrue);
      await studio.saveStudyMemory(KnowledgeTopic.chess);
      final saved =
          jsonDecode((studio.store as _MemoryStore).data['board-user:chess']!)
              as Map;
      final savedEvidence = saved['recentEvidence'] as List;
      expect(
        savedEvidence.map((e) => e['answer']),
        containsAll([wrong.uci, correct.uci]),
      );
      expect(
        savedEvidence.map((e) => e['correct']),
        containsAll([false, true]),
      );
      workspace.dispose();
    },
  );

  testWidgets('live physics reacts to the latest lab action in either view', (
    tester,
  ) async {
    final inference = ScriptedInference((_, _) {
      return '{"reply":"Try one more newton on the right.","move":"",'
          '"practice":"none","visual":"none","highlight":"none"}';
    });
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Chess rules',
        topicContexts: const {KnowledgeTopic.physics: 'Forces and motion'},
      ),
      preferences: const StudioPreferences(),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    addTearDown(workspace.dispose);
    workspace.openSession(KnowledgeTopic.physics);
    workspace.setLessonMode(KnowledgeTopic.physics, true);
    workspace.showVisual(CoachVisual.forces);
    final session = workspace.lessonSession(KnowledgeTopic.physics);
    await studio.prepareModel();
    session.lab.leftForce = 4;
    workspace.recordLabObservation(KnowledgeTopic.physics, (
      input: 'Left force: 4 N',
      result: 'Net force is 3 N right.',
      correct: null,
    ));
    session.lab.leftForce = 9;
    workspace.recordLabObservation(KnowledgeTopic.physics, (
      input: 'Left force: 9 N',
      result: 'Net force is 2 N left.',
      correct: null,
    ));
    workspace.navigate(StudioScreen.chat);
    await tester.pump(const Duration(milliseconds: 450));
    final messages = workspace.lessonTutor(KnowledgeTopic.physics).messages;
    expect(inference.prompts, hasLength(1));
    expect(inference.prompts.single, contains('"leftNewtons":9'));
    expect(inference.prompts.single, contains('Net force is 2 N left.'));
    expect(inference.prompts.single, contains('latestActivity'));
    expect(
      workspace.lessonTutor(KnowledgeTopic.physics).analysisFailed,
      isFalse,
    );
    expect(messages.last.text, 'Try one more newton on the right.');
    expect(workspace.mathTutor.messages, isEmpty);
    workspace.navigate(StudioScreen.board);
    await tester.pump(const Duration(milliseconds: 450));
    expect(inference.prompts, hasLength(1));
    expect(messages.last.text, 'Try one more newton on the right.');
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('switching subjects discards a pending automatic lesson reply', (
    tester,
  ) async {
    final inference = _HeldReply();
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Chess rules',
        topicContexts: const {
          KnowledgeTopic.physics: 'Forces and motion',
          KnowledgeTopic.math: 'Whole number arithmetic',
        },
      ),
      preferences: const StudioPreferences(),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    addTearDown(workspace.dispose);
    workspace.openSession(KnowledgeTopic.physics);
    await studio.prepareModel();
    workspace.recordLabObservation(KnowledgeTopic.physics, (
      input: 'Speed: 8 m/s',
      result: 'The cart speeds up.',
      correct: null,
    ));
    await tester.pump(const Duration(milliseconds: 400));
    expect(inference.prompts, hasLength(1));

    workspace.openSession(KnowledgeTopic.math, focused: false);
    final problem = workspace.math.problem;
    await workspace.sendChat('${problem.answer + 1}');
    await tester.pump(const Duration(milliseconds: 400));
    inference.first.complete('{"reply":"Old physics reply.","move":""}');
    await tester.pump();
    await tester.pump();
    expect(inference.prompts, hasLength(1));
    expect(
      workspace.math.latestAttempt!.problem.expression,
      problem.expression,
    );
    expect(workspace.math.latestAttempt!.correct, isFalse);
    expect(workspace.mathTutor.messages.last.text, isNotEmpty);
    expect(
      workspace
          .lessonTutor(KnowledgeTopic.physics)
          .messages
          .map((message) => message.text),
      isNot(contains('Old physics reply.')),
    );
    expect(
      workspace.mathTutor.messages.map((message) => message.text),
      isNot(contains('Old physics reply.')),
    );
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('Chess chat refreshes live advice when a suggestion is played', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final inference = _suggestingCoach();
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(inference, 'Chess rules'),
      preferences: const StudioPreferences(),
      language: 'English',
    )..practice = false;
    studio.navigate(StudioScreen.chat);
    await studio.prepareModel();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: AnimatedBuilder(
            animation: studio,
            builder: (context, _) => StudioChat(studio: studio),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(inference.prompts, isEmpty);
    await tester.tap(find.byTooltip('Add practice to chat'));
    await tester.pump();
    final board = tester.element(find.byType(StudioBoard));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(tester.element(find.byType(StudioBoard)), same(board));
    expect(find.textContaining('Position advice 1'), findsOneWidget);
    expect(inference.prompts.single, isNot(contains('matchHistory')));
    final firstMove = studio.match.legalMoves.singleWhere(
      (move) => move.uci == studio.advice?.move,
    );
    await tester.tap(find.text('Play ${firstMove.san}'));
    await tester.pump();
    expect(studio.match.history.single.uci, firstMove.uci);
    expect(tester.element(find.byType(StudioBoard)), same(board));
    expect(find.textContaining('Position advice 1'), findsNothing);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text(studio.advice!.reply), findsOneWidget);
    expect(studio.advice!.reply, contains(firstMove.san));
    expect(
      inference.prompts.last,
      contains('"recentMoves":["1. ${firstMove.san}"]'),
    );

    studio.undo();
    studio.navigate(StudioScreen.home);
    await tester.pump(const Duration(milliseconds: 400));
    expect(inference.prompts, hasLength(2));
    studio.navigate(StudioScreen.chat);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.textContaining('Position advice 3'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    studio.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('Damas chat begins live advice when the model becomes ready', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Iterable<Object?>? requestedFields;
    final inference = ScriptedInference((_, schema) {
      final properties = schema['properties']! as Map;
      requestedFields = properties.keys;
      final move = properties['move']! as Map;
      return jsonEncode({
        'move': (move['enum']! as List).first,
        'reply': 'This move captures a piece.',
      });
    });
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Chess rules',
        topicContexts: {KnowledgeTopic.damas: 'Damas rules'},
      ),
      preferences: const StudioPreferences(),
      language: 'English',
    );
    final workspace = KnowledgeStudio(studio);
    final game = workspace.damas..againstComputer = false;
    final tutor = workspace.damasTutor;
    workspace.select(KnowledgeTopic.damas);
    workspace.navigate(StudioScreen.chat);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: AnimatedBuilder(
            animation: workspace.changes,
            builder: (context, _) => SubjectChat(tutor: tutor, damas: game),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Add practice to chat'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(inference.prompts, isEmpty);
    final board = tester.element(find.byType(DamasBoard));
    await studio.prepareModel();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(inference.prompts, hasLength(1));
    expect(requestedFields, orderedEquals(['move']));
    expect(tutor.analysisFailed, isFalse);
    expect(tutor.damasAdvice, isNotNull);
    final firstMove = tutor.damasAdvice!;
    final firstTip = 'Move to ${firstMove.path.last} without capturing.';
    expect(find.text(firstTip), findsOneWidget);
    expect(find.text('This move captures a piece.'), findsNothing);
    expect(inference.prompts.single, contains('No capture is possible'));
    expect(inference.prompts.single, contains('"capturedSquares":[]'));
    expect(tester.element(find.byType(DamasBoard)), same(board));

    final play = find.text('Play ${firstMove.notation}');
    await Scrollable.ensureVisible(tester.element(play), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(play);
    await tester.pump();
    expect(game.recentActivity, firstMove.notation);
    expect(find.text(firstTip), findsNothing);
    expect(tester.element(find.byType(DamasBoard)), same(board));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(
      find.text('Move to ${tutor.damasAdvice!.path.last} without capturing.'),
      findsOneWidget,
    );
    expect(
      inference.prompts.last,
      contains('"recentMoves":["${firstMove.notation}"]'),
    );
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('Damas board explains capture and promotion in Spanish', (
    tester,
  ) async {
    final inference = ScriptedInference((_, _) => '{"move":"b6-d8"}');
    final studio = StudioController(
      account: 'test',
      store: _Store(),
      coach: LocalCoach(
        inference,
        'Chess rules',
        topicContexts: {KnowledgeTopic.damas: 'Damas rules'},
      ),
      preferences: const StudioPreferences(),
      language: 'Spanish',
    );
    final game = DamasController.position({
      'b6': const DamasPiece(DamasSide.white),
      'c7': const DamasPiece(DamasSide.black),
    });
    final tutor = SubjectTutor(
      topic: KnowledgeTopic.damas,
      studio: studio,
      damas: game,
      revision: () => game.revision,
      context: () => game.coachContext,
      candidates: () => game.candidateMoves,
      play: game.play,
    );
    game.addListener(tutor.positionChanged);
    await studio.prepareModel();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: AnimatedBuilder(
            animation: tutor,
            builder: (context, _) => SubjectCoachingPanel(tutor: tutor),
          ),
        ),
      ),
    );
    await tutor.analyzeNow();
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Esta jugada captura una ficha. La ficha también se corona como dama.',
      ),
      findsOneWidget,
    );
    expect(inference.prompts.single, contains('"promotes":true'));
    final suggestion = find.widgetWithText(FilledButton, 'Jugar b6-d8');
    await tester.tap(suggestion);
    await tester.pumpAndSettle();
    expect(game.board['d8']?.king, isTrue);
    expect(find.textContaining('Victoria'), findsOneWidget);
    expect(suggestion, findsNothing);
    await tutor.analyzeNow();
    expect(inference.prompts, hasLength(1));
    await tester.pumpWidget(const SizedBox());
    game.removeListener(tutor.positionChanged);
    tutor.dispose();
    game.dispose();
    studio.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));
}
