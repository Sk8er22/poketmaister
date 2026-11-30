import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:a2ui_flutter/basic_catalog.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/presentation/studio/star_trail.dart';
import 'package:poketmaister/presentation/studio/syllabus_panel.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:poketmaister/presentation/studio/studio_chat.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';
import 'package:poketmaister/presentation/studio/topic_labels.dart';
import 'package:material_ui/material_ui.dart';
import 'package:json_schema_builder/json_schema_builder.dart';

class StudioHome extends StatelessWidget {
  const StudioHome({
    super.key,
    required this.workspace,
    required this.openStarTrail,
    required this.onBand,
  });
  final VoidCallback openStarTrail;
  final ValueChanged<TrailBand> onBand;
  final KnowledgeStudio workspace;
  StudioController get studio => workspace.chess;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final name = studio.preferences.name.trim();
    final hero = _HomeHero(
      openStarTrail: openStarTrail,
      onBand: onBand,
      workspace: workspace,
      name: name.isEmpty ? studio.account : name,
    );
    final syllabus = HomeSyllabus(workspace: workspace);
    final layout = _HomeSurface(
      key: ValueKey(workspace.topic),
      workspace: workspace,
    );
    final chat = ChessGlass(
      radius: 27,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            s.personalizeHome,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(s.personalizeHomeBody),
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              PopupMenuButton<KnowledgeTopic>(
                key: ValueKey('home-context-${workspace.topic.name}'),
                initialValue: workspace.topic,
                tooltip: s.sessionHomeContext,
                onSelected: workspace.select,
                itemBuilder: (_) => [
                  for (final topic in KnowledgeTopic.values)
                    PopupMenuItem(
                      value: topic,
                      key: ValueKey('home-context-option-${topic.name}'),
                      child: Text(topic.label(s)),
                    ),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          '${s.sessionHomeContext}: ${workspace.topic.label(s)}',
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.expand_more_rounded, size: 18),
                    ],
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                key: const ValueKey('new-exercise'),
                onPressed: () => workspace.newExercise(workspace.topic),
                icon: const Icon(Icons.add_rounded),
                label: Text(s.tutorNewExercise),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StudioChat(
            key: ValueKey(workspace.topic),
            studio: studio,
            home: true,
            onSend: workspace.sendChat,
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        Widget scroll(Widget child) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(2, 10, 2, 18),
          child: child,
        );
        final subjectColumn = [hero, const SizedBox(height: 14), syllabus];
        if (bounds.maxWidth >= 780) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: scroll(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: subjectColumn,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                flex: 5,
                child: scroll(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [chat, const SizedBox(height: 14), layout],
                  ),
                ),
              ),
            ],
          );
        }
        return scroll(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...subjectColumn,
              const SizedBox(height: 14),
              chat,
              const SizedBox(height: 14),
              layout,
            ],
          ),
        );
      },
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({
    required this.workspace,
    required this.name,
    required this.openStarTrail,
    required this.onBand,
  });
  final VoidCallback openStarTrail;
  final ValueChanged<TrailBand> onBand;
  final KnowledgeStudio workspace;
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.l10n;
    final topic = workspace.topic;
    final colors = theme.colorScheme;
    return FutureBuilder<Map<KnowledgeTopic, StudyMemory>>(
      future: workspace.starTrailMemories,
      builder: (context, snapshot) {
        final memories = snapshot.data;
        final band = workspace.chess.trailBand;
        return ChessGlass(
          radius: 32,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    s.studioGreeting(name),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey('open-star-trail'),
                    onPressed: openStarTrail,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: Text(s.starTrailTitle),
                  ),
                ],
              ),
              if (workspace.chess.trailBand == null) ...[
                const SizedBox(height: 8),
                Text(s.skillTrailChooseAge, style: theme.textTheme.titleMedium),
                TrailBandPicker(band: null, onBand: onBand),
              ],
              const SizedBox(height: 10),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colors.primaryContainer,
                      Color.alphaBlend(
                        colors.tertiary.withValues(alpha: 0.10),
                        colors.surface,
                      ),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.homeContinueTitle,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              band == null || memories == null
                                  ? topic.label(s)
                                  : LearningPathProgress(
                                          topic,
                                          band,
                                          memories[topic]!,
                                        ).current?.label(s) ??
                                        s.syllabusComplete,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              s.homeLessonTutor(
                                topic.label(s),
                                topic.professor,
                              ),
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 10),
                            FilledButton.icon(
                              key: const ValueKey('home-continue-practice'),
                              onPressed: () =>
                                  workspace.openHomePractice(topic),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(s.homeContinuePractice),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ProfessorMark(
                        asset: topic.professorAsset,
                        size: MediaQuery.sizeOf(context).width < 400 ? 48 : 86,
                        greet: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                s.homeSubjectsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 480 ? 3 : 2;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 8) / columns;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final subject in KnowledgeTopic.values)
                        SizedBox(
                          width: width,
                          child: _SubjectButton(
                            key: ValueKey('start-${subject.name}-session'),
                            subject: subject,
                            progress: band == null || memories == null
                                ? null
                                : LearningPathProgress(
                                    subject,
                                    band,
                                    memories[subject]!,
                                  ),
                            onPressed: () =>
                                workspace.openHomePractice(subject),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SubjectButton extends StatelessWidget {
  const _SubjectButton({
    super.key,
    required this.subject,
    required this.progress,
    required this.onPressed,
  });

  final KnowledgeTopic subject;
  final LearningPathProgress? progress;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = switch (subject) {
      KnowledgeTopic.chess => colors.primary,
      KnowledgeTopic.damas => colors.secondary,
      KnowledgeTopic.math => colors.tertiary,
      KnowledgeTopic.english => const Color(0xffbf717f),
      KnowledgeTopic.logic => const Color(0xff6498cc),
      KnowledgeTopic.geography => const Color(0xff399489),
      KnowledgeTopic.physics => const Color(0xffb78e44),
    };
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: Color.alphaBlend(
          accent.withValues(alpha: 0.12),
          colors.surface,
        ),
        foregroundColor: colors.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        alignment: AlignmentDirectional.centerStart,
      ),
      child: Row(
        children: [
          Icon(
            subject.icon,
            color: Color.alphaBlend(
              colors.onSurface.withValues(alpha: 0.22),
              accent,
            ),
            size: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject.label(context.l10n),
                  style: theme.textTheme.labelLarge,
                ),
                Text(
                  subject.professor,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (progress case final path?) ...[
                  Text(
                    context.l10n.skillTrailProgress(
                      path.learnedCount,
                      path.skills.length,
                    ),
                    key: ValueKey('home-progress-${subject.name}'),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 3),
                  Semantics(
                    label: path.current == null
                        ? null
                        : '${path.current!.label(context.l10n)} · ${context.l10n.skillTrailExamples(path.currentExamples)}',
                    child: ExcludeSemantics(
                      child: LinearProgressIndicator(
                        key: ValueKey('home-meter-${subject.name}'),
                        value: path.fractionSolved,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(3),
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSurface extends StatefulWidget {
  const _HomeSurface({super.key, required this.workspace});
  final KnowledgeStudio workspace;
  StudioController get studio => workspace.chess;

  @override
  State<_HomeSurface> createState() => _HomeSurfaceState();
}

class _HomeSurfaceState extends State<_HomeSurface> {
  static const _catalog = 'https://poketmaister.local/a2ui/home';
  static const _surface = 'home';
  late final MessageProcessor<ComponentImplementation> _processor;
  List<StudioTile> _rendered = const [];

  @override
  void initState() {
    super.initState();
    _processor = MessageProcessor<ComponentImplementation>(
      catalogs: [
        CatalogImplementation(
          id: _catalog,
          protocolVersion: A2uiProtocolVersion.v1_0,
          components: [
            BasicComponents.column,
            for (final tile in StudioTile.values)
              ComponentImplementation(
                name: _componentName(tile),
                schema: Schema.object(properties: const {}),
                builder: (_, node, _, _) => Padding(
                  key: NodeKey(node.instanceId),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _Tile(workspace: widget.workspace, tile: tile),
                ),
              ),
          ],
        ),
      ],
    );
    _processor.processMessages([
      {
        'version': '1.0',
        'createSurface': {'surfaceId': _surface, 'catalogId': _catalog},
      },
    ]);
    _render();
  }

  static String _componentName(StudioTile tile) => switch (tile) {
    StudioTile.board => 'BoardTile',
    StudioTile.coach => 'CoachTile',
    StudioTile.moves => 'MovesTile',
  };

  void _render() {
    _rendered = List.of(widget.studio.preferences.tiles);
    if (_rendered.isEmpty) return;
    _processor.processMessages([
      {
        'version': '1.0',
        'updateComponents': {
          'surfaceId': _surface,
          'components': [
            {
              'id': 'root',
              'component': 'Column',
              'children': _rendered.map((tile) => tile.name).toList(),
            },
            for (final tile in _rendered)
              {'id': tile.name, 'component': _componentName(tile)},
          ],
        },
      },
    ]);
  }

  @override
  void didUpdateWidget(covariant _HomeSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    final tiles = widget.studio.preferences.tiles;
    if (tiles.length != _rendered.length ||
        tiles.indexed.any((item) => item.$2 != _rendered[item.$1])) {
      _render();
    }
  }

  @override
  void dispose() {
    _processor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surface = _processor.model.getSurface(_surface);
    if (surface == null || _rendered.isEmpty) return const SizedBox.shrink();
    return A2uiSurface(surface: surface);
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.workspace, required this.tile});
  final KnowledgeStudio workspace;
  final StudioTile tile;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final topic = workspace.topic;
    final boardBody = switch (topic) {
      KnowledgeTopic.chess => s.boardTileBody,
      KnowledgeTopic.damas => s.damasTileBody,
      KnowledgeTopic.math => s.mathTileBody,
      _ => s.lessonPracticeBody,
    };
    final activity = switch (topic) {
      KnowledgeTopic.chess =>
        workspace.chess.match.history.isEmpty
            ? s.noMoves
            : workspace.chess.match.history.reversed
                  .take(6)
                  .toList()
                  .reversed
                  .map((move) => move.san)
                  .join('   '),
      KnowledgeTopic.damas => workspace.damas.recentActivity ?? s.noMoves,
      KnowledgeTopic.math => s.mathProgress(
        workspace.math.solvedCount,
        workspace.math.totalAttempts,
      ),
      _ => switch (workspace.lessonActivity(topic)) {
        (total: 0, correct: _) => s.lessonNoActivity,
        final score => s.lessonActivity(score.correct, score.total),
      },
    };
    final (icon, title, description, dest) = switch (tile) {
      StudioTile.board => (
        topic.icon,
        topic.isBoardGame ? s.tabBoard : s.tabPractice,
        boardBody,
        StudioScreen.board,
      ),
      StudioTile.coach => (
        Icons.forum_outlined,
        topic.chatTitle(s),
        topic == KnowledgeTopic.chess ? s.coachTileBody : s.topicCoachTileBody,
        StudioScreen.chat,
      ),
      StudioTile.moves => (
        Icons.history_rounded,
        topic.isBoardGame ? s.movesTitle : s.progressTitle,
        activity,
        StudioScreen.board,
      ),
    };
    return ChessGlass(
      radius: 20,
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => workspace.openHomePractice(
          topic,
          focused: dest != StudioScreen.chat,
        ),
      ),
    );
  }
}
