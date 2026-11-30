import 'dart:convert';

typedef PracticeGoal = ({String family, String mode});

enum PracticeMilestone { solvedWithHelp, independentReview }

/// Bounded, sanitized learning evidence for adapting practice.
class StudyMemory {
  static const starMilestones = [3, 6, 12];
  final Set<String> _starActivities = {};

  int get stars => _starActivities.length;

  bool earnPracticeStar(String verifiedActivityIdentity) {
    if (verifiedActivityIdentity.trim().isEmpty ||
        stars >= starMilestones.last) {
      return false;
    }
    return _starActivities.add(_fingerprint(verifiedActivityIdentity));
  }

  final Map<String, Set<String>> _demonstrated = {};
  final Map<String, Map<String, String>> _demonstrationCaptions = {};

  int skillExamples(String family) => _demonstrated[family]?.length ?? 0;
  bool hasLearned(String family) => skillExamples(family) >= 2;

  String? skillExampleCaption(String family, int index) {
    final examples = _demonstrated[family];
    if (examples == null || index < 0 || index >= examples.length) return null;
    return _demonstrationCaptions[family]?[examples.elementAt(index)];
  }

  bool recordSkillDemonstration(
    String family,
    String identity, {
    String? caption,
  }) {
    if (!_validGoal((family: family, mode: 'quiz')) ||
        identity.trim().isEmpty) {
      return false;
    }
    final examples = _demonstrated.putIfAbsent(family, () => <String>{});
    if (examples.length >= 2) return false;
    final fingerprint = _fingerprint(identity);
    if (!examples.add(fingerprint)) return false;
    if (caption != null) {
      final safeCaption = _sanitize(caption, 160);
      if (safeCaption.isNotEmpty && !safeCaption.contains('[redacted]')) {
        _demonstrationCaptions.putIfAbsent(family, () => {})[fingerprint] =
            safeCaption;
      }
    }
    return true;
  }

  final Map<String, Map<String, int>> _skills = {};
  final List<Map<String, Object?>> _evidence = [];
  final List<String> _seen = [];
  final List<String> _preferences = [];
  final List<String> _exercises = [];
  final List<Map<String, String>> _englishPatterns = [];
  final List<String> _practiceFamilies = [];
  final Set<String> _declaredPreferences = {};

  final _reviews = <PracticeGoal, int>{};
  final _helped = <String>{};

  PracticeGoal? nextReview(String? requestedMode) => _reviews.entries
      .where(
        (e) =>
            e.value == 0 &&
            (requestedMode == null || requestedMode == e.key.mode),
      )
      .lastOrNull
      ?.key;

  int grammarStartingStep(String family) {
    var independent = 0;
    for (final answer in _evidence.reversed) {
      if (answer['quizFamily'] != family) continue;
      if (answer['correct'] != true || answer['assisted'] == true) break;
      if (answer['retry'] != true && ++independent == 2) break;
    }
    return independent;
  }

  bool _validGoal(PracticeGoal goal) =>
      const {
        'sentence',
        'quiz',
        'pattern',
        'math',
        'chess',
        'damas',
      }.contains(goal.mode) &&
      RegExp(r'^[a-z][a-z0-9_ -]{0,59}$').hasMatch(goal.family);

  void noteHelp(PracticeGoal goal, String prompt) {
    if (!_validGoal(goal) || prompt.isEmpty) return;
    final key = _fingerprint(prompt);
    if (_evidence.any((e) => e['question'] == key && e['correct'] == true)) {
      return;
    }
    _helped.remove(key);
    _helped.add(key);
    if (_helped.length > 60) _helped.remove(_helped.first);
    _reviews.remove(goal);
    _reviews[goal] = 0;
    if (_reviews.length > 16) _reviews.remove(_reviews.keys.first);
  }

  void practiceOffered(PracticeGoal? goal) {
    for (final review in _reviews.keys.toList()) {
      final wait = _reviews[review]!;
      _reviews[review] = goal == review ? 2 : (wait > 0 ? wait - 1 : 0);
    }
  }

  void _rememberPattern(String verb, String structure) {
    if (!RegExp(r'^[a-z]{1,24}$').hasMatch(verb) ||
        !{
          'simple',
          'negative',
          'question',
          'modal',
          'progressive',
          'future',
          'article',
          'polite_request',
        }.contains(structure)) {
      return;
    }
    _englishPatterns.add({'verb': verb, 'structure': structure});
    if (_englishPatterns.length > 24) _englishPatterns.removeAt(0);
  }

  static String _fingerprint(String value) {
    var hash = 0x811c9dc5;
    for (final byte in utf8.encode(value.trim().toLowerCase())) {
      final mixed = hash ^ byte;
      hash = ((mixed * 0x193) + ((mixed & 0xff) * 0x1000000)) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  static String _sanitize(String input, int limit) {
    var value = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    value = value.replaceAll(
      RegExp(r'https?://\S+|www\.\S+', caseSensitive: false),
      '[redacted]',
    );
    value = value.replaceAll(
      RegExp(r'[\w.+-]+@[\w.-]+\.[a-zA-Z]{2,}'),
      '[redacted]',
    );
    value = value.replaceAll(
      RegExp(
        r'\b(?:sk|pk|api|token|secret|password)[-_:= ]+[a-zA-Z0-9_/-]{8,}\b',
        caseSensitive: false,
      ),
      '[redacted]',
    );
    value = value.replaceAll(RegExp(r'\b[0-9]{7,}\b'), '[redacted]');
    return value.length <= limit ? value : value.substring(0, limit);
  }

  static String? _safeLabel(String value) {
    final label = _sanitize(value, 80).toLowerCase();
    return label.isEmpty || label.contains('[redacted]') ? null : label;
  }

  PracticeMilestone? recordAnswer({
    required String skill,
    required String prompt,
    required String answer,
    required bool correct,
    String? feedback,
    String? structure,
    String? quizFamily,
    PracticeGoal? goal,
  }) {
    final label = _safeLabel(skill);
    if (label == null || prompt.trim().isEmpty || answer.trim().isEmpty) {
      return null;
    }
    if (!_skills.containsKey(label) && _skills.length >= 40) {
      final oldest = _skills.keys.first;
      _skills.remove(oldest);
      _evidence.removeWhere((item) => item['skill'] == oldest);
    }
    final key = _fingerprint(prompt);
    final retry = _evidence.any((item) => item['question'] == key);
    final helped = _helped.contains(key);
    PracticeMilestone? milestone;
    if (goal != null && _validGoal(goal)) {
      if (!correct) {
        noteHelp(goal, prompt);
      } else if (helped) {
        if (!_evidence.any(
          (e) => e['question'] == key && e['correct'] == true,
        )) {
          milestone = PracticeMilestone.solvedWithHelp;
        }
      } else if (!retry && _reviews.remove(goal) != null) {
        milestone = PracticeMilestone.independentReview;
      }
    }
    final counts = _skills.putIfAbsent(
      label,
      () => {'correct': 0, 'wrong': 0, 'retries': 0},
    );
    _skills.remove(label);
    _skills[label] = counts;
    final field = (retry || (correct && helped))
        ? 'retries'
        : (correct ? 'correct' : 'wrong');
    counts[field] = ((counts[field] ?? 0) + 1).clamp(0, 9999);
    final family = quizFamily ?? (goal?.mode == 'quiz' ? goal?.family : null);
    _evidence.add({
      'skill': label,
      'structure': ?structure,
      if (family != null && _validGoal((family: family, mode: 'quiz')))
        'quizFamily': family,
      'question': key,
      'prompt': _sanitize(prompt, 300),
      'answer': _sanitize(answer, 120),
      if (feedback != null) 'feedback': _sanitize(feedback, 200),
      'correct': correct,
      'retry': retry,
      if (correct && helped) 'assisted': true,
      if (milestone != null) 'milestone': milestone.name,
    });
    if (_evidence.length > 30) _evidence.removeAt(0);
    rememberExercise([prompt]);
    return milestone;
  }

  void rememberPreference(String preference, {bool declared = false}) {
    final value = _sanitize(preference, 120);
    if (value.isEmpty || value == '[redacted]') return;
    _preferences.remove(value);
    _preferences.add(value);
    if (declared) _declaredPreferences.add(value);
    if (_preferences.length > 10) {
      _declaredPreferences.remove(_preferences.removeAt(0));
    }
  }

  bool hasSeen(String key) => _seen.contains(_fingerprint(key));

  void rememberExercise(
    List<String> contentKeys, {
    String? description,
    ({String verb, String structure})? englishPattern,
    String? practiceFamily,
  }) {
    if (practiceFamily != null &&
        RegExp(r'^[a-zA-Z][a-zA-Z0-9_. -]{0,60}$').hasMatch(practiceFamily)) {
      _practiceFamilies.add(practiceFamily);
      if (_practiceFamilies.length > 24) _practiceFamilies.removeAt(0);
    }
    if (englishPattern != null) {
      _rememberPattern(englishPattern.verb, englishPattern.structure);
    }
    if (description != null) {
      final value = _sanitize(description, 160);
      if (value.isNotEmpty && value != '[redacted]') {
        _exercises.remove(value);
        _exercises.add(value);
        if (_exercises.length > 20) _exercises.removeAt(0);
      }
    }
    for (final key in contentKeys.take(40)) {
      if (key.trim().isEmpty) continue;
      final hash = _fingerprint(key);
      _seen.remove(hash);
      _seen.add(hash);
      if (_seen.length > 100) _seen.removeAt(0);
    }
  }

  Map<String, Object?> toPrompt() {
    final selected = <int>{};
    for (final correct in [false, true]) {
      var count = 0;
      for (var i = _evidence.length - 1; i >= 0 && count < 3; i--) {
        if (_evidence[i]['correct'] == correct) {
          selected.add(i);
          count++;
        }
      }
    }
    final ordered = selected.toList()..sort();
    final recentSkills = _skills.entries.toList().reversed.take(8);
    return {
      'skills': {
        for (final entry in recentSkills)
          entry.key: Map<String, int>.of(entry.value),
      },
      'weakSkills': [
        for (final entry in _skills.entries.toList().reversed)
          if ((entry.value['wrong'] ?? 0) > (entry.value['correct'] ?? 0))
            entry.key,
      ].take(8).toList(),
      'recentEvidence': [
        for (final index in ordered)
          {
            for (final entry in _evidence[index].entries)
              if (entry.key != 'question')
                entry.key: entry.value is String
                    ? _sanitize(entry.value as String, switch (entry.key) {
                        'prompt' => 160,
                        'answer' => 80,
                        'feedback' => 120,
                        _ => 80,
                      })
                    : entry.value,
          },
      ],
      'preferences': _preferences.reversed.take(4).toList().reversed.toList(),
      if (_practiceFamilies.isNotEmpty)
        'practiceFamilies': List.of(_practiceFamilies),
      if (_englishPatterns.isNotEmpty)
        'englishPatterns': [
          for (final pattern in _englishPatterns) Map.of(pattern),
        ],
      if (_declaredPreferences.isNotEmpty)
        'declaredPreferences': _declaredPreferences.toList(),
      'recentExercises': _exercises.reversed.take(5).toList().reversed.toList(),
    };
  }

  String serialize() => jsonEncode({
    'starActivities': _starActivities.toList(),
    'demonstratedSkills': {
      for (final e in _demonstrated.entries) e.key: e.value.toList(),
    },
    'demonstrationCaptions': _demonstrationCaptions,
    'skills': _skills,
    'helped': _helped.toList(),
    'reviews': [
      for (final e in _reviews.entries)
        {'family': e.key.family, 'mode': e.key.mode, 'wait': e.value},
    ],
    'recentEvidence': _evidence,
    'preferences': _preferences,
    'seenKeys': _seen,
    'englishPatterns': _englishPatterns,
    'practiceFamilies': _practiceFamilies,
    'declaredPreferences': _declaredPreferences.toList(),
    'recentExercises': _exercises,
  });

  static StudyMemory deserialize(String? json) {
    final result = StudyMemory();
    if (json == null || json.length > 256 * 1024) return result;
    try {
      final raw = jsonDecode(json);
      if (raw is! Map) return result;
      final demonstrated = raw['demonstratedSkills'];
      if (demonstrated is Map) {
        for (final entry in demonstrated.entries) {
          if (entry.key is! String ||
              entry.value is! List ||
              !result._validGoal((family: entry.key as String, mode: 'quiz'))) {
            continue;
          }
          final examples = (entry.value as List)
              .whereType<String>()
              .where((s) => RegExp(r'^[0-9a-f]{8}$').hasMatch(s))
              .take(2)
              .toSet();
          if (examples.isNotEmpty) {
            result._demonstrated[entry.key as String] = examples;
          }
        }
      }
      final captions = raw['demonstrationCaptions'];
      if (captions is Map) {
        for (final entry in result._demonstrated.entries) {
          final saved = captions[entry.key];
          if (saved is! Map) continue;
          for (final fingerprint in entry.value) {
            final value = saved[fingerprint];
            if (value is! String) continue;
            final safe = _sanitize(value, 160);
            if (safe.isNotEmpty && !safe.contains('[redacted]')) {
              result._demonstrationCaptions.putIfAbsent(
                entry.key,
                () => {},
              )[fingerprint] = safe;
            }
          }
        }
      }
      final helped = raw['helped'];
      if (helped is List) {
        result._helped.addAll(
          helped
              .whereType<String>()
              .where((s) => RegExp(r'^[0-9a-f]{8}$').hasMatch(s))
              .take(60),
        );
      }
      final reviews = raw['reviews'];
      if (reviews is List) {
        for (final r in reviews.whereType<Map>().take(16)) {
          if (r['family'] is! String ||
              r['mode'] is! String ||
              r['wait'] is! int) {
            continue;
          }
          final goal = (
            family: r['family'] as String,
            mode: r['mode'] as String,
          );
          if (result._validGoal(goal)) {
            result._reviews[goal] = (r['wait'] as int).clamp(0, 2);
          }
        }
      }
      final skills = raw['skills'];
      if (skills is Map) {
        for (final entry in skills.entries.take(40)) {
          if (entry.key is! String ||
              _safeLabel(entry.key as String) != entry.key ||
              entry.value is! Map) {
            continue;
          }
          final counts = entry.value as Map;
          result._skills[entry.key as String] = {
            for (final key in ['correct', 'wrong', 'retries'])
              key: counts[key] is int ? (counts[key] as int).clamp(0, 9999) : 0,
          };
        }
      }
      final evidence = raw['recentEvidence'];
      if (evidence is List) {
        for (final item in evidence.reversed.take(30).toList().reversed) {
          if (item is Map &&
              item['skill'] is String &&
              result._skills.containsKey(item['skill']) &&
              item['question'] is String &&
              RegExp(r'^[0-9a-f]{8}$').hasMatch(item['question'] as String) &&
              item['correct'] is bool &&
              item['retry'] is bool) {
            result._evidence.add({
              'skill': item['skill'],
              'question': item['question'],
              if (item['quizFamily'] case final String family
                  when result._validGoal((family: family, mode: 'quiz')))
                'quizFamily': family,
              if (item['structure'] is String)
                'structure': _sanitize(item['structure'] as String, 24),
              'prompt': item['prompt'] is String
                  ? _sanitize(item['prompt'] as String, 300)
                  : '',
              'answer': item['answer'] is String
                  ? _sanitize(item['answer'] as String, 120)
                  : '',
              if (item['feedback'] is String)
                'feedback': _sanitize(item['feedback'] as String, 200),
              'correct': item['correct'],
              'retry': item['retry'],
              if (item['assisted'] == true) 'assisted': true,
              if (PracticeMilestone.values.any(
                (m) => m.name == item['milestone'],
              ))
                'milestone': item['milestone'],
            });
          }
        }
      }
      final starActivities = raw['starActivities'];
      if (starActivities is List) {
        result._starActivities.addAll(
          starActivities
              .whereType<String>()
              .where((s) => RegExp(r'^[0-9a-f]{8}$').hasMatch(s))
              .toSet()
              .take(starMilestones.last),
        );
      } else if (!raw.containsKey('starActivities')) {
        // Lab observations also used these two quiz-mode families.
        for (final answer in result._evidence) {
          final prompt = answer['prompt'];
          if (answer['correct'] == true &&
              answer['quizFamily'] is String &&
              !const {
                'physics_net_force',
                'geography_scale',
              }.contains(answer['quizFamily']) &&
              prompt is String &&
              prompt.trim().isNotEmpty &&
              answer['answer'] is String &&
              (answer['answer'] as String).trim().isNotEmpty &&
              _fingerprint(prompt) == answer['question']) {
            result._starActivities.add(answer['question'] as String);
            if (result.stars == starMilestones.last) break;
          }
        }
      }
      if (!raw.containsKey('demonstratedSkills') && starActivities is List) {
        for (final answer in result._evidence) {
          final family = answer['quizFamily'];
          final question = answer['question'];
          if (answer['correct'] == true &&
              family is String &&
              question is String &&
              result._starActivities.contains(question) &&
              result._validGoal((family: family, mode: 'quiz'))) {
            final examples = result._demonstrated.putIfAbsent(
              family,
              () => <String>{},
            );
            if (examples.length < 2) examples.add(question);
          }
        }
      }
      final seen = raw['seenKeys'];
      if (seen is List) {
        result._seen.addAll(
          seen
              .whereType<String>()
              .where((s) => RegExp(r'^[0-9a-f]{8}$').hasMatch(s))
              .toList()
              .reversed
              .take(100)
              .toList()
              .reversed,
        );
      }
      final exercises = raw['recentExercises'];
      if (exercises is List) {
        for (final item in exercises.whereType<String>().take(20)) {
          result.rememberExercise([], description: item);
        }
      }
      final families = raw['practiceFamilies'];
      if (families is List) {
        for (final family
            in families
                .whereType<String>()
                .toList()
                .reversed
                .take(24)
                .toList()
                .reversed) {
          result.rememberExercise([], practiceFamily: family);
        }
      }
      final patterns = raw['englishPatterns'];
      if (patterns is List) {
        for (final item in patterns.reversed.take(24).toList().reversed) {
          if (item is Map &&
              item['verb'] is String &&
              item['structure'] is String) {
            result._rememberPattern(
              item['verb'] as String,
              item['structure'] as String,
            );
          }
        }
      }
      final declared = raw['declaredPreferences'];
      final preferences = raw['preferences'];
      if (preferences is List) {
        for (final item in preferences.whereType<String>().take(10)) {
          result.rememberPreference(
            item,
            declared: declared is List && declared.contains(item),
          );
        }
      }
    } on FormatException {
      return result;
    }
    return result;
  }
}
