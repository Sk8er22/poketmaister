// ignore_for_file: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';
import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/presentation/lesson_practice/scale_motion_labs.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';
import 'package:poketmaister/presentation/lesson_practice/word_pattern_labs.dart';

void main() {
  test('pattern feedback explains descending and changing rules', () {
    final s = lookupStrings(const Locale('en'));
    final descending = (
      terms: <int>[10, 8, 6, 4],
      options: <int>[1, 2, 3],
      step: -2,
    );
    expect(
      patternObservation(s, descending, 2).result.toLowerCase(),
      contains('subtract 2'),
    );
    final geometric = (
      terms: <int>[2, 4, 8, 16],
      options: <int>[30, 32, 34],
      step: 16,
    );
    final wrong = patternObservation(s, geometric, 30);
    expect(wrong.correct, isFalse);
    expect(wrong.result, contains('30'));
    expect(wrong.result.toLowerCase(), contains('multiply by 2'));
    final alternating = (
      terms: <int>[1, 3, 6, 8],
      options: <int>[9, 10, 11],
      step: 3,
    );
    expect(patternObservation(s, alternating, 10).result, contains('2'));
    expect(patternObservation(s, alternating, 10).result, contains('3'));
  });

  test('pattern grading follows every term, not a stale stored step', () {
    final s = lookupStrings(const Locale('en'));
    final exercise = (
      terms: <int>[2, 4, 8, 16],
      options: <int>[24, 32, 34],
      step: 8,
    );
    expect(patternObservation(s, exercise, 24).correct, isFalse);
    expect(patternObservation(s, exercise, 32).correct, isTrue);
    expect(patternObservation(s, exercise, 32).result, contains('32'));
  });

  test('alternating feedback uses the actual next phase', () {
    final s = lookupStrings(const Locale('en'));
    final exercise = (
      terms: <int>[10, 7, 9, 6, 8],
      options: <int>[5, 10, 11],
      step: -3,
    );
    final result = patternObservation(s, exercise, 5);
    expect(result.correct, isTrue);
    expect(result.result, contains('-3'));
    expect(result.result, contains('+2'));
  });

  test('both sentence orders format names, pronouns and punctuation', () {
    final cases = [
      (
        chunks: ['yesterday.', 'Maya', 'visited', 'the bakery'],
        order: [1, 2, 3, 0],
        expected: 'Yesterday, Maya visited the bakery.',
      ),
      (
        chunks: ['last week.', 'She', 'drove', 'the old car'],
        order: [1, 2, 3, 0],
        expected: 'Last week, she drove the old car.',
      ),
      (
        chunks: ['this morning.', 'I', 'climbed', 'the hill'],
        order: [1, 2, 3, 0],
        expected: 'This morning, I climbed the hill.',
      ),
    ];
    for (final item in cases) {
      final exercise = (chunks: item.chunks, order: item.order);
      final accepted = sentenceAcceptedOrders(exercise);
      expect(accepted, hasLength(2));
      expect(sentenceOrderIsCorrect(exercise, accepted.first), isTrue);
      expect(sentenceOrderIsCorrect(exercise, accepted.last), isTrue);
      expect(formatSentence(exercise, accepted.last), item.expected);
      expect(sentenceOrderIsCorrect(exercise, [0, 1, 3, 2]), isFalse);
      expect(closestSentenceOrder(exercise, [0, 1, 3, 2]), accepted.last);
    }
  });

  test('article omission matching is exact and preserves noun phrases', () {
    final apple = (
      chunks: ['I', 'ate', 'an apple', 'yesterday.'],
      order: [0, 1, 2, 3],
    );
    expect(
      sentenceMissingArticlePhrase(apple, 'I ate apple yesterday'),
      'an apple',
    );
    expect(
      sentenceMissingArticlePhrase(apple, 'Yesterday, I ate apple.'),
      'an apple',
    );
    expect(
      sentenceMissingArticlePhrase(apple, 'I ate an apple yesterday'),
      isNull,
    );
    expect(
      sentenceMissingArticlePhrase(apple, 'Why did I eat an apple?'),
      isNull,
    );
    expect(sentenceMissingArticlePhrase(apple, 'I ate apple today'), isNull);
    final bread = (
      chunks: ['She', 'ate', 'bread', 'yesterday.'],
      order: [0, 1, 2, 3],
    );
    expect(
      sentenceMissingArticlePhrase(bread, 'She ate bread yesterday'),
      isNull,
    );
    final baker = (
      chunks: ['The baker', 'read', 'a book', 'yesterday.'],
      order: [0, 1, 2, 3],
    );
    expect(
      sentenceMissingArticlePhrase(baker, 'Baker read a book yesterday'),
      'The baker',
    );
    expect(
      sentenceMissingArticlePhrase(baker, 'The baker read book yesterday'),
      'a book',
    );
    expect(
      sentenceMissingArticlePhrase(baker, 'Baker read book yesterday'),
      isNull,
    );
  });

  test('sentence submission snapshots and notifies once', () {
    final lab = LessonLabState();
    var notifications = 0;
    lab.addListener(() => notifications++);
    final order = [0, 1, 2, 3];
    lab.submitSentence(order, correct: true);
    order.clear();
    expect(lab.sentence, [0, 1, 2, 3]);
    expect(lab.sentenceCorrect, isTrue);
    expect(notifications, 1);
    lab.submitSentence(lab.sentence, correct: false);
    expect(lab.sentence, [0, 1, 2, 3]);
    expect(notifications, 2);
    lab.dispose();
  });

  testWidgets('incomplete typed answer replaces success and clears on edit', (
    tester,
  ) async {
    final lab = LessonLabState();
    lab.useSentence((
      chunks: ['He', 'drove', 'the old car', 'yesterday.'],
      order: [0, 1, 2, 3],
    ));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SentenceLab(spanish: false, session: lab),
          ),
        ),
      ),
    );
    lab.submitSentence([0, 1, 2, 3], correct: true);
    await tester.pump();
    lab.submitIncompleteSentence(
      'he drove old car yesterday',
      'Add the missing article: the old car.',
    );
    await tester.pump();
    expect(find.text('he drove old car yesterday'), findsOneWidget);
    expect(find.text('Add the missing article: the old car.'), findsOneWidget);
    expect(find.byKey(const ValueKey('placed-2')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('word-0')));
    await tester.pump();
    expect(find.text('he drove old car yesterday'), findsNothing);
    expect(find.text('Add the missing article: the old car.'), findsNothing);
    lab.submitSentence([0, 1, 2, 3], correct: true);
    await tester.pump();
    expect(lab.sentenceCorrect, isTrue);
    expect(lab.sentenceAttempt, isNull);
    lab.submitIncompleteSentence('old', 'feedback');
    lab.useSentence((
      chunks: ['She', 'ate', 'bread', 'today.'],
      order: [0, 1, 2, 3],
    ));
    await tester.pump();
    expect(lab.sentenceAttempt, isNull);
    expect(lab.sentenceFeedback, isNull);
    await tester.pumpWidget(const SizedBox());
    lab.dispose();
  });

  testWidgets('fronted time is accepted and formatted', (tester) async {
    final lab = LessonLabState();
    final observations = <LabObservation>[];
    lab.useSentence((
      chunks: ['yesterday.', 'Maya', 'visited', 'the bakery'],
      order: [1, 2, 3, 0],
    ));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SentenceLab(
              spanish: false,
              session: lab,
              onObserved: observations.add,
            ),
          ),
        ),
      ),
    );
    for (final word in ['yesterday.', 'Maya', 'visited', 'the bakery']) {
      await tester.tap(find.text(word));
      await tester.pump();
    }
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(lab.sentenceCorrect, isTrue);
    expect(observations.single.correct, isTrue);
    expect(observations.single.input, 'Yesterday, Maya visited the bakery.');
    expect(
      observations.single.result,
      contains('Yesterday, Maya visited the bakery.'),
    );
    await tester.pumpWidget(const SizedBox());
    lab.dispose();
  });

  testWidgets('fronted time correction identifies the closest role', (
    tester,
  ) async {
    final lab = LessonLabState();
    final observations = <LabObservation>[];
    lab.useSentence((
      chunks: ['yesterday.', 'Maya', 'visited', 'the bakery'],
      order: [1, 2, 3, 0],
    ));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SentenceLab(
              spanish: false,
              session: lab,
              onObserved: observations.add,
            ),
          ),
        ),
      ),
    );
    for (final word in ['yesterday.', 'Maya', 'the bakery', 'visited']) {
      await tester.tap(find.text(word));
      await tester.pump();
    }
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(observations.single.correct, isFalse);
    expect(observations.single.input, 'Yesterday, Maya the bakery visited.');
    expect(observations.single.result, contains('verb follows the subject'));
    expect(observations.single.result, contains('visited'));
    await tester.pumpWidget(const SizedBox());
    lab.dispose();
  });

  testWidgets('sentence correction explains the first misplaced chunk', (
    tester,
  ) async {
    final observations = <LabObservation>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SentenceLab(spanish: false, onObserved: observations.add),
          ),
        ),
      ),
    );
    for (final word in ['goes', 'She', 'to school', 'every day.']) {
      await tester.tap(find.text(word));
      await tester.pump();
    }
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(observations.single.result, contains('goes'));
    expect(observations.single.result, contains('She'));
    expect(observations.single.result, contains('subject'));
    expect(find.text(observations.single.result), findsOneWidget);
  });

  testWidgets('authored sentence and sequence render and grade their content', (
    tester,
  ) async {
    final lab = LessonLabState();
    lab.useSentence((
      chunks: ['today.', 'Birds', 'sing', 'songs'],
      order: [1, 2, 3, 0],
    ));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SentenceLab(spanish: false, session: lab),
          ),
        ),
      ),
    );
    for (final word in ['Birds', 'songs', 'sing', 'today.']) {
      await tester.tap(find.text(word));
      await tester.pump();
    }
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(find.textContaining('verb follows the subject'), findsOneWidget);
    expect(find.textContaining('sing'), findsWidgets);
    lab.usePattern((terms: [10, 13, 16], options: [18, 19, 20], step: 3));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PatternLab(spanish: false, session: lab),
          ),
        ),
      ),
    );
    await tester.tap(find.widgetWithText(ChoiceChip, '19'));
    await tester.pump();
    expect(find.textContaining('16 + 3 = 19'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    lab.dispose();
  });

  testWidgets('lab controls produce useful results with reduced motion', (
    tester,
  ) async {
    Future<void> show(Widget lab) => tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: SingleChildScrollView(child: lab),
          ),
        ),
      ),
    );

    await show(const SentenceLab(spanish: false));
    for (final word in ['She', 'goes', 'to school', 'every day.']) {
      await tester.tap(find.text(word));
      await tester.pump();
    }
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(find.textContaining('She goes to school every day.'), findsWidgets);

    await show(const PatternLab(spanish: false));
    await tester.tap(find.widgetWithText(ChoiceChip, '10'));
    await tester.pump();
    expect(find.textContaining('8 + 2 = 10'), findsOneWidget);

    await show(const MapScaleLab(spanish: false));
    tester.widget<Slider>(find.byType(Slider)).onChanged!(5);
    await tester.pump();
    expect(find.text('Real distance: 20 km'), findsOneWidget);
    expect(find.textContaining('1:500,000'), findsOneWidget);

    await show(const MotionLab(spanish: false));
    await tester.tap(find.text('Advance 1 s'));
    await tester.pump();
    expect(find.text('5.0 m · 1.0 s'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('0.0 m · 0.0 s'), findsOneWidget);
  });
}
