import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';

import '../support/scripted_inference.dart';

void main() {
  test(
    'the model can only select a visual registered for this subject',
    () async {
      var selection = 'heatFlow';
      var part = 'heatTransfer';
      List<String>? offered;
      List<String>? offeredParts;
      final coach = LocalCoach(
        ScriptedInference((_, schema) {
          final properties = schema['properties']! as Map;
          final visual = properties['visual'] as Map?;
          offered = (visual?['enum'] as List?)?.cast<String>();
          final highlight = properties['highlight'] as Map?;
          offeredParts = (highlight?['enum'] as List?)?.cast<String>();
          return jsonEncode({
            'reply': 'Let’s look at an example.',
            'move': '',
            'practice': 'none',
            'visual': selection,
            'highlight': part,
          });
        }),
        'Chess',
        topicContexts: const {KnowledgeTopic.physics: 'Physics concepts'},
      );

      Future<CoachReply> ask(String question) => coach.adviseTopic(
        topic: KnowledgeTopic.physics,
        language: 'English',
        question: question,
        position: const {},
        recentChat: const [],
        candidateMoves: const {},
      );

      final valid = await ask('Could you walk me through a related idea?');
      expect(valid.visual, CoachVisual.heatFlow);
      expect(offered, ['none', 'motion', 'forces', 'heatFlow']);
      expect(valid.highlight, CoachHighlight.heatTransfer);
      expect(
        offeredParts,
        containsAll(['leftForce', 'rightForce', 'netForce']),
      );
      expect(offeredParts, isNot(contains('equator')));

      part = 'leftForce';
      expect(
        (await ask('Could you walk me through a related idea?')).highlight,
        isNull,
      );
      part = 'arbitraryPart';
      expect(
        (await ask('Could you walk me through a related idea?')).highlight,
        isNull,
      );

      selection = 'latitude';
      expect(
        (await ask('Could you walk me through a related idea?')).visual,
        isNull,
      );
      selection = 'customScript';
      expect(
        (await ask('Could you walk me through a related idea?')).visual,
        isNull,
      );

      selection = 'heatFlow';
      expect(
        (await ask('Show me a force diagram.')).visual,
        CoachVisual.forces,
      );
      expect(
        (await ask('Explain net force without a diagram.')).visual,
        isNull,
      );
      expect(offered, isNull);
      expect(offeredParts, isNull);
      part = 'rightForce';
      final explicit = await ask('Highlight the left force arrow.');
      expect(explicit.visual, CoachVisual.forces);
      expect(explicit.highlight, CoachHighlight.leftForce);
      expect(
        (await ask('Do not highlight the left force arrow.')).highlight,
        isNull,
      );
    },
  );

  test('sentence guidance allows time at either end', () {
    final en = CoachVisual.sentence.explanation(spanish: false);
    final es = CoachVisual.sentence.explanation(spanish: true);
    expect(en, contains('beginning or end'));
    expect(es, contains('principio o al final'));
  });

  test('common visual requests resolve locally in English and Spanish', () {
    expect(
      CoachHighlight.forQuestion(
        KnowledgeTopic.physics,
        'Point out the left arrow',
        active: CoachVisual.forces,
      ),
      CoachHighlight.leftForce,
    );
    expect(
      CoachHighlight.forQuestion(
        KnowledgeTopic.physics,
        'Resalta la flecha hacia la derecha.',
      ),
      CoachHighlight.rightForce,
    );
    expect(
      CoachHighlight.forQuestion(
        KnowledgeTopic.physics,
        'Compare the left and right force',
      ),
      isNull,
    );
    expect(
      CoachVisual.forQuestion(
        KnowledgeTopic.physics,
        'Muéstrame la conducción de calor',
      ),
      CoachVisual.heatFlow,
    );
    expect(
      CoachVisual.forQuestion(
        KnowledgeTopic.geography,
        '¿Qué significa 20° de latitud?',
      ),
      CoachVisual.latitude,
    );
    expect(
      CoachVisual.forQuestion(KnowledgeTopic.logic, 'open a pattern'),
      CoachVisual.pattern,
    );
    expect(
      CoachVisual.forQuestion(KnowledgeTopic.chess, 'open a force diagram'),
      isNull,
    );
  });
}
