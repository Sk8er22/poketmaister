import 'dart:async';

import 'package:poketmaister/data/math_practice/math_problem.dart';
import 'package:poketmaister/data/math_practice/math_progress.dart';
import 'package:flutter/foundation.dart';

export 'package:poketmaister/data/math_practice/math_problem.dart';

enum MathFeedback { none, invalid, incorrect, correct }

typedef MathAttempt = ({MathProblem problem, int answer, bool correct});

class MathPracticeController extends ChangeNotifier {
  MathPracticeController({MathProgress progress = const MathProgress()})
    : operation = progress.operation,
      _index = progress.questionIndex,
      _problemSeed = progress.problemSeed,
      _authoredProblem = progress.authoredProblem,
      instruction = progress.instruction,
      solvedCount = progress.solvedCount,
      totalAttempts = progress.totalAttempts,
      attempts = progress.attempts,
      lastAnswer = progress.lastAnswer {
    if (lastAnswer case final answer?) {
      _recordAnswer(answer);
    }
  }

  static const advanceDelay = Duration(milliseconds: 1100);
  static final _wholeNumber = RegExp(r'^-?\d+$');
  static final _chatAnswer = RegExp(
    r'^(?:(?:my answer is|the answer is|mi respuesta es|la respuesta es)\s+)?(-?\d+)[.!]?$',
    caseSensitive: false,
  );

  Timer? _advance;
  MathAttempt? _latestAttempt;
  MathAttempt? get latestAttempt => _latestAttempt;

  MathOperation operation;
  int _index;
  int? _problemSeed;
  MathProblem? _authoredProblem;
  String? instruction;
  int revision = 0;
  int questionRevision = 0;
  int solvedCount;
  int totalAttempts;
  int attempts;
  int? lastAnswer;
  MathFeedback feedback = MathFeedback.none;
  int? numberLinePosition;
  String? answerDraft;
  bool numberLineExpanded = false;
  MathProblem get problem =>
      _authoredProblem ??
      MathProblem.forIndex(operation, _problemSeed ?? _index);
  bool get solved => feedback == MathFeedback.correct;
  bool get hasProgress =>
      operation != MathOperation.addition ||
      totalAttempts > 0 ||
      _problemSeed != null ||
      _authoredProblem != null;
  MathProgress get progress => MathProgress(
    operation: operation,
    questionIndex: _index,
    solvedCount: solvedCount,
    totalAttempts: totalAttempts,
    attempts: attempts,
    lastAnswer: lastAnswer,
    problemSeed: _problemSeed,
    authoredProblem: _authoredProblem,
    instruction: instruction,
  );
  String? get recentActivity => totalAttempts == 0
      ? null
      : '$solvedCount solved; $totalAttempts attempts';

  /// The answer is supplied only to ground the coach; the coach should not
  /// reveal it unless the learner asks for the answer explicitly.
  Map<String, Object?> get coachContext => {
    'operation': operation.name,
    if (instruction != null) 'exerciseInstruction': instruction,
    'expression': problem.expression,
    'left': problem.left,
    'right': problem.right,
    'answer': problem.answer,
    'attempts': attempts,
    'lastAnswer': lastAnswer,
    'lastAnswerCorrect': lastAnswer == null ? null : solved,
    'solvedCount': solvedCount,
    'totalAttempts': totalAttempts,
    if (_latestAttempt case final latest?)
      'latestAttempt': {
        'expression': latest.problem.expression,
        'submittedAnswer': latest.answer,
        'correct': latest.correct,
      },
    if (numberLinePosition != null) 'numberLinePosition': numberLinePosition,
    'instruction':
        'Help with a hint first; do not reveal the answer unless explicitly requested.',
  };

  void selectOperation(MathOperation next) {
    if (next == operation) return;
    operation = next;
    _index = 0;
    _problemSeed = null;
    _authoredProblem = null;
    instruction = null;
    _resetQuestion();
    _changed();
  }

  void startExercise({required MathOperation operation, required int seed}) {
    if (this.operation == operation &&
        _problemSeed == seed &&
        _authoredProblem == null) {
      return;
    }
    this.operation = operation;
    _index = 0;
    _problemSeed = seed;
    _authoredProblem = null;
    instruction = null;
    _resetQuestion();
    _changed();
  }

  void startAuthoredExercise(
    MathProblem problem, {
    required String instruction,
  }) {
    operation = problem.operation;
    _index = 0;
    _problemSeed = null;
    _authoredProblem = problem;
    this.instruction = instruction;
    _resetQuestion();
    _changed();
  }

  bool trySubmitChatAnswer(String text) {
    final answer = _chatAnswer.firstMatch(text.trim())?.group(1);
    if (answer == null) return false;
    submit(answer);
    return true;
  }

  void submit(String input) {
    if (solved) return;
    final trimmed = input.trim();
    answerDraft = trimmed;
    final answer = _wholeNumber.hasMatch(trimmed)
        ? int.tryParse(trimmed)
        : null;
    if (answer == null) {
      feedback = MathFeedback.invalid;
    } else {
      _recordAnswer(answer);
      attempts++;
      totalAttempts++;
      if (solved) {
        solvedCount++;
        if (_authoredProblem == null) {
          _advance = Timer(advanceDelay, nextQuestion);
        }
      }
    }
    _changed();
  }

  void _recordAnswer(int answer) {
    final current = problem;
    final correct = answer == current.answer;
    lastAnswer = answer;
    feedback = correct ? MathFeedback.correct : MathFeedback.incorrect;
    _latestAttempt = (problem: current, answer: answer, correct: correct);
  }

  void nextQuestion() {
    if (!solved) return;
    _index++;
    _problemSeed = null;
    _authoredProblem = null;
    instruction = null;
    _resetQuestion();
    _changed();
  }

  void _resetQuestion() {
    questionRevision++;
    _latestAttempt = null;
    _advance?.cancel();
    _advance = null;
    feedback = MathFeedback.none;
    attempts = 0;
    lastAnswer = null;
    numberLinePosition = null;
    answerDraft = null;
  }

  @override
  void dispose() {
    _advance?.cancel();
    super.dispose();
  }

  void _changed() {
    revision++;
    notifyListeners();
  }
}
