import 'package:poketmaister/data/math_practice/math_problem.dart';

class MathProgress {
  const MathProgress({
    this.operation = MathOperation.addition,
    this.questionIndex = 0,
    this.solvedCount = 0,
    this.totalAttempts = 0,
    this.attempts = 0,
    this.lastAnswer,
    this.problemSeed,
    this.authoredProblem,
    this.instruction,
  });

  final MathOperation operation;
  final int questionIndex;
  final int solvedCount;
  final int totalAttempts;
  final int attempts;
  final int? lastAnswer;
  final int? problemSeed;
  final MathProblem? authoredProblem;
  final String? instruction;

  Map<String, Object?> toJson() => {
    'operation': operation.name,
    'questionIndex': questionIndex,
    'solvedCount': solvedCount,
    'totalAttempts': totalAttempts,
    'attempts': attempts,
    'lastAnswer': lastAnswer,
    'problemSeed': problemSeed,
    if (authoredProblem case final p?)
      'authoredProblem': {
        'operation': p.operation.name,
        'left': p.left,
        'right': p.right,
        'answer': p.answer,
      },
    if (instruction != null) 'instruction': instruction,
  };

  static MathProgress? fromJson(Object? data) {
    if (data is! Map<String, dynamic>) return null;
    final operation = MathOperation.values.asNameMap()[data['operation']];
    final questionIndex = data['questionIndex'];
    final solvedCount = data['solvedCount'];
    final totalAttempts = data['totalAttempts'];
    final attempts = data['attempts'];
    final lastAnswer = data['lastAnswer'];
    final rawSeed = data['problemSeed'];
    if (operation == null ||
        questionIndex is! int ||
        questionIndex < 0 ||
        solvedCount is! int ||
        solvedCount < questionIndex ||
        totalAttempts is! int ||
        totalAttempts < solvedCount ||
        attempts is! int ||
        attempts < 0 ||
        attempts > totalAttempts ||
        (rawSeed != null && rawSeed is! int) ||
        (lastAnswer != null && lastAnswer is! int) ||
        (lastAnswer == null) != (attempts == 0)) {
      return null;
    }
    MathProblem? authoredProblem;
    final rawProblem = data['authoredProblem'];
    final instruction = data['instruction'];
    if ((rawProblem == null) != (instruction == null)) return null;
    if (rawProblem != null) {
      if (rawProblem is! Map ||
          instruction is! String ||
          instruction.trim().isEmpty) {
        return null;
      }
      final op = MathOperation.values.asNameMap()[rawProblem['operation']];
      final left = rawProblem['left'];
      final right = rawProblem['right'];
      final answer = rawProblem['answer'];
      if (op != operation || left is! int || right is! int || answer is! int) {
        return null;
      }
      final valid = switch (op!) {
        MathOperation.addition => left + right == answer,
        MathOperation.subtraction => left - right == answer,
        MathOperation.multiplication => left * right == answer,
        MathOperation.division => right != 0 && answer * right == left,
      };
      if (!valid) return null;
      authoredProblem = MathProblem(op, left, right, answer);
    }
    // Legacy snapshots used a nine-question cycle; preserve the open problem.
    final seed = !data.containsKey('problemSeed') && questionIndex >= 9
        ? questionIndex % 9
        : rawSeed as int?;
    final currentSolved =
        lastAnswer ==
        (authoredProblem ??
                MathProblem.forIndex(operation, seed ?? questionIndex))
            .answer;
    final previouslySolved = solvedCount - (currentSolved ? 1 : 0);
    if (previouslySolved < questionIndex ||
        previouslySolved > totalAttempts - attempts) {
      return null;
    }
    return MathProgress(
      operation: operation,
      questionIndex: questionIndex,
      solvedCount: solvedCount,
      totalAttempts: totalAttempts,
      attempts: attempts,
      lastAnswer: lastAnswer as int?,
      problemSeed: seed,
      authoredProblem: authoredProblem,
      instruction: instruction as String?,
    );
  }
}
