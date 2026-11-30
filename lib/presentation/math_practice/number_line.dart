// ignore_for_file: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/data/math_practice/math_problem.dart';

/// An optional scratchpad: moving the marker never submits an answer.
class NumberLine extends StatefulWidget {
  const NumberLine({
    required this.problem,
    this.initialPosition,
    this.initiallyExpanded = false,
    this.onPositionChanged,
    this.onExpansionChanged,
    super.key,
  });

  final MathProblem problem;
  final int? initialPosition;
  final bool initiallyExpanded;
  final ValueChanged<int>? onPositionChanged;
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<NumberLine> createState() => _NumberLineState();
}

class _NumberLineState extends State<NumberLine> {
  late int _position = widget.initialPosition ?? widget.problem.left;

  void _move(int position) {
    setState(() => _position = position);
    widget.onPositionChanged?.call(position);
  }

  @override
  void didUpdateWidget(covariant NumberLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.problem.expression != widget.problem.expression) {
      _position = widget.problem.left;
    }
  }

  @override
  Widget build(BuildContext context) {
    final es = Localizations.localeOf(context).languageCode == 'es';
    String t(String en, String spanish) => es ? spanish : en;
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ExpansionTile(
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      title: Text(t('Explore a number line', 'Explora la recta numérica')),
      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      children: [
        Text(
          t(
            'Start at ${widget.problem.left}. Move one step at a time.',
            'Empieza en ${widget.problem.left}. Muévete paso a paso.',
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          label: t('Position: $_position', 'Posición: $_position'),
          child: ExcludeSemantics(
            child: AnimatedSwitcher(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: Row(
                key: ValueKey(_position),
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (
                    var value = _position - 2;
                    value <= _position + 2;
                    value++
                  )
                    Column(
                      children: [
                        Icon(
                          value == _position ? Icons.location_on : Icons.remove,
                          color: value == _position
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outline,
                        ),
                        Text(
                          '$value',
                          style: value == _position
                              ? theme.textTheme.titleMedium
                              : theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _move(_position - 1),
              icon: const Icon(Icons.arrow_back),
              label: Text(t('Step left', 'Paso a la izquierda')),
            ),
            OutlinedButton.icon(
              onPressed: () => _move(_position + 1),
              icon: const Icon(Icons.arrow_forward),
              label: Text(t('Step right', 'Paso a la derecha')),
            ),
            TextButton(
              onPressed: _position == widget.problem.left
                  ? null
                  : () => _move(widget.problem.left),
              child: Text(t('Reset', 'Reiniciar')),
            ),
          ],
        ),
      ],
    );
  }
}
