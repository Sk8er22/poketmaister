import 'package:poketmaister/data/coach/knowledge_topic.dart';

/// IDs and descriptions offered to the model. Flutter owns the components and
/// all numerical inputs. The response selects only an ID.
enum CoachVisual {
  motion(
    KnowledgeTopic.physics,
    'MotionLab',
    'speed, distance and elapsed time',
  ),
  forces(
    KnowledgeTopic.physics,
    'ForceLab',
    'opposing forces and acceleration',
  ),
  heatFlow(
    KnowledgeTopic.physics,
    'HeatFlowLab',
    'thermal conduction from warm to cool',
  ),
  mapScale(
    KnowledgeTopic.geography,
    'MapScaleLab',
    'map scale and real distance',
  ),
  latitude(
    KnowledgeTopic.geography,
    'LatitudeLab',
    'latitude relative to the equator',
  ),
  sentence(
    KnowledgeTopic.english,
    'SentenceLab',
    'English word order and sentence building',
  ),
  pattern(
    KnowledgeTopic.logic,
    'PatternLab',
    'sequences and pattern recognition',
  ),
  numberLine(
    KnowledgeTopic.math,
    'NumberPractice',
    'integer steps on a number line',
  );

  const CoachVisual(this.topic, this.component, this.description);

  final KnowledgeTopic topic;
  final String component;
  final String description;

  static Iterable<CoachVisual> forTopic(KnowledgeTopic topic) =>
      values.where((visual) => visual.topic == topic);

  static CoachVisual? defaultFor(KnowledgeTopic topic) =>
      forTopic(topic).firstOrNull;

  static CoachVisual? parse(KnowledgeTopic topic, Object? value) {
    if (value is! String) return null;
    final visual = values.asNameMap()[value];
    return visual?.topic == topic ? visual : null;
  }

  static CoachVisual? forQuestion(KnowledgeTopic topic, String text) {
    if (declinesVisual(text)) return null;
    return _concepts.keys
        .where(
          (visual) =>
              visual.topic == topic && _concepts[visual]!.hasMatch(text),
        )
        .firstOrNull;
  }

  static bool explicitlyAsked(String text) =>
      !declinesVisual(text) && _visualRequest.hasMatch(text);

  static bool declinesVisual(String text) => _visualDecline.hasMatch(text);

  static final _visualRequest = RegExp(
    r'\b(?:show(?: me)?|open|animate|highlight|point out|draw|display|visuali[sz]e|demonstrate|mu[eé]strame|muestra|abre|anima|resalta|destaca|dibuja|visualiza)\b',
    caseSensitive: false,
  );

  static final _visualDecline = RegExp(
    r'\b(?:do not|don[’\x27]?t|never|no)\s+(?:show|open|draw|animate|highlight|display|muestres|abras|dibujes|animes|resaltes|destaques)\b'
    r'|\b(?:without|sin)\s+(?:(?:a|any|un|una)\s+)?(?:visuals?|animations?|diagrams?|cards?|gr[aá]ficos?|diagramas?|animaci[oó]n(?:es)?|tarjetas?)\b',
    caseSensitive: false,
  );

  static final _concepts = <CoachVisual, RegExp>{
    forces: RegExp(
      r'\b(?:forces?|fuerzas?|newtons?|acceleration due to gravity|gravity|gravedad)\b',
      caseSensitive: false,
    ),
    heatFlow: RegExp(
      r'\b(?:heat|calor|thermal|thermal conduction|conduction|conducci[oó]n|temperatur[a-z]*|metal spoon|cuchara de metal|cuchara met[aá]lica)\b',
      caseSensitive: false,
    ),
    motion: RegExp(
      r'\b(?:motion|movement|moves?|motion lab|speed|velocity|distance|acceleration|rapidez|velocidad|movimiento|distancia|aceleraci[oó]n)\b',
      caseSensitive: false,
    ),
    latitude: RegExp(
      r'\b(?:latitud[e]?|equator|ecuador|hemispheres?|hemisferios?|parallels?|paralelos?)\b',
      caseSensitive: false,
    ),
    mapScale: RegExp(
      r'\b(?:scale|escala|map distance|distancia real|centimetres per|cent[ií]metros por)\b',
      caseSensitive: false,
    ),
    sentence: RegExp(
      r'\b(?:word order|sentence|grammar|orden de las palabras|frase|oraci[oó]n|gram[aá]tica)\b',
      caseSensitive: false,
    ),
    pattern: RegExp(
      r'\b(?:pattern|sequence|patr[oó]n|secuencia)\b',
      caseSensitive: false,
    ),
    numberLine: RegExp(
      r'\b(?:number line|recta num[eé]rica)\b',
      caseSensitive: false,
    ),
  };

  String explanation({required bool spanish}) => switch ((this, spanish)) {
    (motion, false) =>
      'Distance grows by speed × time at a steady speed. Change the speed and watch how far the marker travels.',
    (motion, true) =>
      'A velocidad constante, distancia = velocidad × tiempo. Cambia la velocidad y observa cuánto avanza el marcador.',
    (forces, false) =>
      'Opposing forces subtract. An unbalanced force changes velocity in its direction. When the forces balance, velocity stays constant.',
    (forces, true) =>
      'Las fuerzas opuestas se restan. Una fuerza neta cambia la velocidad en su dirección. Si se equilibran, la velocidad se mantiene.',
    (heatFlow, false) =>
      'When objects touch, heat flows from warmer to cooler. Metal often feels colder because it pulls heat from your hand faster than wood.',
    (heatFlow, true) =>
      'Al tocarse dos objetos, el calor fluye del más caliente al más frío. El metal suele sentirse más frío porque extrae calor de la mano más rápido que la madera.',
    (mapScale, false) =>
      'A map scale links a distance on paper to a real distance. Multiply the centimetres on the map by the kilometres each centimetre represents.',
    (mapScale, true) =>
      'La escala relaciona una distancia en el mapa con su distancia real. Multiplica los centímetros del mapa por los kilómetros que representa cada centímetro.',
    (latitude, false) =>
      'The equator is 0° latitude. North and south describe which side of it you’re on. Move the point to compare.',
    (latitude, true) =>
      'El ecuador está a 0° de latitud. Norte y sur indican a qué lado estás. Desplaza el punto para comparar.',
    (sentence, false) =>
      'Keep the subject, verb and object together. Put the time phrase at the beginning or end.',
    (sentence, true) =>
      'Mantén juntos el sujeto, el verbo y el complemento. Pon la expresión de tiempo al principio o al final.',
    (pattern, false) =>
      'Look at how each term changes into the next. Apply the same rule to the final term.',
    (pattern, true) =>
      'Mira cómo cambia cada término respecto al anterior y aplica la misma regla al último.',
    (numberLine, false) =>
      'Start at the first number. Step right to add or left to subtract.',
    (numberLine, true) =>
      'Empieza en el primer número. Avanza a la derecha para sumar o a la izquierda para restar.',
  };
}

/// The exact app-owned part a tutor can point out within a diagram.
enum CoachHighlight {
  leftForce(CoachVisual.forces, 'the arrow pointing left'),
  rightForce(CoachVisual.forces, 'the arrow pointing right'),
  netForce(CoachVisual.forces, 'the resultant arrow beneath the object'),
  leftHeatBlock(CoachVisual.heatFlow, 'the left temperature block'),
  rightHeatBlock(CoachVisual.heatFlow, 'the right temperature block'),
  heatTransfer(
    CoachVisual.heatFlow,
    'the heat transfer arrow between the blocks',
  ),
  equator(CoachVisual.latitude, 'the horizontal equator line'),
  latitudeMarker(CoachVisual.latitude, 'the movable latitude point');

  const CoachHighlight(this.visual, this.description);

  final CoachVisual visual;
  final String description;

  static Iterable<CoachHighlight> forVisual(CoachVisual visual) =>
      values.where((part) => part.visual == visual);

  static CoachHighlight? parse(CoachVisual? visual, Object? value) {
    if (visual == null || value is! String) return null;
    final part = values.asNameMap()[value];
    return part?.visual == visual ? part : null;
  }

  /// Recognizes named parts even when the local model is unavailable.
  /// An ambiguous comparison leaves the choice of focus to the response.
  static CoachHighlight? forQuestion(
    KnowledgeTopic topic,
    String text, {
    CoachVisual? active,
  }) {
    if (CoachVisual.declinesVisual(text) || _bothSides.hasMatch(text)) {
      return null;
    }
    final intendedVisual = CoachVisual.forQuestion(topic, text) ?? active;
    final matches = _patterns.entries.where(
      (entry) =>
          entry.key.visual.topic == topic &&
          (intendedVisual == null || intendedVisual == entry.key.visual) &&
          entry.value.hasMatch(text),
    );
    final parts = matches.map((entry) => entry.key).take(2).toList();
    return parts.length == 1 ? parts.single : null;
  }

  static final _bothSides = RegExp(
    r'\b(?:left and right|right and left|izquierda y derecha|derecha y izquierda)\b',
    caseSensitive: false,
  );

  static final _patterns = <CoachHighlight, RegExp>{
    leftForce: RegExp(
      r'\b(?:left(?:ward|[ -]pointing)? (?:force(?: arrow)?|arrow)|force(?: arrow)? pointing left|flecha (?:de la |hacia la |que apunta a la )?izquierda|fuerza hacia la izquierda)\b',
      caseSensitive: false,
    ),
    rightForce: RegExp(
      r'\b(?:right(?:ward|[ -]pointing)? (?:force(?: arrow)?|arrow)|force(?: arrow)? pointing right|flecha (?:de la |hacia la |que apunta a la )?derecha|fuerza hacia la derecha)\b',
      caseSensitive: false,
    ),
    netForce: RegExp(
      r'\b(?:net(?: force)? arrow|net force|resultant(?: force)?(?: arrow)?|fuerza neta|fuerza resultante|flecha resultante)\b',
      caseSensitive: false,
    ),
    leftHeatBlock: RegExp(
      r'\b(?:left (?:temperature )?block|bloque izquierdo)\b',
      caseSensitive: false,
    ),
    rightHeatBlock: RegExp(
      r'\b(?:right (?:temperature )?block|bloque derecho)\b',
      caseSensitive: false,
    ),
    heatTransfer: RegExp(
      r'\b(?:heat(?: transfer| flow)? arrow|transfer arrow|flecha (?:de |del )(?:calor|flujo|transferencia))\b',
      caseSensitive: false,
    ),
    equator: RegExp(
      r'\b(?:equator|equator line|equatorial line|ecuador|l[ií]nea ecuatorial)\b',
      caseSensitive: false,
    ),
    latitudeMarker: RegExp(
      r'\b(?:latitude (?:point|marker)|punto de latitud|marcador de latitud)\b',
      caseSensitive: false,
    ),
  };

  String explanation({required bool spanish}) => switch ((this, spanish)) {
    (leftForce, false) =>
      'This arrow is the force pushing left. A longer arrow means a stronger leftward push.',
    (leftForce, true) =>
      'Esta flecha representa la fuerza hacia la izquierda. Una flecha más larga indica un empuje mayor.',
    (rightForce, false) =>
      'This arrow is the force pushing right. A longer arrow means a stronger rightward push.',
    (rightForce, true) =>
      'Esta flecha representa la fuerza hacia la derecha. Una flecha más larga indica un empuje mayor.',
    (netForce, false) =>
      'The lower arrow is the net force after the two pushes are combined. If they cancel, it becomes a dot.',
    (netForce, true) =>
      'La flecha inferior muestra la fuerza neta al combinar los dos empujes. Si se compensan, se convierte en un punto.',
    (leftHeatBlock, false) =>
      'This is the left block. Compare both temperatures to see whether it gains or loses heat.',
    (leftHeatBlock, true) =>
      'Este es el bloque izquierdo. Compara las dos temperaturas para ver si gana o pierde calor.',
    (rightHeatBlock, false) =>
      'This is the right block. Compare both temperatures to see whether it gains or loses heat.',
    (rightHeatBlock, true) =>
      'Este es el bloque derecho. Compara las dos temperaturas para ver si gana o pierde calor.',
    (heatTransfer, false) =>
      'The center arrow points from the warmer block to the cooler one. It becomes a dot at equilibrium.',
    (heatTransfer, true) =>
      'La flecha del centro apunta del bloque más caliente al más frío. En equilibrio se convierte en un punto.',
    (equator, false) =>
      'This horizontal line is the equator, at latitude 0°. It separates the Northern and Southern Hemispheres.',
    (equator, true) =>
      'Esta línea horizontal es el ecuador, a 0° de latitud. Separa los hemisferios norte y sur.',
    (latitudeMarker, false) =>
      'This point is the selected latitude. Move it above or below the equator to compare north and south.',
    (latitudeMarker, true) =>
      'Este punto indica la latitud elegida. Muévelo por encima o por debajo del ecuador para comparar norte y sur.',
  };
}

typedef OpenCoachVisual =
    void Function(CoachVisual visual, {CoachHighlight? highlight});
