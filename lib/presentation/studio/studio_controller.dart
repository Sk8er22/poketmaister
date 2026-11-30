import 'dart:async';

import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/data/chess/chess_move_query.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/coach/coach_visual.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/data/studio/skill_trail.dart';
import 'package:poketmaister/data/studio/learning_profile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:poketmaister/app/l10n/strings.dart';

enum StudioScreen { home, board, chat }

enum CoachConnection {
  unknown,
  checking,
  available,
  downloadable,
  downloading,
  disabled,
  ready,
  unavailable,
  configurationRequired,
}

enum ChatNotice {
  unavailable,
  needsModel,
  oldPosition,
  illegalMove,
  legalMove,
  unrecordedDamasMove,
  divisionByZero,
  movePlayed,
  newMatch,
  saveFailed,
  newerAppearance,
  homeAlreadySet,
  lessonWelcome,
  practiceWelcome,
  lessonQuizSelected,
  lessonExploreSelected,
  lessonRoundStarted,
  lessonActivityChanged,
  newExercise,
  sessionOpening,
  sessionUndo,
  visualSelected,
}

enum PracticeTone { correct, retry, celebration }

typedef HomeChanges = ({
  String? name,
  List<StudioTile>? tiles,
  bool? live,
  StudioAppearance? appearance,
});

class StudioMessage {
  const StudioMessage({
    this.user = false,
    this.text = '',
    this.notice,
    this.move,
    this.positionRevision,
    this.practiceCard = false,
    this.damasFacts = const [],
    this.homeChanges,
    this.practiceTone,
    this.roundScore,
    this.opening,
    this.visual,
    this.highlight,
    this.boardGuidance = false,
  });

  final bool user;
  final String text;
  final ChatNotice? notice;
  final String? move;
  final int? positionRevision;
  final bool practiceCard;
  final List<DamasMoveFacts> damasFacts;
  final HomeChanges? homeChanges;
  final PracticeTone? practiceTone;
  final ({int correct, int total})? roundScore;
  final ({KnowledgeTopic topic, bool lab})? opening;
  final CoachVisual? visual;
  final CoachHighlight? highlight;
  final bool boardGuidance;

  bool get hasBubble =>
      text.isNotEmpty ||
      notice != null ||
      move != null ||
      homeChanges != null ||
      roundScore != null ||
      visual != null ||
      damasFacts.isNotEmpty;
}

typedef StudioAppearanceState = ({StudioAppearance value, int revision});
typedef ApplyStudioAppearance =
    Future<bool> Function(StudioAppearance next, int? expectedRevision);

class StudioController extends ChangeNotifier {
  StudioController({
    required this.account,
    required this.store,
    required this.coach,
    required this.preferences,
    required this.language,
    this.readAppearance = _systemAppearance,
    this.applyAppearance,
    ChessMatch? match,
    this.practice = true,
    this.flipped = false,
    String? historyAccount,
    SavedHomeHistory? homeHistory,
  }) : _match = match ?? ChessMatch(),
       _storageAccount = historyAccount ?? account {
    _restoreHome(homeHistory ?? const SavedHomeHistory());
  }

  static const pieceAnimationDuration = Duration(milliseconds: 180);
  static StudioAppearanceState _systemAppearance() =>
      (value: StudioAppearance.system, revision: 0);

  final String account;
  final String _storageAccount;
  final StudioStore store;
  final LocalCoach coach;
  final StudioAppearanceState Function() readAppearance;
  final ApplyStudioAppearance? applyAppearance;
  ChessMatch _match;
  ({ChessMatch board, bool practice, bool flipped})? _regularMatch;
  List<Map<String, String>> _matchHistoryPrefix = [];
  List<Map<String, String>>? _savedRegularChat;
  final _contextExcludedMatchMessages = <StudioMessage>{};
  ChessMatch get match => _match;
  bool get inBoardExercise => _regularMatch != null;
  int _exerciseHistoryStart = 0;

  String? _boardSkill;

  bool startBoardExercise(List<String> moves, {String? skillFamily}) {
    final position = ChessMatch();
    if (!moves.every(position.play) ||
        position.turn != ChessColor.white ||
        position.isGameOver) {
      return false;
    }
    if (_regularMatch == null) {
      _savedRegularChat = _matchHistory();
      _regularMatch = (board: match, practice: practice, flipped: flipped);
    }
    _boardSkill = skillFamily;
    _match = position;
    _exerciseHistoryStart = position.history.length;
    _resetBoardConversation();
    return true;
  }

  void resumeBoardMatch() {
    final saved = _regularMatch;
    if (saved == null) return;
    _regularMatch = null;
    _boardSkill = null;
    _exerciseHistoryStart = 0;
    _match = saved.board;
    practice = saved.practice;
    flipped = saved.flipped;
    if (practice && match.turn == ChessColor.black && !match.isGameOver) {
      match.playPracticeMove();
    }
    _resetBoardConversation();
    _matchHistoryPrefix = _savedRegularChat ?? [];
    _savedRegularChat = null;
  }

  void _resetBoardConversation() {
    _practiceReply?.cancel();
    _matchRequest?.cancel();
    _matchRequest = null;
    askingMatch = false;
    _removeBoardGuidance();
    _matchChatStart = matchChat.length;
    _matchHistoryPrefix = [];
    _positionChanged();
  }

  StudioPreferences preferences;
  String language;

  StudioScreen screen = StudioScreen.home;
  CoachConnection connection = CoachConnection.unknown;
  final _homeChats = <KnowledgeTopic, List<StudioMessage>>{};
  KnowledgeTopic selectedHomeTopic = KnowledgeTopic.chess;
  List<StudioMessage> get homeChat => homeChatFor(selectedHomeTopic);
  List<StudioMessage> homeChatFor(KnowledgeTopic topic) =>
      _homeChats.putIfAbsent(topic, () => []);

  void selectHomeTopic(KnowledgeTopic topic) {
    if (selectedHomeTopic == topic) return;
    selectedHomeTopic = topic;
    _persistHome();
    if (!_closed) notifyListeners();
  }

  final _homeLessonHistory = <KnowledgeTopic, List<Map<String, String>>>{};
  ({KnowledgeTopic topic, StudioMessage input, StudioMessage reply})?
  latestHomeLesson;

  Iterable<StudioMessage> homeLessonMessages(KnowledgeTopic topic) sync* {
    for (final message
        in _homeLessonHistory[topic] ?? const <Map<String, String>>[]) {
      final content = message['content'];
      if (content != null && content.isNotEmpty) {
        yield StudioMessage(text: content, user: message['role'] == 'user');
      }
    }
  }

  final matchChat = <StudioMessage>[];
  String matchDraft = '';
  CoachReply? advice;
  String? selected;
  bool practice;
  bool flipped;
  bool askingHome = false;
  bool askingMatch = false;
  bool analyzing = false;
  bool analysisFailed = false;
  bool _modelActionInProgress = false;
  bool _closed = false;
  bool _chessActive = true;
  int _revision = 0;
  int _connectionRevision = 0;
  int _matchChatStart = 0;

  Timer? _debounce;
  Timer? _practiceReply;
  InferenceCancellation? _liveRequest;
  InferenceCancellation? _matchRequest;
  InferenceCancellation? _homeRequest;
  Future<void> _saveQueue = Future.value();

  final _studyMemories = <KnowledgeTopic, Future<StudyMemory>>{};
  Future<void> _studyWrites = Future.value();

  Future<StudyMemory> studyMemory(KnowledgeTopic topic) =>
      _studyMemories.putIfAbsent(topic, () async {
        try {
          return StudyMemory.deserialize(
            await store.loadStudyMemory(_storageAccount, topic),
          );
        } catch (_) {
          return StudyMemory();
        }
      });

  Future<void> saveStudyMemory(KnowledgeTopic topic) async {
    final memory = await studyMemory(topic);
    final snapshot = memory.serialize();
    final previous = _studyWrites;
    final saved = _writeStudyMemory(previous, topic, snapshot);
    _studyWrites = saved;
    await saved;
  }

  Future<void> _writeStudyMemory(
    Future<void> previous,
    KnowledgeTopic topic,
    String snapshot,
  ) async {
    try {
      await previous;
      await store.saveStudyMemory(_storageAccount, topic, snapshot);
    } catch (_) {
      // A storage failure must not stop learning or later writes.
    }
  }

  int get positionRevision => _revision;

  bool get modelActionInProgress => _modelActionInProgress;

  bool get canAutoAnalyze =>
      preferences.live && connection == CoachConnection.ready;

  bool get playerTurn => !practice || match.turn == ChessColor.white;

  bool get _canGuidePosition =>
      preferences.live &&
      (connection == CoachConnection.ready ||
          (match.history.isNotEmpty && !_modelActionInProgress));

  bool get _livePractice =>
      _chessActive &&
      (screen == StudioScreen.board ||
          (screen == StudioScreen.chat &&
              matchChat.any((message) => message.practiceCard)));

  void navigate(StudioScreen value, {bool? chessActive}) {
    _chessActive = chessActive ?? _chessActive;
    screen = value;
    _refreshLiveAnalysis();
    notifyListeners();
  }

  Future<void>? _modelCheck;
  Future<void>? _modelPrepare;

  Future<void> checkConnection() {
    if (_closed) return Future.value();
    if (_modelPrepare case final active?) return active;
    if (_modelCheck case final active?) return active;
    final check = _runModelCheck();
    _modelCheck = check;
    return check;
  }

  Future<void> _runModelCheck() async {
    try {
      await _updateModel(prepare: false);
    } finally {
      _modelCheck = null;
    }
  }

  Future<void> prepareModel() {
    if (_closed) return Future.value();
    if (_modelPrepare case final active?) return active;
    final preparation = _runModelPrepare(_modelCheck);
    _modelPrepare = preparation;
    return preparation;
  }

  Future<void> _runModelPrepare(Future<void>? check) async {
    try {
      if (check != null) await check;
      if (!_closed) await _updateModel(prepare: true);
    } finally {
      _modelPrepare = null;
    }
  }

  Future<void> _updateModel({required bool prepare}) async {
    if (_closed || _modelActionInProgress) return;
    final revision = ++_connectionRevision;
    _modelActionInProgress = true;
    connection = prepare && connection == CoachConnection.downloadable
        ? CoachConnection.downloading
        : CoachConnection.checking;
    _cancelLive();
    notifyListeners();
    try {
      final result = await (prepare ? coach.prepare() : coach.check());
      if (_closed || revision != _connectionRevision) return;
      connection = switch (result) {
        ModelStatus.ready =>
          prepare ? CoachConnection.ready : CoachConnection.available,
        ModelStatus.downloadable => CoachConnection.downloadable,
        ModelStatus.downloading => CoachConnection.downloading,
        ModelStatus.disabled => CoachConnection.disabled,
        ModelStatus.unavailable => CoachConnection.unavailable,
        ModelStatus.configurationRequired =>
          CoachConnection.configurationRequired,
      };
    } catch (_) {
      if (_closed || revision != _connectionRevision) return;
      connection = CoachConnection.unavailable;
    }
    _modelActionInProgress = false;
    _refreshLiveAnalysis();
    notifyListeners();
  }

  TrailBand? get trailBand => preferences.trailBand;

  Future<void> chooseTrailBand(TrailBand band) =>
      _updatePreferences((value) => value.copyWith(trailBand: band));

  Future<void> toggleLive() =>
      _updatePreferences((value) => value.copyWith(live: !value.live));

  Future<void> _updatePreferences(
    StudioPreferences Function(StudioPreferences) update,
  ) {
    final saved = _persistPreferences(_saveQueue, update);
    _saveQueue = saved;
    return saved;
  }

  Future<void> _persistPreferences(
    Future<void> previous,
    StudioPreferences Function(StudioPreferences) update,
  ) async {
    try {
      await previous;
    } catch (_) {
      // A later change can still save after an earlier write failed.
    }
    if (_closed) return;
    final value = update(preferences);
    await store.save(_storageAccount, value);
    if (_closed) return;
    final wasLive = preferences.live;
    preferences = value;
    if (wasLive != value.live) _refreshLiveAnalysis();
    notifyListeners();
  }

  List<ChessMove> selectSquare(String square) {
    if (!playerTurn || match.isGameOver) return const [];
    if (selected != null) {
      final moves = match.legalMoves
          .where((move) => move.from == selected && move.to == square)
          .toList();
      if (moves.isNotEmpty) return moves;
    }
    selected = selected != square && match.board[square]?.color == match.turn
        ? square
        : null;
    notifyListeners();
    return const [];
  }

  bool play(String move, {bool narrate = true}) {
    if (!playerTurn || !match.play(move)) return false;
    if (narrate) _recordBoardMove(match.history.last.san);
    if (practice && !match.isGameOver) {
      final waitingPosition = match.fen;
      _practiceReply = Timer(
        pieceAnimationDuration + const Duration(milliseconds: 45),
        () {
          if (_closed || !practice || match.fen != waitingPosition) return;
          if (match.playPracticeMove() != null) {
            _recordBoardMove(match.history.last.san, opponent: true);
            _positionChanged();
          }
        },
      );
    }
    _positionChanged();
    return true;
  }

  void _recordBoardMove(String notation, {bool opponent = false}) {
    if (!_livePractice) return;
    final spanish = language == 'Spanish';
    matchChat.add(
      StudioMessage(
        text: opponent
            ? (spanish
                  ? 'La otra parte jugó $notation.'
                  : 'Opponent played $notation.')
            : (spanish ? 'Jugué $notation.' : 'Played $notation.'),
        user: !opponent,
        practiceCard: true,
      ),
    );
  }

  void undo() {
    if (match.history.isEmpty) return;
    final moves = List.of(match.history);
    _practiceReply?.cancel();
    if (practice && match.turn == ChessColor.white) match.undo();
    match.undo();
    if (_livePractice) {
      final undone = moves
          .skip(match.history.length)
          .map((move) => move.san)
          .join(', ');
      matchChat.add(
        StudioMessage(
          notice: ChatNotice.sessionUndo,
          text: undone,
          practiceCard: true,
        ),
      );
    }
    _positionChanged();
  }

  void reset({bool? practice, bool keepChat = false}) {
    _practiceReply?.cancel();
    this.practice = practice ?? this.practice;
    match.reset();
    _exerciseHistoryStart = 0;
    _matchHistoryPrefix = [];
    _removeBoardGuidance();
    if (keepChat) {
      _matchChatStart = matchChat.length;
      matchChat.add(
        const StudioMessage(notice: ChatNotice.newMatch, practiceCard: true),
      );
    } else {
      matchChat.clear();
      _matchChatStart = 0;
    }
    _matchRequest?.cancel();
    _matchRequest = null;
    askingMatch = false;
    _positionChanged();
  }

  void flip() {
    flipped = !flipped;
    notifyListeners();
  }

  void _positionChanged() {
    _revision++;
    moveChangeHighlights = const {};
    _removeBoardGuidance();
    selected = null;
    advice = null;
    analysisFailed = false;
    _scheduleAnalysis();
    notifyListeners();
  }

  void _refreshLiveAnalysis() {
    if (!_livePractice || !_canGuidePosition) {
      _cancelLive();
    } else if (advice == null && !analyzing && !askingMatch) {
      _scheduleAnalysis();
    }
  }

  void _scheduleAnalysis() {
    _cancelLive();
    if (!_livePractice ||
        !_canGuidePosition ||
        askingMatch ||
        match.isGameOver ||
        !playerTurn) {
      return;
    }
    _debounce = Timer(
      const Duration(milliseconds: 380),
      () => unawaited(_analyzePosition(automatic: true)),
    );
  }

  void pausePositionGuidance() => _cancelLive();

  void _cancelLive() {
    _debounce?.cancel();
    _liveRequest?.cancel();
    _liveRequest = null;
    analyzing = false;
  }

  Future<void> analyzeNow() => _analyzePosition(automatic: false);

  Future<void> _analyzePosition({required bool automatic}) async {
    if (_closed || askingMatch) return;
    final modelReady = connection == CoachConnection.ready;
    if (!modelReady && !automatic) return;
    _cancelLive();
    final token = _liveRequest = InferenceCancellation();
    final revision = _revision;
    final shortlist = match.suggestedMoves(limit: 5);
    final immediate =
        automatic && match.history.isNotEmpty && shortlist.isNotEmpty
        ? _positionGuidance(shortlist, null)
        : null;
    if (immediate != null) _publishPositionGuidance(immediate);
    analyzing = modelReady;
    analysisFailed = false;
    notifyListeners();
    try {
      CoachReply? reply;
      if (modelReady) {
        reply = await _analyze(
          'Explain one concrete next step from the current position for the '
          'side to move. Address the latest move or check first. Give one '
          'legal candidate by exact SAN and explain its effect. For a '
          'finished game, explain the result.',
          token,
          shortlist: shortlist,
          recentChat: automatic ? const [] : null,
        );
      }
      if (_closed || token.isCancelled || revision != _revision) return;
      if (automatic && shortlist.isNotEmpty) {
        reply =
            immediate != null &&
                (reply?.move == null || reply?.move == immediate.move)
            ? immediate
            : _positionGuidance(shortlist, reply);
      }
      if (reply != null && !identical(reply, immediate)) {
        _publishPositionGuidance(reply);
      }
    } catch (_) {
      if (_closed || token.isCancelled || revision != _revision) return;
      if (automatic && shortlist.isNotEmpty) {
        if (immediate == null) {
          _publishPositionGuidance(_positionGuidance(shortlist, null));
        }
      } else {
        analysisFailed = true;
      }
    } finally {
      if (!_closed && identical(_liveRequest, token)) {
        analyzing = false;
        _liveRequest = null;
        notifyListeners();
      }
    }
  }

  void _publishPositionGuidance(CoachReply reply) {
    advice = reply;
    if (!_livePractice || reply.reply.isEmpty) return;
    _removeBoardGuidance();
    matchChat.add(
      StudioMessage(
        text: reply.reply,
        move: reply.move,
        positionRevision: _revision,
        practiceCard: true,
        boardGuidance: true,
      ),
    );
  }

  CoachReply _positionGuidance(List<ChessMove> shortlist, CoachReply? reply) {
    final s = lookupStrings(Locale(language == 'Spanish' ? 'es' : 'en'));
    final candidate = shortlist
        .where((move) => move.uci == reply?.move)
        .firstOrNull;
    final move = candidate ?? shortlist.first;
    final captured = move.captureSquare;
    final body = switch (move) {
      _ when candidate != null && match.history.isEmpty => reply!.reply,
      _ when move.san.endsWith('#') => s.chessLiveMate(move.san),
      _ when match.isCheck => s.chessLiveCheck(move.san),
      _ when captured != null => s.chessLiveCapture(move.san, captured),
      _ when move.castlingRook != null => s.chessLiveCastle(move.san),
      _ when move.san.endsWith('+') => s.chessLiveGivesCheck(move.san),
      _ when move.promotion != null => s.chessLivePromote(move.san, move.to),
      _ when move.destinationRegion == 'center' => s.chessLiveCenter(
        move.san,
        move.to,
      ),
      _
          when (move.piece == ChessPieceType.knight ||
                  move.piece == ChessPieceType.bishop) &&
              move.from[1] == (move.color == ChessColor.white ? '1' : '8') =>
        s.chessLiveDevelop(move.san, move.to),
      _ => s.chessLiveTry(move.san, move.from, move.to),
    };
    final last = match.history.lastOrNull;
    if (last == null) return CoachReply(body, move.uci);
    final turn = match.turn == ChessColor.white ? s.sideWhite : s.sideBlack;
    final history = match.history;
    final context =
        practice && last.color == ChessColor.black && history.length >= 2
        ? s.chessLiveExchange(history[history.length - 2].san, last.san)
        : s.chessLiveAfter(last.numberedSan, turn);
    return CoachReply('$context $body', move.uci);
  }

  void addPracticeMessages(Iterable<StudioMessage> messages) {
    matchChat.addAll(messages);
    notifyListeners();
  }

  void attachPracticeCard({ChatNotice? introduction}) {
    matchChat.add(StudioMessage(notice: introduction, practiceCard: true));
    _refreshLiveAnalysis();
    notifyListeners();
  }

  static final _positionQuestion = RegExp(
    r"^[¿]?(?:what should i play(?: next| now)?|what is the plan here|what['’]s the plan here|"
    r"what is my next move|qu[eé] deber[ií]a jugar(?: ahora)?|"
    r"cu[aá]l es (?:el plan aqu[ií]|mi siguiente jugada))[?!.]?$",
    caseSensitive: false,
  );

  static final _moveChangeQuestion = RegExp(
    r'(?:what (?:has )?changed|what happened|qu[eé] cambi[oó]|qu[eé] pas[oó]).*(?:move|play|jugada|movimiento)|(?:after|despu[eé]s de) (?:my |mi )?(?:move|jugada|movimiento).*(?:changed|happened|cambi[oó]|pas[oó])',
    caseSensitive: false,
  );

  static bool isMoveChangeQuestion(String text) =>
      _moveChangeQuestion.hasMatch(text);
  Set<String> moveChangeHighlights = const {};

  StudioMessage damasMoveChangeMessage(DamasController game) {
    final s = lookupStrings(Locale(language == 'Spanish' ? 'es' : 'en'));
    final facts = game.lastLearnerMoveFacts;
    if (facts == null) return StudioMessage(text: s.moveChangeEmpty);
    game.highlightLastLearnerMove();
    final captured = facts['capturedSquares']! as List<String>;
    return StudioMessage(
      text: [
        s.moveChangeMoved(facts['from']! as String, facts['to']! as String),
        for (final square in captured) s.moveChangeCapture(square),
        if (facts['promoted'] == true)
          s.moveChangePromotion(facts['to']! as String),
        if (facts['reply'] case final Map reply)
          s.moveChangeReply(reply['path'] as String),
        if (facts['reply'] case final Map reply)
          for (final square in reply['capturedSquares'] as List<String>)
            s.moveChangeCapture(square),
      ].join(' '),
    );
  }

  StudioMessage _chessMoveChangeMessage() {
    final s = lookupStrings(Locale(language == 'Spanish' ? 'es' : 'en'));
    final facts = match.lastLearnerMoveFacts(
      againstComputer: practice,
      historyStart: _exerciseHistoryStart,
    );
    if (facts == null) return StudioMessage(text: s.moveChangeEmpty);
    final move = facts['move']! as Map<String, Object?>;
    final from = move['from']! as String;
    final to = move['to']! as String;
    final capture = move['captureSquare'] as String?;
    final rook = move['castlingRook'] as Map<String, String>?;
    moveChangeHighlights = {from, to, ?capture, if (rook != null) rook['to']!};
    return StudioMessage(
      text: [
        s.moveChangeMoved(from, to),
        if (capture != null) s.moveChangeCapture(capture),
        if (move['promotedTo'] != null) s.moveChangePromotion(to),
        if (rook != null) s.moveChangeCastle(rook['from']!, rook['to']!),
        if (move['givesCheck'] == true) s.moveChangeCheck,
        if (facts['reply'] case final Map reply)
          s.moveChangeReply(reply['san'] as String),
        if (facts['reply'] case {'captureSquare': final String square})
          s.moveChangeCapture(square),
      ].join(' '),
    );
  }

  Future<void> sendMatch(String input) async {
    final text = input.trim();
    if (text.isEmpty) return;
    final cardRequest = LocalCoach.practiceCardRequest(text);
    if (askingMatch && cardRequest != PracticeCardRequest.cardOnly) return;
    final recentChat = _matchHistory();
    matchChat.add(StudioMessage(user: true, text: text));
    if (isMoveChangeQuestion(text)) {
      matchChat.add(_chessMoveChangeMessage());
      notifyListeners();
      return;
    }
    if (text.toLowerCase().startsWith('/move ')) {
      final success = play(text.substring(6), narrate: false);
      matchChat.add(
        StudioMessage(
          notice: success ? ChatNotice.movePlayed : ChatNotice.illegalMove,
        ),
      );
      notifyListeners();
      return;
    }
    final notation = ChessMoveQuery.legalityQuestion(text);
    if (notation != null) {
      final move = match.isGameOver
          ? null
          : ChessMoveQuery.resolve(notation, match.legalMoves);
      matchChat.add(
        StudioMessage(
          notice: move == null ? ChatNotice.illegalMove : ChatNotice.legalMove,
          move: move?.uci,
          positionRevision: _revision,
        ),
      );
      notifyListeners();
      return;
    }
    if (cardRequest == PracticeCardRequest.cardOnly) {
      attachPracticeCard();
      return;
    }
    if (cardRequest == PracticeCardRequest.withQuestion) {
      matchChat.add(const StudioMessage(practiceCard: true));
    }
    final revision = _revision;
    final positionQuestion = _positionQuestion.hasMatch(text);
    CoachReply? positionFallback() {
      if (!positionQuestion || revision != _revision) return null;
      final candidates = match.suggestedMoves(limit: 1);
      return candidates.isEmpty ? null : _positionGuidance(candidates, null);
    }

    void recordReply(CoachReply reply) {
      matchChat.add(
        StudioMessage(
          text: reply.reply,
          notice: revision == _revision ? null : ChatNotice.oldPosition,
          move: revision == _revision ? reply.move : null,
          positionRevision: revision,
          practiceCard:
              cardRequest == PracticeCardRequest.none && reply.showPractice,
        ),
      );
    }

    if (connection != CoachConnection.ready) {
      final fallback = positionFallback();
      if (fallback == null) {
        matchChat.add(const StudioMessage(notice: ChatNotice.needsModel));
      } else {
        recordReply(fallback);
      }
      notifyListeners();
      return;
    }
    final connectionRevision = _connectionRevision;
    _cancelLive();
    final token = _matchRequest = InferenceCancellation();
    askingMatch = true;
    notifyListeners();
    try {
      final reply = await _analyze(
        text,
        token,
        recentChat: recentChat,
        includeMatchHistory: true,
      );
      if (_closed || token.isCancelled) return;
      recordReply(reply.move == null ? positionFallback() ?? reply : reply);
      if (connectionRevision == _connectionRevision) {
        connection = CoachConnection.ready;
      }
    } catch (_) {
      if (_closed || token.isCancelled) return;
      final fallback = positionFallback();
      if (fallback == null) {
        matchChat.add(const StudioMessage(notice: ChatNotice.unavailable));
      } else {
        recordReply(fallback);
      }
    } finally {
      if (!_closed && identical(_matchRequest, token)) {
        _matchRequest = null;
        askingMatch = false;
        _refreshLiveAnalysis();
        notifyListeners();
      }
    }
  }

  void recordHomeExercise(KnowledgeTopic topic, List<StudioMessage> exchange) {
    homeChatFor(topic).addAll(exchange);
    _persistHome();
    notifyListeners();
  }

  Future<void> sendHome(
    String input, {
    KnowledgeTopic topic = KnowledgeTopic.chess,
  }) async {
    final text = input.trim();
    if (text.isEmpty || askingHome) return;
    final messages = homeChatFor(topic);
    if (connection != CoachConnection.ready) {
      messages.add(StudioMessage(user: true, text: text));
      messages.add(const StudioMessage(notice: ChatNotice.needsModel));
      _persistHome();
      notifyListeners();
      return;
    }
    final token = _homeRequest = InferenceCancellation();
    final connectionRevision = _connectionRevision;
    final recentChat = _history(messages);
    final previousAppearance = readAppearance();
    final previousPreferences = preferences;
    messages.add(StudioMessage(user: true, text: text));
    askingHome = true;
    _persistHome();
    notifyListeners();
    try {
      final reply = await coach.personalize(
        language: language,
        request: text,
        current: previousPreferences,
        currentAppearance: previousAppearance.value,
        recentChat: recentChat,
        topic: topic,
        lessonHistory: _homeLessonHistory[topic] ?? const [],
        cancellation: token,
      );
      if (_closed) return;
      try {
        try {
          await _saveQueue;
        } catch (_) {
          // Continue from the last successfully saved preferences.
        }
        if (_closed) return;
        final current = preferences;
        final next = current.copyWith(
          name: current.name == previousPreferences.name
              ? reply.preferences.name
              : current.name,
          live: current.live == previousPreferences.live
              ? reply.preferences.live
              : current.live,
          tiles: listEquals(current.tiles, previousPreferences.tiles)
              ? reply.preferences.tiles
              : current.tiles,
        );
        if (next.name != current.name ||
            next.live != current.live ||
            !listEquals(next.tiles, current.tiles)) {
          await _updatePreferences(
            (saved) => saved.copyWith(
              name: next.name,
              tiles: next.tiles,
              live: saved.live == current.live ? next.live : saved.live,
            ),
          );
        }
        if (_closed) return;
        final appearance = reply.appearance;
        final apply = applyAppearance;
        final themeConflict =
            appearance != null &&
            apply != null &&
            !await apply(appearance, previousAppearance.revision);
        if (_closed) return;
        final applied = (
          name: next.name == current.name ? null : next.name,
          tiles: listEquals(next.tiles, current.tiles) ? null : next.tiles,
          live: next.live == current.live ? null : next.live,
          appearance:
              !themeConflict &&
                  apply != null &&
                  appearance != previousAppearance.value
              ? appearance
              : null,
        );
        if (applied.name != null ||
            applied.tiles != null ||
            applied.live != null ||
            applied.appearance != null) {
          messages.add(StudioMessage(homeChanges: applied));
        } else if (!themeConflict) {
          if (reply.requestedEdit) {
            messages.add(
              const StudioMessage(notice: ChatNotice.homeAlreadySet),
            );
          } else {
            final answer = StudioMessage(text: reply.reply);
            messages.add(answer);
            latestHomeLesson = (
              topic: topic,
              input: StudioMessage(text: text, user: true),
              reply: answer,
            );
            final history = _homeLessonHistory.putIfAbsent(topic, () => []);
            if (!LocalCoach.continuesHomeLesson(text)) history.clear();
            history.addAll([
              {'role': 'user', 'content': text},
              {'role': 'assistant', 'content': reply.reply},
            ]);
            if (history.length > 4) history.removeRange(0, 2);
          }
        }
        if (themeConflict) {
          messages.add(const StudioMessage(notice: ChatNotice.newerAppearance));
        }
      } catch (_) {
        if (!_closed) {
          messages.add(const StudioMessage(notice: ChatNotice.saveFailed));
        }
        return;
      }
      if (connectionRevision == _connectionRevision) {
        connection = CoachConnection.ready;
      }
    } catch (_) {
      if (_closed) return;
      messages.add(const StudioMessage(notice: ChatNotice.unavailable));
    } finally {
      _persistHome();
      if (!_closed) {
        askingHome = false;
        _homeRequest = null;
        notifyListeners();
      }
    }
  }

  // Keep preferences-backed web storage bounded per subject. The most recent
  // 40 messages and two completed lessons survive a restart.
  static const _homeMessageLimit = 40;
  static const _homeTextLimit = 4000;

  void _restoreHome(SavedHomeHistory saved) {
    selectedHomeTopic =
        KnowledgeTopic.values.asNameMap()[saved.selectedTopic] ??
        KnowledgeTopic.chess;
    for (final topic in KnowledgeTopic.values) {
      final data = saved.topics[topic.name];
      if (data == null) continue;
      final entries = data['messages'];
      if (entries is List) {
        final messages = homeChatFor(topic);
        for (final raw
            in entries.reversed.take(_homeMessageLimit).toList().reversed) {
          if (raw is! Map) continue;
          final text = raw['text'];
          final notice = raw['notice'];
          final changes = raw['changes'];
          HomeChanges? homeChanges;
          if (changes is Map) {
            final tiles = changes['tiles'];
            homeChanges = (
              name: changes['name'] is String
                  ? changes['name'] as String
                  : null,
              tiles: tiles is List
                  ? tiles
                        .whereType<String>()
                        .map((name) => StudioTile.values.asNameMap()[name])
                        .nonNulls
                        .toList()
                  : null,
              live: changes['live'] is bool ? changes['live'] as bool : null,
              appearance: changes['appearance'] is String
                  ? StudioAppearance.values.asNameMap()[changes['appearance']]
                  : null,
            );
          }
          final parsedNotice = notice is String
              ? ChatNotice.values.asNameMap()[notice]
              : null;
          if (text is! String && parsedNotice == null && homeChanges == null) {
            continue;
          }
          messages.add(
            StudioMessage(
              user: raw['user'] == true,
              text: text is String ? _boundedHomeText(text) : '',
              notice: parsedNotice,
              homeChanges: homeChanges,
            ),
          );
        }
      }
      final lessons = data['lessons'];
      if (lessons is List) {
        final restored = <Map<String, String>>[];
        for (final raw in lessons.reversed.take(4).toList().reversed) {
          if (raw is Map &&
              (raw['role'] == 'user' || raw['role'] == 'assistant') &&
              raw['content'] is String) {
            restored.add({
              'role': raw['role'] as String,
              'content': _boundedHomeText(raw['content'] as String),
            });
          }
        }
        // Only complete question/answer pairs become model context.
        final complete = <Map<String, String>>[];
        for (var i = 0; i + 1 < restored.length; i++) {
          if (restored[i]['role'] == 'user' &&
              restored[i + 1]['role'] == 'assistant') {
            complete.addAll([restored[i], restored[++i]]);
          }
        }
        _homeLessonHistory[topic] = complete;
      }
    }
  }

  String _boundedHomeText(String value) => value.length <= _homeTextLimit
      ? value
      : value.substring(0, _homeTextLimit);

  void _persistHome() {
    final topics = <String, Map<String, Object?>>{};
    for (final topic in KnowledgeTopic.values) {
      final messages = homeChatFor(topic);
      final lessons = _homeLessonHistory[topic] ?? const [];
      topics[topic.name] = {
        'messages': [
          for (final message
              in messages.reversed.take(_homeMessageLimit).toList().reversed)
            {
              'user': message.user,
              'text': _boundedHomeText(message.text),
              if (message.notice != null) 'notice': message.notice!.name,
              if (message.homeChanges case final changes?)
                'changes': {
                  if (changes.name != null)
                    'name': _boundedHomeText(changes.name!),
                  if (changes.tiles != null)
                    'tiles': [for (final tile in changes.tiles!) tile.name],
                  if (changes.live != null) 'live': changes.live,
                  if (changes.appearance != null)
                    'appearance': changes.appearance!.name,
                },
            },
        ],
        'lessons': [
          for (final item in lessons)
            {
              'role': item['role'],
              'content': _boundedHomeText(item['content'] ?? ''),
            },
        ],
      };
    }
    final snapshot = SavedHomeHistory(
      selectedTopic: selectedHomeTopic.name,
      topics: topics,
    );
    // Never let a storage failure cancel a reply or block the next snapshot.
    unawaited(
      Future.sync(
        () => store.saveHomeHistory(_storageAccount, snapshot),
      ).catchError((Object _) {}),
    );
  }

  Future<CoachReply> _analyze(
    String text,
    InferenceCancellation token, {
    List<Map<String, String>>? recentChat,
    bool includeMatchHistory = false,
    List<ChessMove>? shortlist,
  }) async {
    final preferred = shortlist ?? match.suggestedMoves(limit: 5);
    final mentions = includeMatchHistory
        ? ChessMoveQuery.mentions(text).toSet()
        : const <String>{};
    final legalMoves = mentions.isEmpty || match.isGameOver
        ? const <ChessMove>[]
        : match.legalMoves;
    final requested = {
      for (final move in mentions
          .map((notation) => ChessMoveQuery.resolve(notation, legalMoves))
          .nonNulls)
        move.uci: move,
    }.values.take(4);
    final candidates = {
      if (preferred.isNotEmpty) preferred.first.uci: preferred.first,
      for (final move in requested) move.uci: move,
      for (final move in preferred.skip(1)) move.uci: move,
    }.values.take(5);
    final history = match.history;
    final lastMove = history.lastOrNull;
    final reply = await coach.analyze(
      language: language,
      question: text,
      position: {
        if (trailBand case final band?) 'coachingStyle': band.coachingStyle,
        if (inBoardExercise && _boardSkill != null) 'activeSkill': _boardSkill,
        'fen': match.fen,
        'turn': match.turn.name,
        'check': match.isCheck,
        'checkmate': match.isCheckmate,
        'draw': match.isDraw,
        if (match.isCheckmate)
          'winner': match.turn == ChessColor.white ? 'black' : 'white',
        'recentMoves': history.reversed
            .take(12)
            .toList()
            .reversed
            .map((move) => move.numberedSan)
            .toList(),
        if (lastMove != null) 'lastMove': _moveFacts(lastMove),
        if (includeMatchHistory) 'matchHistory': match.coachHistory,
        if (requested.isNotEmpty)
          'requestedMoves': [for (final move in requested) move.san],
        'legalCandidates': [for (final move in candidates) _moveFacts(move)],
      },
      recentChat: recentChat ?? _matchHistory(),
      candidateMoves: candidates.map((move) => move.uci).toSet(),
      cancellation: token,
    );
    if (reply.move == null) return reply;
    final selected = candidates
        .where((move) => move.uci == reply.move)
        .firstOrNull;
    if (selected != null) {
      final san = RegExp.escape(selected.san);
      final uci = RegExp.escape(selected.uci);
      if (RegExp(
        '(?<![A-Za-z0-9-])(?:$san|$uci)(?![A-Za-z0-9+#=-])',
      ).hasMatch(reply.reply)) {
        return reply;
      }
    }
    return CoachReply(reply.reply, null, showPractice: reply.showPractice);
  }

  Map<String, Object?> _moveFacts(ChessMove move) => {
    ...move.coachFacts,
    'destinationRegion': move.destinationRegion,
  };

  void _removeBoardGuidance() {
    _matchChatStart -= matchChat
        .take(_matchChatStart)
        .where((item) => item.boardGuidance)
        .length;
    matchChat.removeWhere((item) => item.boardGuidance);
  }

  void addVisibleMatchMessages(Iterable<StudioMessage> messages) {
    _contextExcludedMatchMessages.addAll(messages);
    matchChat.addAll(messages);
  }

  List<Map<String, String>> _matchHistory() => [
    ..._matchHistoryPrefix,
    ..._history(matchChat, start: _matchChatStart),
  ].reversed.take(8).toList().reversed.toList();

  List<Map<String, String>> _history(
    List<StudioMessage> messages, {
    int start = 0,
  }) => messages.reversed
      .take(messages.length - start)
      .where(
        (message) =>
            message.text.isNotEmpty &&
            (!identical(messages, matchChat) ||
                !_contextExcludedMatchMessages.contains(message)),
      )
      .take(8)
      .toList()
      .reversed
      .map(
        (message) => {
          'role': message.user ? 'user' : 'assistant',
          'content': message.notice == ChatNotice.sessionUndo
              ? 'Undid ${message.text}; use the current board and move history.'
              : message.text,
        },
      )
      .toList();

  @override
  void dispose() {
    _closed = true;
    _practiceReply?.cancel();
    _cancelLive();
    _homeRequest?.cancel();
    _matchRequest?.cancel();
    super.dispose();
  }
}
