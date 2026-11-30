// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/presentation/studio/skill_chapter_card.dart';

String syllabusSummary(LearningPathProgress progress, Strings s) {
  final current = progress.current;
  if (current == null) return s.syllabusComplete;
  final next = progress.next;
  return next == null
      ? s.syllabusCurrentSummary(current.label(s))
      : s.syllabusCurrentNextSummary(current.label(s), next.label(s));
}

class SubjectSyllabus extends StatelessWidget {
  const SubjectSyllabus({
    super.key,
    required this.topic,
    required this.band,
    required this.memory,
  });

  final KnowledgeTopic topic;
  final TrailBand band;
  final StudyMemory memory;

  @override
  Widget build(BuildContext context) {
    final path = LearningPathProgress(topic, band, memory);
    final skills = path.skills;
    final current = path.current;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    for (final skill in skills)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 4),
                          child: LinearProgressIndicator(
                            value: memory.skillExamples(skill.family) / 2,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(3),
                            color: colors.primary,
                            backgroundColor: colors.outlineVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                context.l10n.skillTrailProgress(
                  path.learnedCount,
                  skills.length,
                ),
                style: theme.textTheme.labelMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < skills.length; i++) ...[
          if (i > 0) const SizedBox(height: 4),
          _SyllabusLesson(
            key: ValueKey('syllabus-${skills[i].family}'),
            topic: topic,
            skill: skills[i],
            number: i + 1,
            memory: memory,
            current: identical(skills[i], current),
          ),
        ],
      ],
    );
  }
}

class _SyllabusLesson extends StatelessWidget {
  const _SyllabusLesson({
    super.key,
    required this.topic,
    required this.skill,
    required this.number,
    required this.memory,
    required this.current,
  });

  final KnowledgeTopic topic;
  final TrailSkill skill;
  final int number;
  final StudyMemory memory;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final earned = memory.hasLearned(skill.family);
    final count = memory.skillExamples(skill.family).clamp(0, 2);
    final status = earned
        ? s.syllabusEarned
        : current
        ? s.syllabusCurrent
        : s.syllabusUpcoming;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: current
          ? BorderSide(color: colors.primary.withValues(alpha: 0.44))
          : BorderSide.none,
    );
    final fill = current
        ? colors.primary.withValues(alpha: 0.09)
        : Colors.transparent;
    return ExpansionTile(
      key: ValueKey((skill.family, current)),
      initiallyExpanded: current,
      shape: shape,
      collapsedShape: shape,
      backgroundColor: fill,
      collapsedBackgroundColor: fill,
      tilePadding: const EdgeInsets.symmetric(horizontal: 12),
      childrenPadding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
      leading: ExcludeSemantics(
        child: CircleAvatar(
          radius: 17,
          backgroundColor: current || earned
              ? colors.primary
              : colors.surfaceContainerHighest,
          foregroundColor: current || earned
              ? colors.onPrimary
              : colors.onSurfaceVariant,
          child: earned
              ? const Icon(Icons.check_rounded, size: 20)
              : Text(MaterialLocalizations.of(context).formatDecimal(number)),
        ),
      ),
      title: Text(
        skill.label(s),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        status,
        style: theme.textTheme.labelMedium?.copyWith(
          color: current || earned ? colors.primary : colors.onSurfaceVariant,
        ),
      ),
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i == 1)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: ValueKey('read-chapter-${skill.family}'),
                onPressed: () => _readChapter(context),
                icon: const Icon(Icons.menu_book_rounded, size: 17),
                label: Text(s.chapterRead),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    i < count
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 16,
                    color: i < count ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    i < count
                        ? s.syllabusExerciseDone(
                            memory.skillExampleCaption(skill.family, i) ??
                                s.syllabusExercise,
                            i + 1,
                          )
                        : current && i == count
                        ? s.syllabusPracticeNext(i + 1)
                        : s.syllabusExerciseUpcoming(i + 1),
                    key: ValueKey('syllabus-${skill.family}-exercise-$i'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _readChapter(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      constraints: const BoxConstraints(maxWidth: 520),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: AlignmentDirectional.centerEnd,
              child: CloseButton(key: ValueKey('close-chapter')),
            ),
            SkillChapterCard(topic: topic, skill: skill),
          ],
        ),
      ),
    ),
  );
}
