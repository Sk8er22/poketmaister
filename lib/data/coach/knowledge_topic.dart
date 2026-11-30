/// An isolated subject for the local coach and its bundled grounding material.
enum KnowledgeTopic {
  chess('assets/knowledge/coach_context.txt'),
  damas('assets/knowledge/damas_context.txt'),
  math('assets/knowledge/math_context.txt'),
  english('assets/knowledge/english_context.txt'),
  logic('assets/knowledge/logic_context.txt'),
  geography('assets/knowledge/geography_context.txt'),
  physics('assets/knowledge/physics_context.txt');

  const KnowledgeTopic(this.contextAsset);

  final String contextAsset;

  bool get usesLessonPractice => switch (this) {
    chess || damas || math => false,
    english || logic || geography || physics => true,
  };

  bool get isBoardGame => this == chess || this == damas;
}
