// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:poketmaister/presentation/studio/star_trail.dart';
import 'package:poketmaister/presentation/studio/subject_syllabus.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';
import 'package:poketmaister/presentation/studio/topic_labels.dart';

class _BrowseSubject extends Cubit<KnowledgeTopic?> {
  _BrowseSubject() : super(null);
  void select(KnowledgeTopic topic) => emit(topic);
}

class HomeSyllabus extends StatelessWidget {
  const HomeSyllabus({super.key, required this.workspace});
  final KnowledgeStudio workspace;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    return BlocProvider(
      create: (_) => _BrowseSubject(),
      child: BlocBuilder<_BrowseSubject, KnowledgeTopic?>(
        builder: (context, selection) {
          final subject = selection ?? workspace.topic;
          final band = workspace.chess.trailBand;
          return ChessGlass(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        s.homeSyllabusTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    PopupMenuButton<KnowledgeTopic>(
                      key: const ValueKey('home-syllabus-subject'),
                      tooltip: s.syllabusViewSubject,
                      initialValue: subject,
                      onSelected: context.read<_BrowseSubject>().select,
                      itemBuilder: (_) => [
                        for (final item in KnowledgeTopic.values)
                          PopupMenuItem(
                            value: item,
                            key: ValueKey('syllabus-select-${item.name}'),
                            child: Text(item.label(s)),
                          ),
                      ],
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(subject.icon, size: 20),
                              const SizedBox(width: 5),
                              Flexible(child: Text(subject.label(s))),
                              const Icon(Icons.expand_more_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (band == null) Text(s.syllabusPreview),
                const SizedBox(height: 12),
                _Lessons(workspace: workspace, topic: subject),
                if (band != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => workspace.openHomePractice(subject),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(s.syllabusStartPractice),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class SessionSyllabus extends StatelessWidget {
  const SessionSyllabus({
    super.key,
    required this.workspace,
    required this.onBand,
  });
  final KnowledgeStudio workspace;
  final ValueChanged<TrailBand> onBand;

  @override
  Widget build(BuildContext context) {
    final topic = workspace.topic;
    final s = context.l10n;
    final band = workspace.chess.trailBand;
    return FutureBuilder<StudyMemory>(
      key: ValueKey(topic),
      future: workspace.chess.studyMemory(topic),
      builder: (context, snapshot) {
        final memory = snapshot.data;
        final path = band == null || memory == null
            ? null
            : LearningPathProgress(topic, band, memory);
        final current = path?.current;
        return TextButton(
          key: const ValueKey('session-syllabus'),
          onPressed: () => _open(context, topic),
          style: TextButton.styleFrom(
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.menu_book_rounded, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          s.subjectSyllabusTitle(topic.label(s)),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        if (path != null)
                          Text(
                            current == null
                                ? s.skillTrailProgress(
                                    path.learnedCount,
                                    path.skills.length,
                                  )
                                : s.pathStepPosition(
                                    path.skills.indexOf(current) + 1,
                                    path.skills.length,
                                  ),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                      ],
                    ),
                    if (band == null || path != null)
                      Text(
                        path == null
                            ? s.syllabusPreviewShort
                            : syllabusSummary(path, s),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (path != null && current != null)
                      Row(
                        key: const ValueKey('session-learning-progress'),
                        children: [
                          ExcludeSemantics(
                            child: SizedBox(
                              width: 44,
                              child: LinearProgressIndicator(
                                value: path.currentExamples / 2,
                                minHeight: 5,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              s.skillTrailExamples(path.currentExamples),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.expand_more_rounded, size: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _open(BuildContext context, KnowledgeTopic topic) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        constraints: const BoxConstraints(maxWidth: 640),
        builder: (context) => ListenableBuilder(
          listenable: workspace.changes,
          builder: (context, _) => SafeArea(
            top: false,
            child: SingleChildScrollView(
              key: const ValueKey('syllabus-details'),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            context.l10n.subjectSyllabusTitle(
                              topic.label(context.l10n),
                            ),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                      CloseButton(key: const ValueKey('close-syllabus')),
                    ],
                  ),
                  if (workspace.chess.trailBand == null) ...[
                    Text(context.l10n.syllabusPreview),
                    TrailBandPicker(band: null, onBand: onBand),
                  ],
                  const SizedBox(height: 10),
                  _Lessons(workspace: workspace, topic: topic),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Lessons extends StatelessWidget {
  const _Lessons({required this.workspace, required this.topic});
  final KnowledgeStudio workspace;
  final KnowledgeTopic topic;

  @override
  Widget build(BuildContext context) => FutureBuilder<StudyMemory>(
    key: ValueKey(topic),
    future: workspace.chess.studyMemory(topic),
    builder: (_, snapshot) => snapshot.data == null
        ? const LinearProgressIndicator()
        : SubjectSyllabus(
            topic: topic,
            band: workspace.chess.trailBand ?? TrailBand.early,
            memory: snapshot.requireData,
          ),
  );
}
