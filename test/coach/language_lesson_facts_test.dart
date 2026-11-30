import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/language_lesson_facts.dart';

void main() {
  String? ask(
    KnowledgeTopic topic,
    String question, {
    bool spanish = true,
    List<Map<String, String>> history = const [],
  }) => answerLanguageLesson(
    topic,
    question,
    spanish: spanish,
    recentChat: history,
  );

  test('translates a range of explicitly requested ages idiomatically', () {
    expect(
      ask(KnowledgeTopic.english, 'Traduce: Tengo 12 años'),
      contains('I am 12 years old'),
    );
    expect(
      ask(KnowledgeTopic.english, 'Traduce al inglés: Tengo un año'),
      contains('I am 1 year old'),
    );
    expect(
      ask(KnowledgeTopic.english, 'Traduce: Tengo dieciséis años'),
      contains('I am 16 years old'),
    );
    expect(ask(KnowledgeTopic.english, 'Traduce: Tengo 121 años'), isNull);
    expect(ask(KnowledgeTopic.english, 'Tengo 12 años'), isNull);
    expect(ask(KnowledgeTopic.english, 'Traduce: No tengo 12 años'), isNull);
  });

  test('explains false friends and context-bound followups', () {
    final direct = ask(
      KnowledgeTopic.english,
      '¿Qué significa actually? ¿Es actualmente?',
    )!;
    expect(direct, contains('en realidad'));
    expect(direct, contains('currently'));
    final history = [
      {'role': 'user', 'content': '¿Qué significa actually?'},
    ];
    final examples = ask(
      KnowledgeTopic.english,
      'Pon un ejemplo de cada palabra.',
      history: history,
    )!;
    expect(examples, contains('Actually, I am tired'));
    expect(examples, contains('currently work'));
    expect(
      ask(KnowledgeTopic.english, '¿Y currently?', history: history),
      contains('actualmente'),
    );
    expect(
      ask(KnowledgeTopic.english, 'Pon un ejemplo de cada palabra.'),
      isNull,
    );
    expect(ask(KnowledgeTopic.english, 'Actually, I went home.'), isNull);
    expect(
      ask(
        KnowledgeTopic.english,
        'Pon un ejemplo de gravedad.',
        history: history,
      ),
      isNull,
    );
    expect(
      ask(KnowledgeTopic.english, 'Can a bird fly or could it swim?'),
      isNull,
    );
  });

  test('answers polite water request and contextual could question', () {
    expect(
      ask(
        KnowledgeTopic.english,
        '¿Cómo pido un vaso de agua educadamente en inglés?',
      ),
      contains('Could I have a glass of water, please?'),
    );
    expect(
      ask(
        KnowledgeTopic.english,
        '¿Qué significa could en esa frase?',
        history: [
          {'role': 'user', 'content': '¿Cómo pido agua en inglés?'},
        ],
      ),
      contains('más cortés'),
    );
    expect(
      ask(
        KnowledgeTopic.english,
        'What is the difference between can and could?',
        spanish: false,
      ),
      contains('more polite'),
    );
    expect(
      ask(KnowledgeTopic.english, '¿Qué significa could en esa frase?'),
      isNull,
    );
    expect(
      ask(KnowledgeTopic.english, '¿Cómo pido agua sin ser educado en inglés?'),
      isNull,
    );
  });

  test('invalid converse answers preserve the given implication', () {
    final rain = ask(
      KnowledgeTopic.logic,
      'Si llueve, el suelo se moja. Está mojado. ¿Seguro que llovió?',
    )!;
    expect(rain, contains('No necesariamente'));
    expect(rain, contains('aspersor'));
    final shop = ask(
      KnowledgeTopic.logic,
      'If a shop is open, its lights are on. Its lights are on. Must the shop be open?',
      spanish: false,
    )!;
    expect(shop, contains('Not necessarily'));
    expect(shop, contains('while the shop is closed'));
    expect(
      ask(
        KnowledgeTopic.logic,
        'If a shop is open, its lights are on. Its lights are on. Must the shop be open, assuming it is open?',
        spanish: false,
      ),
      isNull,
    );
    expect(
      ask(
        KnowledgeTopic.logic,
        'Si no llueve, el suelo se moja. Está mojado. ¿Seguro que llovió?',
      ),
      isNull,
    );
    expect(
      ask(
        KnowledgeTopic.logic,
        'Si llueve, el suelo se moja. Llueve. ¿Está mojado?',
      ),
      isNull,
    );
    expect(
      ask(
        KnowledgeTopic.physics,
        'Si llueve, el suelo se moja. Está mojado. ¿Seguro que llovió?',
      ),
      isNull,
    );
  });
  test('handles suggested rain question without assuming a cause', () {
    final en = ask(
      KnowledgeTopic.logic,
      'If the ground is wet, does that prove it rained?',
      spanish: false,
    )!;
    expect(en, contains('sprinkler'));
    expect(en, contains('does not prove'));
    final es = ask(
      KnowledgeTopic.logic,
      'Si el suelo está mojado, ¿eso demuestra que llovió?',
    )!;
    expect(es, contains('aspersor'));
    expect(
      ask(
        KnowledgeTopic.logic,
        'If the ground is wet, does that prove it rained, assuming rain is the only possible cause?',
        spanish: false,
      ),
      isNull,
    );
    expect(
      ask(
        KnowledgeTopic.logic,
        'If the ground is not wet, does that prove it rained?',
        spanish: false,
      ),
      isNull,
    );
  });

  test('grounds shop observation followups only after the matched premise', () {
    final shop =
        'If a shop is open, its lights are on. Its lights are on. Must the shop be open?';
    final h = [
      {'role': 'user', 'content': shop},
      {'role': 'assistant', 'content': 'Not necessarily.'},
    ];
    expect(
      ask(
        KnowledgeTopic.logic,
        'So what observation would show the shop is open?',
        spanish: false,
        history: h,
      ),
      contains('serving customers'),
    );
    expect(
      ask(
        KnowledgeTopic.logic,
        'Entonces, ¿qué observación demostraría que la tienda está abierta?',
        history: h,
      ),
      contains('atiende a clientes'),
    );
    expect(
      ask(
        KnowledgeTopic.logic,
        'So what observation would show the shop is open?',
        spanish: false,
      ),
      isNull,
    );
    expect(
      ask(
        KnowledgeTopic.logic,
        'What observation would show the shop is not open?',
        spanish: false,
        history: h,
      ),
      isNull,
    );
    expect(
      ask(
        KnowledgeTopic.logic,
        'So what observation would show the shop is open?',
        spanish: false,
        history: [
          ...h,
          {'role': 'user', 'content': 'Different topic'},
        ],
      ),
      isNull,
    );
  });

  test('supports an English translation instruction', () {
    expect(
      ask(KnowledgeTopic.english, 'Translate: Tengo 12 años', spanish: false),
      contains('I am 12 years old'),
    );
    expect(
      ask(
        KnowledgeTopic.english,
        'Translate: No tengo 12 años',
        spanish: false,
      ),
      isNull,
    );
  });
  test('explains she goes as present simple, not past tense', () {
    final result = ask(
      KnowledgeTopic.english,
      'Why do we say “she goes” instead of “she go”?',
      spanish: false,
    )!;
    expect(result, contains('present simple'));
    expect(result, contains('third-person singular'));
    expect(result, contains('“Went” is past tense, not the form needed here'));
    expect(
      ask(
        KnowledgeTopic.english,
        'Correct the present simple: she go',
        spanish: false,
      ),
      contains('goes'),
    );
    expect(
      ask(KnowledgeTopic.english, 'Why did she go yesterday?', spanish: false),
      isNull,
    );
    expect(
      ask(
        KnowledgeTopic.english,
        'Why do we say she goes instead of she go in the past tense?',
        spanish: false,
      ),
      isNull,
    );
  });
}
