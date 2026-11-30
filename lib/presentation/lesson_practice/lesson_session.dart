import 'package:flutter/foundation.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';

bool quizAnswerCanRetry(KnowledgeTopic topic, bool correct) =>
    topic == KnowledgeTopic.english && !correct;

/// Interactive lesson state shared by Practice and Chat for one subject.
class LessonSession extends ChangeNotifier {
  bool exploring = false;
  ({bool exploring, CoachVisual? visual, CoachHighlight? highlight})?
  exerciseBeforeTool;
  CoachVisual? inlineVisual;
  int experimentStep = 0;

  void setExperimentStep(int value) {
    if (experimentStep == value) return;
    experimentStep = value;
    revision++;
    notifyListeners();
  }

  CoachVisual? visual;
  CoachHighlight? highlight;
  int round = 0;
  int revision = 0;
  int activityEpoch = 0;
  int questionIndex = 0;
  int? selected;
  int? prediction;

  void predict(int index) {
    if (index < 0 || selected != null || prediction == index) return;
    prediction = index;
    revision++;
    notifyListeners();
  }

  int score = 0;
  bool _missedCurrent = false;
  List<LessonQuestion>? _questions;

  List<LessonQuestion> questions(KnowledgeTopic topic, String language) =>
      _questions ?? lessonQuestions(topic, language, round: round);

  void useRound(List<LessonQuestion> questions) {
    _questions = List.unmodifiable(questions);
    next(newRound: true);
  }

  final lab = LessonLabState();

  void selectAnswer(int index, {required bool correct}) {
    selected = index;
    prediction = null;
    revision++;
    if (correct && !_missedCurrent) score++;
    if (!correct) _missedCurrent = true;
    notifyListeners();
  }

  void retry() {
    selected = null;
    prediction = null;
    revision++;
    notifyListeners();
  }

  @override
  void dispose() {
    lab.dispose();
    super.dispose();
  }

  void next({required bool newRound}) {
    inlineVisual = null;
    experimentStep = 0;
    prediction = null;
    visual = null;
    highlight = null;
    selected = null;
    _missedCurrent = false;
    revision++;
    if (newRound) {
      round++;
      questionIndex = 0;
      score = 0;
    } else {
      questionIndex++;
    }
    notifyListeners();
  }
}

class LessonLabState extends ChangeNotifier {
  void update(void Function() change) {
    change();
    notifyListeners();
  }

  int exerciseSeed = 0;
  int exerciseRevision = 0;
  int wordRevision = 0;
  SentenceExercise? _sentenceExercise;
  SequenceExercise? _patternExercise;
  SentenceExercise get currentSentence =>
      _sentenceExercise ?? sentenceExercise(exerciseSeed);
  SequenceExercise get currentPattern =>
      _patternExercise ?? sequenceExercise(exerciseSeed);

  void useSentence(SentenceExercise exercise) {
    exerciseRevision++;
    _sentenceExercise = (
      chunks: List.unmodifiable(exercise.chunks),
      order: List.unmodifiable(exercise.order),
    );
    sentence.clear();
    sentenceCorrect = null;
    sentenceAttempt = null;
    sentenceFeedback = null;
    wordRevision++;
    notifyListeners();
  }

  void usePattern(SequenceExercise exercise) {
    exerciseRevision++;
    _patternExercise = (
      terms: List.unmodifiable(exercise.terms),
      options: List.unmodifiable(exercise.options),
      step: exercise.step,
    );
    sequenceChoice = null;
    wordRevision++;
    notifyListeners();
  }

  void prepareExercise(int seed) {
    exerciseRevision++;
    exerciseSeed = seed + 1;
    _sentenceExercise = null;
    _patternExercise = null;
    kilometresPerCm = (1 + (seed % 7)).toDouble();
    latitude = ((seed % 15 - 7) * 10).toDouble();
    leftForce = (1 + (seed % 10)).toDouble();
    rightForce = (1 + (seed ~/ 10 % 10)).toDouble();
    leftTemperature = (10 + (seed % 13) * 5).toDouble();
    rightTemperature = (10 + (seed ~/ 13 % 13) * 5).toDouble();
    speed = (2 + (seed % 8)).toDouble();
    distance = 0;
    seconds = 0;
    sentence.clear();
    sentenceCorrect = null;
    sentenceAttempt = null;
    sentenceFeedback = null;
    sequenceChoice = null;
    mapPrediction = null;
    mapPredictionBaseline = null;
    mapPredictionCorrect = null;
    forcePrediction = null;
    forcePredictionCorrect = null;
    notifyListeners();
  }

  void changeSentence(int word, {required bool add}) {
    if (add) {
      sentence.add(word);
    } else {
      sentence.remove(word);
    }
    sentenceCorrect = null;
    sentenceAttempt = null;
    sentenceFeedback = null;
    wordRevision++;
    notifyListeners();
  }

  void submitSentence(List<int> order, {required bool correct}) {
    final snapshot = List<int>.of(order);
    sentence
      ..clear()
      ..addAll(snapshot);
    sentenceCorrect = correct;
    sentenceAttempt = null;
    sentenceFeedback = null;
    wordRevision++;
    notifyListeners();
  }

  void submitIncompleteSentence(String input, String feedback) {
    sentence.clear();
    sentenceCorrect = false;
    sentenceAttempt = input;
    sentenceFeedback = feedback;
    wordRevision++;
    notifyListeners();
  }

  void gradeSentence(bool correct) {
    sentenceCorrect = correct;
    sentenceAttempt = null;
    sentenceFeedback = null;
    wordRevision++;
    notifyListeners();
  }

  void clearSentence() {
    sentence.clear();
    sentenceCorrect = null;
    sentenceAttempt = null;
    sentenceFeedback = null;
    wordRevision++;
    notifyListeners();
  }

  void chooseSequence(int value) {
    sequenceChoice = value;
    wordRevision++;
    notifyListeners();
  }

  int? mapPrediction;
  double? mapPredictionBaseline;
  bool? mapPredictionCorrect;
  int? forcePrediction;
  bool? forcePredictionCorrect;

  void predictMap(int direction) {
    mapPrediction = direction;
    mapPredictionBaseline = kilometresPerCm;
    mapPredictionCorrect = null;
    notifyListeners();
  }

  bool? checkMapPrediction() {
    if (mapPrediction == null || mapPredictionBaseline == null) return null;
    final actual = kilometresPerCm.compareTo(mapPredictionBaseline!);
    mapPredictionCorrect = actual == mapPrediction;
    mapPrediction = null;
    notifyListeners();
    return mapPredictionCorrect;
  }

  void predictForce(int direction) {
    forcePrediction = direction;
    forcePredictionCorrect = null;
    notifyListeners();
  }

  bool? checkForcePrediction() {
    if (forcePrediction == null) return null;
    forcePredictionCorrect =
        (rightForce - leftForce).compareTo(0) == forcePrediction;
    forcePrediction = null;
    notifyListeners();
    return forcePredictionCorrect;
  }

  double kilometresPerCm = 2;
  double latitude = 20;
  double leftForce = 3;
  double rightForce = 7;
  double leftTemperature = 60;
  double rightTemperature = 20;
  double speed = 5;
  double distance = 0;
  double seconds = 0;
  final sentence = <int>[];
  bool? sentenceCorrect;
  String? sentenceAttempt;
  String? sentenceFeedback;
  int? sequenceChoice;
}

/// A committed action and its known result, in the current interface language.
typedef LabObservation = ({String input, String result, bool? correct});
