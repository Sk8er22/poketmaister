import 'dart:convert';

import 'package:poketmaister/data/math_practice/math_progress.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum StudioTile { board, coach, moves }

enum StudioAppearance { system, light, dark }

enum StudioGame { chess, damas }

class SavedMatch {
  SavedMatch({
    required Iterable<String> moves,
    required this.againstComputer,
    this.flipped = false,
  }) : moves = List.unmodifiable(moves);

  final List<String> moves;
  final bool againstComputer;
  final bool flipped;
}

class StudioPreferences {
  const StudioPreferences({
    this.name = '',
    this.tiles = StudioTile.values,
    this.live = true,
    this.trailBand,
  });

  final String name;
  final List<StudioTile> tiles;
  final bool live;
  final TrailBand? trailBand;

  StudioPreferences copyWith({
    String? name,
    List<StudioTile>? tiles,
    bool? live,
    TrailBand? trailBand,
  }) => StudioPreferences(
    name: name ?? this.name,
    tiles: tiles ?? this.tiles,
    live: live ?? this.live,
    trailBand: trailBand ?? this.trailBand,
  );
}

/// Account-local Home transcript snapshots. Unknown or damaged entries are
/// discarded independently so one bad message does not erase other subjects.
class SavedHomeHistory {
  const SavedHomeHistory({
    this.selectedTopic = 'chess',
    this.topics = const {},
  });

  final String selectedTopic;
  final Map<String, Map<String, Object?>> topics;
}

class StudioStore {
  StudioStore(this._preferences);

  final SharedPreferencesAsync _preferences;
  Future<void> _progressWrites = Future.value();
  Future<void> _homeWrites = Future.value();
  Future<void> _studyWrites = Future.value();

  String _key(String account) =>
      'poketmaster.studio.${Uri.encodeComponent(account.toLowerCase())}';

  Future<StudioPreferences> load(String account) async {
    final data = await _preferences.getString(_key(account));
    if (data == null) return const StudioPreferences();
    final value = jsonDecode(data);
    if (value is! Map<String, dynamic>) return const StudioPreferences();
    final strings = value['tiles'];
    final name = value['name'];
    final live = value['live'];
    return StudioPreferences(
      name: name is String ? name : '',
      tiles: strings is List
          ? strings
                .whereType<String>()
                .map((name) => StudioTile.values.asNameMap()[name])
                .nonNulls
                .toSet()
                .toList(growable: false)
          : StudioTile.values,
      live: live is bool ? live : true,
      trailBand: TrailBand.values.asNameMap()[value['trailBand']],
    );
  }

  Future<void> save(String account, StudioPreferences value) async {
    await _preferences.setString(
      _key(account),
      jsonEncode({
        'name': value.name,
        'tiles': value.tiles.map((tile) => tile.name).toList(growable: false),
        'live': value.live,
        if (value.trailBand != null) 'trailBand': value.trailBand!.name,
      }),
    );
  }

  String _matchKey(String account, StudioGame game) =>
      'poketmaster.match.v1.${game.name}.${Uri.encodeComponent(account.toLowerCase())}';

  String _mathKey(String account) =>
      'poketmaster.math.v1.${Uri.encodeComponent(account.toLowerCase())}';

  Future<SavedMatch?> loadMatch(String account, StudioGame game) async {
    await _progressWrites;
    final stored = await _preferences.getString(_matchKey(account, game));
    if (stored == null) return null;
    try {
      final data = jsonDecode(stored);
      if (data is! Map<String, dynamic>) return null;
      final moves = data['moves'];
      final againstComputer = data['againstComputer'];
      final flipped = data['flipped'];
      if (moves is! List ||
          moves.any((move) => move is! String) ||
          againstComputer is! bool ||
          flipped is! bool) {
        return null;
      }
      return SavedMatch(
        moves: moves.cast<String>(),
        againstComputer: againstComputer,
        flipped: flipped,
      );
    } on FormatException {
      return null;
    }
  }

  Future<void> saveMatch(String account, StudioGame game, SavedMatch match) =>
      _saveProgress(_matchKey(account, game), {
        'moves': match.moves,
        'againstComputer': match.againstComputer,
        'flipped': match.flipped,
      });

  Future<MathProgress?> loadMath(String account) async {
    await _progressWrites;
    final stored = await _preferences.getString(_mathKey(account));
    if (stored == null) return null;
    try {
      return MathProgress.fromJson(jsonDecode(stored));
    } on FormatException {
      return null;
    }
  }

  Future<void> saveMath(String account, MathProgress progress) =>
      _saveProgress(_mathKey(account), progress.toJson());

  Future<void> _saveProgress(String key, Map<String, Object?> value) {
    final saved = _progressWrites.then(
      (_) => _preferences.setString(key, jsonEncode(value)),
    );
    _progressWrites = saved.catchError((Object _) {});
    return saved;
  }

  String _homeKey(String account) =>
      'poketmaster.home.v1.${Uri.encodeComponent(account.toLowerCase())}';

  Future<SavedHomeHistory> loadHomeHistory(String account) async {
    await _homeWrites;
    final stored = await _preferences.getString(_homeKey(account));
    if (stored == null) return const SavedHomeHistory();
    try {
      final data = jsonDecode(stored);
      if (data is! Map || data['topics'] is! Map) {
        return const SavedHomeHistory();
      }
      final topics = <String, Map<String, Object?>>{};
      for (final entry in (data['topics'] as Map).entries) {
        if (entry.key is String && entry.value is Map) {
          topics[entry.key as String] = Map<String, Object?>.from(
            (entry.value as Map).entries
                .where((entry) => entry.key is String)
                .fold(<String, Object?>{}, (map, entry) {
                  map[entry.key as String] = entry.value;
                  return map;
                }),
          );
        }
      }
      return SavedHomeHistory(
        selectedTopic: data['selectedTopic'] is String
            ? data['selectedTopic'] as String
            : 'chess',
        topics: topics,
      );
    } on FormatException {
      return const SavedHomeHistory();
    }
  }

  Future<void> saveHomeHistory(String account, SavedHomeHistory history) {
    final json = jsonEncode({
      'selectedTopic': history.selectedTopic,
      'topics': history.topics,
    });
    final saved = _homeWrites.then(
      (_) => _preferences.setString(_homeKey(account), json),
    );
    _homeWrites = saved.catchError((Object _) {});
    return saved;
  }

  /// Fills empty account slots without erasing data already recorded in either
  /// account. The caller verifies the legacy account credentials first.
  Future<void> importLegacyProfile(String legacyId, String accountId) async {
    await Future.wait([_homeWrites, _progressWrites]);
    final keys = [
      (_key(legacyId), _key(accountId)),
      (_homeKey(legacyId), _homeKey(accountId)),
      (_mathKey(legacyId), _mathKey(accountId)),
      for (final game in StudioGame.values)
        (_matchKey(legacyId, game), _matchKey(accountId, game)),
    ];
    for (final (source, destination) in keys) {
      if (await _preferences.getString(destination) != null) continue;
      final value = await _preferences.getString(source);
      if (value != null) await _preferences.setString(destination, value);
    }
  }

  String _studyKey(String account, KnowledgeTopic topic) =>
      'poketmaster.study.v1.${topic.name}.${Uri.encodeComponent(account.toLowerCase())}';

  Future<String?> loadStudyMemory(String account, KnowledgeTopic topic) async {
    try {
      await _studyWrites;
    } catch (_) {
      // A failed write does not prevent reading the last saved snapshot.
    }
    return _preferences.getString(_studyKey(account, topic));
  }

  Future<void> saveStudyMemory(
    String account,
    KnowledgeTopic topic,
    String json,
  ) {
    final saved = _writeStudyMemory(_studyWrites, account, topic, json);
    _studyWrites = saved;
    return saved;
  }

  Future<void> _writeStudyMemory(
    Future<void> previous,
    String account,
    KnowledgeTopic topic,
    String json,
  ) async {
    try {
      await previous;
    } catch (_) {
      /* Continue after an earlier failure. */
    }
    await _preferences.setString(_studyKey(account, topic), json);
  }

  Future<String?> loadTheme() => _preferences.getString('poketmaster.theme');
  Future<void> saveTheme(String name) =>
      _preferences.setString('poketmaster.theme', name);
}
