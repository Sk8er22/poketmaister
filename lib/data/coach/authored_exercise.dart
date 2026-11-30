import 'dart:convert';

import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/board_practice_variety.dart';
import 'package:poketmaister/data/coach/numeric_practice_variety.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/lesson_practice/controlled_sentence.dart';
import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';
import 'package:poketmaister/data/math_practice/math_problem.dart';

class AuthoredExercise {
  const AuthoredExercise({
    required this.skill,
    required this.instruction,
    required this.fingerprint,
    required this.contentKeys,
    this.questions = const [],
    this.sentence,
    this.englishPattern,
    this.practiceFamily,
    this.boardAcceptedMoves = const {},
    this.pattern,
    this.math,
    this.moves = const [],
    this.targetMove,
  });
  final String skill, instruction, fingerprint;
  final List<String> contentKeys;
  final List<LessonQuestion> questions;
  final SentenceExercise? sentence;
  final ({String verb, String structure})? englishPattern;
  final String? practiceFamily;
  final Set<String> boardAcceptedMoves;
  final SequenceExercise? pattern;
  final MathProblem? math;
  final List<String> moves;
  final String? targetMove;

  static AuthoredExercise? parse(
    KnowledgeTopic topic,
    String mode,
    Map<String, dynamic> json, {
    bool requireCapture = false,
    String structure = 'simple',
    String? practiceFamily,
  }) {
    final skill = json['skill'];
    final instruction = json['instruction'];
    if (skill is! String ||
        skill.trim().isEmpty ||
        skill.length > 100 ||
        instruction is! String ||
        instruction.trim().isEmpty ||
        instruction.length > 400) {
      return null;
    }
    String key(Object value) =>
        jsonEncode(value).toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    AuthoredExercise make(
      Object identity, {
      List<String> keys = const [],
      List<LessonQuestion> questions = const [],
      SentenceExercise? sentence,
      SequenceExercise? pattern,
      MathProblem? math,
      List<String> moves = const [],
      Set<String> boardAcceptedMoves = const {},
      String? targetMove,
    }) => AuthoredExercise(
      skill: skill.trim(),
      practiceFamily: practiceFamily,
      boardAcceptedMoves: Set.unmodifiable(boardAcceptedMoves),
      instruction: instruction.trim(),
      fingerprint: '$mode:${key(identity)}',
      contentKeys: List.unmodifiable(
        keys.isEmpty ? ['$mode:${key(identity)}'] : keys,
      ),
      questions: questions,
      sentence: sentence,
      englishPattern: sentence == null
          ? null
          : (verb: json['verb'] as String, structure: structure),
      pattern: pattern,
      math: math,
      moves: moves,
      targetMove: targetMove,
    );
    List<String>? strings(Object? value) =>
        value is List &&
            value.every(
              (e) => e is String && e.trim().isNotEmpty && e.length <= 400,
            )
        ? value.cast<String>().map((e) => e.trim()).toList()
        : null;
    List<int>? ints(Object? value) =>
        value is List && value.every((e) => e is int)
        ? value.cast<int>().toList()
        : null;
    if (mode == 'quiz' &&
        {
          KnowledgeTopic.english,
          KnowledgeTopic.logic,
          KnowledgeTopic.geography,
          KnowledgeTopic.physics,
        }.contains(topic)) {
      final raw = json['questions'] ?? [json];
      if (raw is! List || raw.isEmpty || raw.length > 3) return null;
      final questions = <LessonQuestion>[];
      for (final item in raw) {
        if (item is! Map) return null;
        final prompt = item['prompt'];
        final options = strings(item['options']);
        final feedback = strings(item['optionFeedback']);
        final indices = item.containsKey('correctIndices')
            ? ints(item['correctIndices'])
            : (item['correctIndex'] is int
                  ? [item['correctIndex'] as int]
                  : null);
        final correct = indices?.firstOrNull;
        if (prompt is! String ||
            prompt.trim().isEmpty ||
            prompt.length > 400 ||
            options == null ||
            options.length < 2 ||
            options.length > 4 ||
            options.map((e) => e.toLowerCase()).toSet().length !=
                options.length ||
            feedback == null ||
            feedback.length != options.length ||
            indices == null ||
            indices.isEmpty ||
            indices.toSet().length != indices.length ||
            indices.any((index) => index < 0 || index >= options.length) ||
            correct == null ||
            (topic == KnowledgeTopic.english &&
                (_vagueEnglishQuiz(prompt) ||
                    _rawArticleQuiz(skill, instruction, prompt, options)))) {
          return null;
        }
        questions.add(
          LessonQuestion(
            prompt.trim(),
            List.unmodifiable(options),
            correct,
            feedback[correct],
            optionFeedback: List.unmodifiable(feedback),
            correctIndices: List.unmodifiable(indices),
          ),
        );
      }
      final keys = questions
          .map(
            (q) =>
                'quiz:${topic.name}:${key([q.prompt, q.options[q.correctIndex]])}',
          )
          .toList();
      if (keys.toSet().length != keys.length) return null;
      return make(keys, keys: keys, questions: List.unmodifiable(questions));
    }
    if (mode == 'sentence' && topic == KnowledgeTopic.english) {
      final sentence = controlledSentence(json, structure: structure);
      if (sentence == null) return null;
      final canonical = sentence.chunks;
      var hash = 0;
      for (final rune in canonical.join(' ').runes) {
        hash = (hash * 31 + rune) & 0x7fffffff;
      }
      final rotation = 1 + hash % 3;
      final shuffled = (
        chunks: List<String>.unmodifiable([
          ...canonical.skip(rotation),
          ...canonical.take(rotation),
        ]),
        order: List<int>.unmodifiable(
          List.generate(4, (index) => (index - rotation + 4) % 4),
        ),
      );
      return make(canonical.join(' '), sentence: shuffled);
    }
    if (mode == 'pattern' && topic == KnowledgeTopic.logic) {
      final terms = ints(json['terms']);
      final options = ints(json['options']);
      final step = json['step'];
      if (terms == null ||
          options == null ||
          step is! int ||
          ![
            'ascending',
            'descending',
            'geometric',
            'alternating',
          ].any((family) => numericFamilyMatches('pattern', family, json))) {
        return null;
      }
      return make(
        [terms, step],
        pattern: (
          terms: List<int>.unmodifiable(terms),
          options: List<int>.unmodifiable(options),
          step: step,
        ),
      );
    }
    if (mode == 'math' && topic == KnowledgeTopic.math) {
      final op = MathOperation.values
          .where((o) => o.name == json['operation'])
          .firstOrNull;
      final left = json['left'];
      final right = json['right'];
      if (op == null ||
          left is! int ||
          right is! int ||
          left.abs() > 10000 ||
          right.abs() > 10000 ||
          (op == MathOperation.division && (right == 0 || left % right != 0))) {
        return null;
      }
      final answer = switch (op) {
        MathOperation.addition => left + right,
        MathOperation.subtraction => left - right,
        MathOperation.multiplication => left * right,
        MathOperation.division => left ~/ right,
      };
      final operands = [left, right];
      if (op == MathOperation.addition || op == MathOperation.multiplication) {
        operands.sort();
      }
      return make([
        op.name,
        ...operands,
      ], math: MathProblem(op, left, right, answer));
    }
    if ((mode == 'chess' && topic == KnowledgeTopic.chess) ||
        (mode == 'damas' && topic == KnowledgeTopic.damas)) {
      final moves = strings(json['moves']);
      final targetMove = json['targetMove'];
      if (moves == null ||
          moves.isEmpty ||
          moves.length > 20 ||
          targetMove is! String ||
          targetMove.trim().isEmpty) {
        return null;
      }
      if (mode == 'chess') {
        final board = ChessMatch();
        if (!moves.every(board.play) ||
            board.isGameOver ||
            board.turn != ChessColor.white ||
            !board.legalMoves.any(
              (m) => m.san == targetMove || m.uci == targetMove,
            )) {
          return null;
        }
        final target = board.legalMoves.firstWhere(
          (m) => m.san == targetMove || m.uci == targetMove,
        );
        if (requireCapture && target.captured == null) return null;
        if (practiceFamily != null &&
            !chessMoveMatchesFamily(board, target, practiceFamily)) {
          return null;
        }
        final accepted = practiceFamily == null
            ? {target.uci}
            : board.legalMoves
                  .where(
                    (m) => chessMoveMatchesFamily(board, m, practiceFamily),
                  )
                  .map((m) => m.uci)
                  .toSet();
        return make(
          board.fen.split(' ').take(4).join(' '),
          moves: List.unmodifiable(moves),
          targetMove: target.uci,
          boardAcceptedMoves: accepted,
        );
      }
      final board = DamasController();
      try {
        if (!moves.every(board.play) ||
            board.gameOver ||
            board.turn != DamasSide.white ||
            !board.candidateMoves.contains(targetMove)) {
          return null;
        }
        if (requireCapture &&
            !board.legalMoves.any(
              (m) => m.notation == targetMove && m.captures.isNotEmpty,
            )) {
          return null;
        }
        final target = board.legalMoves.firstWhere(
          (m) => m.notation == targetMove,
        );
        if (practiceFamily != null &&
            !damasMoveMatchesFamily(board, target, practiceFamily)) {
          return null;
        }
        final accepted = practiceFamily == null
            ? {targetMove}
            : board.legalMoves
                  .where(
                    (m) => damasMoveMatchesFamily(board, m, practiceFamily),
                  )
                  .map((m) => m.notation)
                  .toSet();
        final pieces =
            board.board.entries
                .map((e) => '${e.key}:${e.value.side.name}:${e.value.king}')
                .toList()
              ..sort();
        return make(
          pieces,
          moves: List.unmodifiable(moves),
          targetMove: targetMove,
          boardAcceptedMoves: accepted,
        );
      } finally {
        board.dispose();
      }
    }
    return null;
  }
}

// A generic correctness question gives no basis for rejecting another valid tense.
bool _vagueEnglishQuiz(String prompt) {
  final normalized = prompt.toLowerCase();
  final grammar = RegExp(
    r'\b(grammar|grammatical|agreement|concordancia|gramática|gramatica)\b',
  ).hasMatch(normalized);
  final sentences = RegExp(
    r'\b(sentence|sentences|phrase|frase|oracion|oración)\b',
  ).hasMatch(normalized);
  final correctness = RegExp(
    r'\b(correct|correcta|correcto|correctly)\b',
  ).hasMatch(normalized);
  return grammar || (sentences && correctness);
}

// Model-authored article labels cannot establish whether alternatives are valid.
bool _rawArticleQuiz(
  String skill,
  String instruction,
  String prompt,
  List<String> options,
) {
  final context = '$skill $instruction $prompt'.toLowerCase();
  final mentionsArticles = RegExp(
    r'\b(articles?|artículos?|articulos?)\b',
  ).hasMatch(context);
  final articleOptions = options
      .map((option) => option.toLowerCase().trim())
      .toSet();
  return mentionsArticles ||
      (articleOptions.intersection({'a', 'an', 'the'}).length >= 2);
}
