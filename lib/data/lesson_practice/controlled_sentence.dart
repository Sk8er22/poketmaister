import 'dart:math';

import 'package:poketmaister/data/lesson_practice/word_lab_exercises.dart';

const _complements = {
  'ride': ['bike'],
  'bake': ['bread'],
  'drive': ['old_car'],
  'climb': ['hill'],
  'read': ['book', 'red_book', 'letter'],
  'paint': ['picture'],
  'write': ['letter'],
  'eat': ['bread', 'apple'],
  'watch': ['film'],
  'have': ['dog'],
  'be': ['reading_book', 'going_to_park'],
  'go': ['to_school'],
  'visit': ['Maya', 'Elias', 'Sam'],
  'help': ['Nora', 'Leo', 'Ada'],
  'greet': ['Iris', 'Noah', 'Rosa'],
  'clean': ['kitchen'],
  'water': ['plants'],
  'feed': ['cats'],
  'check': ['weather'],
  'pack': ['lunch'],
  'practice': ['piano'],
  'cook': ['rice', 'pasta'],
  'drink': ['water', 'milk'],
  'play': ['football', 'piano'],
};

const _forms = <String, List<String>>{
  'ride': ['ride', 'rides', 'rode', 'riding', 'cycling', 'cycle', 'bicycle'],
  'bake': ['bake', 'bakes', 'baked', 'baking'],
  'drive': ['drive', 'drives', 'drove', 'driving'],
  'climb': ['climb', 'climbs', 'climbed', 'climbing'],
  'read': ['read', 'reads', 'reading'],
  'paint': ['paint', 'paints', 'painted', 'painting'],
  'write': ['write', 'writes', 'wrote', 'writing'],
  'eat': ['eat', 'eats', 'ate', 'eating'],
  'watch': ['watch', 'watches', 'watched', 'watching'],
  'have': ['have', 'has', 'had'],
  'be': ['to be'],
  'go': ['go', 'goes', 'went'],
  'visit': ['visit', 'visits', 'visited'],
  'help': ['help', 'helps', 'helped'],
  'greet': ['greet', 'greets', 'greeted'],
  'clean': ['clean', 'cleans', 'cleaned'],
  'water': ['water', 'waters', 'watered'],
  'feed': ['feed', 'feeds', 'fed'],
  'check': ['check', 'checks', 'checked'],
  'pack': ['pack', 'packs', 'packed'],
  'cook': ['cook', 'cooks', 'cooked', 'cooking'],
  'drink': ['drink', 'drinks', 'drank', 'drinking'],
  'play': ['play', 'plays', 'played', 'playing'],
  'practice': [
    'practice',
    'practices',
    'practiced',
    'practise',
    'practises',
    'practised',
  ],
};

bool _containsFocusPhrase(String text, String phrase) => RegExp(
  '\\b${RegExp.escape(phrase.toLowerCase().replaceAll('_', ' '))}\\b',
).hasMatch(text);

List<String> _matchedActions(String focus) {
  final text = focus.toLowerCase();
  bool containsPhrase(String phrase) => _containsFocusPhrase(text, phrase);
  return _complements.keys
      .where(
        (verb) =>
            (verb != 'practice' && _forms[verb]!.any(containsPhrase)) ||
            _complements[verb]!.any(containsPhrase),
      )
      .toList();
}

bool isSpecificSentenceAction(String focus) =>
    _matchedActions(focus).isNotEmpty;

// On retry, bind the verb and its permitted complements together. Independent
// unconstrained strings let small models invent incompatible combinations.
Map<String, Object?> sentenceRoleFields(
  String focus, {
  required bool retry,
  List<String> recentVerbs = const [],
  String structure = 'simple',
  Random? random,
}) {
  final text = focus.toLowerCase();
  final past = RegExp(r'\b(past|pasado|pretérito|preterito)\b').hasMatch(text);
  final agreement = RegExp(r'\b(agreement|concordancia)\b').hasMatch(text);
  final present = agreement || RegExp(r'\b(present|presente)\b').hasMatch(text);
  final forceBe =
      (structure == 'simple' || structure == 'negative') &&
      ((agreement && past) ||
          RegExp(
            r'\b(to be|be agreement|progressive|continuous)\b',
          ).hasMatch(text));
  final matched = _matchedActions(focus);
  final explicitVerbs = matched
      .where(
        (verb) =>
            verb != 'practice' &&
            _forms[verb]!.any((form) => _containsFocusPhrase(text, form)),
      )
      .toList();
  final verbs = forceBe
      ? ['be']
      : RegExp(r'\b(have|has)\b').hasMatch(text)
      ? ['have']
      : explicitVerbs.isNotEmpty
      ? explicitVerbs
      : matched.isNotEmpty
      ? matched
      : _complements.keys
            .where((verb) => verb != 'be' || !text.contains('simple'))
            .toList();
  final candidates = verbs
      .where(
        (verb) =>
            (structure != 'progressive' || !{'be', 'have'}.contains(verb)) &&
            (structure != 'modal' || verb != 'be') &&
            (structure != 'future' || verb != 'be') &&
            (structure != 'question' || verb != 'be'),
      )
      .toList();
  if (candidates.isEmpty) candidates.add('read');
  final nonRecent = candidates
      .where((verb) => !recentVerbs.contains(verb))
      .toList();
  final pool = nonRecent.isNotEmpty ? nonRecent : candidates;
  pool.shuffle(random);
  if (nonRecent.isEmpty) {
    pool.sort(
      (a, b) =>
          recentVerbs.lastIndexOf(a).compareTo(recentVerbs.lastIndexOf(b)),
    );
  }
  final verb = pool.first;
  final matchingObjects = _complements[verb]!
      .where((object) => _containsFocusPhrase(text, object))
      .toList();
  if (matchingObjects.length > 1) {
    final longest = matchingObjects
        .map((object) => object.length)
        .reduce((a, b) => a > b ? a : b);
    matchingObjects.removeWhere((object) => object.length != longest);
  }
  final allowedTimes = switch (structure) {
    'future' => ['tomorrow', 'next_week', 'today'],
    'progressive' => [
      if (!past) ...['now', 'today'],
      if (past || !present) ...['yesterday', 'last_week'],
    ],
    'modal' => ['today', 'every_day', 'every_morning'],
    _ => [
      if (!past && verb != 'be') ...['every_day', 'every_morning'],
      if (!past) 'today',
      if (!past && verb == 'be') 'now',
      if (past || !present) ...['yesterday', 'last_week'],
    ],
  }..shuffle(random);
  Map<String, Object?> choice(List<String> options) => {
    'type': 'string',
    'enum': options,
  };
  final pronoun = RegExp(
    r'\b(?:subject|pronoun|with|for)\s+(he|she|they|we|you)\b',
  ).firstMatch(text)?.group(1);
  final subjects = [
    'i',
    'he',
    'she',
    'we',
    'you',
    'they',
    'baker',
    'Amelia',
    'Felix',
    'Jun',
    'Sofia',
    'Oscar',
    'Lina',
  ]..shuffle(random);
  return {
    'subject': pronoun != null ? choice([pronoun]) : choice(subjects),
    'verb': choice([verb]),
    'object': choice(
      matchingObjects.isEmpty ? _complements[verb]! : matchingObjects,
    ),
    'time': choice(allowedTimes),
  };
}

// Surface forms and verb complements are curated together, so generated
// choices cannot change tense, number agreement, or transitivity.
SentenceExercise? controlledSentence(
  Map<String, dynamic> json, {
  String structure = 'simple',
}) {
  final rawSubject = json['subject'];
  final verbId = json['verb'];
  final rawObject = json['object'];
  final timeId = json['time'];
  if (rawSubject is! String ||
      verbId is! String ||
      rawObject is! String ||
      timeId is! String) {
    return null;
  }
  final subjectId = switch (rawSubject.toLowerCase()) {
    'i' || 'you' || 'he' || 'she' || 'we' || 'they' => rawSubject.toLowerCase(),
    'the baker' || 'baker' => 'baker',
    _ => rawSubject,
  };
  final objectId = switch (rawObject.toLowerCase()) {
    'old car' || 'the old car' => 'old_car',
    'the hill' => 'hill',
    'a book' => 'book',
    'a red book' => 'red_book',
    'a picture' => 'picture',
    'a letter' => 'letter',
    'an apple' => 'apple',
    'a film' => 'film',
    'a dog' => 'dog',
    'to school' => 'to_school',
    'reading a book' => 'reading_book',
    'going to the park' => 'going_to_park',
    'the kitchen' => 'kitchen',
    'the plants' => 'plants',
    'the cats' => 'cats',
    'the weather' => 'weather',
    'a lunch' => 'lunch',
    'the piano' => 'piano',
    _ => rawObject,
  };
  const names = {
    'Amelia',
    'Felix',
    'Jun',
    'Sofia',
    'Oscar',
    'Lina',
    'Maya',
    'Elias',
    'Sam',
    'Nora',
    'Leo',
    'Ada',
    'Iris',
    'Noah',
    'Rosa',
    'Maria',
    'Lucas',
  };
  bool isName(String value) => names.contains(value);
  final subject = switch (subjectId) {
    'i' => 'I',
    'you' => 'You',
    'he' => 'He',
    'she' => 'She',
    'we' => 'We',
    'they' => 'They',
    'baker' => 'The baker',
    _ when isName(subjectId) => subjectId,
    _ => null,
  };
  final object = switch (objectId) {
    'bike' => 'a bike',
    'bread' => 'bread',
    'old_car' => 'the old car',
    'hill' => 'the hill',
    'book' => 'a book',
    'red_book' => 'a red book',
    'picture' => 'a picture',
    'letter' => 'a letter',
    'apple' => 'an apple',
    'film' => 'a film',
    'dog' => 'a dog',
    'to_school' => 'to school',
    'reading_book' => 'reading a book',
    'going_to_park' => 'going to the park',
    'kitchen' => 'the kitchen',
    'plants' => 'the plants',
    'cats' => 'the cats',
    'weather' => 'the weather',
    'lunch' => 'a lunch',
    'piano' => 'the piano',
    'rice' => 'rice',
    'pasta' => 'pasta',
    'water' => 'water',
    'milk' => 'milk',
    'football' => 'football',
    _ when isName(objectId) => objectId,
    _ => null,
  };
  final time = switch (timeId) {
    'yesterday' => ('yesterday.', true),
    'today' => ('today.', false),
    'now' => ('now.', false),
    'last_week' => ('last week.', true),
    'every_morning' => ('every morning.', false),
    'every_day' => ('every day.', false),
    'tomorrow' => ('tomorrow.', false),
    'next_week' => ('next week.', false),
    _ => null,
  };
  final verb = switch (verbId) {
    'go' when objectId == 'to_school' => ('go', 'goes', 'went'),
    'have' when objectId == 'dog' => ('have', 'has', 'had'),
    'be' when {'reading_book', 'going_to_park'}.contains(objectId) => (
      'are',
      'is',
      'were',
    ),
    'ride' when objectId == 'bike' => ('ride', 'rides', 'rode'),
    'bake' when objectId == 'bread' => ('bake', 'bakes', 'baked'),
    'drive' when objectId == 'old_car' => ('drive', 'drives', 'drove'),
    'climb' when objectId == 'hill' => ('climb', 'climbs', 'climbed'),
    'read' when {'book', 'red_book', 'letter'}.contains(objectId) => (
      'read',
      'reads',
      'read',
    ),
    'paint' when objectId == 'picture' => ('paint', 'paints', 'painted'),
    'write' when objectId == 'letter' => ('write', 'writes', 'wrote'),
    'eat' when {'bread', 'apple'}.contains(objectId) => ('eat', 'eats', 'ate'),
    'watch' when objectId == 'film' => ('watch', 'watches', 'watched'),
    'cook' when {'rice', 'pasta'}.contains(objectId) => (
      'cook',
      'cooks',
      'cooked',
    ),
    'drink' when {'water', 'milk'}.contains(objectId) => (
      'drink',
      'drinks',
      'drank',
    ),
    'play' when {'football', 'piano'}.contains(objectId) => (
      'play',
      'plays',
      'played',
    ),
    'clean' when objectId == 'kitchen' => ('clean', 'cleans', 'cleaned'),
    'water' when objectId == 'plants' => ('water', 'waters', 'watered'),
    'feed' when objectId == 'cats' => ('feed', 'feeds', 'fed'),
    'check' when objectId == 'weather' => ('check', 'checks', 'checked'),
    'pack' when objectId == 'lunch' => ('pack', 'packs', 'packed'),
    'practice' when objectId == 'piano' => (
      'practice',
      'practices',
      'practiced',
    ),
    'greet' when isName(objectId) => ('greet', 'greets', 'greeted'),
    'help' when isName(objectId) => ('help', 'helps', 'helped'),
    'visit' when isName(objectId) => ('visit', 'visits', 'visited'),
    _ => null,
  };
  if (subject == null ||
      object == null ||
      time == null ||
      verb == null ||
      subject == object) {
    return null;
  }
  if (!{
    'simple',
    'negative',
    'modal',
    'future',
    'progressive',
    'question',
    'polite_request',
  }.contains(structure)) {
    return null;
  }
  final validTime = switch (structure) {
    'future' => {'tomorrow', 'next_week', 'today'}.contains(timeId),
    'progressive' => {
      'now',
      'today',
      'yesterday',
      'last_week',
    }.contains(timeId),
    'modal' => {'today', 'every_day', 'every_morning'}.contains(timeId),
    _ =>
      !{'tomorrow', 'next_week'}.contains(timeId) &&
          (verbId == 'be'
              ? {'now', 'today', 'yesterday', 'last_week'}.contains(timeId)
              : timeId != 'now'),
  };
  if (!validTime ||
      (verbId == 'be' &&
          {'modal', 'future', 'progressive', 'question'}.contains(structure)) ||
      (structure == 'progressive' && verbId == 'have')) {
    return null;
  }
  final thirdPerson = !{'i', 'you', 'we', 'they'}.contains(subjectId);
  final be = time.$2
      ? (thirdPerson || subjectId == 'i' ? 'was' : 'were')
      : subjectId == 'i'
      ? 'am'
      : thirdPerson
      ? 'is'
      : 'are';
  final simple = verbId == 'be'
      ? be
      : time.$2
      ? verb.$3
      : thirdPerson
      ? verb.$2
      : verb.$1;
  final participle = switch (verbId) {
    'ride' => 'riding',
    'bake' => 'baking',
    'drive' => 'driving',
    'climb' => 'climbing',
    'read' => 'reading',
    'paint' => 'painting',
    'write' => 'writing',
    'eat' => 'eating',
    'watch' => 'watching',
    'have' => 'having',
    'go' => 'going',
    'visit' => 'visiting',
    'help' => 'helping',
    'greet' => 'greeting',
    'clean' => 'cleaning',
    'water' => 'watering',
    'feed' => 'feeding',
    'check' => 'checking',
    'pack' => 'packing',
    'practice' => 'practicing',
    'cook' => 'cooking',
    'drink' => 'drinking',
    'play' => 'playing',
    _ => null,
  };
  final conjugated = switch (structure) {
    'negative' when verbId == 'be' => '$be not',
    'negative' =>
      '${time.$2
          ? 'did'
          : thirdPerson
          ? 'does'
          : 'do'} not ${verb.$1}',
    'modal' => 'can ${verb.$1}',
    'future' => 'will ${verb.$1}',
    'progressive' => '$be $participle',
    _ => simple,
  };
  if (structure == 'polite_request') {
    return (
      chunks: List.unmodifiable([
        'Could',
        'you',
        '${verb.$1} $object',
        'please?',
      ]),
      order: const [0, 1, 2, 3],
    );
  }
  if (structure == 'question') {
    final auxiliary = time.$2
        ? 'Did'
        : thirdPerson
        ? 'Does'
        : 'Do';
    final questionSubject = subjectId == 'i'
        ? 'I'
        : subject.replaceFirstMapped(
            RegExp(r'^(You|He|She|We|They|The)\b'),
            (match) => match[0]!.toLowerCase(),
          );
    return (
      chunks: List.unmodifiable([
        auxiliary,
        questionSubject,
        '${verb.$1} $object',
        time.$1.replaceFirst('.', '?'),
      ]),
      order: const [0, 1, 2, 3],
    );
  }
  return (
    chunks: List.unmodifiable([subject, conjugated, object, time.$1]),
    order: const [0, 1, 2, 3],
  );
}
