import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/data/math_practice/math_problem.dart';

String mathRetryFeedback(Strings s, MathProblem problem, int choice) {
  final (check, expected) = switch (problem.operation) {
    MathOperation.addition => ('$choice − ${problem.right}', problem.left),
    MathOperation.subtraction => ('$choice + ${problem.right}', problem.left),
    MathOperation.multiplication when problem.right != 0 => (
      '$choice ÷ ${problem.right}',
      problem.left,
    ),
    MathOperation.multiplication when problem.left != 0 => (
      '$choice ÷ ${problem.left}',
      problem.right,
    ),
    MathOperation.multiplication => ('', 0),
    MathOperation.division => ('$choice × ${problem.right}', problem.left),
  };
  return check.isEmpty
      ? s.mathRetryZeroProduct(choice)
      : s.mathRetryInverse(choice, check, expected);
}
