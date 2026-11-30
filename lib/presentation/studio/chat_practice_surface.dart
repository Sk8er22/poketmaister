import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';

/// The model can select this fixed component, never define arbitrary widgets.
class ChatPracticeSurface extends StatefulWidget {
  const ChatPracticeSurface({
    required this.topic,
    required this.child,
    this.visual,
    this.highlight,
    super.key,
  });

  final KnowledgeTopic topic;
  final CoachVisual? visual;
  final CoachHighlight? highlight;
  final Widget child;

  static String componentFor(KnowledgeTopic topic) => switch (topic) {
    KnowledgeTopic.chess => 'ChessBoard',
    KnowledgeTopic.damas => 'DraughtsBoard',
    KnowledgeTopic.math => 'NumberPractice',
    KnowledgeTopic.english => 'SentenceLab',
    KnowledgeTopic.logic => 'PatternLab',
    KnowledgeTopic.geography => 'MapScaleLab',
    KnowledgeTopic.physics => 'MotionLab',
  };

  String get component => visual != null && visual!.topic == topic
      ? visual!.component
      : componentFor(topic);

  CoachHighlight? get activeHighlight =>
      visual?.topic == topic && highlight?.visual == visual ? highlight : null;

  @override
  State<ChatPracticeSurface> createState() => _ChatPracticeSurfaceState();
}

class _ChatPracticeSurfaceState extends State<ChatPracticeSurface> {
  late MessageProcessor<ComponentImplementation> _processor;
  late final ValueNotifier<Widget> _content;

  @override
  void initState() {
    super.initState();
    _content = ValueNotifier(widget.child);
    _createSurface();
  }

  @override
  void didUpdateWidget(covariant ChatPracticeSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    _content.value = widget.child;
    if (oldWidget.component != widget.component) {
      _processor.dispose();
      _createSurface();
    } else if (oldWidget.activeHighlight != widget.activeHighlight) {
      _updateComponent();
    }
  }

  void _createSurface() {
    final component = widget.component;
    _processor = MessageProcessor<ComponentImplementation>(
      catalogs: [
        CatalogImplementation(
          id: 'https://poketmaister.local/a2ui/chat-practice',
          protocolVersion: A2uiProtocolVersion.v1_0,
          components: [
            ComponentImplementation(
              name: component,
              schema: Schema.object(
                properties: {
                  if (_parts.isNotEmpty)
                    'highlight': Schema.string(
                      enumValues: ['none', ..._parts.map((part) => part.name)],
                    ),
                },
              ),
              builder: (_, node, _, _) => KeyedSubtree(
                key: NodeKey(node.instanceId),
                child: ValueListenableBuilder<Widget>(
                  valueListenable: _content,
                  builder: (_, child, _) => child,
                ),
              ),
            ),
          ],
        ),
      ],
    );
    _processor.processMessages([
      {
        'version': '1.0',
        'createSurface': {
          'surfaceId': 'practice',
          'catalogId': 'https://poketmaister.local/a2ui/chat-practice',
        },
      },
    ]);
    _updateComponent();
  }

  List<CoachHighlight> get _parts {
    final visual = widget.visual;
    if (visual == null || visual.topic != widget.topic) return const [];
    return CoachHighlight.forVisual(visual).toList();
  }

  void _updateComponent() {
    _processor.processMessages([
      {
        'version': '1.0',
        'updateComponents': {
          'surfaceId': 'practice',
          'components': [
            {
              'id': 'root',
              'component': widget.component,
              if (_parts.isNotEmpty)
                'highlight': widget.activeHighlight?.name ?? 'none',
            },
          ],
        },
      },
    ]);
  }

  @override
  void dispose() {
    _processor.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surface = _processor.model.getSurface('practice');
    if (surface == null) return const SizedBox.shrink();
    final child = A2uiSurface(surface: surface);
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(widget.component),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: const Cubic(.23, 1, .32, 1),
      child: child,
      builder: (context, progress, child) => Opacity(
        opacity: .72 + .28 * progress,
        child: Transform.translate(
          offset: Offset(0, 9 * (1 - progress)),
          child: child,
        ),
      ),
    );
  }
}
