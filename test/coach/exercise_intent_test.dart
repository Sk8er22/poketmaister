import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/local_coach.dart';

void main() {
  test('recognizes focused exercise and set requests', () {
    const requests = {
      'and now an exercise about past tense': 'past tense',
      'no, give me a nex exercise about past tenses': 'past tenses',
      'can you quiz me on irregular verbs?': 'irregular verbs',
      'give me a set of practice questions on fractions': 'fractions',
      'a set of questions on fractions': 'fractions',
      'give me some practice questions on fractions': 'fractions',
      'practice questions about gravity': 'gravity',
      'ahora dame ejercicios sobre el pasado': 'el pasado',
      'hazme un cuestionario sobre verbos irregulares': 'verbos irregulares',
      'I’d like to practise past tense': 'past tense',
      'let’s practice past tense': 'past tense',
      'give me some past tense exercises': 'past tense',
      'make three questions about past tense': 'past tense',
      'a new set of exercises on map scales': 'map scales',
      'quiz me on the topic we just discussed': 'the topic we just discussed',
    };
    for (final entry in requests.entries) {
      expect(
        LocalCoach.newExerciseTopic(entry.key, KnowledgeTopic.english),
        KnowledgeTopic.english,
        reason: entry.key,
      );
      expect(LocalCoach.studyFocus(entry.key), entry.value, reason: entry.key);
    }
  });

  test('explicit subject changes and existing questions remain distinct', () {
    expect(
      LocalCoach.newExerciseTopic(
        'and now an exercise about physics',
        KnowledgeTopic.english,
      ),
      KnowledgeTopic.physics,
    );
    expect(
      LocalCoach.newExerciseTopic(
        'Generate an English exercise.',
        KnowledgeTopic.math,
      ),
      KnowledgeTopic.english,
    );
    for (final request in [
      'Why is my answer about physics wrong?',
      'Explain this practice question',
      'What do you think about past tense?',
      'Can you explain the exercise about fractions?',
      'I have a question about physics',
      'I practise past tense every day',
      'How do I practise past tense?',
      'Can you explain my past tense exercises?',
    ]) {
      expect(
        LocalCoach.newExerciseTopic(request, KnowledgeTopic.english),
        isNull,
        reason: request,
      );
    }
  });
}
