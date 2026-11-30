/// Keeps each phase of a long match within the on-device model's prompt budget.
Map<String, Object?> matchHistoryForCoach(
  List<String> moves,
  List<Map<String, Object>> events,
) {
  const openingSize = 16;
  const middleSize = 16;
  const latestSize = 32;
  const maxMoves = openingSize + middleSize + latestSize;
  const maxEvents = 12;
  final eventSample = events.length <= maxEvents
      ? events
      : [
          for (var i = 0; i < maxEvents; i++)
            events[i * (events.length - 1) ~/ (maxEvents - 1)],
        ];
  return {
    'pliesPlayed': moves.length,
    if (moves.length <= maxMoves)
      'moves': moves
    else ...{
      'openingMoves': moves.take(openingSize).toList(),
      'middleMoves': moves
          .skip((moves.length - latestSize + openingSize - middleSize) ~/ 2)
          .take(middleSize)
          .toList(),
      'latestMoves': moves.skip(moves.length - latestSize).toList(),
      'omittedPlies': moves.length - maxMoves,
    },
    if (eventSample.isNotEmpty) 'events': eventSample,
  };
}
