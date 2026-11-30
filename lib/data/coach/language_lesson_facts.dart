import 'package:poketmaister/data/coach/knowledge_topic.dart';

/// Returns a grounded answer only for recognizable, unambiguous lesson cases.
/// Other questions are left to the subject tutor.
String? answerLanguageLesson(
  KnowledgeTopic topic,
  String question, {
  required bool spanish,
  required List<Map<String, String>> recentChat,
}) {
  final q = question.trim().toLowerCase();
  final history = recentChat
      .where((entry) => entry['role'] == 'user')
      .map((entry) => (entry['content'] ?? '').toLowerCase())
      .join(' ');

  if (topic == KnowledgeTopic.english) {
    final grammar = q.replaceAll(RegExp(r'''[‘’'“”"]'''), '');
    final goContrast = RegExp(
      r'^[¿]?(?:why do we say she goes instead of she go|why (?:is|do we use) she goes (?:and not|instead of) she go|por qu[eé] (?:se dice|decimos) she goes (?:y no|en vez de) she go)[?!.]*$',
    ).hasMatch(grammar);
    final goCorrection = RegExp(
      r'^(?:correct (?:the )?present simple:?|corrige (?:el )?presente simple:?)\s*she go[?!.]*$',
    ).hasMatch(grammar);
    if (goContrast || goCorrection) {
      return spanish
          ? 'En presente simple, con “she”, la tercera persona del singular, el verbo “go” cambia a “goes”: “She goes to school”. “Went” es pasado, no la forma que corresponde aquí.'
          : 'In the present simple, “she” is third-person singular, so “go” becomes “goes”: “She goes to school.” “Went” is past tense, not the form needed here.';
    }
    final age = RegExp(
      r'^(?:(?:traduce(?: al ingl[eé]s)?|translate)\s*:?\s*|(?:c[oó]mo (?:se dice|digo))\s+)?[«"“]?tengo\s+(\d{1,3}|cero|un|uno|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|once|doce|trece|catorce|quince|diecis[eé]is|diecisiete|dieciocho|diecinueve|veinte)\s+a[nñ]os?[»"”]?(?:\s+en ingl[eé]s)?[.?!¿¡]*$',
    ).firstMatch(q);
    if (age != null &&
        (q.contains('traduce') ||
            q.contains('translate') ||
            q.contains('ingl') ||
            q.contains('cómo') ||
            q.contains('como'))) {
      const numbers = {
        'cero': 0,
        'un': 1,
        'uno': 1,
        'dos': 2,
        'tres': 3,
        'cuatro': 4,
        'cinco': 5,
        'seis': 6,
        'siete': 7,
        'ocho': 8,
        'nueve': 9,
        'diez': 10,
        'once': 11,
        'doce': 12,
        'trece': 13,
        'catorce': 14,
        'quince': 15,
        'dieciséis': 16,
        'dieciseis': 16,
        'diecisiete': 17,
        'dieciocho': 18,
        'diecinueve': 19,
        'veinte': 20,
      };
      final n = int.tryParse(age[1]!) ?? numbers[age[1]];
      if (n != null && n <= 120) {
        final unit = n == 1 ? 'year' : 'years';
        return spanish
            ? '“I am $n $unit old.” En inglés se usa “I am” para decir la edad.'
            : '“I am $n $unit old.” English uses “I am” to state your age.';
      }
    }

    final actual = RegExp(r'\bactually\b').hasMatch(q);
    final current = RegExp(
      r'\b(?:actualmente|currently|nowadays)\b',
    ).hasMatch(q);
    final relatedHistory = RegExp(
      r'\b(?:actually|actualmente|currently|nowadays)\b',
    ).hasMatch(history);
    final example = RegExp(
      r'\b(?:ejemplo|ejemplos|example|examples)\b',
    ).hasMatch(q);
    final followUp =
        relatedHistory &&
        (RegExp(
              r'^(?:pon|dame|give|show)(?: me)? (?:un |an? )?(?:ejemplo|ejemplos|example|examples)(?: de cada palabra| de ambos| of each| of both)?[.?!¿¡]*$',
            ).hasMatch(q) ||
            RegExp(
              r'^(?:[¿?]?y\s+|and\s+|what about\s+).*(?:currently|actualmente|actually|nowadays)',
            ).hasMatch(q));
    final asksMeaning = RegExp(
      r'\b(?:significa|significado|qu[eé] es|meaning|mean|means|translate|traduce|traducir|diferencia|difference|ejemplo|ejemplos|example|examples)\b',
    ).hasMatch(q);
    if ((actual || current) && asksMeaning || followUp) {
      if (example) {
        return spanish
            ? '“Actually, I am tired” significa «En realidad, estoy cansado». “I currently work here” significa «Actualmente trabajo aquí».'
            : '“Actually, I am tired” means «En realidad, estoy cansado». “I currently work here” means «Actualmente trabajo aquí».';
      }
      return spanish
          ? '“Actually” suele significar «en realidad», no «actualmente». «Actualmente» suele traducirse como “currently” o “nowadays”.'
          : '“Actually” usually means «en realidad», not «actualmente». «Actualmente» usually translates as “currently” or “nowadays”.';
    }

    final water = RegExp(r'\b(?:agua|water)\b').hasMatch(q);
    final polite = RegExp(
      r'\b(?:educadamente|educada|educado|cortes[ií]a|cort[eé]s|polite|politely)\b',
    ).hasMatch(q);
    final ask = RegExp(r'\b(?:pido|pedir|pida|ask|request)\b').hasMatch(q);
    if (water &&
        polite &&
        ask &&
        RegExp(r'\b(?:ingl[eé]s|english)\b').hasMatch(q) &&
        !RegExp(r'\b(?:sin|no|without|don.t|not)\b').hasMatch(q)) {
      return spanish
          ? '“Could I have a glass of water, please?” significa «¿Me podría dar un vaso de agua, por favor?».'
          : '“Could I have a glass of water, please?” is a polite request for water.';
    }
    final couldQuestion =
        RegExp(r'\bcould\b').hasMatch(q) &&
        RegExp(
          r'\b(?:significa|meaning|mean|means|diferencia|difference|cortes[ií]a|polite)\b',
        ).hasMatch(q);
    if (couldQuestion &&
        (RegExp(
              r'\b(?:can|polite|cortes[ií]a|request|petici[oó]n)\b',
            ).hasMatch(q) ||
            RegExp(r'\b(?:could|agua|water)\b').hasMatch(history))) {
      return spanish
          ? 'En una petición, “could” la hace más cortés: “Could I have some water, please?” = «¿Me podría dar agua, por favor?». “Can I have some water, please?” también es válido y suele sonar más directo.'
          : 'In a request, “could” can sound more polite: “Could I have some water, please?” “Can I have some water, please?” is also valid and often more direct.';
    }
  }

  if (topic == KnowledgeTopic.logic) {
    // Only match the complete propositions and questions, so negations,
    // converses and extra assumptions are never silently reinterpreted.
    final rain = RegExp(
      r'^[¿¡\s]*si llueve,? el suelo se moja[.!;]\s*(?:el suelo )?est[aá] mojado[.!;]\s*[¿]?\s*(?:seguro que llovi[oó]|ha llovido necesariamente|necesariamente llovi[oó])[?!.]*$',
    ).hasMatch(q);
    final shopPattern = RegExp(
      r'^(?:if a shop is open,? its lights are on[.!;]\s*its lights are on[.!;]\s*must the shop be open)[?!.]*$',
    );
    final shop = shopPattern.hasMatch(q);
    final wetGround = RegExp(
      r'^(?:if the ground is wet,? does that prove it rained|[¿]?si el suelo est[aá] mojado,? [¿]?eso demuestra que llovi[oó])[?!.]*$',
    ).hasMatch(q);
    final lastUser = recentChat
        .where((entry) => entry['role'] == 'user')
        .lastOrNull;
    final previousShop =
        lastUser != null &&
        shopPattern.hasMatch((lastUser['content'] ?? '').trim().toLowerCase());
    final shopFollowUp =
        previousShop &&
        RegExp(
          r'^(?:(?:so )?what observation would (?:show|prove|confirm) (?:the )?shop is open|[¿]?(?:entonces,? )?[¿]?qu[eé] observaci[oó]n (?:demostrar[ií]a|mostrar[ií]a|confirmar[ií]a) que la tienda est[aá] abierta)[?!.]*$',
        ).hasMatch(q);
    if (shopFollowUp) {
      return spanish
          ? 'Por ejemplo, observar directamente que la tienda atiende a clientes confirmaría que está abierta en ese momento.'
          : 'For example, directly observing the shop serving customers would show it is open at that moment.';
    }
    if (wetGround) {
      return spanish
          ? 'No. El suelo puede estar mojado por otras causas, como un aspersor; por sí solo no demuestra que haya llovido.'
          : 'No. The ground could be wet for another reason, such as a sprinkler; wet ground alone does not prove it rained.';
    }
    if (rain || shop) {
      if (rain) {
        return spanish
            ? 'No necesariamente. El suelo podría estar mojado por un aspersor; que llueva implique suelo mojado no significa que todo suelo mojado implique lluvia.'
            : 'Not necessarily. A sprinkler could have wet the ground. Rain implying wet ground does not make the converse true.';
      }
      return spanish
          ? 'No necesariamente. Las luces podrían quedar encendidas con la tienda cerrada. La regla solo dice que, si está abierta, las luces están encendidas.'
          : 'Not necessarily. The lights could be on while the shop is closed. The rule only says that if the shop is open, its lights are on.';
    }
  }
  return null;
}
