import 'package:poketmaister/data/coach/knowledge_topic.dart';

/// A single-answer question with an explanation shown after every attempt.
class LessonQuestion {
  const LessonQuestion(
    this.prompt,
    this.options,
    this.correctIndex,
    this.explanation, {
    this.hint,
    this.optionFeedback,
    this.correctIndices,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? hint;
  final List<String>? optionFeedback;
  final List<int>? correctIndices;

  bool isCorrect(int index) =>
      correctIndices?.contains(index) ?? index == correctIndex;
}

/// Returns an immutable, offline question set. Unsupported topics have no set.
List<LessonQuestion> lessonQuestions(
  KnowledgeTopic topic,
  String languageCode, {
  int round = 0,
}) {
  final spanish = languageCode == 'es';
  if (round.isOdd) {
    return switch (topic) {
      KnowledgeTopic.english => spanish ? _englishNextEs : _englishNextEn,
      KnowledgeTopic.logic => spanish ? _logicNextEs : _logicNextEn,
      KnowledgeTopic.geography => spanish ? _geographyNextEs : _geographyNextEn,
      KnowledgeTopic.physics => spanish ? _physicsNextEs : _physicsNextEn,
      _ => const [],
    };
  }
  return switch (topic.name) {
    'english' => spanish ? _englishEs : _englishEn,
    'logic' => spanish ? _logicEs : _logicEn,
    'geography' => spanish ? _geographyEs : _geographyEn,
    'physics' => spanish ? _physicsEs : _physicsEn,
    _ => const [],
  };
}

const _englishEn = <LessonQuestion>[
  LessonQuestion(
    'Choose the correct sentence.',
    [
      'She goes to school every day.',
      'She go to school every day.',
      'She going to school every day.',
    ],
    0,
    'With she in the present simple, the verb usually ends in -s: she goes.',
  ),
  LessonQuestion(
    'Which word is the opposite of “hot”?',
    ['Warm', 'Cold', 'Bright'],
    1,
    '“Cold” means having a low temperature, the opposite of hot.',
  ),
  LessonQuestion(
    'Which indefinite article completes “I saw ___ elephant”?',
    ['a', 'an', 'the'],
    1,
    'Use “an” before a singular countable noun that starts with a vowel sound.',
  ),
  LessonQuestion(
    'Which sentence describes a completed past action?',
    [
      'They play yesterday.',
      'They played yesterday.',
      'They will play yesterday.',
    ],
    1,
    '“Played” is the past form of play; “yesterday” places the action in the past.',
  ),
];
const _englishEs = <LessonQuestion>[
  LessonQuestion(
    'Elige la frase correcta.',
    [
      'She goes to school every day.',
      'She go to school every day.',
      'She going to school every day.',
    ],
    0,
    'Con she en presente simple, el verbo suele terminar en -s: she goes.',
  ),
  LessonQuestion(
    '¿Qué palabra significa lo contrario de «hot»?',
    ['Warm', 'Cold', 'Bright'],
    1,
    '«Cold» significa frío, lo contrario de hot (caliente).',
  ),
  LessonQuestion(
    '¿Qué artículo indefinido completa «I saw ___ elephant»?',
    ['a', 'an', 'the'],
    1,
    'Se usa «an» ante un sustantivo contable singular que empieza con sonido vocálico.',
  ),
  LessonQuestion(
    '¿Qué frase describe una acción terminada en el pasado?',
    [
      'They play yesterday.',
      'They played yesterday.',
      'They will play yesterday.',
    ],
    1,
    '«Played» es el pasado de play; «yesterday» sitúa la acción en el pasado.',
  ),
];
const _logicEn = <LessonQuestion>[
  LessonQuestion(
    'What comes next: 2, 4, 6, 8, …?',
    ['9', '10', '12'],
    1,
    'Each number increases by 2, so 8 + 2 = 10.',
  ),
  LessonQuestion(
    'All cats are animals. Luna is a cat. What must be true?',
    ['Luna is an animal.', 'All animals are cats.', 'Luna is a dog.'],
    0,
    'Luna belongs to the group of cats, and every cat is an animal.',
  ),
  LessonQuestion(
    'A shape is either a circle or a square. It is not a circle. What is it?',
    ['A triangle', 'A square', 'Impossible to know'],
    1,
    'The two stated possibilities are circle and square; excluding circle leaves square.',
  ),
  LessonQuestion(
    'What comes next: A, C, E, G, …?',
    ['H', 'I', 'J'],
    1,
    'The sequence skips one letter each time: A, C, E, G, I.',
  ),
];
const _logicEs = <LessonQuestion>[
  LessonQuestion(
    '¿Qué sigue: 2, 4, 6, 8, …?',
    ['9', '10', '12'],
    1,
    'Cada número aumenta en 2, así que 8 + 2 = 10.',
  ),
  LessonQuestion(
    'Todos los gatos son animales. Luna es una gata. ¿Qué debe ser cierto?',
    [
      'Luna es un animal.',
      'Todos los animales son gatos.',
      'Luna es un perro.',
    ],
    0,
    'Luna pertenece al grupo de los gatos y todos los gatos son animales.',
  ),
  LessonQuestion(
    'Una figura es un círculo o un cuadrado. No es un círculo. ¿Qué es?',
    ['Un triángulo', 'Un cuadrado', 'Es imposible saberlo'],
    1,
    'Las dos posibilidades indicadas son círculo y cuadrado; al excluir círculo queda cuadrado.',
  ),
  LessonQuestion(
    '¿Qué sigue: A, C, E, G, …?',
    ['H', 'I', 'J'],
    1,
    'La secuencia salta una letra cada vez: A, C, E, G, I.',
  ),
];
const _geographyEn = <LessonQuestion>[
  LessonQuestion(
    'Which ocean lies between Africa and Australia?',
    ['Atlantic Ocean', 'Indian Ocean', 'Arctic Ocean'],
    1,
    'The Indian Ocean lies between eastern Africa and western Australia.',
  ),
  LessonQuestion(
    'What is the capital of Japan?',
    ['Kyoto', 'Tokyo', 'Osaka'],
    1,
    'Tokyo is Japan’s capital; Kyoto and Osaka are other Japanese cities.',
  ),
  LessonQuestion(
    'What does the equator divide Earth into?',
    [
      'Eastern and Western Hemispheres',
      'Northern and Southern Hemispheres',
      'Land and sea',
    ],
    1,
    'The equator is the line of 0° latitude, separating the Northern and Southern Hemispheres.',
  ),
  LessonQuestion(
    'Which continent contains the Sahara Desert?',
    ['Africa', 'Asia', 'South America'],
    0,
    'The Sahara stretches across much of northern Africa.',
  ),
];
const _geographyEs = <LessonQuestion>[
  LessonQuestion(
    '¿Qué océano se encuentra entre África y Australia?',
    ['Océano Atlántico', 'Océano Índico', 'Océano Ártico'],
    1,
    'El océano Índico se encuentra entre el este de África y el oeste de Australia.',
  ),
  LessonQuestion(
    '¿Cuál es la capital de Japón?',
    ['Kioto', 'Tokio', 'Osaka'],
    1,
    'Tokio es la capital de Japón; Kioto y Osaka son otras ciudades japonesas.',
  ),
  LessonQuestion(
    '¿En qué divide el ecuador a la Tierra?',
    [
      'Hemisferios oriental y occidental',
      'Hemisferios norte y sur',
      'Tierra y mar',
    ],
    1,
    'El ecuador es la línea de latitud 0° y separa los hemisferios norte y sur.',
  ),
  LessonQuestion(
    '¿En qué continente está el desierto del Sahara?',
    ['África', 'Asia', 'América del Sur'],
    0,
    'El Sahara se extiende por gran parte del norte de África.',
  ),
];
const _physicsEn = <LessonQuestion>[
  LessonQuestion(
    'What force pulls an unsupported object toward Earth?',
    ['Gravity', 'Magnetism', 'Friction'],
    0,
    'Earth’s gravity attracts the object toward Earth.',
  ),
  LessonQuestion(
    'What is the SI unit of force?',
    ['Watt', 'Newton', 'Metre'],
    1,
    'Force is measured in newtons (N); watts measure power and metres measure length.',
  ),
  LessonQuestion(
    'A car travels 100 km in 2 hours at constant speed. What is its speed?',
    ['50 km/h', '100 km/h', '200 km/h'],
    0,
    'Speed is distance divided by time: 100 km ÷ 2 h = 50 km/h.',
  ),
  LessonQuestion(
    'Which form of energy is stored in a stretched spring?',
    ['Elastic potential energy', 'Nuclear energy', 'Sound energy'],
    0,
    'A stretched spring stores elastic potential energy that can be released as it returns to shape.',
  ),
];
const _physicsEs = <LessonQuestion>[
  LessonQuestion(
    '¿Qué fuerza atrae hacia la Tierra un objeto sin apoyo?',
    ['La gravedad', 'El magnetismo', 'La fricción'],
    0,
    'La gravedad terrestre atrae el objeto hacia la Tierra.',
  ),
  LessonQuestion(
    '¿Cuál es la unidad de fuerza del SI?',
    ['Vatio', 'Newton', 'Metro'],
    1,
    'La fuerza se mide en newtons (N); el vatio mide potencia y el metro mide longitud.',
  ),
  LessonQuestion(
    'Un coche recorre 100 km en 2 horas a velocidad constante. ¿Cuál es su velocidad?',
    ['50 km/h', '100 km/h', '200 km/h'],
    0,
    'La velocidad es la distancia dividida entre el tiempo: 100 km ÷ 2 h = 50 km/h.',
  ),
  LessonQuestion(
    '¿Qué forma de energía almacena un muelle estirado?',
    ['Energía potencial elástica', 'Energía nuclear', 'Energía sonora'],
    0,
    'Un muelle estirado almacena energía potencial elástica, que puede liberarse al recuperar su forma.',
  ),
];

const _englishNextEn = [
  LessonQuestion(
    'Which request is the most polite?',
    ['Give me water.', 'Could I have some water, please?', 'Water now.'],
    1,
    '“Could I have …, please?” is a polite way to ask for something.',
  ),
  LessonQuestion(
    'Which word means a place where you can borrow books?',
    ['Bookshop', 'Stationery shop', 'Library'],
    2,
    'A library lends books. A bookshop sells them.',
  ),
  LessonQuestion(
    'Which question asks about price?',
    ['How much is it?', 'How many is it?', 'How old is it?'],
    0,
    'Ask “How much?” when you want to know the price.',
  ),
  LessonQuestion(
    'Complete: “I ___ 12 years old.”',
    ['have', 'am', 'do'],
    1,
    'English uses “be” for age. Say “I am 12 years old.”',
  ),
];

const _englishNextEs = [
  LessonQuestion(
    '¿Qué petición suena más educada?',
    ['Give me water.', 'Could I have some water, please?', 'Water now.'],
    1,
    '«Could I have …, please?» es una forma educada de pedir algo.',
  ),
  LessonQuestion(
    '¿Qué palabra indica un lugar donde puedes pedir libros prestados?',
    ['Bookshop', 'Stationery shop', 'Library'],
    2,
    'Una library presta libros. Una bookshop los vende.',
  ),
  LessonQuestion(
    '¿Qué pregunta se refiere al precio?',
    ['How much is it?', 'How many is it?', 'How old is it?'],
    0,
    'Usa «How much?» cuando quieres saber el precio.',
  ),
  LessonQuestion(
    'Completa: «I ___ 12 years old».',
    ['have', 'am', 'do'],
    1,
    'En inglés se usa be para indicar la edad. Se dice «I am 12 years old».',
  ),
];

const _logicNextEn = [
  LessonQuestion(
    'If a shop is open, its lights are on. The lights are on. Must it be open?',
    [
      'Yes, always',
      'No, the lights alone do not prove it',
      'It must be closed',
    ],
    1,
    'The lights could be on for another reason, such as cleaning after closing.',
  ),
  LessonQuestion(
    'What comes next if the same rule continues: 3, 6, 12, 24?',
    ['30', '36', '48'],
    2,
    'Each term is double the previous one, so 24 × 2 = 48.',
  ),
  LessonQuestion(
    'No triangles have four sides. This shape is a triangle. How many sides can it have?',
    ['Three', 'Four', 'Five'],
    0,
    'A triangle has three sides by definition.',
  ),
  LessonQuestion(
    'Sam arrived before Noor. Noor arrived before Eli. Who arrived first?',
    ['Eli', 'Noor', 'Sam'],
    2,
    'The order is Sam, then Noor, then Eli.',
  ),
];

const _logicNextEs = [
  LessonQuestion(
    'Si una tienda abre, sus luces están encendidas. Las luces están encendidas. ¿Está abierta necesariamente?',
    [
      'Sí, siempre',
      'No, las luces por sí solas no lo demuestran',
      'Tiene que estar cerrada',
    ],
    1,
    'Las luces podrían estar encendidas por otro motivo, como la limpieza al cerrar.',
  ),
  LessonQuestion(
    '¿Qué sigue si continúa la misma regla: 3, 6, 12, 24?',
    ['30', '36', '48'],
    2,
    'Cada término es el doble del anterior, así que 24 × 2 = 48.',
  ),
  LessonQuestion(
    'Ningún triángulo tiene cuatro lados. Esta figura es un triángulo. ¿Cuántos lados tiene?',
    ['Tres', 'Cuatro', 'Cinco'],
    0,
    'Por definición, un triángulo tiene tres lados.',
  ),
  LessonQuestion(
    'Sam llegó antes que Noor. Noor llegó antes que Eli. ¿Quién llegó primero?',
    ['Eli', 'Noor', 'Sam'],
    2,
    'El orden es Sam, luego Noor y después Eli.',
  ),
];

const _geographyNextEn = [
  LessonQuestion(
    'On a 1:100,000 map, how far apart are two points separated by 2 cm?',
    ['200 m', '2 km', '20 km'],
    1,
    'One centimetre stands for 100,000 cm, which is 1 km. Two centimetres represent 2 km.',
  ),
  LessonQuestion(
    'On which side of the equator is 20° S?',
    ['North', 'South', 'On the equator'],
    1,
    'The S stands for south. The equator itself is 0° latitude.',
  ),
  LessonQuestion(
    'On a contour map, what do tightly packed lines usually show?',
    ['A steep slope', 'A flat plain', 'A border'],
    0,
    'When elevation changes over a short horizontal distance, the slope is steep.',
  ),
  LessonQuestion(
    'Which statement describes climate?',
    [
      'It is raining now.',
      'It may be windy tomorrow.',
      'This region usually has dry summers.',
    ],
    2,
    'Climate describes typical conditions over a long period.',
  ),
];

const _geographyNextEs = [
  LessonQuestion(
    'En un mapa a escala 1:100.000, ¿qué distancia real separa dos puntos a 2 cm?',
    ['200 m', '2 km', '20 km'],
    1,
    'Un centímetro equivale a 100.000 cm, que son 1 km. Dos centímetros representan 2 km.',
  ),
  LessonQuestion(
    '¿A qué lado del ecuador se encuentra 20° S?',
    ['Al norte', 'Al sur', 'En el ecuador'],
    1,
    'La S significa sur. El ecuador está a 0° de latitud.',
  ),
  LessonQuestion(
    '¿Qué suelen indicar las curvas de nivel muy juntas?',
    ['Una pendiente pronunciada', 'Una llanura', 'Una frontera'],
    0,
    'Si la altitud cambia mucho en poca distancia horizontal, la pendiente es pronunciada.',
  ),
  LessonQuestion(
    '¿Qué frase describe el clima?',
    [
      'Llueve ahora.',
      'Puede hacer viento mañana.',
      'Esta región suele tener veranos secos.',
    ],
    2,
    'El clima describe las condiciones habituales durante periodos largos.',
  ),
];

const _physicsNextEn = [
  LessonQuestion(
    'At a constant speed of 5 m/s, how far do you travel in 4 s?',
    ['9 m', '20 m', '25 m'],
    1,
    'Distance is speed multiplied by time. Here, 5 × 4 = 20 m.',
  ),
  LessonQuestion(
    'A cyclist turns at a steady speed. What changes?',
    ['Their direction', 'Their mass', 'Their speed'],
    0,
    'Velocity depends on direction as well as speed. Turning changes the direction.',
  ),
  LessonQuestion(
    'Why can a metal spoon feel colder than wood at the same temperature?',
    [
      'Metal is always colder.',
      'Metal draws heat from your hand faster.',
      'Wood produces heat.',
    ],
    1,
    'Metal conducts heat more readily, so it draws heat from your hand faster.',
  ),
  LessonQuestion(
    'When the net force is zero, how can an object already in motion move?',
    [
      'It must stop.',
      'It must speed up.',
      'It can continue at constant velocity.',
    ],
    2,
    'Zero net force means zero acceleration, so an object can keep its speed and direction.',
  ),
];

const _physicsNextEs = [
  LessonQuestion(
    'A una rapidez constante de 5 m/s, ¿qué distancia recorres en 4 s?',
    ['9 m', '20 m', '25 m'],
    1,
    'La distancia es la rapidez por el tiempo. En este caso, 5 × 4 = 20 m.',
  ),
  LessonQuestion(
    'Un ciclista gira sin cambiar su rapidez. ¿Qué cambia?',
    ['Su dirección', 'Su masa', 'Su rapidez'],
    0,
    'La velocidad depende tanto de la rapidez como de la dirección. Al girar cambia la dirección.',
  ),
  LessonQuestion(
    '¿Por qué una cuchara de metal puede parecer más fría que la madera a la misma temperatura?',
    [
      'El metal siempre está más frío.',
      'El metal absorbe más rápido el calor de la mano.',
      'La madera produce calor.',
    ],
    1,
    'El metal conduce mejor el calor y, por eso, lo extrae más rápido de tu mano.',
  ),
  LessonQuestion(
    'Si la fuerza neta es cero, ¿cómo puede moverse un objeto que ya está en movimiento?',
    [
      'Debe detenerse.',
      'Debe acelerar.',
      'Puede seguir a velocidad constante.',
    ],
    2,
    'Una fuerza neta nula implica aceleración nula. El objeto puede mantener su rapidez y su dirección.',
  ),
];
