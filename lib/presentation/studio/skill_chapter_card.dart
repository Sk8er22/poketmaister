// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/skill_chapter.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';

class SkillChapterCard extends StatelessWidget {
  const SkillChapterCard({
    super.key,
    required this.topic,
    required this.skill,
    this.onContinue,
  });

  final KnowledgeTopic topic;
  final TrailSkill skill;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final chapter = chapterFor(topic, skill, s);
    final theme = Theme.of(context);
    return ChessGlass(
      radius: 22,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            s.chapterTitle,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            skill.label(s),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Text(chapter.explanation, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: .09),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.chapterExample,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(chapter.example, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
          if (onContinue != null) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const ValueKey('chapter-continue'),
              onPressed: onContinue,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(s.chapterContinue),
            ),
          ],
        ],
      ),
    );
  }
}
