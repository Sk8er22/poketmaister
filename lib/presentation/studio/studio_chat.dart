import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:poketmaister/presentation/studio/coach_activation.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/studio_board.dart';
import 'package:poketmaister/presentation/studio/chat_practice_surface.dart';
import 'package:poketmaister/presentation/studio/topic_labels.dart';
import 'package:material_ui/material_ui.dart';

class StudioChat extends StatelessWidget {
  const StudioChat({
    super.key,
    required this.studio,
    this.home = false,
    this.onSend,
    this.chapterCard,
  });
  final StudioController studio;
  final bool home;
  final ValueChanged<String>? onSend;
  final Widget? chapterCard;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    return CoachConversation(
      composerKey: ValueKey(home ? 'home-prompt' : 'match-prompt'),
      studio: studio,
      compact: home,
      draft: home ? '' : studio.matchDraft,
      rememberDraft: home ? null : (text) => studio.matchDraft = text,
      professorAsset: home
          ? ProfessorMark.mainAsset
          : KnowledgeTopic.chess.professorAsset,
      messages: home ? studio.homeChat : studio.matchChat,
      busy: home ? studio.askingHome : studio.askingMatch,
      prompt: home ? s.homeChatHint : s.matchChatHint,
      examples: home
          ? [
              s.exampleName,
              s.exampleReorder,
              s.exampleHide,
              Theme.of(context).brightness == Brightness.dark
                  ? s.exampleLightAppearance
                  : s.exampleDarkAppearance,
            ]
          : [
              s.exampleNextMove,
              s.examplePlan,
              if (studio.match.history.isNotEmpty) s.reviewMatchPrompt,
              s.examplePlayMove,
            ],
      onSend: onSend ?? (home ? studio.sendHome : studio.sendMatch),
      moveLabel: (message) {
        if (!studio.playerTurn ||
            message.positionRevision != studio.positionRevision) {
          return null;
        }
        return studio.match.legalMoves
            .where((candidate) => candidate.uci == message.move)
            .firstOrNull
            ?.san;
      },
      onPlay: studio.play,
      onAttach: home || chapterCard != null ? null : studio.attachPracticeCard,
      chapterCard: chapterCard,
      practiceCard: home
          ? null
          : () => AnimatedBuilder(
              animation: studio,
              builder: (context, _) {
                final move = studio.advice?.move;
                final suggestion = move == null || !studio.playerTurn
                    ? null
                    : studio.match.legalMoves
                          .where((candidate) => candidate.uci == move)
                          .firstOrNull;
                return ChatBoardCoach(
                  enabled: studio.preferences.live,
                  advice: studio.advice?.reply,
                  analyzing: studio.analyzing,
                  failed: studio.analysisFailed,
                  moveLabel: suggestion?.san,
                  onPlay: suggestion == null
                      ? null
                      : () => studio.play(suggestion.uci),
                  board: StudioMatchBoard(studio: studio, inChat: true),
                );
              },
            ),
    );
  }
}

class ChatBoardCoach extends StatelessWidget {
  const ChatBoardCoach({
    super.key,
    required this.enabled,
    required this.advice,
    required this.analyzing,
    required this.failed,
    required this.board,
    this.moveLabel,
    this.onPlay,
  });

  final bool enabled;
  final String? advice;
  final bool analyzing;
  final bool failed;
  final Widget board;
  final String? moveLabel;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final body =
        advice ??
        (analyzing
            ? s.kingThinking
            : failed
            ? s.modelReplyFailed
            : null);
    final style = Theme.of(context).textTheme;
    final move = moveLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        board,
        if (enabled && body != null) ...[
          const SizedBox(height: 8),
          ChessGlass(
            radius: 18,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.liveCoach, style: style.labelLarge),
                const SizedBox(height: 4),
                Semantics(liveRegion: true, child: Text(body)),
                if (!failed && move != null && onPlay != null)
                  TextButton(
                    onPressed: onPlay,
                    child: Text(s.playSuggestion(move)),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class CoachConversation extends StatefulWidget {
  const CoachConversation({
    super.key,
    required this.composerKey,
    required this.studio,
    required this.messages,
    required this.busy,
    required this.prompt,
    required this.examples,
    required this.onSend,
    this.compact = false,
    this.professorAsset = ProfessorMark.mainAsset,
    this.moveLabel,
    this.onPlay,
    this.onAttach,
    this.practiceCard,
    this.chapterCard,
    this.practiceTopic = KnowledgeTopic.chess,
    this.showActivation = true,
    this.focusPreview = false,
    this.visual,
    this.highlight,
    this.onVisual,
    this.draft = '',
    this.rememberDraft,
  });

  final Key composerKey;
  final StudioController studio;
  final List<StudioMessage> messages;
  final bool busy;
  final String prompt;
  final List<String> examples;
  final ValueChanged<String> onSend;
  final bool compact;
  final String professorAsset;
  final String? Function(StudioMessage message)? moveLabel;
  final ValueChanged<String>? onPlay;
  final VoidCallback? onAttach;
  final Widget Function()? practiceCard;
  final Widget? chapterCard;
  final KnowledgeTopic practiceTopic;
  final bool showActivation;
  final bool focusPreview;
  final CoachVisual? visual;
  final CoachHighlight? highlight;
  final OpenCoachVisual? onVisual;
  final String draft;
  final ValueChanged<String>? rememberDraft;

  @override
  State<CoachConversation> createState() => _CoachConversationState();
}

class _CoachConversationState extends State<CoachConversation> {
  late final _text = TextEditingController(text: widget.draft);
  final _scroll = ScrollController();
  StudioMessage? _lastMessage;

  @override
  void initState() {
    super.initState();
    _lastMessage = widget.messages.lastOrNull;
  }

  @override
  void didUpdateWidget(covariant CoachConversation oldWidget) {
    super.didUpdateWidget(oldWidget);
    final last = widget.messages.lastOrNull;
    final chapterAppeared =
        oldWidget.chapterCard == null && widget.chapterCard != null;
    if (identical(last, _lastMessage) && !chapterAppeared) return;
    final leavingOpening = _lastMessage?.opening != null;
    _lastMessage = last;
    final activityResponse =
        last != null &&
        last.practiceCard &&
        last.hasBubble &&
        !last.user &&
        widget.practiceCard != null;
    if (!_scroll.hasClients ||
        (!activityResponse &&
            !leavingOpening &&
            !chapterAppeared &&
            _scroll.offset > 40)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || _scroll.offset <= 0) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(0);
      } else {
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    _text.clear();
    widget.rememberDraft?.call('');
    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final home = widget.compact;
    final focusPreview = widget.focusPreview;
    final editing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final messages = widget.messages;
    final busy = widget.busy;
    final prompt = widget.prompt;
    final examples = widget.examples;

    final bubbles = messages
        .where(
          (item) =>
              item.hasBubble &&
              !(item.boardGuidance && widget.practiceCard != null),
        )
        .toList();
    final showCard =
        widget.chapterCard != null ||
        (widget.practiceCard != null &&
            messages.any((item) => item.practiceCard));
    // On entry, explain the activity before the scrollable card, even on phones.
    final opening = showCard && bubbles.lastOrNull?.opening != null
        ? bubbles.removeLast()
        : null;
    final lastCoach = focusPreview
        ? bubbles.reversed.where((item) => !item.user).firstOrNull
        : null;
    // Keep the card keyed independently of new messages.
    final hasLatest = opening == null && showCard && bubbles.isNotEmpty;
    final items = <StudioMessage?>[
      if (opening != null) null,
      if (hasLatest) bubbles.last,
      if (showCard && opening == null) null,
      ...bubbles.reversed.skip(hasLatest ? 1 : 0),
    ];
    const cardKey = ValueKey('active-practice-card');
    final suggestions = Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final example in examples)
          ActionChip(
            label: Text(example),
            onPressed: busy ? null : () => _send(example),
          ),
      ],
    );
    final transcript = items.isEmpty
        ? (home
              ? suggestions
              : Align(alignment: Alignment.topLeft, child: suggestions))
        : ListView.builder(
            shrinkWrap: home,
            primary: false,
            controller: _scroll,
            reverse: opening == null,
            itemCount: items.length,
            findChildIndexCallback: (key) {
              final index = key == cardKey
                  ? items.indexOf(null)
                  : items.indexWhere(
                      (item) => item != null && ObjectKey(item) == key,
                    );
              return index == -1 ? null : index;
            },
            itemBuilder: (context, index) {
              final item = items[index];
              if (item == null) {
                return Padding(
                  key: cardKey,
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child:
                          widget.chapterCard ??
                          ChatPracticeSurface(
                            topic: widget.practiceTopic,
                            visual: widget.visual,
                            highlight: widget.highlight,
                            child: widget.practiceCard!(),
                          ),
                    ),
                  ),
                );
              }
              return Padding(
                key: ObjectKey(item),
                padding: const EdgeInsets.only(bottom: 10),
                child: CoachBubble(
                  item,
                  professorAsset: widget.professorAsset,
                  moveLabel: widget.moveLabel?.call(item),
                  onVisual: widget.onVisual,
                  onPlay: widget.onPlay,
                ),
              );
            },
          );

    return Column(
      mainAxisSize: home || focusPreview ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (opening != null && !editing)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CoachBubble(opening, professorAsset: widget.professorAsset),
          ),
        if (focusPreview) ...[
          if (lastCoach != null && !editing)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: CoachBubble(
                lastCoach,
                key: ObjectKey(lastCoach),
                professorAsset: widget.professorAsset,
                preview: true,
                onVisual: widget.onVisual,
              ),
            ),
        ] else if (home)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 340),
            child: transcript,
          )
        else
          Expanded(child: transcript),
        if (widget.showActivation &&
            !editing &&
            !focusPreview &&
            widget.studio.connection != CoachConnection.ready)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: CoachActivation(studio: widget.studio),
          ),
        if (busy && !editing)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              s.kingThinking,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ChessGlass(
          radius: 22,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              Expanded(
                child: TextField(
                  key: widget.composerKey,
                  controller: _text,
                  onChanged: widget.rememberDraft,
                  maxLength: 500,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: busy ? null : _send,
                  decoration: InputDecoration(
                    hintText: prompt,
                    counterText: '',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              if ((focusPreview || editing) &&
                  widget.studio.connection != CoachConnection.ready)
                CoachActivation(studio: widget.studio, inline: true),
              if (widget.onAttach != null)
                IconButton(
                  tooltip: s.addPracticeToChat,
                  onPressed: widget.onAttach,
                  icon: const Icon(Icons.dashboard_customize_outlined),
                ),
              IconButton.filled(
                tooltip: s.chatSend,
                onPressed: busy ? null : () => _send(_text.text),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CoachBubble extends StatelessWidget {
  const CoachBubble(
    this.item, {
    required this.professorAsset,
    this.moveLabel,
    this.onPlay,
    this.preview = false,
    this.onVisual,
    super.key,
  });
  final StudioMessage item;
  final bool preview;
  final OpenCoachVisual? onVisual;
  final String professorAsset;
  final String? moveLabel;
  final ValueChanged<String>? onPlay;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final notice = switch (item.notice) {
      ChatNotice.unavailable => s.modelReplyFailed,
      ChatNotice.needsModel => s.modelNotEnabled,
      ChatNotice.oldPosition => s.matchOlderPosition,
      ChatNotice.illegalMove => s.matchIllegalMove,
      ChatNotice.legalMove => s.matchLegalMove,
      ChatNotice.unrecordedDamasMove => s.damasUnrecordedMove,
      ChatNotice.divisionByZero => s.mathDivisionByZero,
      ChatNotice.movePlayed => s.matchMovePlayed,
      ChatNotice.newMatch => s.newMatchStarted,
      ChatNotice.saveFailed => s.storageError,
      ChatNotice.newerAppearance => s.newerAppearance,
      ChatNotice.homeAlreadySet => s.homeAlreadySet,
      ChatNotice.lessonWelcome => s.lessonWelcome,
      ChatNotice.practiceWelcome => s.practiceCoachReady,
      ChatNotice.lessonQuizSelected => s.lessonQuizSelected,
      ChatNotice.lessonExploreSelected => s.lessonExploreSelected,
      ChatNotice.lessonRoundStarted => s.lessonRoundStarted,
      ChatNotice.lessonActivityChanged => s.lessonActivityChanged,
      ChatNotice.newExercise => s.tutorNewExerciseReady,
      ChatNotice.sessionOpening =>
        item.opening?.topic.sessionOpening(s, lab: item.opening!.lab) ??
            s.practiceCoachReady,
      ChatNotice.sessionUndo => s.sessionUndo(item.text),
      ChatNotice.visualSelected =>
        item.visual == null
            ? ''
            : s.openCoachVisual(
                item.highlight?.label(s) ?? item.visual!.label(s),
              ),
      null => '',
    };
    final move = item.move;
    final changes = item.homeChanges;
    final score = item.roundScore;
    final theme = Theme.of(context);
    final (icon, accent) = switch (item.practiceTone) {
      PracticeTone.correct => (
        Icons.check_circle_outline,
        lessonSuccessColor(context),
      ),
      PracticeTone.retry => (
        Icons.tips_and_updates_outlined,
        theme.colorScheme.error,
      ),
      PracticeTone.celebration => (
        Icons.emoji_events_outlined,
        theme.colorScheme.primary,
      ),
      null => (null, null),
    };
    return Align(
      alignment: item.user ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: preview ? 1 : 0.9,
        child: ChessGlass(
          radius: 19,
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!item.user) ...[
                if (icon != null)
                  Icon(icon, size: 26, color: accent)
                else
                  ProfessorMark(asset: professorAsset, size: 32),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.text.isNotEmpty &&
                        item.notice != ChatNotice.sessionUndo)
                      Text(
                        item.text,
                        maxLines: preview ? 4 : null,
                        overflow: preview ? TextOverflow.ellipsis : null,
                      ),
                    if (score != null) ...[
                      Text(
                        s.lessonRoundComplete,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(s.lessonRoundScore(score.correct, score.total)),
                    ],
                    if (changes != null) Text(_homeChangeText(s, changes)),
                    for (final facts in item.damasFacts) ...[
                      Text(
                        s.damasRecordedMove(facts.moveNumber, facts.path),
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      Text(
                        facts.capturedSquares.isEmpty
                            ? s.damasRecordedQuiet
                            : s.damasRecordedCapture(
                                facts.capturedSquares.join(', '),
                              ),
                      ),
                      Text(s.damasRecordedLanding(facts.landingSquare)),
                    ],
                    if (notice.isNotEmpty)
                      Text(
                        notice,
                        maxLines: preview ? 4 : null,
                        overflow: preview ? TextOverflow.ellipsis : null,
                        style: item.opening != null
                            ? theme.textTheme.bodyMedium
                            : theme.textTheme.bodySmall,
                      ),
                    if (item.visual case final visual?
                        when onVisual != null && !item.user)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: ActionChip(
                          avatar: Icon(visual.icon, size: 17),
                          label: Text(
                            s.openCoachVisual(
                              item.highlight?.label(s) ?? visual.label(s),
                            ),
                          ),
                          onPressed: () =>
                              onVisual!(visual, highlight: item.highlight),
                        ),
                      ),
                    if (move != null && moveLabel != null && onPlay != null)
                      TextButton(
                        onPressed: () => onPlay!(move),
                        child: Text(s.playSuggestion(moveLabel!)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _homeChangeText(Strings s, HomeChanges changes) {
    final name = changes.name;
    final tiles = changes.tiles;
    final live = changes.live;
    return [
      if (name != null) s.homeNameUpdated(name.isEmpty ? s.poketmaister : name),
      if (tiles != null)
        tiles.isEmpty
            ? s.homeCardsHidden
            : s.homeCardsUpdated(
                tiles
                    .map(
                      (tile) => switch (tile) {
                        StudioTile.board => s.tabBoard,
                        StudioTile.coach => s.homeCoachCard,
                        StudioTile.moves => s.movesTitle,
                      },
                    )
                    .join(', '),
              ),
      if (live != null) live ? s.homeLiveOn : s.homeLiveOff,
      switch (changes.appearance) {
        StudioAppearance.light => s.homeThemeLight,
        StudioAppearance.dark => s.homeThemeDark,
        StudioAppearance.system => s.homeThemeSystem,
        null => null,
      },
    ].nonNulls.join('\n');
  }
}
