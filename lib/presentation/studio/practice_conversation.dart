// ignore_for_file: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:poketmaister/presentation/studio/studio_chat.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/topic_labels.dart';

/// Uses the session's transcript and composer alongside the focused activity.
class PracticeConversation extends StatelessWidget {
  const PracticeConversation({
    required this.topic,
    required this.studio,
    required this.messages,
    required this.busy,
    required this.expanded,
    required this.onSend,
    required this.draft,
    required this.rememberDraft,
    this.showActivation = false,
    this.onVisual,
    super.key,
  });

  final KnowledgeTopic topic;
  final StudioController studio;
  final List<StudioMessage> messages;
  final bool busy;
  final bool expanded;
  final ValueChanged<String> onSend;
  final bool showActivation;
  final OpenCoachVisual? onVisual;
  final String draft;
  final ValueChanged<String> rememberDraft;

  @override
  Widget build(BuildContext context) {
    final s = context.l10n;
    final conversation = CoachConversation(
      key: ValueKey(topic),
      draft: draft,
      rememberDraft: rememberDraft,
      composerKey: ValueKey('practice-${topic.name}-prompt'),
      studio: studio,
      messages: messages,
      busy: busy,
      onSend: onSend,
      onVisual: onVisual,
      professorAsset: topic.professorAsset,
      prompt: s.sessionAskCoach,
      showActivation: expanded && showActivation,
      focusPreview: !expanded,
      examples: [
        if (topic.usesLessonPractice) s.lessonHintRequest,
        topic.lessonExample(s) ?? s.examplePlan,
      ],
    );
    if (!expanded) return conversation;
    return ChessGlass(
      padding: const EdgeInsets.all(14),
      radius: 21,
      child: SizedBox(
        height: (MediaQuery.sizeOf(context).height * .62).clamp(285, 580),
        child: conversation,
      ),
    );
  }
}
