import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';
import 'package:poketmaister/presentation/studio/syllabus_panel.dart';
import '../support/scripted_inference.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/presentation/studio/skill_chapter_card.dart';
import 'package:poketmaister/presentation/studio/star_trail.dart';
import 'package:poketmaister/presentation/studio/subject_syllabus.dart';

class _Store extends Fake implements StudioStore {
  @override
  Future<String?> loadStudyMemory(String account, KnowledgeTopic topic) async =>
      null;
}

void main() {
  testWidgets('progression actions have at least 48 logical pixels', (
    tester,
  ) async {
    const topic = KnowledgeTopic.math;
    final skill = learningPath(topic, TrailBand.early).first;
    Future<void> show(Widget child) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      );
      await tester.pumpAndSettle();
    }

    void expectTarget(Key key) {
      final size = tester.getSize(find.byKey(key));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }

    await show(SkillChapterCard(topic: topic, skill: skill, onContinue: () {}));
    expectTarget(const ValueKey('chapter-continue'));
    await show(
      SubjectSyllabus(
        topic: topic,
        band: TrailBand.early,
        memory: StudyMemory(),
      ),
    );
    expectTarget(ValueKey('read-chapter-${skill.family}'));
    expectTarget(ValueKey('syllabus-${skill.family}'));
    await show(
      SizedBox(
        height: 700,
        child: StarTrailView(
          topic: topic,
          stars: const {},
          onSelect: (_) {},
          onPlay: (_) {},
        ),
      ),
    );
    expectTarget(const ValueKey('star-trail-play'));
    expectTarget(const ValueKey('star-trail-subject-math'));
    await show(TrailBandPicker(band: TrailBand.early, onBand: (_) {}));
    expectTarget(const ValueKey('skill-trail-band-early'));
  });
  testWidgets('home subject selector has a 48 pixel target', (tester) async {
    final workspace = KnowledgeStudio(
      StudioController(
        account: 'learner',
        store: _Store(),
        coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess'),
        preferences: const StudioPreferences(
          live: false,
          trailBand: TrailBand.early,
        ),
        language: 'English',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: HomeSyllabus(workspace: workspace),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final size = tester.getSize(
      find.byKey(const ValueKey('home-syllabus-subject')),
    );
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    await tester.pumpWidget(const SizedBox.shrink());
    workspace.dispose();
  });
}
