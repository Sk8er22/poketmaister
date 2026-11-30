import 'package:poketmaister/app/l10n/strings.dart';
import 'package:poketmaister/presentation/math_practice/math_feedback.dart';
import 'package:poketmaister/presentation/math_practice/math_practice_controller.dart';
import 'package:poketmaister/presentation/math_practice/number_line.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// A self-contained practice surface. A coach can be added below the drill.
class MathPractice extends StatefulWidget {
  const MathPractice({
    required this.controller,
    this.coachingPanel,
    this.onMarkerMoved,
    this.onNextAuthoredExercise,
    this.inline = false,
    super.key,
  });
  final MathPracticeController controller;
  final Widget? coachingPanel;
  final ValueChanged<int>? onMarkerMoved;
  final VoidCallback? onNextAuthoredExercise;
  final bool inline;

  @override
  State<MathPractice> createState() => _MathPracticeState();
}

class _MathPracticeState extends State<MathPractice> {
  final _answer = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncAnswer);
    _syncAnswer();
  }

  @override
  void didUpdateWidget(covariant MathPractice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.controller, widget.controller)) return;
    oldWidget.controller.removeListener(_syncAnswer);
    widget.controller.addListener(_syncAnswer);
    _syncAnswer();
  }

  void _syncAnswer() {
    final controller = widget.controller;
    final value =
        controller.answerDraft ?? controller.lastAnswer?.toString() ?? '';
    if (value == _answer.text) return;
    _answer.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _submitOrAdvance() {
    final controller = widget.controller;
    if (controller.solved) {
      final generate = widget.onNextAuthoredExercise;
      if (controller.instruction != null && generate != null) {
        generate();
      } else {
        controller.nextQuestion();
      }
      _focus.requestFocus();
    } else {
      controller.submit(_answer.text);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncAnswer);
    _answer.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final es = Localizations.localeOf(context).languageCode == 'es';
    String t(String en, String spanish) => es ? spanish : en;
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final theme = Theme.of(context);
        final labels = <MathOperation, String>{
          MathOperation.addition: t('Addition', 'Suma'),
          MathOperation.subtraction: t('Subtraction', 'Resta'),
          MathOperation.multiplication: t('Multiplication', 'Multiplicación'),
          MathOperation.division: t('Division', 'División'),
        };
        final feedback = switch (c.feedback) {
          MathFeedback.none => '',
          MathFeedback.invalid => t(
            'Enter a whole number.',
            'Introduce un número entero.',
          ),
          MathFeedback.incorrect => mathRetryFeedback(
            lookupStrings(Localizations.localeOf(context)),
            c.problem,
            c.lastAnswer!,
          ),
          MathFeedback.correct => t('That’s right!', '¡Correcto!'),
        };
        final content = Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    t('Practice maths', 'Practica matemáticas'),
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 14),
                  ChessGlass(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          t('Choose an operation', 'Elige una operación'),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final operation in MathOperation.values)
                              ChoiceChip(
                                label: Text(
                                  '${operation.symbol}  ${labels[operation]}',
                                ),
                                selected: c.operation == operation,
                                onSelected: (_) => c.selectOperation(operation),
                              ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        if (c.instruction case final instruction?) ...[
                          Text(instruction, style: theme.textTheme.bodyLarge),
                          const SizedBox(height: 16),
                        ],
                        Semantics(
                          label:
                              '${c.problem.left} ${labels[c.operation]} ${c.problem.right}',
                          child: AnimatedSwitcher(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            child: Text(
                              '${c.problem.expression} = ?',
                              key: ValueKey(c.problem.expression),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (c.operation == MathOperation.addition ||
                            c.operation == MathOperation.subtraction ||
                            c.numberLineExpanded) ...[
                          const SizedBox(height: 8),
                          NumberLine(
                            key: ValueKey((
                              c.problem.expression,
                              c.numberLineExpanded,
                            )),
                            problem: c.problem,
                            initialPosition: c.numberLinePosition,
                            initiallyExpanded: c.numberLineExpanded,
                            onPositionChanged: (value) {
                              c.numberLinePosition = value;
                              widget.onMarkerMoved?.call(value);
                            },
                            onExpansionChanged: (value) =>
                                c.numberLineExpanded = value,
                          ),
                        ],
                        const SizedBox(height: 20),
                        TextField(
                          key: const ValueKey('math-answer'),
                          controller: _answer,
                          onChanged: (value) => c.answerDraft = value,
                          focusNode: _focus,
                          readOnly: c.solved,
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: true,
                          ),
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(16),
                          ],
                          textInputAction: TextInputAction.done,
                          onEditingComplete: () {},
                          onSubmitted: (_) => _submitOrAdvance(),
                          decoration: InputDecoration(
                            labelText: t('Your answer', 'Tu respuesta'),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            feedback,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color:
                                  c.feedback == MathFeedback.incorrect ||
                                      c.feedback == MathFeedback.invalid
                                  ? theme.colorScheme.error
                                  : c.solved
                                  ? lessonSuccessColor(context)
                                  : theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _submitOrAdvance,
                          child: Text(
                            c.solved
                                ? t('Next question', 'Siguiente pregunta')
                                : t('Check', 'Comprobar'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${t('Solved', 'Resueltos')}: ${c.solvedCount}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  if (widget.coachingPanel != null) ...[
                    const SizedBox(height: 16),
                    widget.coachingPanel!,
                  ],
                ],
              ),
            ),
          ),
        );
        return widget.inline ? content : SingleChildScrollView(child: content);
      },
    );
  }
}
