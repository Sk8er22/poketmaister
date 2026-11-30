/// A whole-number problem with a guaranteed integer answer.
enum MathOperation {
  addition('+'),
  subtraction('−'),
  multiplication('×'),
  division('÷');

  const MathOperation(this.symbol);
  final String symbol;
}

class MathProblem {
  const MathProblem(this.operation, this.left, this.right, this.answer);
  final MathOperation operation;
  final int left;
  final int right;
  final int answer;

  String get expression => '$left ${operation.symbol} $right';

  /// Generates small, friendly problems without requiring network access.
  factory MathProblem.forIndex(MathOperation operation, int index) {
    final a = 2 + (index * 7 + 3) % 9;
    final b = 2 + (index * 5 + 1 + index ~/ 9) % 9;
    return switch (operation) {
      MathOperation.addition => MathProblem(operation, a, b, a + b),
      MathOperation.subtraction => MathProblem(operation, a + b, b, a),
      MathOperation.multiplication => MathProblem(operation, a, b, a * b),
      MathOperation.division => MathProblem(operation, a * b, b, a),
    };
  }
}
