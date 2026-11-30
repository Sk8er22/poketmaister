// ignore_for_file: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/presentation/lesson_practice/lesson_session.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';

class LessonPracticeLabels {
  const LessonPracticeLabels({
    required this.correct,
    required this.incorrect,
    required this.next,
    required this.restart,
    required this.progress,
    this.roundComplete,
    this.score,
  });

  final String correct;
  final String incorrect;
  final String next;
  final String restart;
  final String Function(int current, int total) progress;
  final String? roundComplete;
  final String Function(int correct, int total)? score;
}

typedef LessonPracticeAnswer = ({
  bool correct,
  String question,
  String selected,
  String explanation,
});

String _englishReason(Strings s, LessonQuestion question, int index) {
  final wrong = question.options[index].toLowerCase();
  final answer = question.options[question.correctIndex].toLowerCase();
  final reason = switch ((answer, wrong)) {
    ('she goes to school every day.', 'she go to school every day.') =>
      s.englishReasonGoBase,
    ('she goes to school every day.', 'she going to school every day.') =>
      s.englishReasonGoing,
    ('goes', 'go') => s.englishReasonGoBase,
    ('goes', 'going') => s.englishReasonGoing,
    ('cold', 'warm') => s.englishReasonWarm,
    ('cold', 'bright') => s.englishReasonBright,
    ('an', 'a') => s.englishReasonArticleA,
    ('an', 'the') => s.englishReasonArticleThe,
    ('an', 'some') => s.englishReasonArticleSome,
    ('they played yesterday.', 'they play yesterday.') =>
      s.englishReasonPastPlay,
    ('they played yesterday.', 'they will play yesterday.') =>
      s.englishReasonFuturePlay,
    ('played', 'play') => s.englishReasonPastPlay,
    ('played', 'will play') => s.englishReasonFuturePlay,
    ('could i have some water, please?', 'give me water.') =>
      s.englishReasonImperative,
    ('could i have some water, please?', 'water now.') =>
      s.englishReasonImperative,
    ('library', 'bookshop') => s.englishReasonBookshop,
    ('library', 'stationery shop') => s.englishReasonStationery,
    ('how much is it?', 'how many is it?') => s.englishReasonMany,
    ('how much is it?', 'how old is it?') => s.englishReasonOld,
    ('am', 'have') => s.englishReasonAgeHave,
    ('am', 'do') => s.englishReasonAgeDo,
    ('are', 'is') => s.englishReasonPluralIs,
    ('are', 'am') => s.englishReasonPluralAm,
    ('can', 'cans') => s.englishReasonModalCans,
    ('can', 'can to') => s.englishReasonModalTo,
    ('are eating', 'eats') => s.englishReasonContinuousEats,
    ('are eating', 'is eating') => s.englishReasonContinuousIs,
    ('heavier', 'heavy') => s.englishReasonComparativeHeavy,
    ('heavier', 'heaviest') => s.englishReasonComparativeHeaviest,
    ('late', 'soon') => s.englishReasonSoon,
    ('late', 'quick') => s.englishReasonQuick,
    ('teacher', 'pupil') => s.englishReasonPupil,
    ('teacher', 'driver') => s.englishReasonDriver,
    ('library', 'bakery') => s.englishReasonBakery,
    ('library', 'station') => s.englishReasonStation,
    ('full', 'open') => s.englishReasonOpen,
    ('full', 'small') => s.englishReasonSmall,
    ('breakfast', 'dinner') => s.englishReasonDinner,
    ('breakfast', 'supper') => s.englishReasonSupper,
    ('quiet', 'loud') => s.englishReasonLoud,
    ('quiet', 'busy') => s.englishReasonBusy,
    ('puppy', 'kitten') => s.englishReasonKitten,
    ('puppy', 'calf') => s.englishReasonCalf,
    _ => question.explanation,
  };
  return reason == question.explanation
      ? reason
      : '$reason ${question.explanation}';
}

String lessonAnswerExplanation(
  Strings? s,
  KnowledgeTopic topic,
  LessonQuestion question,
  int index,
) =>
    question.optionFeedback != null &&
        index >= 0 &&
        index < question.optionFeedback!.length
    ? question.optionFeedback![index]
    : s != null && topic == KnowledgeTopic.english && !question.isCorrect(index)
    ? s.englishWrongAnswer(
        question.options[index],
        _englishReason(s, question, index),
        question.options[question.correctIndex],
      )
    : question.explanation;

Color lessonSuccessColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xff9addac)
    : const Color(0xff21633b);

Widget _questionPrompt(
  BuildContext context,
  KnowledgeTopic topic,
  LessonQuestion question,
  int? prediction,
) {
  final style = Theme.of(context).textTheme.titleMedium;
  final prompt = question.prompt;
  if (prediction == null ||
      prediction < 0 ||
      prediction >= question.options.length ||
      (topic != KnowledgeTopic.english && topic != KnowledgeTopic.logic)) {
    return Text(prompt, style: style);
  }
  final option = question.options[prediction].trim();
  final noArticle = const {
    'no article',
    'sin artículo',
  }.contains(option.toLowerCase());
  final gap = RegExp(r'_{3,}').allMatches(prompt).toList();
  final sequence = RegExp(r',\s*(…)(?=[?!.»”"]*$)').firstMatch(prompt);
  if (!noArticle &&
      !RegExp(
        r"^[\p{L}\p{N}]+(?:['’-][\p{L}\p{N}]+)*$",
        unicode: true,
      ).hasMatch(option)) {
    return Text(prompt, style: style);
  }
  final int start;
  final int end;
  if (gap.length == 1) {
    start = gap.single.start;
    end = gap.single.end;
  } else if (gap.isEmpty && sequence != null && !noArticle) {
    end = sequence.end;
    start = end - 1;
  } else {
    return Text(prompt, style: style);
  }
  final before = prompt.substring(0, start);
  var after = prompt.substring(end);
  if (noArticle && before.endsWith(' ') && after.startsWith(' ')) {
    after = after.substring(1);
  }
  return Text.rich(
    TextSpan(
      children: [
        TextSpan(text: before),
        TextSpan(
          text: noArticle ? '' : option,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            decoration: TextDecoration.underline,
          ),
        ),
        TextSpan(text: after),
      ],
    ),
    style: style,
  );
}

/// The same question surface fits either a practice area or a chat card.
class LessonPractice extends StatefulWidget {
  const LessonPractice({
    required this.topic,
    required this.labels,
    this.session,
    this.compact = false,
    this.showExplanation = true,
    this.onAnswered,
    this.onRoundComplete,
    this.onNewRound,
    this.onNextQuestion,
    this.onRetry,
    this.onHint,
    this.questionCompanion,
    this.generating = false,
    super.key,
  });

  final KnowledgeTopic topic;
  final LessonPracticeLabels labels;
  final LessonSession? session;
  final bool compact;
  final bool showExplanation;
  final ValueChanged<LessonPracticeAnswer>? onAnswered;
  final void Function(int correct, int total)? onRoundComplete;
  final VoidCallback? onNewRound;
  final VoidCallback? onNextQuestion;
  final VoidCallback? onRetry;
  final VoidCallback? onHint;
  final Widget? questionCompanion;
  final bool generating;

  @override
  State<LessonPractice> createState() => _LessonPracticeState();
}

class _LessonPracticeState extends State<LessonPractice> {
  LessonSession _local = LessonSession();

  @override
  void didUpdateWidget(covariant LessonPractice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.topic != widget.topic) {
      _local.dispose();
      _local = LessonSession();
    }
  }

  @override
  void dispose() {
    _local.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.session ?? _local;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => _buildLesson(context, state),
    );
  }

  Widget _buildLesson(BuildContext context, LessonSession state) {
    final questions = state.questions(
      widget.topic,
      Localizations.localeOf(context).languageCode,
    );
    if (questions.isEmpty) return const SizedBox.shrink();

    final question = questions[state.questionIndex];
    final theme = Theme.of(context);
    final answered = state.selected != null;
    final correct =
        state.selected != null && question.isCorrect(state.selected!);
    final lastQuestion = state.questionIndex == questions.length - 1;
    final resultColor = correct
        ? lessonSuccessColor(context)
        : theme.colorScheme.error;
    final spacing = widget.compact ? 8.0 : 12.0;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final labels = widget.labels;
    String answerExplanation(int index) => lessonAnswerExplanation(
      Strings.of(context),
      widget.topic,
      question,
      index,
    );
    return ChessGlass(
      padding: EdgeInsets.all(widget.compact ? 12 : 18),
      radius: widget.compact ? 18 : 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            labels.progress(state.questionIndex + 1, questions.length),
            style: theme.textTheme.labelLarge,
          ),
          SizedBox(height: spacing),
          Semantics(
            header: true,
            child: _questionPrompt(
              context,
              widget.topic,
              question,
              state.prediction,
            ),
          ),
          SizedBox(height: spacing),
          widget.questionCompanion ??
              Text(
                question.hint ?? context.l10n.lessonExploreFallback,
                key: const ValueKey('lesson-question-exploration'),
              ),
          SizedBox(height: spacing),
          for (var i = 0; i < question.options.length; i++) ...[
            _AnswerOption(
              text: question.options[i],
              answered: answered,
              selected: answered ? state.selected == i : state.prediction == i,
              correct: question.isCorrect(i),
              onAnswer: () => state.predict(i),
            ),
            SizedBox(height: spacing),
          ],
          if (!answered) ...[
            FilledButton(
              key: const ValueKey('lesson-check-answer'),
              onPressed: state.prediction == null
                  ? null
                  : () {
                      final index = state.prediction!;
                      final isCorrect = question.isCorrect(index);
                      state.selectAnswer(index, correct: isCorrect);
                      widget.onAnswered?.call((
                        correct: isCorrect,
                        question: question.prompt,
                        selected: question.options[index],
                        explanation: answerExplanation(index),
                      ));
                      if (lastQuestion &&
                          !quizAnswerCanRetry(widget.topic, isCorrect)) {
                        widget.onRoundComplete?.call(
                          state.score,
                          questions.length,
                        );
                      }
                    },
              child: Text(context.l10n.lessonCheckAnswer),
            ),
          ],
          if (answered) ...[
            TweenAnimationBuilder<double>(
              key: ValueKey((state.round, state.questionIndex)),
              tween: Tween(begin: reducedMotion ? 1 : 0, end: 1),
              duration: reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 230),
              curve: Curves.easeOutCubic,
              builder: (_, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 5 * (1 - value)),
                  child: child,
                ),
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  widget.showExplanation ||
                          (quizAnswerCanRetry(widget.topic, correct))
                      ? '${correct
                            ? labels.correct
                            : widget.topic == KnowledgeTopic.english
                            ? context.l10n.lessonTryAgain
                            : labels.incorrect} ${answerExplanation(state.selected!)}'
                      : correct
                      ? labels.correct
                      : labels.incorrect,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: resultColor,
                  ),
                ),
              ),
            ),
            SizedBox(height: spacing),
            if (lastQuestion && !quizAnswerCanRetry(widget.topic, correct)) ...[
              Row(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: reducedMotion ? 1 : .74, end: 1),
                    duration: reducedMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 230),
                    curve: Curves.easeOutBack,
                    builder: (_, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: Icon(
                      Icons.emoji_events_outlined,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      labels.roundComplete ??
                          labels.score?.call(state.score, questions.length) ??
                          '${state.score}/${questions.length}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              if (labels.roundComplete != null && labels.score != null)
                Text(labels.score!(state.score, questions.length)),
              SizedBox(height: spacing),
            ],
            FilledButton(
              onPressed: widget.generating
                  ? null
                  : () {
                      if (state.selected == null) return;
                      if (quizAnswerCanRetry(widget.topic, correct)) {
                        if (widget.onRetry case final retry?) {
                          retry();
                        } else {
                          state.retry();
                        }
                        return;
                      }
                      final newRound = widget.onNewRound;
                      if (lastQuestion && newRound != null) {
                        newRound();
                      } else if (!lastQuestion &&
                          widget.onNextQuestion != null) {
                        widget.onNextQuestion!();
                      } else {
                        state.next(newRound: lastQuestion);
                      }
                    },
              child: Text(
                quizAnswerCanRetry(widget.topic, correct)
                    ? context.l10n.lessonTryAgain
                    : lastQuestion
                    ? labels.restart
                    : labels.next,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

(IconData, Color?)? _choiceIcon(String text) =>
    switch (text.trim().toLowerCase()) {
      'circle' ||
      'a circle' ||
      'círculo' ||
      'un círculo' => (Icons.circle_outlined, null),
      'square' ||
      'a square' ||
      'cuadrado' ||
      'un cuadrado' => (Icons.crop_square, null),
      'triangle' ||
      'a triangle' ||
      'triángulo' ||
      'un triángulo' => (Icons.change_history, null),
      'water' || 'agua' || 'ocean' || 'océano' => (Icons.water, null),
      'land' || 'tierra' => (Icons.landscape, null),
      'red' || 'rojo' || 'roja' => (Icons.circle, Colors.red),
      'blue' || 'azul' => (Icons.circle, Colors.blue),
      'green' || 'verde' => (Icons.circle, Colors.green),
      'yellow' || 'amarillo' || 'amarilla' => (Icons.circle, Colors.amber),
      _ => null,
    };

class _AnswerOption extends StatelessWidget {
  const _AnswerOption({
    required this.text,
    required this.answered,
    required this.selected,
    required this.correct,
    required this.onAnswer,
  });

  final String text;
  final bool answered;
  final bool selected;
  final bool correct;
  final VoidCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final highlighted = answered && (selected || correct);
    final verdict = correct ? lessonSuccessColor(context) : color.error;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: answered ? null : onAnswer,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          alignment: Alignment.centerLeft,
          disabledForegroundColor: highlighted
              ? verdict
              : color.onSurfaceVariant,
          disabledBackgroundColor: highlighted
              ? verdict.withValues(alpha: .13)
              : null,
          backgroundColor: !answered && selected
              ? color.primaryContainer
              : null,
          side: highlighted
              ? BorderSide(color: verdict)
              : selected
              ? BorderSide(color: color.primary, width: 2)
              : null,
        ),
        child: Row(
          children: [
            if (_choiceIcon(text) case final icon?) ...[
              ExcludeSemantics(child: Icon(icon.$1, color: icon.$2, size: 20)),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(text)),
            if (highlighted) ...[
              const SizedBox(width: 8),
              Icon(
                correct ? Icons.check_circle_outline : Icons.cancel_outlined,
                size: 19,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
