typedef SentenceExercise = ({List<String> chunks, List<int> order});
typedef SequenceExercise = ({List<int> terms, List<int> options, int step});

SentenceExercise sentenceExercise(int seed) {
  if (seed == 0) {
    return (
      chunks: const ['every day.', 'She', 'to school', 'goes'],
      order: const [1, 3, 2, 0],
    );
  }
  const pairs = [
    (('She', 'They'), ('reads', 'read'), 'the paper'),
    (('Leo', 'We'), ('waters', 'water'), 'the plants'),
    (('Maya', 'I'), ('practises', 'practise'), 'the piano'),
    (('He', 'We'), ('paints', 'paint'), 'the fence'),
    (('Nora', 'They'), ('feeds', 'feed'), 'the cats'),
    (('Sam', 'I'), ('checks', 'check'), 'the weather'),
    (('She', 'We'), ('packs', 'pack'), 'a lunch'),
    (('He', 'They'), ('cleans', 'clean'), 'the kitchen'),
  ];
  const times = [
    'after breakfast.',
    'before dinner.',
    'on Sundays.',
    'each morning.',
    'every week.',
    'after lunch.',
    'on Fridays.',
    'in the evening.',
  ];
  final (subjects, verbs, object) = pairs[seed % pairs.length];
  final singular = (seed ~/ pairs.length).isEven;
  final sentence = [
    singular ? subjects.$1 : subjects.$2,
    singular ? verbs.$1 : verbs.$2,
    object,
    times[(seed ~/ pairs.length ~/ 2) % times.length],
  ];
  final rotation = 1 + (seed % 3);
  return (
    chunks: List.unmodifiable([
      ...sentence.skip(rotation),
      ...sentence.take(rotation),
    ]),
    order: List.unmodifiable(
      List.generate(
        sentence.length,
        (index) => (index - rotation) % sentence.length,
      ),
    ),
  );
}

// Only interpret a chat turn as an answer when it uses every tile once.
List<int>? sentenceOrderFromText(SentenceExercise exercise, String input) {
  String normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[.,!?]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final text = normalize(input);
  final words = exercise.chunks.map(normalize).toList();
  if (words.length != 4 || words.contains('')) return null;
  List<int>? match(String remaining, List<int> order) {
    if (remaining.isEmpty) return order.length == words.length ? order : null;
    for (var i = 0; i < words.length; i++) {
      final tile = words[i];
      if (order.contains(i) ||
          (remaining != tile && !remaining.startsWith('$tile '))) {
        continue;
      }
      final result = match(remaining.substring(tile.length).trimLeft(), [
        ...order,
        i,
      ]);
      if (result != null) return result;
    }
    return null;
  }

  return match(text, []);
}

// Match exactly one omitted article within a subject or object tile.
String? sentenceMissingArticlePhrase(SentenceExercise exercise, String input) {
  String normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[.,!?]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (exercise.chunks.length != 4 ||
      exercise.order.length != 4 ||
      exercise.order.toSet().length != 4 ||
      exercise.order.any((i) => i < 0 || i >= exercise.chunks.length)) {
    return null;
  }
  final matches = <String>{};
  for (final role in [0, 2]) {
    final index = exercise.order[role];
    final chunk = exercise.chunks[index];
    final article = RegExp(
      r'\b(?:a|an|the)\s+[^\s.,!?]+(?:\s+[^\s.,!?]+)*',
      caseSensitive: false,
    ).firstMatch(chunk);
    if (article == null) continue;
    final phrase = article.group(0)!;
    final shortened = chunk.replaceRange(
      article.start,
      article.end,
      phrase.replaceFirst(
        RegExp(r'^(?:a|an|the)\s+', caseSensitive: false),
        '',
      ),
    );
    for (final order in sentenceAcceptedOrders(exercise)) {
      final candidate = order
          .map((tile) => tile == index ? shortened : exercise.chunks[tile])
          .join(' ');
      if (normalize(candidate) == normalize(input)) matches.add(phrase);
    }
  }
  return matches.length == 1 ? matches.single : null;
}

List<List<int>> sentenceAcceptedOrders(SentenceExercise exercise) {
  final canonical = List<int>.unmodifiable(exercise.order);
  if (canonical.length != 4) return [canonical];
  return [
    canonical,
    [canonical[3], ...canonical.take(3)],
    if (exercise.chunks[canonical[3]].toLowerCase().trim() == 'please?')
      [canonical[0], canonical[1], canonical[3], canonical[2]],
  ];
}

bool sentenceOrderIsCorrect(SentenceExercise exercise, List<int> order) =>
    sentenceAcceptedOrders(exercise).any(
      (candidate) =>
          candidate.length == order.length &&
          List.generate(
            order.length,
            (i) => candidate[i] == order[i],
          ).every((matches) => matches),
    );

List<int> closestSentenceOrder(SentenceExercise exercise, List<int> order) {
  final candidates = sentenceAcceptedOrders(exercise);
  int distance(List<int> candidate) => List.generate(
    candidate.length,
    (i) => i >= order.length || candidate[i] != order[i] ? 1 : 0,
  ).fold(0, (sum, value) => sum + value);
  return candidates.reduce((a, b) => distance(a) <= distance(b) ? a : b);
}

String formatSentence(SentenceExercise exercise, List<int> order) {
  if (order.isEmpty) return '';
  final frontedTime =
      exercise.order.length == 4 && order.first == exercise.order.last;
  final parts = <String>[];
  for (var i = 0; i < order.length; i++) {
    var part = exercise.chunks[order[i]].trim().replaceFirst(
      RegExp(r'[.!?,;:]+$'),
      '',
    );
    if (part.isEmpty) continue;
    if (i == 0) {
      part = part[0].toUpperCase() + part.substring(1);
    } else if (frontedTime && i == 1) {
      part = part.replaceFirstMapped(
        RegExp(r'^(She|He|They|We|You|It|The|A|An|Do|Does|Did|Could)\b'),
        (match) => match[0]!.toLowerCase(),
      );
    }
    if (frontedTime && i == 0 && order.length > 1) part += ',';
    parts.add(part);
  }
  final question = exercise.chunks.any((chunk) => chunk.trim().endsWith('?'));
  return '${parts.join(' ')}${question ? '?' : '.'}';
}

SequenceExercise sequenceExercise(int seed) {
  final start = seed == 0 ? 2 : 3 + seed % 42;
  final step = seed == 0 ? 2 : 2 + (seed ~/ 42) % 9;
  final terms = List<int>.generate(4, (index) => start + index * step);
  final answer = terms.last + step;
  final answers = [answer - 1, answer, answer + step];
  final shift = seed % answers.length;
  return (
    terms: List.unmodifiable(terms),
    options: List.unmodifiable([
      ...answers.skip(shift),
      ...answers.take(shift),
    ]),
    step: step,
  );
}
