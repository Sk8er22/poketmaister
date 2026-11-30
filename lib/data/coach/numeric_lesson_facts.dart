import 'package:poketmaister/data/coach/knowledge_topic.dart';

/// Returns a grounded answer only for a small set of unambiguous exercises.
String? answerNumericLesson(
  KnowledgeTopic topic,
  String question, {
  required bool spanish,
  required List<Map<String, String>> recentChat,
}) {
  final text = question.toLowerCase().trim();
  if (RegExp(r'-\s*\d').hasMatch(text)) return null;
  if (topic == KnowledgeTopic.geography) {
    return _geography(text, spanish, recentChat);
  }
  if (topic == KnowledgeTopic.physics) return _physics(text, spanish);
  return null;
}

String? _geography(String text, bool es, List<Map<String, String>> history) {
  final anyScale = RegExp(r'\b1\s*:\s*[\d.,]+');
  final cm = RegExp(r'(\d+(?:[.,]\d+)?)\s*(?:cm|cent[ií]metros?)\b');
  final measurements = cm.allMatches(text).toList();
  final scales = anyScale.allMatches(text).toList();
  int? denominator = scales.length == 1
      ? _scaleDenominator(scales.single.group(0)!)
      : null;
  final followUp = RegExp(
    r'^[¿?\s]*(?:(?:y|and)\s+)?\d+(?:[.,]\d+)?\s*(?:cm|cent[ií]metros?)[?.!\s]*$',
  ).hasMatch(text);
  if (followUp && scales.isEmpty) {
    for (final entry in history.reversed) {
      if (entry['role'] != 'user') continue;
      final previous = (entry['content'] ?? '').toLowerCase();
      final previousScales = anyScale.allMatches(previous).toList();
      if (previousScales.isNotEmpty) {
        denominator = previousScales.length == 1
            ? _scaleDenominator(previousScales.single.group(0)!)
            : null;
        break;
      }
    }
  }
  if (denominator != null &&
      measurements.length == 1 &&
      !RegExp(r'(?:[áa]rea|superficie|square|area|cm\s*[²2])').hasMatch(text)) {
    final distance = _number(measurements.single.group(1)!);
    if (distance == null || distance <= 0 || distance > 1000000) return null;
    final groundKm = distance * denominator / 100000;
    if (!groundKm.isFinite || groundKm > 1000000000) return null;
    final km = _format(groundKm, es);
    final relation = (groundKm * 1000000).round() / 1000000 == groundKm
        ? (es ? 'representan' : 'represents')
        : (es ? 'representan aproximadamente' : 'represents approximately');
    final cmText = measurements.single
        .group(1)!
        .replaceAll(es ? '.' : ',', es ? ',' : '.');
    return es
        ? 'A escala 1:$denominator, 1 cm en el mapa representa $denominator cm reales. Por tanto, $cmText cm $relation $km km.'
        : 'At a scale of 1:$denominator, 1 cm on the map represents $denominator cm on the ground. Therefore, $cmText cm $relation $km km.';
  }
  // Only a standalone latitude, optionally framed as a meaning question.
  final latitude = RegExp(
    r'^[¿\s]*(?:(?:what does|what is|meaning of|qu[eé] significa|qu[eé] es|significado de)\s+)?(\d{1,2}(?:[.,]\d+)?)\s*°\s*(s|sur|south|n|norte|north)(?:\s+(?:mean(?: on a map)?|on a map|en un mapa|en el mapa))?\s*[?.!]*$',
  ).firstMatch(text);
  if (latitude != null) {
    final degrees = _number(latitude.group(1)!);
    if (degrees == null || degrees > 90) return null;
    final value = _format(degrees, es);
    final north = latitude.group(2)!.startsWith('n');
    final symbol = north ? 'N' : 'S';
    final direction = es
        ? (north ? 'norte' : 'sur')
        : (north ? 'north' : 'south');
    return es
        ? '$value° $symbol es una latitud: indica una posición $value grados al $direction del ecuador. Por sí sola no determina la longitud ni un lugar exacto.'
        : '$value° $symbol is a latitude: it indicates a position $value degrees $direction of the equator. On its own it does not specify longitude or an exact place.';
  }
  return null;
}

String? _physics(String text, bool es) {
  final distance = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(?:m|metros?|metres?|meters?)\b',
  ).allMatches(text).toList();
  final time = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(?:s|segundos?|seconds?)\b',
  ).allMatches(text).toList();
  final speedQuestion = RegExp(
    r'(velocidad\s+media|rapidez\s+media|average\s+speed)',
  ).hasMatch(text);
  if (speedQuestion && distance.length == 1 && time.length == 1) {
    final metres = _number(distance.single.group(1)!);
    final seconds = _number(time.single.group(1)!);
    if (metres == null ||
        seconds == null ||
        metres < 0 ||
        seconds <= 0 ||
        metres > 1000000000 ||
        seconds > 1000000000) {
      return null;
    }
    final quotient = metres / seconds;
    if (!quotient.isFinite || quotient > 1000000000) return null;
    final result = _format(quotient, es);
    final equals = (quotient * 1000000).round() / 1000000 == quotient
        ? '='
        : '≈';
    final m = _format(metres, es);
    final s = _format(seconds, es);
    return es
        ? 'La rapidez media es la distancia recorrida dividida entre el tiempo: $m m ÷ $s s $equals $result m/s. La velocidad media vectorial requiere conocer el desplazamiento y su dirección.'
        : 'Average speed is distance travelled divided by time: $m m ÷ $s s $equals $result m/s. Average velocity requires displacement and its direction.';
  }
  final turning = RegExp(
    r'(gira|girar|curva|cambia(?:ndo)? (?:de )?direcci[oó]n|turns?|turning|changes? direction)',
  ).hasMatch(text);
  final constantSpeed = RegExp(
    r'(?:rapidez|velocidad|speed)\s+(?:es\s+)?(?:constante|constant)|constant\s+speed',
  ).hasMatch(text);
  if (turning && constantSpeed) {
    return es
        ? 'Aunque la rapidez permanezca constante, al girar cambia la dirección de la velocidad; por tanto, cambia el vector velocidad y hay aceleración. Para un objeto con masa, esto requiere una fuerza neta distinta de cero.'
        : 'Even if speed stays constant, turning changes the direction of velocity; therefore the velocity vector changes and there is acceleration. For an object with mass, this requires a nonzero net force.';
  }
  final zeroForce = RegExp(
    r'(fuerza\s+(?:neta|resultante)\s+(?:es\s+)?(?:cero|nula|igual a cero|0)|(?:net|resultant)\s+force\s+(?:is\s+)?(?:zero|0))',
  ).hasMatch(text);
  final motion = RegExp(
    r'(velocidad|movimiento|mover|moviendo|speed|velocity|motion|moving)',
  ).hasMatch(text);
  if (zeroForce && motion) {
    return es
        ? 'Con fuerza neta cero, la aceleración es cero: un objeto puede permanecer en reposo o seguir moviéndose con velocidad constante (módulo y dirección).'
        : 'With zero net force, acceleration is zero: an object can remain at rest or continue moving at constant velocity (both speed and direction).';
  }
  return null;
}

int? _scaleDenominator(String scale) {
  final raw = scale.split(':').last.trim().replaceFirst(RegExp(r'[.,]+$'), '');
  if (!RegExp(
    r'^(?:\d+|\d{1,3}(?:,\d{3})+|\d{1,3}(?:\.\d{3})+)$',
  ).hasMatch(raw)) {
    return null;
  }
  final result = int.tryParse(raw.replaceAll(RegExp(r'[.,]'), ''));
  return result != null && result > 0 && result <= 1000000000 ? result : null;
}

double? _number(String value) => double.tryParse(value.replaceAll(',', '.'));
String _format(double value, bool es) {
  final rounded = (value * 1000000).round() / 1000000;
  final text = rounded == rounded.truncateToDouble()
      ? rounded.toInt().toString()
      : rounded.toString();
  return es ? text.replaceAll('.', ',') : text;
}
