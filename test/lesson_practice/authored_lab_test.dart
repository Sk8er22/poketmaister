import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';

void main() {
  test('authored lab exercises replace and reset current state', () {
    final lab = LessonLabState();
    expect(lab.currentSentence.chunks, contains('She'));
    lab.changeSentence(0, add: true);
    lab.useSentence((
      chunks: ['today.', 'Birds', 'sing', 'songs'],
      order: [1, 2, 3, 0],
    ));
    expect(lab.currentSentence.chunks, contains('Birds'));
    expect(lab.sentence, isEmpty);
    lab.usePattern((terms: [10, 13, 16], options: [18, 19, 20], step: 3));
    expect(lab.currentPattern.terms, [10, 13, 16]);
    lab.prepareExercise(4);
    expect(lab.currentPattern.terms, isNot([10, 13, 16]));
    lab.dispose();
  });
}
