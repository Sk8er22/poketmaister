import 'package:poketmaister/data/studio/studio_preferences.dart';

enum _Action { show, hide, first, last, before, after }

class HomeTileEdits {
  HomeTileEdits(Iterable<String> clauses) {
    var precedingActions = <_Action>{};
    for (final clause in clauses) {
      final named = _namedTiles(clause);
      if (named.isEmpty && !_allTiles.hasMatch(clause)) {
        precedingActions = {};
        continue;
      }
      final before = _before.firstMatch(clause);
      final after = _after.firstMatch(clause);
      final placement = [
        if (_first.hasMatch(clause)) _Action.first,
        if (_last.hasMatch(clause)) _Action.last,
        if (before != null) _Action.before,
        if (after != null) _Action.after,
      ];
      final actions = {
        if (_show.hasMatch(clause)) _Action.show,
        if (_hide.hasMatch(clause)) _Action.hide,
        ...placement,
        if (placement.isEmpty && _reorder.hasMatch(clause)) ...[
          _Action.first,
          _Action.last,
          _Action.before,
          _Action.after,
        ],
      };
      if (actions.isEmpty &&
          named.isNotEmpty &&
          _cardMentionOnly.hasMatch(clause)) {
        actions.addAll(precedingActions);
      }
      final reference = before ?? after;
      if (reference != null && actions.length == 1 && named.length == 2) {
        final sources = _namedTiles(clause.substring(0, reference.start));
        final anchors = _namedTiles(clause.substring(reference.end));
        if (sources.length == 1 &&
            anchors.length == 1 &&
            sources.single != anchors.single) {
          final tile = sources.single;
          final action = actions.single;
          _allowed.putIfAbsent(tile, () => {}).add(action);
          _references.putIfAbsent((tile, action), () => {}).add(anchors.single);
          precedingActions = {};
          continue;
        }
      }
      precedingActions = actions;
      if (actions.isEmpty) continue;
      for (final tile in named.isEmpty ? StudioTile.values : named) {
        _allowed.putIfAbsent(tile, () => {}).addAll(actions);
      }
    }
  }

  final _allowed = <StudioTile, Set<_Action>>{};
  final _references = <(StudioTile, _Action), Set<StudioTile>>{};

  bool get isEmpty => _allowed.isEmpty;

  Map<String, Object?> get allowed => {
    for (final entry in _allowed.entries)
      entry.key.name: entry.value.map((action) => action.name).toList(),
  };

  Map<String, Object?> get references => {
    for (final entry in _references.entries)
      '${entry.key.$1.name}.${entry.key.$2.name}': entry.value
          .map((tile) => tile.name)
          .toList(),
  };

  Map<String, Object?> get schema {
    final actions = _allowed.values.expand((actions) => actions).toSet();
    final allHaveReferences = _allowed.entries.every(
      (entry) => entry.value.every(
        (action) => _references.containsKey((entry.key, action)),
      ),
    );
    final anchors = allHaveReferences
        ? _references.values
              .expand((tiles) => tiles)
              .toSet()
              .map((tile) => tile.name)
        : ['', ...StudioTile.values.map((tile) => tile.name)];
    return {
      'type': 'array',
      'maxItems': 6,
      'items': {
        'type': 'object',
        'properties': {
          'tile': {
            'type': 'string',
            'enum': _allowed.keys.map((tile) => tile.name).toList(),
          },
          'action': {
            'type': 'string',
            'enum': actions.map((action) => action.name).toList(),
          },
          'anchor': {'type': 'string', 'enum': anchors.toList()},
        },
        'required': ['tile', 'action', 'anchor'],
        'additionalProperties': false,
      },
    };
  }

  List<StudioTile> apply(List<StudioTile> current, Object? edits) {
    if (edits is! List || edits.length > 6) {
      throw const FormatException('Invalid Home card edits');
    }
    final tiles = List.of(current);
    for (final edit in edits) {
      if (edit is! Map<String, dynamic>) {
        throw const FormatException('Invalid Home card edit');
      }
      final tile = StudioTile.values.asNameMap()[edit['tile']];
      final action = _Action.values.asNameMap()[edit['action']];
      if (tile == null ||
          action == null ||
          _allowed[tile]?.contains(action) != true) {
        throw const FormatException('Unrequested Home card edit');
      }
      switch (action) {
        case _Action.show:
          if (!tiles.contains(tile)) tiles.add(tile);
        case _Action.hide:
          tiles.remove(tile);
        case _Action.first:
          tiles.remove(tile);
          tiles.insert(0, tile);
        case _Action.last:
          tiles.remove(tile);
          tiles.add(tile);
        case _Action.before:
        case _Action.after:
          final anchor = StudioTile.values.asNameMap()[edit['anchor']];
          final references = _references[(tile, action)];
          if (references != null && !references.contains(anchor)) {
            throw const FormatException('Unrequested Home card anchor');
          }
          tiles.remove(tile);
          final index = anchor == null ? -1 : tiles.indexOf(anchor);
          if (index < 0) {
            throw const FormatException('Unknown Home card anchor');
          }
          tiles.insert(action == _Action.before ? index : index + 1, tile);
      }
    }
    return List.unmodifiable(tiles);
  }

  static List<StudioTile> _namedTiles(String clause) => [
    for (final entry in _tileNames.entries)
      if (entry.value.hasMatch(clause)) entry.key,
  ];

  static final _tileNames = {
    StudioTile.board: RegExp(
      r'\b(?:board|tablero|practice (?:card|tile)|tarjeta de pr[aá]ctica)\b',
    ),
    StudioTile.coach: RegExp(
      r'\b(?:coach|tutor|entrenador|chaissy|daimy|maithy|'
      r'claire|blaise|atlais|novai|penny|lin|atlas|nova)\b',
    ),
    StudioTile.moves: RegExp(
      r'\b(?:moves|jugadas|movimientos|activity|actividad|progress|progreso)\b',
    ),
  };
  static final _allTiles = RegExp(
    r'\b(?:cards?|tiles?|widgets?|layout|dashboard|home|tarjetas?|inicio)\b',
  );
  static final _cardMentionOnly = RegExp(
    r'^(?:(?:and|y)\s+)?(?:(?:the|el|la|la tarjeta de)\s+)?'
    r'(?:board|coach|moves|tablero|entrenador|jugadas|movimientos)(?:\s+(?:card|tile))?$',
  );
  static final _show = RegExp(
    r'\b(?:show|add|restore|reset|shown|visible|muestra|mostrar|añade|añadir|restaura(?:r)?)\b',
  );
  static final _hide = RegExp(
    r'\b(?:hide|remove|clear|hidden|removed|gone|oculta(?:r)?|quita(?:r)?)\b',
  );
  static final _reorder = RegExp(
    r'\b(?:move|put|place|sort|arrange|reorder|swap|bring|restore|reset|'
    r'pon(?:er)?|mueve|mover|ordena(?:r)?|reordena(?:r)?)\b',
  );
  static final _first = RegExp(r'\b(?:first|primer[oa]?)\b');
  static final _last = RegExp(r'\blast\b|(?:^|\s)últim[oa]\b|\bal final\b');
  static final _before = RegExp(r'\b(?:above|before|arriba|antes)\b');
  static final _after = RegExp(r'\b(?:below|after|abajo|después)\b');
}
