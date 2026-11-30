// ignore_for_file: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';
import 'package:poketmaister/data/lesson_practice/sequence_rule.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_practice.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';

String? explainPattern(
  Strings s,
  SequenceExercise exercise, {
  int? choice,
  bool hint = false,
}) {
  final rule = SequenceRule.fromTerms(exercise.terms);
  if (rule == null) return null;
  return explainSequenceRule(s, rule, choice: choice, hint: hint);
}

String explainSequenceRule(
  Strings s,
  SequenceRule rule, {
  int? choice,
  bool hint = false,
}) {
  final description = switch (rule.kind) {
    SequenceRuleKind.geometric => s.patternRuleGeometric(rule.ratio!),
    SequenceRuleKind.arithmetic when rule.nextDelta < 0 =>
      s.patternRuleSubtract(-rule.nextDelta),
    SequenceRuleKind.arithmetic => s.patternRuleArithmetic(
      _signed(rule.nextDelta),
    ),
    SequenceRuleKind.alternating => s.patternRuleAlternating(
      _signed(rule.transitions[0]),
      _signed(rule.transitions[1]),
    ),
  };
  final operation = rule.kind == SequenceRuleKind.geometric
      ? '× ${rule.ratio}'
      : '${rule.nextDelta < 0 ? '-' : '+'} ${rule.nextDelta.abs()}';
  final observed = rule.transitions
      .map(
        (delta) => rule.kind == SequenceRuleKind.geometric
            ? '× ${rule.ratio}'
            : _signed(delta),
      )
      .join(', ');
  final equation = '${rule.last} $operation = ${hint ? '?' : rule.answer}';
  if (hint || choice == null) return '$description ($observed) $equation';
  final prefix = choice == rule.answer
      ? s.labSequenceGenericCorrect(rule.answer)
      : s.labSequenceGenericRetry(choice);
  return '$prefix $description ($observed) $equation';
}

LabObservation patternObservation(
  Strings s,
  SequenceExercise exercise,
  int choice,
) {
  final rule = SequenceRule.fromTerms(exercise.terms);
  final correct = rule == null ? null : choice == rule.answer;
  final feedback = rule == null
      ? s.patternRuleUnverified
      : explainSequenceRule(s, rule, choice: choice);
  return (
    input: [...exercise.terms, choice].join(', '),
    result: feedback,
    correct: correct,
  );
}

String sentenceOrderHint(Strings s, SentenceExercise exercise) =>
    exercise.chunks[exercise.order.last].endsWith('?')
    ? s.labSentenceQuestionHint
    : s.labSentenceOrderHint;

LabObservation sentenceObservation(
  Strings s,
  SentenceExercise exercise,
  List<int> order,
) {
  final correct = sentenceOrderIsCorrect(exercise, order);
  final sentence = formatSentence(exercise, order);
  if (correct) {
    return (
      input: sentence,
      result: s.labSentenceVerified(sentence),
      correct: true,
    );
  }
  final expected = closestSentenceOrder(exercise, order);
  final first = order.asMap().entries.firstWhere(
    (entry) =>
        entry.key >= expected.length || entry.value != expected[entry.key],
  );
  final role = exercise.order.indexOf(expected[first.key]);
  final question = exercise.chunks[exercise.order.last].endsWith('?');
  final reason = switch (role) {
    0 when question => s.labSentenceQuestionAuxiliaryHint,
    1 when question => s.labSentenceQuestionSubjectHint,
    2 when question => s.labSentenceQuestionVerbObjectHint,
    3 when question => s.labSentenceQuestionTimeHint,
    0 => s.labSentenceSubjectReason,
    1 => s.labSentenceVerbReason,
    2 => s.labSentenceObjectReason,
    _ => s.labSentenceTimeReason,
  };
  return (
    input: sentence,
    result: s.labSentenceMisplaced(
      exercise.chunks[first.value],
      first.key + 1,
      reason,
      exercise.chunks[expected[first.key]],
    ),
    correct: false,
  );
}

/// An offline sentence-building exercise that works in a page or chat card.
class SentenceLab extends StatefulWidget {
  const SentenceLab({
    required this.spanish,
    this.session,
    this.onObserved,
    this.onNextExercise,
    super.key,
  });

  final bool spanish;
  final LessonLabState? session;
  final ValueChanged<LabObservation>? onObserved;
  final VoidCallback? onNextExercise;

  @override
  State<SentenceLab> createState() => _SentenceLabState();
}

class _SentenceLabState extends State<SentenceLab> {
  final _local = LessonLabState();
  LessonLabState get _state => widget.session ?? _local;
  SentenceExercise get _exercise => _state.currentSentence;
  List<String> get _words => _exercise.chunks;
  List<int> get _placed => _state.sentence;
  bool? get _correct => _state.sentenceCorrect;

  @override
  void dispose() {
    _local.dispose();
    super.dispose();
  }

  void _check(Strings s) {
    final observation = sentenceObservation(s, _exercise, _placed);
    _state.submitSentence(_placed, correct: observation.correct!);
    widget.onObserved?.call(observation);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _state,
    builder: (context, _) => _buildSentence(context),
  );

  Widget _buildSentence(BuildContext context) {
    final s = context.l10n;
    final es = widget.spanish;
    final theme = Theme.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          es ? 'Construye la frase' : 'Build the sentence',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(sentenceOrderHint(s, _exercise)),
        const SizedBox(height: 12),
        AnimatedContainer(
          duration: duration,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _correct == null
                  ? theme.colorScheme.outlineVariant
                  : _correct!
                  ? lessonSuccessColor(context)
                  : theme.colorScheme.error,
            ),
          ),
          child: _state.sentenceAttempt != null
              ? Text(_state.sentenceAttempt!)
              : _placed.isEmpty
              ? Text(
                  es ? 'Tu frase aparecerá aquí' : 'Your sentence appears here',
                )
              : Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final id in _placed)
                      ActionChip(
                        key: ValueKey('placed-$id'),
                        label: Text(_words[id]),
                        tooltip: es
                            ? 'Quitar ${_words[id]}'
                            : 'Remove ${_words[id]}',
                        onPressed: () => _state.changeSentence(id, add: false),
                      ),
                  ],
                ),
        ),
        if (_placed.length == _exercise.order.length) ...[
          const SizedBox(height: 8),
          Text(formatSentence(_exercise, _placed)),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var id = 0; id < _words.length; id++)
              if (!_placed.contains(id))
                ActionChip(
                  key: ValueKey('word-$id'),
                  label: Text(_words[id]),
                  tooltip: es ? 'Añadir ${_words[id]}' : 'Add ${_words[id]}',
                  onPressed: () => _state.changeSentence(id, add: true),
                ),
          ],
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: _placed.length == _exercise.order.length
              ? () => _check(s)
              : null,
          child: Text(es ? 'Comprobar' : 'Check'),
        ),
        if (_correct != null) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              _state.sentenceFeedback ??
                  sentenceObservation(s, _exercise, _placed).result,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          TextButton(
            onPressed: _correct == true
                ? (widget.onNextExercise ??
                      () => _state.prepareExercise(_state.exerciseSeed))
                : _state.clearSentence,
            child: Text(
              _correct == true
                  ? s.tutorNewExercise
                  : es
                  ? 'Empezar de nuevo'
                  : 'Start again',
            ),
          ),
        ],
      ],
    );
  }
}

/// A small sequence puzzle with immediate, explanatory feedback.
class PatternLab extends StatefulWidget {
  const PatternLab({
    required this.spanish,
    this.session,
    this.onObserved,
    this.onNextExercise,
    super.key,
  });

  final bool spanish;
  final LessonLabState? session;
  final ValueChanged<LabObservation>? onObserved;
  final VoidCallback? onNextExercise;

  @override
  State<PatternLab> createState() => _PatternLabState();
}

class _PatternLabState extends State<PatternLab> {
  final _local = LessonLabState();
  LessonLabState get _state => widget.session ?? _local;
  int? get _selected => _state.sequenceChoice;

  @override
  void dispose() {
    _local.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _state,
    builder: (context, _) => _buildPattern(context),
  );

  Widget _buildPattern(BuildContext context) {
    final s = context.l10n;
    final pattern = _state.currentPattern;
    final terms = pattern.terms;
    final inferred = SequenceRule.fromTerms(terms);
    final answer = inferred?.answer;
    final rule = inferred == null
        ? null
        : switch (inferred.kind) {
            SequenceRuleKind.geometric => s.patternRuleGeometric(
              inferred.ratio!,
            ),
            SequenceRuleKind.alternating => s.patternRuleAlternating(
              _signed(inferred.transitions[0]),
              _signed(inferred.transitions[1]),
            ),
            SequenceRuleKind.arithmetic => s.patternRuleArithmetic(
              _signed(inferred.nextDelta),
            ),
          };
    String expectedOperation() => inferred == null
        ? '?'
        : inferred.kind == SequenceRuleKind.geometric
        ? '× ${inferred.ratio}'
        : _signed(inferred.nextDelta);
    String actualOperation(int choice) =>
        inferred?.kind == SequenceRuleKind.geometric
        ? '${terms.last} → $choice'
        : _signed(choice - terms.last);
    String feedback(int choice) =>
        patternObservation(s, pattern, choice).result;
    final es = widget.spanish;
    final theme = Theme.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          es ? 'Descubre el patrón' : 'Discover the pattern',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(es ? '¿Qué número sigue?' : 'Which number comes next?'),
        Text(rule ?? s.patternRuleUnverified),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (var i = 0; i < terms.length; i++) ...[
              if (i > 0 && inferred != null)
                Text(
                  inferred.kind == SequenceRuleKind.geometric
                      ? '× ${inferred.ratio}'
                      : _signed(inferred.transitions[i - 1]),
                ),
              _SequenceTile(value: '${terms[i]}'),
            ],
            if (_selected != null && _selected != answer)
              Semantics(
                label: s.labWrongTransition(
                  actualOperation(_selected!),
                  expectedOperation(),
                ),
                child: DecoratedBox(
                  key: const ValueKey('wrong-pattern-transition'),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(actualOperation(_selected!)),
                  ),
                ),
              ),
            AnimatedSwitcher(
              duration: duration,
              child: _SequenceTile(
                key: ValueKey(_selected),
                value: _selected?.toString() ?? '?',
                accent: switch (_selected) {
                  final int value when value == answer => lessonSuccessColor(
                    context,
                  ),
                  final int _ => theme.colorScheme.error,
                  null => null,
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in pattern.options)
              ChoiceChip(
                label: Text('$value'),
                selected: _selected == value,
                showCheckmark: false,
                selectedColor:
                    (value == answer
                            ? lessonSuccessColor(context)
                            : theme.colorScheme.error)
                        .withValues(alpha: .18),
                onSelected: inferred == null
                    ? null
                    : (_) {
                        if (_selected == value) return;
                        _state.chooseSequence(value);
                        widget.onObserved?.call(
                          patternObservation(s, pattern, value),
                        );
                      },
              ),
          ],
        ),
        if (_selected != null && inferred != null) ...[
          const SizedBox(height: 10),
          if (_selected != answer)
            Text(
              s.labWrongTransition(
                actualOperation(_selected!),
                expectedOperation(),
              ),
            ),
          Semantics(
            liveRegion: true,
            child: Text(
              feedback(_selected!),
              style: theme.textTheme.bodyMedium,
            ),
          ),
          if (_selected == answer)
            TextButton(
              onPressed:
                  widget.onNextExercise ??
                  () => _state.prepareExercise(_state.exerciseSeed),
              child: Text(s.tutorNewExercise),
            ),
        ],
      ],
    );
  }
}

String _signed(int value) => value > 0 ? '+$value' : '$value';

class _SequenceTile extends StatelessWidget {
  const _SequenceTile({required this.value, this.accent, super.key});

  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent?.withValues(alpha: .18) ?? colors.surfaceContainerHighest,
        border: accent == null ? null : Border.all(color: accent!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        value,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: accent),
      ),
    );
  }
}
