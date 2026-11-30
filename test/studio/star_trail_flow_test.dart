// Match the app's Material widgets on the pinned Flutter SDK.
// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/board_practice_variety.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/studio_page.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';

import '../support/scripted_inference.dart';

class _MemoryStore extends Fake implements StudioStore {
  final values = <String, String>{};

  @override
  Future<String?> loadStudyMemory(String account, KnowledgeTopic topic) async =>
      values['$account:${topic.name}'];

  @override
  Future<void> saveStudyMemory(
    String account,
    KnowledgeTopic topic,
    String json,
  ) async => values['$account:${topic.name}'] = json;
}

StudioController _controller(
  _MemoryStore store, [
  String account = 'student',
]) => StudioController(
  account: account,
  store: store,
  coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
  preferences: const StudioPreferences(live: false),
  language: 'English',
);

void main() {
  testWidgets('Home trail opens English and Math practice and keeps awards', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = _MemoryStore();
    final controller = _controller(store);
    final workspace = KnowledgeStudio(controller);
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
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    await settle();
    await tester.tap(find.byKey(const ValueKey('open-star-trail')).first);
    await settle();
    await tester.tap(find.byKey(const ValueKey('star-trail-subject-english')));
    await settle();
    await tester.ensureVisible(find.byKey(const ValueKey('star-trail-play')));
    await tester.tap(find.byKey(const ValueKey('star-trail-play')));
    await settle();
    expect(workspace.topic, KnowledgeTopic.english);
    expect(workspace.screen, StudioScreen.board);
    final question = workspace
        .lessonSession(KnowledgeTopic.english)
        .questions(KnowledgeTopic.english, 'en')
        .first;
    final answer = find.text(question.options[question.correctIndex]);
    await tester.ensureVisible(answer.first);
    await tester.tap(answer.first);
    await settle();
    expect((await controller.studyMemory(KnowledgeTopic.english)).stars, 0);
    final check = find.byKey(const ValueKey('lesson-check-answer'));
    await tester.ensureVisible(check);
    await tester.tap(check);
    await settle();
    expect((await controller.studyMemory(KnowledgeTopic.english)).stars, 1);

    await tester.tap(find.byKey(const ValueKey('open-star-trail')).first);
    await settle();
    await tester.tap(find.byKey(const ValueKey('star-trail-subject-math')));
    await settle();
    await tester.ensureVisible(find.byKey(const ValueKey('star-trail-play')));
    await tester.tap(find.byKey(const ValueKey('star-trail-play')));
    await settle();
    expect(workspace.topic, KnowledgeTopic.math);
    expect(workspace.screen, StudioScreen.board);
    final mathAnswer = workspace.math.problem.answer;
    await tester.enterText(
      find.byKey(const ValueKey('math-answer')),
      '$mathAnswer',
    );
    await tester.tap(find.text('Check'));
    await settle();
    expect((await controller.studyMemory(KnowledgeTopic.math)).stars, 1);
    await controller.saveStudyMemory(KnowledgeTopic.english);
    await controller.saveStudyMemory(KnowledgeTopic.math);
    await tester.pumpWidget(const SizedBox.shrink());
    workspace.dispose();

    final reopened = _controller(store);
    expect((await reopened.studyMemory(KnowledgeTopic.english)).stars, 1);
    expect((await reopened.studyMemory(KnowledgeTopic.math)).stars, 1);
    expect((await reopened.studyMemory(KnowledgeTopic.physics)).stars, 0);
    reopened.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  test('only checked answers earn stars, including retries and chat', () async {
    final store = _MemoryStore();
    final controller = _controller(store);
    final workspace = KnowledgeStudio(controller);
    workspace.openSession(KnowledgeTopic.english);
    workspace.setLessonMode(KnowledgeTopic.english, false);
    final memory = await controller.studyMemory(KnowledgeTopic.english);
    final question = workspace
        .lessonSession(KnowledgeTopic.english)
        .questions(KnowledgeTopic.english, 'en')
        .first;
    final correct = question.options[question.correctIndex];
    final wrong = question.options
        .asMap()
        .entries
        .firstWhere((entry) => !question.isCorrect(entry.key))
        .value;

    workspace.recordLessonAnswer(KnowledgeTopic.english, (
      question: 'invented question',
      selected: correct,
      correct: true,
      explanation: 'invented feedback',
    ));
    await Future<void>.delayed(Duration.zero);
    expect(memory.stars, 0);
    await workspace.sendChat('Give me a hint');
    expect(memory.stars, 0);
    await workspace.sendChat(wrong);
    expect(memory.stars, 0);
    await workspace.sendChat(correct);
    await Future<void>.delayed(Duration.zero);
    expect(memory.stars, 1);
    await workspace.sendChat(correct);
    await Future<void>.delayed(Duration.zero);
    expect(memory.stars, 1);
    await controller.saveStudyMemory(KnowledgeTopic.english);
    workspace.dispose();
    final reopened = _controller(store);
    expect((await reopened.studyMemory(KnowledgeTopic.english)).stars, 1);
    final another = _controller(store, 'another');
    expect((await another.studyMemory(KnowledgeTopic.english)).stars, 0);
    another.dispose();
    reopened.dispose();
  });

  test(
    'Math rejects invalid attempts and credits the same problem once',
    () async {
      final store = _MemoryStore();
      final controller = _controller(store);
      final workspace = KnowledgeStudio(controller);
      workspace.openSession(KnowledgeTopic.math);
      final memory = await controller.studyMemory(KnowledgeTopic.math);
      final answer = workspace.math.problem.answer;
      workspace.math.submit('not a number');
      workspace.math.submit('${answer + 1}');
      await Future<void>.delayed(Duration.zero);
      expect(memory.stars, 0);
      await workspace.sendChat('$answer');
      await Future<void>.delayed(Duration.zero);
      expect(memory.stars, 1);
      workspace.math.submit('$answer');
      await workspace.sendChat('$answer');
      await Future<void>.delayed(Duration.zero);
      expect(memory.stars, 1);
      workspace.dispose();
    },
  );
  test('guided exercises advance only the demonstrated skill', () async {
    final store = _MemoryStore();
    final controller = StudioController(
      account: 'guided',
      store: store,
      coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
      preferences: const StudioPreferences(
        live: false,
        trailBand: TrailBand.early,
      ),
      language: 'English',
    );
    final workspace = KnowledgeStudio(controller);
    final memory = await controller.studyMemory(KnowledgeTopic.english);
    for (var i = 0; i < 12; i++) {
      memory.earnPracticeStar('already earned $i');
    }
    await workspace.startTrailPractice(KnowledgeTopic.english);
    final session = workspace.lessonSession(KnowledgeTopic.english);
    var q = session.questions(KnowledgeTopic.english, 'en').first;
    workspace.recordLessonAnswer(KnowledgeTopic.english, (
      question: 'invented',
      selected: q.options[q.correctIndex],
      correct: true,
      explanation: 'invented',
    ));
    await Future<void>.delayed(Duration.zero);
    expect(memory.skillExamples('english_colors'), 0);
    await workspace.sendChat(q.options[q.correctIndex]);
    await Future<void>.delayed(Duration.zero);
    expect(memory.skillExamples('english_colors'), 1);
    expect(memory.skillExamples('english_animals'), 0);
    await workspace.newExercise(KnowledgeTopic.english);
    q = session.questions(KnowledgeTopic.english, 'en').first;
    await workspace.sendChat(q.options[q.correctIndex]);
    await Future<void>.delayed(Duration.zero);
    expect(memory.hasLearned('english_colors'), isTrue);
    expect(
      workspace
          .lessonTutor(KnowledgeTopic.english)
          .messages
          .any((m) => m.text.contains('You learned')),
      isTrue,
    );
    await workspace.newExercise(KnowledgeTopic.english);
    q = session.questions(KnowledgeTopic.english, 'en').first;
    await workspace.sendChat(q.options[q.correctIndex]);
    await Future<void>.delayed(Duration.zero);
    expect(memory.skillExamples('english_animals'), 1);
    workspace.dispose();
  });
  test(
    'every subject opens and grades the first skill at each starting level',
    () async {
      for (final band in TrailBand.values) {
        final controller = StudioController(
          account: band.name,
          store: _MemoryStore(),
          coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
          preferences: StudioPreferences(live: false, trailBand: band),
          language: 'English',
          practice: false,
        );
        final workspace = KnowledgeStudio(controller);
        for (final topic in KnowledgeTopic.values) {
          await workspace.openHomePractice(topic);
          final family = learningPath(topic, band).first.family;
          final memory = await controller.studyMemory(topic);
          switch (topic) {
            case KnowledgeTopic.chess:
              final match = controller.match;
              final wrong = match.legalMoves
                  .where((move) => !chessMoveMatchesFamily(match, move, family))
                  .firstOrNull;
              if (wrong != null) {
                expect(controller.play(wrong.san), isTrue);
              }
            case KnowledgeTopic.damas:
              final board = workspace.damas;
              final wrong = board.legalMoves
                  .where((move) => !damasMoveMatchesFamily(board, move, family))
                  .firstOrNull;
              if (wrong != null) {
                expect(board.play(wrong.notation), isTrue);
              }
            case KnowledgeTopic.math:
              await workspace.sendChat(
                (workspace.math.problem.answer + 1).toString(),
              );
            default:
              final session = workspace.lessonSession(topic);
              final question = session.questions(
                topic,
                'en',
              )[session.questionIndex];
              final wrong = question.options.indexWhere(
                (option) => option != question.options[question.correctIndex],
              );
              await workspace.sendChat(question.options[wrong]);
          }
          await Future<void>.delayed(Duration.zero);
          expect(memory.skillExamples(family), 0, reason: '$topic $band wrong');
          await workspace.newExercise(topic, guided: true);
          for (var i = 1; i <= 2; i++) {
            if (i == 2) await workspace.newExercise(topic);
            expect(
              workspace.exerciseError,
              isNull,
              reason: '$band $topic $family',
            );
            switch (topic) {
              case KnowledgeTopic.chess:
                final match = controller.match;
                final move = match.legalMoves.firstWhere(
                  (m) => chessMoveMatchesFamily(match, m, family),
                );
                expect(controller.play(move.san), isTrue);
              case KnowledgeTopic.damas:
                final board = workspace.damas;
                final move = board.legalMoves.firstWhere(
                  (m) => damasMoveMatchesFamily(board, m, family),
                );
                expect(board.play(move.notation), isTrue);
              case KnowledgeTopic.math:
                await workspace.sendChat(
                  workspace.math.problem.answer.toString(),
                );
              default:
                final session = workspace.lessonSession(topic);
                final question = session.questions(
                  topic,
                  'en',
                )[session.questionIndex];
                await workspace.sendChat(
                  question.options[question.correctIndex],
                );
            }
            await Future<void>.delayed(Duration.zero);
            expect(
              memory.skillExamples(family),
              i,
              reason: '$topic $band $family',
            );
          }
          workspace.navigate(StudioScreen.home);
        }
        workspace.dispose();
      }
    },
  );
  test('guided practice completes every placement in every subject', () async {
    for (final band in TrailBand.values) {
      final controller = StudioController(
        account: 'long-path-${band.name}',
        store: _MemoryStore(),
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
        preferences: StudioPreferences(live: false, trailBand: band),
        language: 'English',
        practice: false,
      );
      final workspace = KnowledgeStudio(controller);
      for (final topic in KnowledgeTopic.values) {
        await workspace.openHomePractice(topic);
        final memory = await controller.studyMemory(topic);
        final path = learningPath(topic, band);
        for (final skill in path) {
          for (var i = 0; i < 2; i++) {
            if (i == 1) {
              expect(
                workspace.activeChapter?.family,
                skill.family,
                reason: '$topic $band chapter',
              );
              await workspace.continueChapter();
              expect(workspace.activeChapter, isNull);
            } else if (skill != path.first) {
              await workspace.newExercise(topic, guided: true);
            }
            switch (topic) {
              case KnowledgeTopic.chess:
                final match = controller.match;
                final move = match.legalMoves.firstWhere(
                  (m) => chessMoveMatchesFamily(match, m, skill.family),
                );
                expect(controller.play(move.san), isTrue);
              case KnowledgeTopic.damas:
                final board = workspace.damas;
                final move = board.legalMoves.firstWhere(
                  (m) => damasMoveMatchesFamily(board, m, skill.family),
                );
                expect(board.play(move.notation), isTrue);
              case KnowledgeTopic.math:
                await workspace.sendChat(
                  workspace.math.problem.answer.toString(),
                );
              default:
                final session = workspace.lessonSession(topic);
                final question = session.questions(
                  topic,
                  'en',
                )[session.questionIndex];
                await workspace.sendChat(
                  question.options[question.correctIndex],
                );
            }
            await Future<void>.delayed(Duration.zero);
            expect(
              memory.skillExamples(skill.family),
              i + 1,
              reason: '$topic ${skill.family}',
            );
            if (i == 1) expect(workspace.activeChapter, isNull);
          }
        }
        expect(
          LearningPathProgress(topic, band, memory).current,
          isNull,
          reason: '$topic',
        );
        workspace.navigate(StudioScreen.home);
      }
      workspace.dispose();
    }
  });
}
