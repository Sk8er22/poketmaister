enum SequenceRuleKind { arithmetic, geometric, alternating }

class SequenceRule {
  const SequenceRule._(
    this.kind,
    this.answer,
    this.transitions,
    this.last, {
    this.ratio,
  });

  final SequenceRuleKind kind;
  final int answer;
  final List<int> transitions;
  final int last;
  final int? ratio;

  int get nextDelta => answer - last;

  static SequenceRule? fromTerms(List<int> terms) {
    if (terms.length < 3) return null;
    final deltas = List<int>.generate(
      terms.length - 1,
      (i) => terms[i + 1] - terms[i],
    );
    if (deltas.first != 0 && deltas.every((d) => d == deltas.first)) {
      return SequenceRule._(
        SequenceRuleKind.arithmetic,
        terms.last + deltas.first,
        deltas,
        terms.last,
      );
    }
    if (terms.first != 0 && terms[1] % terms.first == 0) {
      final ratio = terms[1] ~/ terms.first;
      if (ratio >= 2 &&
          ratio <= 10 &&
          List.generate(
            terms.length - 1,
            (i) => i,
          ).every((i) => terms[i + 1] == terms[i] * ratio)) {
        return SequenceRule._(
          SequenceRuleKind.geometric,
          terms.last * ratio,
          deltas,
          terms.last,
          ratio: ratio,
        );
      }
    }
    if (deltas.length >= 3 &&
        deltas[0] != 0 &&
        deltas[1] != 0 &&
        deltas[0] != deltas[1] &&
        List.generate(
          deltas.length,
          (i) => i,
        ).every((i) => deltas[i] == deltas[i % 2])) {
      return SequenceRule._(
        SequenceRuleKind.alternating,
        terms.last + deltas[deltas.length % 2],
        deltas,
        terms.last,
      );
    }
    return null;
  }
}
