// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/presentation/studio/subject_syllabus.dart';

void main() {
  testWidgets('shows earned evidence out of order and current skill', (
    tester,
  ) async {
    final memory = StudyMemory();
    memory.recordSkillDemonstration('addition', 'one', caption: '2 + 2 = 4');
    memory.recordSkillDemonstration(
      'multiplication',
      'two',
      caption: '2 × 3 = 6',
    );
    memory.recordSkillDemonstration(
      'multiplication',
      'three',
      caption: '3 × 3 = 9',
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SubjectSyllabus(
              topic: KnowledgeTopic.math,
              band: TrailBand.early,
              memory: memory,
            ),
          ),
        ),
      ),
    );
    final read = find.byKey(const ValueKey('read-chapter-addition'));
    final first = find.byKey(const ValueKey('syllabus-addition-exercise-0'));
    final second = find.byKey(const ValueKey('syllabus-addition-exercise-1'));
    expect(tester.getCenter(read).dy, greaterThan(tester.getCenter(first).dy));
    expect(tester.getCenter(read).dy, lessThan(tester.getCenter(second).dy));
    await tester.tap(read);
    await tester.pumpAndSettle();
    expect(find.text('Worked example'), findsOneWidget);
    expect(find.text('Try another example'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('close-chapter')));
    await tester.pumpAndSettle();
    expect(memory.skillExamples('addition'), 1);
    final addition = find.byKey(const ValueKey('syllabus-addition'));
    final subtraction = find.byKey(const ValueKey('syllabus-subtraction'));
    final multiplication = find.byKey(
      const ValueKey('syllabus-multiplication'),
    );
    expect(
      tester.getTopLeft(addition).dy,
      lessThan(tester.getTopLeft(subtraction).dy),
    );
    expect(
      tester.getTopLeft(subtraction).dy,
      lessThan(tester.getTopLeft(multiplication).dy),
    );
    expect(
      find.descendant(of: addition, matching: find.text('Learning now')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: subtraction, matching: find.text('Coming up')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: multiplication,
        matching: find.text('You learned this!'),
      ),
      findsOneWidget,
    );
    expect(find.text('Exercise 1 done: 2 + 2 = 4'), findsOneWidget);
    expect(find.text('1 of 6 learned'), findsOneWidget);
    expect(find.text('Exercise 1: Coming up'), findsNothing);
    expect(find.text('Exercise 1 done: 2 × 3 = 6'), findsNothing);
    await tester.tap(find.text('You learned this!'));
    await tester.pumpAndSettle();
    expect(find.text('Exercise 1 done: 2 × 3 = 6'), findsOneWidget);
    expect(find.text('Exercise 2 done: 3 × 3 = 9'), findsOneWidget);
    expect(find.text('Exercise 2: Practice next'), findsOneWidget);
    await tester.tap(
      find.descendant(of: subtraction, matching: find.text('Coming up')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Exercise 1: Coming up'), findsOneWidget);
    expect(find.text('Exercise 2: Coming up'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('summary follows remaining skills and completion', (
    tester,
  ) async {
    final memory = StudyMemory();
    late Strings s;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Builder(
          builder: (context) {
            s = context.l10n;
            return const SizedBox();
          },
        ),
      ),
    );
    final path = LearningPathProgress(
      KnowledgeTopic.math,
      TrailBand.early,
      memory,
    );
    final skills = path.skills;
    expect(
      syllabusSummary(path, s),
      s.syllabusCurrentNextSummary(skills[0].label(s), skills[1].label(s)),
    );
    for (final skill in skills) {
      memory.recordSkillDemonstration(skill.family, 'one');
      memory.recordSkillDemonstration(skill.family, 'two');
    }
    expect(syllabusSummary(path, s), s.syllabusComplete);
  });
}
