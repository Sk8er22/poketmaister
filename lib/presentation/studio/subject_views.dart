import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/presentation/damas/damas_practice.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';
import 'package:poketmaister/presentation/lesson_practice/concept_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';
import 'package:poketmaister/presentation/lesson_practice/question_experiment.dart';
import 'package:poketmaister/presentation/lesson_practice/scale_motion_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/word_pattern_labs.dart';
import 'package:poketmaister/presentation/math_practice/math_practice.dart';
import 'package:poketmaister/presentation/math_practice/math_practice_controller.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:poketmaister/presentation/studio/coach_activation.dart';
import 'package:poketmaister/presentation/studio/studio_chat.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';
import 'package:poketmaister/presentation/studio/topic_labels.dart';
import 'package:material_ui/material_ui.dart';

class SubjectChat extends StatelessWidget {
  const SubjectChat({
    super.key,
    required this.tutor,
    this.damas,
    this.math,
    this.onMarkerMoved,
    this.onNextAuthoredExercise,
    this.lessonPractice,
    this.practiceMode,
    this.visual,
    this.highlight,
    this.onVisual,
    this.onSend,
    this.showHeading = true,
    this.chapterCard,
  });
  final SubjectTutor tutor;
  final DamasController? damas;
  final MathPracticeController? math;
  final ValueChanged<int>? onMarkerMoved;
  final VoidCallback? onNextAuthoredExercise;
  final Widget Function()? lessonPractice;
  final Widget? practiceMode;
  final CoachVisual? visual;
  final CoachHighlight? highlight;
  final OpenCoachVisual? onVisual;
  final bool showHeading;
  final ValueChanged<String>? onSend;
  final Widget? chapterCard;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final topic = tutor.topic;
    final damas = topic == KnowledgeTopic.damas;
    final lesson = topic.usesLessonPractice;
    final game = this.damas;
    final practice = game != null
        ? () => _damasCard(context, game)
        : math != null
        ? () => MathPractice(
            controller: math!,
            onNextAuthoredExercise: onNextAuthoredExercise,
            inline: true,
            onMarkerMoved: onMarkerMoved,
          )
        : lessonPractice;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeading)
            ChessGlass(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ProfessorMark(asset: topic.professorAsset, size: 48),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic.chatTitle(s),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          damas
                              ? s.damasChatBody
                              : lesson
                              ? s.topicCoachTileBody
                              : s.mathChatBody,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (MediaQuery.viewInsetsOf(context).bottom == 0 &&
              practiceMode != null &&
              chapterCard == null) ...[
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: practiceMode!),
          ],
          const SizedBox(height: 10),
          Expanded(
            child: CoachConversation(
              key: ValueKey(tutor.topic),
              composerKey: ValueKey('${tutor.topic.name}-prompt'),
              studio: tutor.studio,
              professorAsset: tutor.topic.professorAsset,
              messages: tutor.messages,
              busy: tutor.asking,
              draft: tutor.draft,
              rememberDraft: (value) => tutor.draft = value,
              prompt: damas
                  ? s.damasChatHint
                  : lesson
                  ? s.lessonChatHint
                  : s.mathChatHint,
              examples: damas
                  ? [
                      s.damasExample,
                      s.damasRulesExample,
                      if (this.damas?.recentActivity != null)
                        s.reviewMatchPrompt,
                    ]
                  : lesson
                  ? [
                      ?topic.lessonExample(s),
                      s.lessonPracticeInChat,
                    ]
                  : [s.mathExample, s.mathExplainExample],
              onSend: onSend ?? tutor.send,
              moveLabel: (item) => tutor.canPlay(item) ? item.move : null,
              onPlay: tutor.play,
              onAttach: practice == null || chapterCard != null
                  ? null
                  : tutor.attachPracticeCard,
              chapterCard: chapterCard,
              practiceCard: practice,
              practiceTopic: topic,
              visual: visual,
              highlight: highlight,
              onVisual: onVisual,
            ),
          ),
        ],
      ),
    );
  }

  Widget _damasCard(BuildContext context, DamasController game) {
    final move = tutor.playableDamasAdvice;
    return ChatBoardCoach(
      enabled: tutor.studio.preferences.live,
      advice: tutor.damasAdvice == null ? null : _subjectAdvice(context, tutor),
      analyzing: tutor.analyzing,
      failed: tutor.analysisFailed,
      moveLabel: move,
      onPlay: move == null ? null : () => tutor.play?.call(move),
      board: DamasBoard(controller: game, showMatchControls: true),
    );
  }
}

class SubjectLessonPractice extends StatelessWidget {
  const SubjectLessonPractice({
    super.key,
    required this.workspace,
    required this.topic,
    this.compact = false,
  });

  final KnowledgeStudio workspace;
  final KnowledgeTopic topic;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final session = workspace.lessonSession(topic);
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => _buildActivity(context, session),
    );
  }

  Widget _buildActivity(BuildContext context, LessonSession session) {
    final s = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final spanish = language == 'es';
    final questions = session.questions(topic, language);
    final question = questions.isEmpty
        ? null
        : questions[session.questionIndex];
    final explore = session.exploring;
    void onObserved(LabObservation observation) =>
        workspace.recordLabObservation(topic, observation);
    final visual = explore
        ? workspace.activeVisual(topic) ?? CoachVisual.defaultFor(topic)
        : workspace.questionVisual(topic);
    final highlight = workspace.activeHighlight(topic);
    final lab = switch (visual) {
      CoachVisual.sentence => SentenceLab(
        spanish: spanish,
        session: session.lab,
        onObserved: onObserved,
        onNextExercise: () => workspace.startNextRound(topic),
      ),
      CoachVisual.pattern => PatternLab(
        spanish: spanish,
        session: session.lab,
        onObserved: onObserved,
        onNextExercise: () => workspace.startNextRound(topic),
      ),
      CoachVisual.mapScale => MapScaleLab(
        spanish: spanish,
        session: session.lab,
        onObserved: onObserved,
      ),
      CoachVisual.latitude => LatitudeLab(
        highlight: highlight,
        highlightLabel: highlight == null
            ? null
            : s.coachHighlighted(highlight.label(s)),
        spanish: spanish,
        session: session.lab,
        onObserved: onObserved,
      ),
      CoachVisual.motion => MotionLab(
        spanish: spanish,
        active: explore,
        session: session.lab,
        onObserved: onObserved,
      ),
      CoachVisual.forces => ForceLab(
        highlight: highlight,
        highlightLabel: highlight == null
            ? null
            : s.coachHighlighted(highlight.label(s)),
        spanish: spanish,
        session: session.lab,
        onObserved: onObserved,
      ),
      CoachVisual.heatFlow => HeatFlowLab(
        highlight: highlight,
        highlightLabel: highlight == null
            ? null
            : s.coachHighlighted(highlight.label(s)),
        spanish: spanish,
        session: session.lab,
        onObserved: onObserved,
      ),
      CoachVisual.numberLine || null => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (explore) ...[
          if (workspace.canReturnToExercise(topic))
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('lesson-return-questions'),
                onPressed: () => workspace.returnToExercise(topic),
                icon: const Icon(Icons.arrow_back),
                label: Text(s.lessonReturnQuestions),
              ),
            ),
          if (lab != null)
            ChessGlass(
              radius: compact ? 18 : 24,
              padding: EdgeInsets.all(compact ? 12 : 18),
              child: lab,
            ),
        ] else ...[
          LessonPractice(
            topic: topic,
            session: session,
            compact: compact,
            showExplanation: false,
            questionCompanion: Column(
              key: const ValueKey('lesson-question-exploration'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(workspace.questionHint(topic) ?? s.lessonExploreFallback),
                if (question != null)
                  QuestionExperiment(
                    visual: workspace.activeVisual(topic),
                    question: question,
                    session: session,
                    highlight: highlight,
                    onObserved: onObserved,
                  ),
              ],
            ),
            onAnswered: (answer) => workspace.recordLessonAnswer(topic, answer),
            onRoundComplete: (correct, total) =>
                workspace.finishRound(topic, correct, total),
            onNewRound: () => workspace.startNextRound(topic),
            onNextQuestion: () => workspace.advanceLessonQuiz(topic),
            onRetry: () => workspace.advanceLessonQuiz(topic, retry: true),
            generating: workspace.generatingExercise(topic),
            labels: LessonPracticeLabels(
              correct: s.lessonCorrect,
              incorrect: s.lessonIncorrect,
              next: s.lessonNextQuestion,
              restart: s.lessonNewQuiz,
              progress: s.lessonQuestionProgress,
              roundComplete: s.lessonScoreTitle,
              score: s.lessonRoundScore,
            ),
          ),
        ],
      ],
    );
  }
}

String? _subjectAdvice(BuildContext context, SubjectTutor tutor) {
  final game = tutor.damas;
  if (game == null) return tutor.advice?.reply;
  final s = context.l10n;
  final move = tutor.damasAdvice;
  if (move == null) {
    if (game.isDraw) return s.boardDraw;
    return switch (game.winner) {
      DamasSide.white => s.damasCoachWin(s.sideWhite),
      DamasSide.black => s.damasCoachWin(s.sideBlack),
      null => null,
    };
  }
  final effects = move.captures.isEmpty
      ? s.damasCoachQuiet(move.path.last)
      : s.damasCoachCapture(move.captures.length);
  return game.promotes(move) ? '$effects ${s.damasCoachPromotion}' : effects;
}

class SubjectCoachingPanel extends StatelessWidget {
  const SubjectCoachingPanel({super.key, required this.tutor, this.onHint});
  final VoidCallback? onHint;

  final SubjectTutor tutor;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final studio = tutor.studio;
    final damas = tutor.topic == KnowledgeTopic.damas;
    final modelReady = studio.connection == CoachConnection.ready;
    final suggestion = tutor.playableDamasAdvice;
    final body = tutor.analyzing
        ? s.kingThinking
        : tutor.analysisFailed
        ? s.modelReplyFailed
        : _subjectAdvice(context, tutor) ??
              (modelReady ? (damas ? s.analysisReady : s.mathHintReady) : null);
    return ChessGlass(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (damas)
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              secondary: ProfessorMark(
                asset: tutor.topic.professorAsset,
                size: 42,
              ),
              title: Text(s.liveCoach),
              value: studio.preferences.live,
              onChanged: studio.askingHome
                  ? null
                  : (_) async {
                      try {
                        await studio.toggleLive();
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.storageError)),
                          );
                        }
                      }
                    },
            )
          else ...[
            Text(
              tutor.topic.chatTitle(s),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
          ],
          if (body != null) Semantics(liveRegion: true, child: Text(body)),
          if (!modelReady) CoachActivation(studio: studio),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              if (modelReady || onHint != null)
                OutlinedButton(
                  onPressed:
                      tutor.analyzing ||
                          tutor.asking ||
                          tutor.damas?.gameOver == true
                      ? null
                      : onHint ?? tutor.analyzeNow,
                  child: Text(damas ? s.analyzePosition : s.mathHintTitle),
                ),
              if (tutor.damas?.recentActivity != null)
                TextButton(
                  onPressed: modelReady && !tutor.asking
                      ? () => tutor.send(s.reviewMatchPrompt)
                      : null,
                  child: Text(s.reviewMatch),
                ),
              if (suggestion != null)
                FilledButton(
                  onPressed: () => tutor.play?.call(suggestion),
                  child: Text(s.playSuggestion(suggestion)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
