import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/numeric_lesson_facts.dart';

void main() {
  String? answer(
    KnowledgeTopic topic,
    String text, {
    bool es = true,
    List<Map<String, String>> history = const [],
  }) => answerNumericLesson(topic, text, spanish: es, recentChat: history);

  test('map scale and follow-up use the most recent user scale', () {
    expect(
      answer(
        KnowledgeTopic.geography,
        'En un mapa a escala 1:50.000, ¿qué representan 4 cm?',
      ),
      contains('4 cm representan 2 km'),
    );
    expect(
      answer(
        KnowledgeTopic.geography,
        'And 3 cm?',
        es: false,
        history: [
          {'role': 'user', 'content': 'Scale 1:50,000; what is 4 cm?'},
          {'role': 'assistant', 'content': '2 km.'},
        ],
      ),
      contains('3 cm represents 1.5 km'),
    );
    expect(
      answer(
        KnowledgeTopic.geography,
        '¿Y 3 cm?',
        history: [
          {'role': 'assistant', 'content': 'La escala es 1:50.000'},
        ],
      ),
      isNull,
    );
    expect(
      answer(
        KnowledgeTopic.geography,
        '¿Y 3 cm?',
        history: [
          {'role': 'user', 'content': 'Escala 1:50.000'},
          {'role': 'user', 'content': 'Ahora escala 1:100.000'},
        ],
      ),
      contains('3 cm representan 3 km'),
    );
    expect(
      answer(KnowledgeTopic.geography, 'Escala 1:25.000, 4 cm'),
      contains('4 cm representan 1 km'),
    );
    expect(
      answer(KnowledgeTopic.geography, 'Scale 1:100000, 3 cm', es: false),
      contains('3 cm represents 3 km'),
    );
    expect(
      answer(KnowledgeTopic.geography, 'Scale 1:1, 0.01 cm', es: false),
      contains('approximately'),
    );
    expect(answer(KnowledgeTopic.geography, 'Escala 1:0, 4 cm'), isNull);
    expect(answer(KnowledgeTopic.geography, 'Escala 1:25.00, 4 cm'), isNull);
    expect(
      answer(KnowledgeTopic.geography, 'Escala 1:50.000, área de 4 cm²'),
      isNull,
    );
    expect(
      answer(KnowledgeTopic.geography, 'Escala 1:50.000, 4 cm y 3 cm'),
      isNull,
    );
  });

  test('latitude is an angle and does not identify an exact location', () {
    expect(
      answer(KnowledgeTopic.geography, '¿Qué significa 20° S?'),
      allOf(contains('20 grados al sur del ecuador'), contains('longitud')),
    );
    expect(
      answer(KnowledgeTopic.geography, 'What does 20° S?', es: false),
      contains('20 degrees south of the equator'),
    );
    expect(
      answer(
        KnowledgeTopic.geography,
        'What does 20° S mean on a map?',
        es: false,
      ),
      contains('20 degrees south'),
    );
    expect(
      answer(KnowledgeTopic.geography, '¿Qué significa 40° N en un mapa?'),
      contains('40 grados al norte'),
    );
    expect(
      answer(KnowledgeTopic.geography, '20° N longitude', es: false),
      isNull,
    );
    expect(answer(KnowledgeTopic.geography, '91° S'), isNull);
    expect(answer(KnowledgeTopic.geography, '20° E'), isNull);
  });

  test('speed, zero force and turning preserve physical distinctions', () {
    expect(
      answer(
        KnowledgeTopic.physics,
        'Un corredor recorre 100 metros en 20 segundos. ¿Cuál es su rapidez media?',
      ),
      allOf(contains('5 m/s'), contains('desplazamiento')),
    );
    expect(
      answer(
        KnowledgeTopic.physics,
        'Average speed for 10 m in 3 s?',
        es: false,
      ),
      contains('≈ 3.333333 m/s'),
    );
    expect(
      answer(
        KnowledgeTopic.physics,
        'Average speed for 10 m in 0 s?',
        es: false,
      ),
      isNull,
    );
    expect(
      answer(
        KnowledgeTopic.physics,
        'Si la fuerza neta es cero, ¿puede seguir en movimiento?',
      ),
      contains('velocidad constante'),
    );
    expect(
      answer(
        KnowledgeTopic.physics,
        'A car turns at constant speed. Does velocity change?',
        es: false,
      ),
      contains('direction of velocity'),
    );
    expect(
      answer(
        KnowledgeTopic.physics,
        'A car turns at constant speed with net force zero?',
        es: false,
      ),
      contains('nonzero net force'),
    );
    expect(
      answer(KnowledgeTopic.physics, 'What is energy?', es: false),
      isNull,
    );
    expect(
      answer(
        KnowledgeTopic.english,
        'Average speed for 10 m in 2 s?',
        es: false,
      ),
      isNull,
    );
  });
}
