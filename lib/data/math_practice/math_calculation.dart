import 'package:poketmaister/data/math_practice/math_problem.dart';

/// Evaluates a single whole-number expression from a direct chat question.
class MathCalculation {
  const MathCalculation._(this.operation, this.left, this.right, this.explain);

  static final _question = RegExp(
    r'^(?:what is|what’s|what\x27s|how much is|calculate|solve|explain|'
    r'cu[aá]nto (?:es|da)|calcula|resuelve|explica)\s+',
  );
  static final _explanation = RegExp(
    r'[?.!]?\s+(?:explain(?: briefly| in (?:one|a) short sentence)?|'
    r'expl[ií]calo(?: brevemente| en una frase(?: corta)?)?)[.!?]?$',
  );
  static final _end = RegExp(r'\s*(?:=\s*)?[?.!]$');
  static final _expression = RegExp(
    r'^(-?[0-9]{1,6}|[a-záéíóúüñ]+)\s*'
    r'(\+|-|[×*x÷/]|plus|minus|times|divided by|m[aá]s|menos|por|dividido (?:por|entre)|entre)\s*'
    r'(-?[0-9]{1,6}|[a-záéíóúüñ]+)$',
  );
  static const _english = [
    'zero',
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
    'ten',
    'eleven',
    'twelve',
  ];
  static const _spanish = [
    'cero',
    'uno',
    'dos',
    'tres',
    'cuatro',
    'cinco',
    'seis',
    'siete',
    'ocho',
    'nueve',
    'diez',
    'once',
    'doce',
  ];
  final MathOperation operation;
  final int left;
  final int right;
  final bool explain;

  static MathCalculation? tryParse(String input) {
    if (input.length > 180) return null;
    final text = input
        .trim()
        .toLowerCase()
        .replaceAll('−', '-')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirst(RegExp(r'^¿'), '');
    final explain =
        text.startsWith('explain ') ||
        text.startsWith('explica ') ||
        _explanation.hasMatch(text);
    final expression = text
        .replaceFirst(_question, '')
        .replaceFirst(_explanation, '')
        .replaceFirst(_end, '')
        .trim();
    final match = _expression.firstMatch(expression);
    if (match == null) return null;
    final left = _number(match[1]!);
    final right = _number(match[3]!);
    if (left == null || right == null) return null;
    final operation = switch (match[2]) {
      '+' || 'plus' || 'más' || 'mas' => MathOperation.addition,
      '-' || 'minus' || 'menos' => MathOperation.subtraction,
      '×' || '*' || 'x' || 'times' || 'por' => MathOperation.multiplication,
      _ => MathOperation.division,
    };
    return MathCalculation._(operation, left, right, explain);
  }

  static int? _number(String token) {
    final digits = int.tryParse(token);
    if (digits != null) return digits;
    final english = _english.indexOf(token);
    if (english != -1) return english;
    final spanish = _spanish.indexOf(token);
    return spanish == -1 ? null : spanish;
  }

  /// Null represents division by zero.
  String? get solution {
    final result = switch (operation) {
      MathOperation.addition => '${left + right}',
      MathOperation.subtraction => '${left - right}',
      MathOperation.multiplication => '${left * right}',
      MathOperation.division => _quotient,
    };
    if (result == null) return null;
    final equation = '$left ${operation.symbol} $right = $result';
    if (!explain) return equation;
    final check = switch (operation) {
      MathOperation.addition => '$result − $right = $left',
      MathOperation.subtraction => '$result + $right = $left',
      MathOperation.multiplication when right != 0 =>
        '$result ÷ $right = $left',
      MathOperation.multiplication when left != 0 => '$result ÷ $left = $right',
      MathOperation.multiplication => null,
      MathOperation.division =>
        '${result.contains('/') ? '($result)' : result} × $right = $left',
    };
    return check == null ? equation : '$equation\n$check';
  }

  String? get _quotient {
    if (right == 0) return null;
    if (left % right == 0) return '${left ~/ right}';
    final gcd = left.abs().gcd(right.abs());
    final numerator = right < 0 ? -left : left;
    return '${numerator ~/ gcd}/${right.abs() ~/ gcd}';
  }
}
