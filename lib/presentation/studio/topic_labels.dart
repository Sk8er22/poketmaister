import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:material_ui/material_ui.dart';

extension TopicLabels on KnowledgeTopic {
  String get professor => switch (this) {
    KnowledgeTopic.chess => 'Chaissy',
    KnowledgeTopic.damas => 'Daimy',
    KnowledgeTopic.math => 'Maithy',
    KnowledgeTopic.english => 'ClAIre',
    KnowledgeTopic.logic => 'BlAIse',
    KnowledgeTopic.geography => 'AtlAIs',
    KnowledgeTopic.physics => 'NovAI',
  };

  String get professorAsset => usesLessonPractice
      ? 'assets/images/poketmaister_professor.png'
      : 'assets/images/professor_${professor.toLowerCase()}.png';

  String chatTitle(Strings s) => '$professor · ${label(s)}';

  String sessionOpening(Strings s, {required bool lab}) => switch (this) {
    KnowledgeTopic.chess => s.sessionOpenChess,
    KnowledgeTopic.damas => s.sessionOpenDamas,
    KnowledgeTopic.math => s.sessionOpenMath,
    KnowledgeTopic.english => lab ? s.sessionOpenEnglish : s.sessionOpenQuiz,
    KnowledgeTopic.logic => lab ? s.sessionOpenLogic : s.sessionOpenQuiz,
    KnowledgeTopic.geography =>
      lab ? s.sessionOpenGeography : s.sessionOpenQuiz,
    KnowledgeTopic.physics => lab ? s.sessionOpenPhysics : s.sessionOpenQuiz,
  };

  String label(Strings s) => switch (this) {
    KnowledgeTopic.chess => s.topicChess,
    KnowledgeTopic.damas => s.topicDamas,
    KnowledgeTopic.math => s.topicMath,
    KnowledgeTopic.english => s.topicEnglish,
    KnowledgeTopic.logic => s.topicLogic,
    KnowledgeTopic.geography => s.topicGeography,
    KnowledgeTopic.physics => s.topicPhysics,
  };

  IconData get icon => switch (this) {
    KnowledgeTopic.chess => Icons.grid_on_rounded,
    KnowledgeTopic.damas => Icons.blur_circular_rounded,
    KnowledgeTopic.math => Icons.calculate_outlined,
    KnowledgeTopic.english => Icons.translate_rounded,
    KnowledgeTopic.logic => Icons.extension_outlined,
    KnowledgeTopic.geography => Icons.public,
    KnowledgeTopic.physics => Icons.science_outlined,
  };

  String? lessonExample(Strings s) => switch (this) {
    KnowledgeTopic.english => s.lessonEnglishExample,
    KnowledgeTopic.logic => s.lessonLogicExample,
    KnowledgeTopic.geography => s.lessonGeographyExample,
    KnowledgeTopic.physics => s.lessonPhysicsExample,
    KnowledgeTopic.chess || KnowledgeTopic.damas || KnowledgeTopic.math => null,
  };
}

extension CoachVisualLabels on CoachVisual {
  String label(Strings s) => switch (this) {
    CoachVisual.motion => s.visualMotion,
    CoachVisual.forces => s.visualForce,
    CoachVisual.heatFlow => s.visualHeat,
    CoachVisual.mapScale => s.visualMapScale,
    CoachVisual.latitude => s.visualLatitude,
    CoachVisual.sentence => s.visualSentence,
    CoachVisual.pattern => s.visualPattern,
    CoachVisual.numberLine => s.visualNumberLine,
  };

  IconData get icon => switch (this) {
    CoachVisual.motion => Icons.speed_rounded,
    CoachVisual.forces => Icons.compare_arrows_rounded,
    CoachVisual.heatFlow => Icons.thermostat_rounded,
    CoachVisual.mapScale => Icons.straighten_rounded,
    CoachVisual.latitude => Icons.public_rounded,
    CoachVisual.sentence => Icons.translate_rounded,
    CoachVisual.pattern => Icons.extension_outlined,
    CoachVisual.numberLine => Icons.linear_scale_rounded,
  };
}

extension CoachHighlightLabels on CoachHighlight {
  String label(Strings s) => switch (this) {
    CoachHighlight.leftForce => s.coachHighlightLeftForce,
    CoachHighlight.rightForce => s.coachHighlightRightForce,
    CoachHighlight.netForce => s.coachHighlightNetForce,
    CoachHighlight.leftHeatBlock => s.coachHighlightLeftHeatBlock,
    CoachHighlight.rightHeatBlock => s.coachHighlightRightHeatBlock,
    CoachHighlight.heatTransfer => s.coachHighlightHeatTransfer,
    CoachHighlight.equator => s.coachHighlightEquator,
    CoachHighlight.latitudeMarker => s.coachHighlightLatitudeMarker,
  };
}
