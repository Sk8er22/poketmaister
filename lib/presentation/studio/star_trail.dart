// Match the app's Material widgets on the pinned Flutter SDK.
// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:poketmaister/presentation/studio/topic_labels.dart';
import 'package:poketmaister/presentation/studio/subject_syllabus.dart';

class StarTrailView extends StatelessWidget {
  const StarTrailView({
    super.key,
    required this.topic,
    required this.stars,
    required this.onSelect,
    required this.onPlay,
    this.band,
    this.onBand,
    this.memories = const {},
  });

  final KnowledgeTopic topic;
  final Map<KnowledgeTopic, int> stars;
  final ValueChanged<KnowledgeTopic> onSelect;
  final ValueChanged<KnowledgeTopic> onPlay;
  final TrailBand? band;
  final ValueChanged<TrailBand>? onBand;
  final Map<KnowledgeTopic, StudyMemory> memories;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final milestones = StudyMemory.starMilestones;
    final count = (stars[topic] ?? 0).clamp(0, milestones.last);
    final next = milestones.where((milestone) => count < milestone).firstOrNull;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChessGlass(
                radius: 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ProfessorMark(asset: topic.professorAsset, size: 62),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                topic.label(s),
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(s.starTrailIntro),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: colors.primary,
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.starTrailCount(count),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      key: const ValueKey('star-trail-play'),
                      onPressed: () => onPlay(topic),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(s.starTrailPlay),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _SkillTrail(
                band: band,
                onBand: onBand,
                topic: topic,
                memories: memories,
              ),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(
                  s.starTrailChooseSubject,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final subject in KnowledgeTopic.values)
                    Builder(
                      builder: (context) {
                        final selectedBand = band;
                        final path = selectedBand == null
                            ? null
                            : LearningPathProgress(
                                subject,
                                selectedBand,
                                memories[subject] ?? StudyMemory(),
                              );
                        final progress = path == null
                            ? null
                            : path.skills.isEmpty
                            ? s.skillTrailNoSkills
                            : s.skillTrailProgress(
                                path.learnedCount,
                                path.skills.length,
                              );
                        return ChoiceChip(
                          key: ValueKey('star-trail-subject-${subject.name}'),
                          selected: subject == topic,
                          onSelected: (_) => onSelect(subject),
                          avatar: Icon(subject.icon, size: 20),
                          label: Text(
                            '${subject.label(s)} · ${s.starTrailCount((stars[subject] ?? 0).clamp(0, milestones.last))}'
                            '${progress == null ? '' : '\n$progress'}',
                          ),
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(
                  s.starTrailJourney,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 10),
              ChessGlass(
                radius: 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 14),
                    _Constellation(count: count, total: milestones.last),
                    const SizedBox(height: 12),
                    Text(
                      next == null
                          ? s.starTrailComplete
                          : s.starTrailNextBadge(next),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (var i = 0; i < milestones.length; i++)
                      _BadgeStop(
                        milestone: milestones[i],
                        name: [
                          s.starTrailStargazer,
                          s.starTrailMoonWalker,
                          s.starTrailStarCaptain,
                        ][i],
                        earned: count >= milestones[i],
                        icon: const [
                          Icons.auto_awesome_rounded,
                          Icons.nightlight_round,
                          Icons.rocket_launch_rounded,
                        ][i],
                        last: i == milestones.length - 1,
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
}

class TrailBandPicker extends StatelessWidget {
  const TrailBandPicker({
    super.key,
    required this.band,
    required this.onBand,
    this.enabled = true,
  });

  final TrailBand? band;
  final ValueChanged<TrailBand> onBand;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final age in TrailBand.values)
          ChoiceChip(
            key: ValueKey('skill-trail-band-${age.name}'),
            selected: age == band,
            onSelected: enabled ? (_) => onBand(age) : null,
            label: Text(switch (age) {
              TrailBand.early => s.skillTrailAgeEarly,
              TrailBand.middle => s.skillTrailAgeMiddle,
              TrailBand.older => s.skillTrailAgeOlder,
            }),
          ),
      ],
    );
  }
}

class _SkillTrail extends StatelessWidget {
  const _SkillTrail({
    required this.band,
    required this.onBand,
    required this.topic,
    required this.memories,
  });

  final TrailBand? band;
  final ValueChanged<TrailBand>? onBand;
  final KnowledgeTopic topic;
  final Map<KnowledgeTopic, StudyMemory> memories;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final theme = Theme.of(context);
    final selectedBand = band;
    final memory = memories[topic] ?? StudyMemory();
    final path = selectedBand == null
        ? null
        : LearningPathProgress(topic, selectedBand, memory);
    final learned = <String, TrailSkill>{
      for (final age in TrailBand.values)
        for (final skill in learningPath(topic, age))
          if (memory.hasLearned(skill.family)) skill.family: skill,
    }.values;

    return ChessGlass(
      radius: 28,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(s.skillTrailTitle, style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: 8),
          Text(s.skillTrailChooseAge),
          const SizedBox(height: 8),
          TrailBandPicker(
            band: selectedBand,
            onBand: onBand ?? (_) {},
            enabled: onBand != null,
          ),
          if (selectedBand == null) ...[
            const SizedBox(height: 12),
            Text(s.skillTrailChooseAgeHint),
          ] else ...[
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(topic.label(s), style: theme.textTheme.titleMedium),
            ),
            const SizedBox(height: 8),
            Text(s.skillTrailProgress(path!.learnedCount, path.skills.length)),
            if (path.skills.isEmpty)
              Text(s.skillTrailEmptyBand)
            else if (path.current == null)
              Text(s.skillTrailBandComplete)
            else ...[
              _SkillLine(
                icon: Icons.explore_rounded,
                title: s.skillTrailLearningNow,
                detail: path.current!.label(s),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 28),
                child: Text(s.skillTrailExamples(path.currentExamples)),
              ),
              if (path.next != null)
                _SkillLine(
                  icon: Icons.arrow_forward_rounded,
                  title: s.skillTrailNext,
                  detail: path.next!.label(s),
                ),
            ],
            const SizedBox(height: 8),
            ExpansionTile(
              key: ValueKey((topic, selectedBand)),
              tilePadding: EdgeInsets.zero,
              title: Text(s.subjectSyllabusTitle(topic.label(s))),
              leading: const Icon(Icons.menu_book_rounded),
              children: [
                SubjectSyllabus(
                  topic: topic,
                  band: selectedBand,
                  memory: memory,
                ),
              ],
            ),
            Text(s.skillTrailLearned, style: theme.textTheme.titleSmall),
            if (learned.isEmpty)
              Text(s.skillTrailNoneLearned)
            else
              for (final skill in learned)
                _SkillLine(
                  icon: Icons.check_circle_rounded,
                  title: skill.label(s),
                ),
          ],
        ],
      ),
    );
  }
}

class _SkillLine extends StatelessWidget {
  const _SkillLine({required this.icon, required this.title, this.detail});
  final IconData icon;
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(detail == null ? title : '$title: $detail')),
      ],
    ),
  );
}

class _BadgeStop extends StatelessWidget {
  const _BadgeStop({
    required this.milestone,
    required this.name,
    required this.earned,
    required this.icon,
    required this.last,
  });

  final int milestone;
  final String name;
  final bool earned;
  final IconData icon;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 58,
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: earned
                        ? colors.primaryContainer
                        : colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: earned ? colors.primary : colors.outlineVariant,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: earned
                        ? colors.onPrimaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 3,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: colors.outlineVariant,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4, bottom: last ? 4 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    s.starTrailBadge(milestone),
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    earned ? s.starTrailBadgeUnlocked : s.starTrailBadgeLocked,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (earned)
            Padding(
              padding: const EdgeInsets.only(top: 15),
              child: Align(
                alignment: Alignment.topCenter,
                child: Icon(Icons.check_circle_rounded, color: colors.primary),
              ),
            ),
        ],
      ),
    );
  }
}

class _Constellation extends StatelessWidget {
  const _Constellation({required this.count, required this.total});

  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final s = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        const height = 150.0;
        final width = constraints.maxWidth;
        Offset point(int index) {
          final row = index ~/ 4;
          final column = row.isOdd ? 3 - index % 4 : index % 4;
          return Offset(22 + (width - 44) * column / 3, 23 + row * 50.0);
        }

        return SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _TrailPainter(
                    points: [for (var i = 0; i < total; i++) point(i)],
                    color: colors.primary.withValues(alpha: .35),
                  ),
                ),
              ),
              for (var i = 0; i < total; i++)
                Positioned(
                  left: point(i).dx - 21,
                  top: point(i).dy - 21,
                  child: Semantics(
                    label: s.starTrailStop(
                      i + 1,
                      i < count
                          ? s.starTrailBadgeUnlocked
                          : s.starTrailBadgeLocked,
                    ),
                    child: ExcludeSemantics(
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < count
                              ? colors.tertiaryContainer
                              : colors.surfaceContainerHighest,
                          border: Border.all(
                            color: i < count
                                ? colors.tertiary
                                : colors.outlineVariant,
                          ),
                        ),
                        child: Icon(
                          i < count
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: i < count
                              ? colors.onTertiaryContainer
                              : colors.onSurfaceVariant,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TrailPainter extends CustomPainter {
  const _TrailPainter({required this.points, required this.color});
  final List<Offset> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_TrailPainter oldDelegate) =>
      color != oldDelegate.color || points != oldDelegate.points;
}
