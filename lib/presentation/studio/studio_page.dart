import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/presentation/damas/damas_practice.dart';
import 'package:poketmaister/presentation/math_practice/math_practice.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';
import 'package:poketmaister/presentation/studio/practice_conversation.dart';
import 'package:poketmaister/presentation/studio/subject_views.dart';
import 'package:poketmaister/presentation/studio/topic_labels.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:poketmaister/presentation/studio/coach_activation.dart';
import 'package:poketmaister/presentation/studio/chat_practice_surface.dart';
import 'package:poketmaister/presentation/studio/studio_board.dart';
import 'package:poketmaister/presentation/studio/studio_chat.dart';
import 'package:poketmaister/presentation/studio/skill_chapter_card.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/studio_home.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/presentation/studio/star_trail.dart';
import 'package:poketmaister/presentation/studio/syllabus_panel.dart';

class StudioPage extends StatelessWidget {
  const StudioPage({
    super.key,
    required this.workspace,
    required this.toggleTheme,
    required this.signOut,
  });

  final KnowledgeStudio workspace;
  StudioController get studio => workspace.chess;
  final VoidCallback toggleTheme;
  final Future<bool> Function() signOut;

  @override
  Widget build(BuildContext context) => BlocProvider(
    key: ObjectKey(workspace),
    create: (_) => _TrailSubject(),
    child: BlocBuilder<_TrailSubject, KnowledgeTopic?>(
      builder: (context, subject) =>
          subject == null ? _studioView(context) : _trailView(context, subject),
    ),
  );

  Widget _studioView(BuildContext context) => ListenableBuilder(
    listenable: workspace.changes,
    builder: (context, _) {
      final home = studio.screen == StudioScreen.home;
      return PopScope(
        canPop: home,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !home) workspace.navigate(StudioScreen.home);
        },
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1130),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                child: Column(
                  children: [
                    if (home) _homeHeader(context) else _sessionHeader(context),
                    if (!home)
                      SessionSyllabus(
                        workspace: workspace,
                        onBand: (band) => _chooseBand(context, band),
                      ),
                    if ((home ? null : workspace.celebratingStars)
                        case final int count)
                      _StarCelebration(
                        key: ValueKey((workspace.topic, count)),
                        count: count,
                      ),
                    if ((home ? null : workspace.exerciseError)
                        case final String error)
                      Semantics(
                        liveRegion: true,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(error),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Expanded(child: _currentView(context)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _homeHeader(BuildContext context) {
    final s = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ChessGlass(
      radius: 23,
      padding: const EdgeInsets.fromLTRB(9, 4, 5, 4),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: ColoredBox(
              color: dark ? const Color(0xFF33303B) : const Color(0xFFFAF5ED),
              child: const ProfessorMark(
                asset: ProfessorMark.mainAsset,
                size: 35,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              studio.preferences.name.isEmpty
                  ? s.poketmaister
                  : studio.preferences.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: dark ? s.useLightTheme : s.useDarkTheme,
            onPressed: toggleTheme,
            icon: Icon(
              dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: s.studioSettings,
            onPressed: () => _settings(context),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
    );
  }

  Widget _sessionHeader(BuildContext context) {
    final s = context.l10n;
    final topic = workspace.topic;
    final focused = studio.screen == StudioScreen.board;
    final theme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, bounds) {
        final compact =
            bounds.maxWidth < 760 ||
            MediaQuery.textScalerOf(context).scale(14) > 18;
        final newExercise = FilledButton.tonalIcon(
          key: const ValueKey('new-exercise'),
          onPressed:
              workspace.activeChapter != null ||
                  workspace.generatingExercise(topic)
              ? null
              : workspace.canReviewMistake(topic)
              ? () => workspace.reviewMistake(topic)
              : () => workspace.newExercise(topic),
          icon: workspace.generatingExercise(topic)
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_rounded, size: 18),
          label: Text(
            workspace.generatingExercise(topic)
                ? s.exerciseGenerating
                : workspace.canReviewMistake(topic)
                ? s.practiceReviewMistake
                : s.tutorNewExercise,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
        );
        final presentation = OutlinedButton.icon(
          key: const ValueKey('session-presentation'),
          onPressed: () => workspace.navigate(
            focused ? StudioScreen.chat : StudioScreen.board,
          ),
          icon: Icon(
            focused ? Icons.chat_bubble_outline : Icons.open_in_full,
            size: 18,
          ),
          label: Text(
            focused ? s.sessionConversation : s.sessionFocusActivity,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
        );
        final toolbar = Row(
          children: [
            IconButton(
              key: const ValueKey('session-home'),
              onPressed: () => workspace.navigate(StudioScreen.home),
              tooltip: s.tabHome,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            if (bounds.maxWidth >= (workspace.isBoardExercise ? 445 : 355))
              ProfessorMark(asset: topic.professorAsset, size: 35),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic.label(s),
                    style: theme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    topic.professor,
                    style: theme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            _sessionStars(context, topic),
            if (workspace.isBoardExercise)
              IconButton(
                key: const ValueKey('resume-match'),
                onPressed: workspace.resumeMatch,
                tooltip: s.tutorResumeMatch,
                icon: const Icon(Icons.undo_rounded),
              ),
            if (!compact) ...[
              newExercise,
              const SizedBox(width: 4),
              presentation,
            ],
          ],
        );
        return ChessGlass(
          radius: 23,
          padding: const EdgeInsets.fromLTRB(4, 4, 7, 4),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    toolbar,
                    Padding(
                      padding: const EdgeInsets.fromLTRB(7, 0, 4, 3),
                      child: Row(
                        children: [
                          Expanded(child: newExercise),
                          const SizedBox(width: 8),
                          Expanded(child: presentation),
                        ],
                      ),
                    ),
                  ],
                )
              : toolbar,
        );
      },
    );
  }

  void _openStarTrail(BuildContext context) =>
      context.read<_TrailSubject>().select(workspace.topic);

  Future<void> _chooseBand(BuildContext context, TrailBand band) async {
    try {
      await studio.chooseTrailBand(band);
    } catch (_) {
      if (context.mounted) _showSaveError(context);
    }
  }

  Widget _trailView(BuildContext context, KnowledgeTopic selected) {
    final trail = context.read<_TrailSubject>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) trail.select(null);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => trail.select(null)),
          title: Text(context.l10n.starTrailTitle),
        ),
        body: SafeArea(
          child: FutureBuilder<Map<KnowledgeTopic, StudyMemory>>(
            future: workspace.starTrailMemories,
            builder: (context, snapshot) {
              final data = snapshot.data;
              if (data == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListenableBuilder(
                listenable: workspace.changes,
                builder: (_, _) => StarTrailView(
                  topic: selected,
                  band: studio.trailBand,
                  memories: data,
                  onBand: (band) => _chooseBand(context, band),
                  stars: {
                    for (final entry in data.entries)
                      entry.key: entry.value.stars,
                  },
                  onSelect: trail.select,
                  onPlay: (subject) {
                    trail.select(null);
                    if (studio.trailBand == null) {
                      workspace.playStarChallenge(subject);
                    } else {
                      workspace.startTrailPractice(subject);
                    }
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _sessionStars(BuildContext context, KnowledgeTopic subject) {
    final s = context.l10n;
    return FutureBuilder<StudyMemory>(
      key: ValueKey(subject),
      future: studio.studyMemory(subject),
      builder: (context, snapshot) {
        final count = snapshot.data?.stars;
        return Tooltip(
          message: s.starTrailHomeAction,
          child: Semantics(
            label: count == null ? s.starTrailTitle : s.starTrailCount(count),
            child: TextButton.icon(
              key: const ValueKey('open-star-trail'),
              onPressed: () => _openStarTrail(context),
              icon: const Icon(Icons.star_rounded, size: 21),
              label: Text(count?.toString() ?? '…'),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 7),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _currentView(BuildContext context) {
    final topic = workspace.topic;
    if (studio.screen == StudioScreen.home) {
      return StudioHome(
        workspace: workspace,
        openStarTrail: () => _openStarTrail(context),
        onBand: (band) => _chooseBand(context, band),
      );
    }
    final chapter = workspace.activeChapter;
    final chapterCard = chapter == null
        ? null
        : SkillChapterCard(
            topic: topic,
            skill: chapter,
            onContinue: workspace.continueChapter,
          );
    if (studio.screen == StudioScreen.chat) {
      return switch (topic) {
        KnowledgeTopic.chess => _ChatView(
          studio: studio,
          onSend: workspace.sendChat,
          chapterCard: chapterCard,
        ),
        KnowledgeTopic.damas => SubjectChat(
          tutor: workspace.damasTutor,
          chapterCard: chapterCard,
          showHeading: false,
          damas: workspace.damas,
          onSend: workspace.sendChat,
        ),
        KnowledgeTopic.math => SubjectChat(
          tutor: workspace.mathTutor,
          chapterCard: chapterCard,
          showHeading: false,
          math: workspace.math,
          onNextAuthoredExercise: () => workspace.newExercise(topic),
          onMarkerMoved: workspace.recordMathMarker,
          onVisual: workspace.showVisual,
          onSend: workspace.sendChat,
        ),
        _ => SubjectChat(
          tutor: workspace.lessonTutor(topic),
          chapterCard: chapterCard,
          visual: workspace.activeVisual(topic),
          highlight: workspace.activeHighlight(topic),
          onVisual: workspace.showVisual,
          showHeading: false,
          lessonPractice: () => SubjectLessonPractice(
            workspace: workspace,
            topic: topic,
            compact: true,
          ),
          onSend: workspace.sendChat,
        ),
      };
    }
    if (topic == KnowledgeTopic.chess) {
      return _BoardView(workspace: workspace);
    }
    final tutor = switch (topic) {
      KnowledgeTopic.damas => workspace.damasTutor,
      KnowledgeTopic.math => workspace.mathTutor,
      _ => workspace.lessonTutor(topic),
    };
    return _PracticeLayout(
      exerciseVersion: workspace.exerciseVersion,
      generating: workspace.generatingExercise(workspace.topic),
      instruction: workspace.practiceInstruction,
      chapterCard: chapterCard,
      topic: topic,
      studio: studio,
      messages: tutor.messages,
      visual: workspace.activeVisual(topic),
      highlight: workspace.activeHighlight(topic),
      onVisual: workspace.showVisual,
      draft: tutor.draft,
      rememberDraft: (value) => tutor.draft = value,
      busy: tutor.asking || tutor.analyzing,
      onSend: workspace.sendChat,
      controls: topic.usesLessonPractice
          ? null
          : SubjectCoachingPanel(
              tutor: tutor,
              onHint: topic == KnowledgeTopic.math
                  ? () => workspace.sendChat(context.l10n.lessonHintRequest)
                  : null,
            ),
      activity: (controls) => switch (topic) {
        KnowledgeTopic.damas => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(2, 10, 2, 16),
          child: DamasPractice(
            controller: workspace.damas,
            coachingPanel: controls,
          ),
        ),
        KnowledgeTopic.math => MathPractice(
          controller: workspace.math,
          onNextAuthoredExercise: () => workspace.newExercise(topic),
          onMarkerMoved: workspace.recordMathMarker,
          coachingPanel: controls,
        ),
        _ => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SubjectLessonPractice(
                key: ValueKey(topic),
                workspace: workspace,
                topic: topic,
              ),
            ],
          ),
        ),
      },
    );
  }

  Future<void> _settings(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _SettingsDialog(studio: studio, signOut: signOut),
    );
  }
}

class _PracticeLayout extends StatelessWidget {
  const _PracticeLayout({
    required this.exerciseVersion,
    required this.generating,
    this.instruction,
    this.chapterCard,
    required this.topic,
    required this.studio,
    required this.messages,
    required this.busy,
    required this.onSend,
    required this.activity,
    required this.draft,
    required this.rememberDraft,
    this.controls,
    this.visual,
    this.highlight,
    this.onVisual,
  });

  final int exerciseVersion;
  final bool generating;
  final String? instruction;
  final Widget? chapterCard;
  final KnowledgeTopic topic;
  final StudioController studio;
  final List<StudioMessage> messages;
  final bool busy;
  final ValueChanged<String> onSend;
  final Widget Function(Widget? controls) activity;
  final String draft;
  final ValueChanged<String> rememberDraft;
  final Widget? controls;
  final CoachVisual? visual;
  final CoachHighlight? highlight;
  final OpenCoachVisual? onVisual;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final wide = bounds.maxWidth >= 770;
      final conversation = PracticeConversation(
        topic: topic,
        studio: studio,
        messages: messages,
        draft: draft,
        rememberDraft: rememberDraft,
        busy: busy,
        expanded: wide,
        onSend: onSend,
        onVisual: onVisual,
        showActivation: controls == null,
      );
      final mainActivity = chapterCard != null
          ? SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
              child: chapterCard,
            )
          : generating
          ? Center(
              child: CircularProgressIndicator(
                semanticsLabel: context.l10n.exerciseGenerating,
              ),
            )
          : ChatPracticeSurface(
              key: ValueKey((topic, exerciseVersion)),
              topic: topic,
              visual: visual,
              highlight: highlight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (instruction case final prompt?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
                      child: Text(
                        prompt,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  Expanded(child: activity(wide ? null : controls)),
                ],
              ),
            );
      if (!wide) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            conversation,
            const SizedBox(height: 5),
            Expanded(child: mainActivity),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: mainActivity),
          const SizedBox(width: 16),
          SizedBox(
            width: (bounds.maxWidth * .4).clamp(306, 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  conversation,
                  if (controls != null && chapterCard == null) ...[
                    const SizedBox(height: 12),
                    controls!,
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _BoardView extends StatelessWidget {
  const _BoardView({required this.workspace});

  final KnowledgeStudio workspace;
  StudioController get studio => workspace.chess;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final match = studio.match;
    final chapter = workspace.activeChapter;
    return _PracticeLayout(
      exerciseVersion: workspace.exerciseVersion,
      generating: workspace.generatingExercise(workspace.topic),
      instruction: workspace.practiceInstruction,
      chapterCard: chapter != null
          ? SkillChapterCard(
              topic: KnowledgeTopic.chess,
              skill: chapter,
              onContinue: workspace.continueChapter,
            )
          : null,
      topic: KnowledgeTopic.chess,
      studio: studio,
      messages: studio.matchChat,
      draft: studio.matchDraft,
      rememberDraft: (value) => studio.matchDraft = value,
      busy: studio.analyzing || studio.askingMatch,
      onSend: workspace.sendChat,
      controls: _AnalysisPanel(studio: studio),
      activity: (controls) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(2, 9, 2, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StudioMatchBoard(studio: studio),
            if (controls != null) ...[const SizedBox(height: 12), controls],
            const SizedBox(height: 12),
            ChessGlass(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.movesTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (match.history.isEmpty)
                    Text(s.noMoves)
                  else
                    Wrap(
                      spacing: 12,
                      runSpacing: 7,
                      children: [
                        for (final group in _movePairs(match.history))
                          Text(
                            group,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Iterable<String> _movePairs(List<ChessMove> moves) sync* {
    for (var i = 0; i < moves.length; i += 2) {
      yield '${i ~/ 2 + 1}. ${moves[i].san}'
          '${i + 1 < moves.length ? ' ${moves[i + 1].san}' : ''}';
    }
  }
}

class _AnalysisPanel extends StatelessWidget {
  const _AnalysisPanel({required this.studio});
  final StudioController studio;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final advice = studio.advice;
    final move = advice?.move;
    final modelReady = studio.connection == CoachConnection.ready;
    final body = studio.analyzing
        ? s.kingThinking
        : studio.analysisFailed
        ? s.modelReplyFailed
        : advice?.reply ?? (modelReady ? s.analysisReady : null);
    return ChessGlass(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            secondary: ProfessorMark(
              asset: KnowledgeTopic.chess.professorAsset,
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
                      if (context.mounted) _showSaveError(context);
                    }
                  },
          ),
          const SizedBox(height: 8),
          if (body != null) Semantics(liveRegion: true, child: Text(body)),
          if (!modelReady) CoachActivation(studio: studio),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            children: [
              if (modelReady)
                OutlinedButton(
                  onPressed: studio.analyzing || studio.askingMatch
                      ? null
                      : studio.analyzeNow,
                  child: Text(s.analyzePosition),
                ),
              if (studio.match.history.isNotEmpty)
                TextButton(
                  onPressed: modelReady && !studio.askingMatch
                      ? () {
                          studio.sendMatch(s.reviewMatchPrompt);
                        }
                      : null,
                  child: Text(s.reviewMatch),
                ),
              if (move != null && studio.playerTurn)
                FilledButton(
                  onPressed: () => studio.play(move),
                  child: Text(
                    s.playSuggestion(
                      studio.match.legalMoves
                              .where((candidate) => candidate.uci == move)
                              .firstOrNull
                              ?.san ??
                          move,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatView extends StatelessWidget {
  const _ChatView({
    required this.studio,
    required this.onSend,
    this.chapterCard,
  });
  final StudioController studio;
  final ValueChanged<String> onSend;
  final Widget? chapterCard;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
    child: StudioChat(studio: studio, onSend: onSend, chapterCard: chapterCard),
  );
}

void _showSaveError(BuildContext context) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(context.l10n.storageError)));

class _SettingsDialog extends StatefulWidget {
  const _SettingsDialog({required this.studio, required this.signOut});
  final StudioController studio;
  final Future<bool> Function() signOut;

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  bool _signingOut = false;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    return ListenableBuilder(
      listenable: widget.studio,
      builder: (context, _) {
        return ChessDialog(
          title: s.studioSettings,
          children: [
            Text(s.modelDeviceBody),
            const SizedBox(height: 12),
            CoachActivation(studio: widget.studio, inSettings: true),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _signingOut
                  ? null
                  : () async {
                      setState(() => _signingOut = true);
                      final signedOut = await widget.signOut();
                      if (!context.mounted) return;
                      if (signedOut) {
                        Navigator.pop(context);
                      } else {
                        setState(() => _signingOut = false);
                        _showSaveError(context);
                      }
                    },
              child: Text(s.signOut),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(MaterialLocalizations.of(context).closeButtonLabel),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TrailSubject extends Cubit<KnowledgeTopic?> {
  _TrailSubject() : super(null);
  void select(KnowledgeTopic? topic) => emit(topic);
}

class _StarCelebration extends StatelessWidget {
  const _StarCelebration({super.key, required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final badge = switch (count) {
      3 => s.starTrailStargazer,
      6 => s.starTrailMoonWalker,
      12 => s.starTrailStarCaptain,
      _ => null,
    };
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.90, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 320),
          curve: Curves.easeOutBack,
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.tertiaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 7,
                children: [
                  Icon(
                    badge == null
                        ? Icons.star_rounded
                        : Icons.emoji_events_rounded,
                    size: 20,
                    color: colors.onTertiaryContainer,
                  ),
                  Text(
                    badge == null
                        ? '${s.starTrailEarned} · ${s.starTrailCount(count)}'
                        : '${s.starTrailBadgeEarned} · $badge',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.onTertiaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
