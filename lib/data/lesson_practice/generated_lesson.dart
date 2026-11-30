import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';

/// Stable identifiers understood by the local lesson generator.
List<String> lessonExerciseFamilies(KnowledgeTopic topic) => switch (topic) {
  KnowledgeTopic.english => const ['grammar', 'vocabulary'],
  KnowledgeTopic.logic => const ['sequences', 'deduction'],
  KnowledgeTopic.geography => const ['capitals', 'continents', 'mapScale'],
  KnowledgeTopic.physics => const ['speed', 'force'],
  _ => const [],
};

/// Creates four verifiable questions without relying on model-generated answers.
List<LessonQuestion> buildLessonRound(
  KnowledgeTopic topic,
  String languageCode,
  String family,
  int seed,
) {
  if (!lessonExerciseFamilies(topic).contains(family)) return const [];
  final es = languageCode == 'es';
  if (topic == KnowledgeTopic.logic && family == 'sequences') {
    return List.generate(4, (i) {
      final start = 1 + (seed % 97) + i * 3;
      final step = 2 + ((seed ~/ 97 + i) % 8);
      final answer = start + 3 * step;
      return _numeric(
        es
            ? '¿Qué número sigue: $start, ${start + step}, ${start + 2 * step}, …?'
            : 'What number comes next: $start, ${start + step}, ${start + 2 * step}, …?',
        answer,
        step,
        es
            ? 'La secuencia suma $step cada vez: ${start + 2 * step} + $step = $answer.'
            : 'The sequence adds $step each time: ${start + 2 * step} + $step = $answer.',
      );
    }, growable: false);
  }
  if (topic == KnowledgeTopic.geography && family == 'mapScale') {
    return List.generate(4, (index) {
      final map = 2 + (seed + index * 7) % 19;
      final scale = 2 + (seed ~/ 19 + index * 3) % 14;
      final answer = map * scale;
      return _numeric(
        es
            ? 'En un mapa, 1 cm son $scale km. ¿Cuántos kilómetros representan $map cm?'
            : 'On a map, 1 cm is $scale km. How many kilometres does $map cm represent?',
        answer,
        scale,
        es
            ? 'Multiplica los centímetros del mapa por los kilómetros de cada centímetro: $map × $scale = $answer km.'
            : 'Multiply the map centimetres by the kilometres per centimetre: $map × $scale = $answer km.',
      );
    }, growable: false);
  }
  if (topic == KnowledgeTopic.physics) {
    return List.generate(4, (i) {
      final a = 2 + ((seed + i * 7) % 24);
      final b = 2 + ((seed ~/ 24 + i * 3) % 8);
      final answer = a * b;
      if (family == 'speed') {
        return _numeric(
          es
              ? 'Un móvil viaja a $a m/s durante $b s. ¿Qué distancia recorre en metros?'
              : 'An object travels at $a m/s for $b s. How far does it travel in metres?',
          answer,
          a,
          es
              ? 'Distancia = velocidad × tiempo = $a × $b = $answer m.'
              : 'Distance = speed × time = $a × $b = $answer m.',
        );
      }
      return _numeric(
        es
            ? 'Una masa de $a kg acelera a $b m/s². ¿Cuál es la fuerza neta en newtons?'
            : 'A $a kg mass accelerates at $b m/s². What is the net force in newtons?',
        answer,
        a,
        es
            ? 'Fuerza = masa × aceleración = $a × $b = $answer N.'
            : 'Force = mass × acceleration = $a × $b = $answer N.',
      );
    }, growable: false);
  }
  final bank = switch ((topic, family)) {
    (KnowledgeTopic.english, 'grammar') => _grammar,
    (KnowledgeTopic.english, 'vocabulary') => _vocabulary,
    (KnowledgeTopic.logic, 'deduction') => _deduction,
    (KnowledgeTopic.geography, 'capitals') => _capitals,
    (KnowledgeTopic.geography, 'continents') => _continents,
    _ => const <_Item>[],
  };
  final start = ((seed % bank.length) * 3) % bank.length;
  return List.generate(
    4,
    (i) => bank[(start + i) % bank.length].question(es),
    growable: false,
  );
}

LessonQuestion _numeric(
  String prompt,
  int answer,
  int difference,
  String explanation,
) {
  final options = ['$answer', '${answer + difference}', '${answer - 1}'];
  final shift = (answer + difference) % options.length;
  return LessonQuestion(
    prompt,
    List.unmodifiable([...options.skip(shift), ...options.take(shift)]),
    (options.length - shift) % options.length,
    explanation,
  );
}

class _Item {
  const _Item(
    this.en,
    this.es,
    this.correctEn,
    this.correctEs,
    this.wrongEn,
    this.wrongEs,
    this.whyEn,
    this.whyEs,
  );
  final String en, es, correctEn, correctEs, whyEn, whyEs;
  final List<String> wrongEn, wrongEs;
  LessonQuestion question(bool spanish) => LessonQuestion(
    spanish ? es : en,
    [spanish ? correctEs : correctEn, ...(spanish ? wrongEs : wrongEn)],
    0,
    spanish ? whyEs : whyEn,
  );
}

const _grammar = <_Item>[
  _Item(
    'Complete: “She ___ to school every day.”',
    'Completa: «She ___ to school every day.»',
    'goes',
    'goes',
    ['go', 'going'],
    ['go', 'going'],
    'The present simple takes “goes” with she.',
    'En presente simple se usa «goes» con she.',
  ),
  _Item(
    'Which indefinite article completes “I saw ___ elephant”?',
    '¿Qué artículo indefinido completa «I saw ___ elephant»?',
    'an',
    'an',
    ['a', 'some'],
    ['a', 'some'],
    'Use “an” before a vowel sound.',
    'Se usa «an» antes de un sonido vocálico.',
  ),
  _Item(
    'Complete: “They ___ football yesterday.”',
    'Completa: «They ___ football yesterday.»',
    'played',
    'played',
    ['play', 'will play'],
    ['play', 'will play'],
    '“Yesterday” calls for the past tense here.',
    '«Yesterday» sitúa la acción en el pasado.',
  ),
  _Item(
    'Complete: “There ___ two books on the table.”',
    'Completa: «There ___ two books on the table.»',
    'are',
    'are',
    ['is', 'am'],
    ['is', 'am'],
    'Use “are” with plural “books”.',
    'Se usa «are» con el plural «books».',
  ),
  _Item(
    'Complete: “He ___ swim.”',
    'Completa: «He ___ swim.»',
    'can',
    'can',
    ['cans', 'can to'],
    ['cans', 'can to'],
    'A modal verb is followed by the base form.',
    'Tras un verbo modal se usa la forma base.',
  ),
  _Item(
    'Complete: “We ___ breakfast now.”',
    'Completa: «We ___ breakfast now.»',
    'are eating',
    'are eating',
    ['eats', 'is eating'],
    ['eats', 'is eating'],
    'With “we”, the present continuous uses “are”.',
    'Con «we», el presente continuo usa «are».',
  ),
  _Item(
    'Complete: “This bag is ___ than that one.”',
    'Completa: «This bag is ___ than that one.»',
    'heavier',
    'heavier',
    ['heavy', 'heaviest'],
    ['heavy', 'heaviest'],
    'The comparative “heavier” compares two bags.',
    'El comparativo «heavier» compara dos bolsas.',
  ),
  _Item(
    'Complete: “My friends ___ happy.”',
    'Completa: «My friends ___ happy.»',
    'are',
    'are',
    ['is', 'am'],
    ['is', 'am'],
    'The plural subject “friends” takes “are”.',
    'El sujeto plural «friends» requiere «are».',
  ),
];

const _vocabulary = <_Item>[
  _Item(
    'What is the opposite of “hot”?',
    '¿Qué palabra significa lo contrario de «hot»?',
    'cold',
    'cold',
    ['warm', 'bright'],
    ['warm', 'bright'],
    '“Cold” is the opposite of “hot”.',
    '«Cold» significa frío, lo contrario de caliente.',
  ),
  _Item(
    'What is the opposite of “early”?',
    '¿Qué palabra significa lo contrario de «early»?',
    'late',
    'late',
    ['soon', 'quick'],
    ['soon', 'quick'],
    '“Late” is the opposite of “early”.',
    '«Late» significa tarde, lo contrario de temprano.',
  ),
  _Item(
    'Which word means a person who teaches?',
    '¿Qué palabra significa una persona que enseña?',
    'teacher',
    'teacher',
    ['pupil', 'driver'],
    ['pupil', 'driver'],
    'A teacher teaches.',
    '«Teacher» significa profesor o profesora.',
  ),
  _Item(
    'Which word names a place to borrow books?',
    '¿Qué palabra nombra un lugar donde tomar libros prestados?',
    'library',
    'library',
    ['bakery', 'station'],
    ['bakery', 'station'],
    'A library lends books.',
    'Una «library» es una biblioteca.',
  ),
  _Item(
    'What is the opposite of “empty”?',
    '¿Qué palabra significa lo contrario de «empty»?',
    'full',
    'full',
    ['open', 'small'],
    ['open', 'small'],
    '“Full” is the opposite of “empty”.',
    '«Full» significa lleno, lo contrario de vacío.',
  ),
  _Item(
    'Which word means a meal eaten in the morning?',
    '¿Qué palabra significa la comida de la mañana?',
    'breakfast',
    'breakfast',
    ['dinner', 'supper'],
    ['dinner', 'supper'],
    'Breakfast is the morning meal.',
    '«Breakfast» significa desayuno.',
  ),
  _Item(
    'What is the opposite of “noisy”?',
    '¿Qué palabra significa lo contrario de «noisy»?',
    'quiet',
    'quiet',
    ['loud', 'busy'],
    ['loud', 'busy'],
    '“Quiet” means making little noise.',
    '«Quiet» significa silencioso.',
  ),
  _Item(
    'Which word means a young dog?',
    '¿Qué palabra significa un perro joven?',
    'puppy',
    'puppy',
    ['kitten', 'calf'],
    ['kitten', 'calf'],
    'A puppy is a young dog.',
    '«Puppy» significa cachorro de perro.',
  ),
];

const _deduction = <_Item>[
  _Item(
    'All roses are flowers. This is a rose. What follows?',
    'Todas las rosas son flores. Esto es una rosa. ¿Qué se deduce?',
    'It is a flower.',
    'Es una flor.',
    ['It is a tree.', 'It is red.'],
    ['Es un árbol.', 'Es roja.'],
    'Every rose is a flower; its colour is unspecified.',
    'Toda rosa es una flor; no se indica su color.',
  ),
  _Item(
    'All squares have four sides. This shape is a square. What follows?',
    'Todos los cuadrados tienen cuatro lados. Esta figura es un cuadrado. ¿Qué se deduce?',
    'It has four sides.',
    'Tiene cuatro lados.',
    ['It is a circle.', 'It has three sides.'],
    ['Es un círculo.', 'Tiene tres lados.'],
    'The rule applies to every square.',
    'La regla se aplica a todos los cuadrados.',
  ),
  _Item(
    'No birds are mammals. A sparrow is a bird. What follows?',
    'Ningún ave es mamífero. Un gorrión es un ave. ¿Qué se deduce?',
    'It is not a mammal.',
    'No es un mamífero.',
    ['It is a mammal.', 'It cannot fly.'],
    ['Es un mamífero.', 'No puede volar.'],
    'No bird belongs to the mammal group.',
    'Ningún ave pertenece al grupo de los mamíferos.',
  ),
  _Item(
    'All cubes are solids. This object is a cube. What follows?',
    'Todos los cubos son sólidos. Este objeto es un cubo. ¿Qué se deduce?',
    'It is a solid.',
    'Es un sólido.',
    ['It is flat.', 'It is made of wood.'],
    ['Es plano.', 'Es de madera.'],
    'Every cube is a solid; material is unspecified.',
    'Todo cubo es un sólido; no se indica el material.',
  ),
  _Item(
    'All cats are animals. Luna is a cat. What follows?',
    'Todos los gatos son animales. Luna es un gato. ¿Qué se deduce?',
    'Luna is an animal.',
    'Luna es un animal.',
    ['Luna is a dog.', 'Luna is black.'],
    ['Luna es un perro.', 'Luna es negra.'],
    'The rule includes Luna because Luna is a cat.',
    'La regla incluye a Luna porque es un gato.',
  ),
  _Item(
    'No triangles have four sides. This shape is a triangle. What follows?',
    'Ningún triángulo tiene cuatro lados. Esta figura es un triángulo. ¿Qué se deduce?',
    'It does not have four sides.',
    'No tiene cuatro lados.',
    ['It has four sides.', 'It is blue.'],
    ['Tiene cuatro lados.', 'Es azul.'],
    'The rule excludes four sides for triangles.',
    'La regla excluye cuatro lados en los triángulos.',
  ),
  _Item(
    'Every violin is an instrument. This is a violin. What follows?',
    'Todo violín es un instrumento. Esto es un violín. ¿Qué se deduce?',
    'It is an instrument.',
    'Es un instrumento.',
    ['It is a piano.', 'It is new.'],
    ['Es un piano.', 'Es nuevo.'],
    'Every violin belongs to the instrument group.',
    'Todo violín pertenece al grupo de los instrumentos.',
  ),
  _Item(
    'All oaks are trees. This is an oak. What follows?',
    'Todos los robles son árboles. Esto es un roble. ¿Qué se deduce?',
    'It is a tree.',
    'Es un árbol.',
    ['It is a flower.', 'It is tall.'],
    ['Es una flor.', 'Es alto.'],
    'Every oak is a tree; height is unspecified.',
    'Todo roble es un árbol; no se indica su altura.',
  ),
];

const _capitals = <_Item>[
  _Item(
    'What is the capital of Japan?',
    '¿Cuál es la capital de Japón?',
    'Tokyo',
    'Tokio',
    ['Kyoto', 'Osaka'],
    ['Kioto', 'Osaka'],
    'Tokyo is Japan’s capital.',
    'Tokio es la capital de Japón.',
  ),
  _Item(
    'What is the capital of France?',
    '¿Cuál es la capital de Francia?',
    'Paris',
    'París',
    ['Lyon', 'Nice'],
    ['Lyon', 'Niza'],
    'Paris is France’s capital.',
    'París es la capital de Francia.',
  ),
  _Item(
    'What is the capital of Italy?',
    '¿Cuál es la capital de Italia?',
    'Rome',
    'Roma',
    ['Milan', 'Venice'],
    ['Milán', 'Venecia'],
    'Rome is Italy’s capital.',
    'Roma es la capital de Italia.',
  ),
  _Item(
    'What is the capital of Spain?',
    '¿Cuál es la capital de España?',
    'Madrid',
    'Madrid',
    ['Barcelona', 'Seville'],
    ['Barcelona', 'Sevilla'],
    'Madrid is Spain’s capital.',
    'Madrid es la capital de España.',
  ),
  _Item(
    'What is the capital of Portugal?',
    '¿Cuál es la capital de Portugal?',
    'Lisbon',
    'Lisboa',
    ['Porto', 'Faro'],
    ['Oporto', 'Faro'],
    'Lisbon is Portugal’s capital.',
    'Lisboa es la capital de Portugal.',
  ),
  _Item(
    'What is the capital of Canada?',
    '¿Cuál es la capital de Canadá?',
    'Ottawa',
    'Ottawa',
    ['Toronto', 'Vancouver'],
    ['Toronto', 'Vancouver'],
    'Ottawa is Canada’s capital.',
    'Ottawa es la capital de Canadá.',
  ),
  _Item(
    'What is the capital of Australia?',
    '¿Cuál es la capital de Australia?',
    'Canberra',
    'Canberra',
    ['Sydney', 'Melbourne'],
    ['Sídney', 'Melbourne'],
    'Canberra is Australia’s capital.',
    'Canberra es la capital de Australia.',
  ),
  _Item(
    'What is the capital of Brazil?',
    '¿Cuál es la capital de Brasil?',
    'Brasília',
    'Brasilia',
    ['Rio de Janeiro', 'São Paulo'],
    ['Río de Janeiro', 'São Paulo'],
    'Brasília is Brazil’s capital.',
    'Brasilia es la capital de Brasil.',
  ),
];

const _continents = <_Item>[
  _Item(
    'On which continent is Kenya?',
    '¿En qué continente está Kenia?',
    'Africa',
    'África',
    ['Europe', 'Asia'],
    ['Europa', 'Asia'],
    'Kenya is in East Africa.',
    'Kenia está en África oriental.',
  ),
  _Item(
    'On which continent is Peru?',
    '¿En qué continente está Perú?',
    'South America',
    'América del Sur',
    ['Europe', 'Africa'],
    ['Europa', 'África'],
    'Peru is in South America.',
    'Perú está en América del Sur.',
  ),
  _Item(
    'On which continent is India?',
    '¿En qué continente está India?',
    'Asia',
    'Asia',
    ['Africa', 'Europe'],
    ['África', 'Europa'],
    'India is in South Asia.',
    'India está en Asia meridional.',
  ),
  _Item(
    'On which continent is Germany?',
    '¿En qué continente está Alemania?',
    'Europe',
    'Europa',
    ['Asia', 'Africa'],
    ['Asia', 'África'],
    'Germany is in Europe.',
    'Alemania está en Europa.',
  ),
  _Item(
    'On which continent is most of Egypt?',
    '¿En qué continente está la mayor parte de Egipto?',
    'Africa',
    'África',
    ['Europe', 'South America'],
    ['Europa', 'América del Sur'],
    'Most of Egypt is in Africa.',
    'La mayor parte de Egipto está en África.',
  ),
  _Item(
    'On which continent is Argentina?',
    '¿En qué continente está Argentina?',
    'South America',
    'América del Sur',
    ['Asia', 'Africa'],
    ['Asia', 'África'],
    'Argentina is in South America.',
    'Argentina está en América del Sur.',
  ),
  _Item(
    'On which continent is Thailand?',
    '¿En qué continente está Tailandia?',
    'Asia',
    'Asia',
    ['Europe', 'Africa'],
    ['Europa', 'África'],
    'Thailand is in Southeast Asia.',
    'Tailandia está en el sudeste asiático.',
  ),
  _Item(
    'On which continent is Norway?',
    '¿En qué continente está Noruega?',
    'Europe',
    'Europa',
    ['Africa', 'South America'],
    ['África', 'América del Sur'],
    'Norway is in Europe.',
    'Noruega está en Europa.',
  ),
];
