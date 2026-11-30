import 'dart:async';

import 'package:poketmaister/app/browser_appearance_native.dart'
    if (dart.library.js_interop) 'package:poketmaister/app/browser_appearance_web.dart';
import 'package:poketmaister/app/l10n/l10n.dart';
import 'package:poketmaister/data/chess/chess_match.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/damas/damas_controller.dart';
import 'package:poketmaister/data/math_practice/math_progress.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/access/access_controller.dart';
import 'package:poketmaister/presentation/access/access_screen.dart';
import 'package:poketmaister/presentation/math_practice/math_practice_controller.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:poketmaister/presentation/studio/studio_controller.dart';
import 'package:poketmaister/presentation/studio/studio_page.dart';
import 'package:poketmaister/presentation/studio/subject_tutor.dart';
import 'package:material_ui/material_ui.dart';
import 'package:g1455/g1455.dart';

class PoketmaisterApp extends StatefulWidget {
  const PoketmaisterApp({
    super.key,
    required this.access,
    required this.store,
    required this.coach,
  });

  final AccessController access;
  final StudioStore store;
  final LocalCoach coach;

  @override
  State<PoketmaisterApp> createState() => _PoketmaisterAppState();
}

class _PoketmaisterAppState extends State<PoketmaisterApp> {
  StudioAppearance _appearance = StudioAppearance.system;
  int _appearanceRevision = 0;
  late Future<void> _appearanceWrites;

  @override
  void initState() {
    super.initState();
    _appearanceWrites = _restoreTheme();
    widget.access.initialize();
  }

  Future<void> _restoreTheme() async {
    try {
      final mode = await widget.store.loadTheme();
      _updateAppearance(
        StudioAppearance.values.asNameMap()[mode] ?? StudioAppearance.system,
      );
    } catch (_) {
      // The default follows the system appearance when preferences are unavailable.
    }
  }

  void _updateAppearance(StudioAppearance next) {
    if (!mounted || next == _appearance) return;
    setState(() {
      _appearance = next;
      _appearanceRevision++;
    });
    setBrowserAppearance(next.name);
  }

  StudioAppearanceState _readAppearance() =>
      (value: _appearance, revision: _appearanceRevision);

  Future<bool> _setAppearance(StudioAppearance next, int? expectedRevision) {
    final update = _appearanceWrites.then((_) async {
      if (!mounted) return false;
      if (next == _appearance) return true;
      if (expectedRevision != null && expectedRevision != _appearanceRevision) {
        return false;
      }
      await widget.store.saveTheme(next.name);
      _updateAppearance(next);
      return true;
    });
    _appearanceWrites = update.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return update;
  }

  Future<void> _toggleTheme(BuildContext context) async {
    final next = Theme.of(context).brightness == Brightness.dark
        ? StudioAppearance.light
        : StudioAppearance.dark;
    try {
      await _setAppearance(next, null);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.storageError)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    onGenerateTitle: (context) => context.l10n.poketmaister,
    localizationsDelegates: [
      ...GlobalMaterialLocalizations.delegates,
      ...Strings.localizationsDelegates,
    ],
    supportedLocales: Strings.supportedLocales,
    theme: chessTheme(Brightness.light),
    darkTheme: chessTheme(Brightness.dark),
    themeMode: switch (_appearance) {
      StudioAppearance.system => ThemeMode.system,
      StudioAppearance.light => ThemeMode.light,
      StudioAppearance.dark => ThemeMode.dark,
    },
    builder: (context, navigator) => GlassHost(
      appearance: Theme.of(context).brightness,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(child: StudioWallpaper()),
          ?navigator,
        ],
      ),
    ),
    home: Scaffold(
      body: ListenableBuilder(
        listenable: widget.access,
        builder: (context, _) {
          final account = widget.access.account;
          if (widget.access.status == AccessStatus.ready && account != null) {
            return _SignedInStudio(
              key: ValueKey(account.id),
              account: account.name,
              accountId: account.id,
              store: widget.store,
              coach: widget.coach,
              onTheme: () => _toggleTheme(context),
              readAppearance: _readAppearance,
              applyAppearance: _setAppearance,
              signOut: () async {
                await widget.access.signOut();
                return widget.access.status == AccessStatus.signedOut;
              },
            );
          }

          final s = context.l10n;
          final dark = Theme.of(context).brightness == Brightness.dark;
          return Stack(
            children: [
              Positioned.fill(
                child: AccessScreen(
                  controller: widget.access,
                  strings: AccessStrings(
                    welcomeTitle: s.welcomeTitle,
                    welcomeBody: s.welcomeBody,
                    signIn: s.signIn,
                    createAccount: s.createAccount,
                    username: s.username,
                    password: s.password,
                    passwordHint: s.passwordHint,
                    localNotice: s.localNotice,
                    invalidCredentials: s.invalidCredentials,
                    usernameTaken: s.usernameTaken,
                    invalidInput: s.invalidInput,
                    storageError: s.storageError,
                    tutorialOneTitle: s.tutorialOneTitle,
                    tutorialOneBody: s.tutorialOneBody,
                    tutorialTwoTitle: s.tutorialTwoTitle,
                    tutorialTwoBody: s.tutorialTwoBody,
                    tutorialThreeTitle: s.tutorialThreeTitle,
                    tutorialThreeBody: s.tutorialThreeBody,
                    next: s.next,
                    letsPlay: s.letsPlay,
                    signOut: s.signOut,
                    firebaseEmail: s.firebaseEmail,
                    firebaseNotice: s.firebaseNotice,
                    firebaseInvalidCredentials: s.firebaseInvalidCredentials,
                    firebaseEmailTaken: s.firebaseEmailTaken,
                    firebaseInvalidInput: s.firebaseInvalidInput,
                    firebaseAccessError: s.firebaseAccessError,
                    firebasePasswordReset: s.firebasePasswordReset,
                    firebaseResetSent: s.firebaseResetSent,
                    firebaseGoogle: s.firebaseGoogle,
                    firebaseApple: s.firebaseApple,
                    importDeviceProfile: s.importDeviceProfile,
                    importProfileInstructions: s.importProfileInstructions,
                    importProfileAction: s.importProfileAction,
                    importProfileDone: s.importProfileDone,
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: ChessGlass(
                      radius: 21,
                      padding: EdgeInsets.zero,
                      child: IconButton(
                        onPressed: () => _toggleTheme(context),
                        tooltip: dark ? s.useLightTheme : s.useDarkTheme,
                        icon: Icon(
                          dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _SignedInStudio extends StatefulWidget {
  const _SignedInStudio({
    super.key,
    required this.account,
    required this.accountId,
    required this.store,
    required this.coach,
    required this.onTheme,
    required this.readAppearance,
    required this.applyAppearance,
    required this.signOut,
  });

  final String account;
  final String accountId;
  final StudioStore store;
  final LocalCoach coach;
  final VoidCallback onTheme;
  final StudioAppearanceState Function() readAppearance;
  final ApplyStudioAppearance applyAppearance;
  final Future<bool> Function() signOut;

  @override
  State<_SignedInStudio> createState() => _SignedInStudioState();
}

class _SignedInStudioState extends State<_SignedInStudio> {
  KnowledgeStudio? _workspace;
  ({int revision, bool practice, bool flipped})? _lastChess;
  ({int revision, bool againstComputer})? _lastDamas;

  @override
  void initState() {
    super.initState();
    _loadStudio();
  }

  Future<void> _loadStudio() async {
    final (preferences, savedChess, savedDamas, savedMath, savedHome) = await (
      widget.store
          .load(widget.accountId)
          .catchError((Object _) => const StudioPreferences()),
      widget.store
          .loadMatch(widget.accountId, StudioGame.chess)
          .catchError((Object _) => null),
      widget.store
          .loadMatch(widget.accountId, StudioGame.damas)
          .catchError((Object _) => null),
      widget.store.loadMath(widget.accountId).catchError((Object _) => null),
      widget.store
          .loadHomeHistory(widget.accountId)
          .catchError((Object _) => const SavedHomeHistory()),
    ).wait;
    if (!mounted) return;

    final match = ChessMatch();
    final chessRestored =
        savedChess != null && savedChess.moves.every(match.play);
    if (!chessRestored) match.reset();
    final chessPractice = chessRestored ? savedChess.againstComputer : true;
    final chessResumedReply =
        chessPractice &&
        match.turn == ChessColor.black &&
        match.playPracticeMove() != null;

    final damas = DamasController();
    if (savedDamas != null && savedDamas.moves.every(damas.play)) {
      damas.againstComputer = savedDamas.againstComputer;
    } else {
      damas.newGame();
    }
    final damasResumedReply =
        damas.againstComputer &&
        damas.turn == DamasSide.black &&
        damas.playComputer();

    final studio = StudioController(
      account: widget.account,
      historyAccount: widget.accountId,
      homeHistory: savedHome,
      store: widget.store,
      coach: widget.coach,
      preferences: preferences,
      language: _language,
      readAppearance: widget.readAppearance,
      applyAppearance: widget.applyAppearance,
      match: match,
      practice: chessPractice,
      flipped: chessRestored && savedChess.flipped,
    );
    final math = MathPracticeController(
      progress: savedMath ?? const MathProgress(),
    );
    final workspace = KnowledgeStudio(
      studio,
      initialDamas: damas,
      initialMath: math,
    );
    _lastChess = _chessState(studio);
    _lastDamas = _damasState(damas);
    studio.addListener(_onChessChanged);
    damas.addListener(_onDamasChanged);
    math.addListener(_onMathChanged);
    setState(() => _workspace = workspace);
    if (chessResumedReply) _saveChess(studio);
    if (damasResumedReply) _saveDamas(damas);
    unawaited(studio.checkConnection());
  }

  ({int revision, bool practice, bool flipped}) _chessState(
    StudioController chess,
  ) => (
    revision: chess.positionRevision,
    practice: chess.practice,
    flipped: chess.flipped,
  );

  ({int revision, bool againstComputer}) _damasState(DamasController damas) =>
      (revision: damas.revision, againstComputer: damas.againstComputer);

  void _onChessChanged() {
    final chess = _workspace!.chess;
    final state = _chessState(chess);
    if (state == _lastChess) return;
    _lastChess = state;
    if (!chess.inBoardExercise) _saveChess(chess);
  }

  void _onDamasChanged() {
    final damas = _workspace!.damas;
    final state = _damasState(damas);
    if (state == _lastDamas) return;
    _lastDamas = state;
    if (!damas.inBoardExercise) _saveDamas(damas);
  }

  void _onMathChanged() {
    final math = _workspace!.math;
    if (math.feedback == MathFeedback.invalid) return;
    final progress = math.progress;
    unawaited(
      _writeProgress(() => widget.store.saveMath(widget.accountId, progress)),
    );
  }

  void _saveChess(StudioController chess) {
    final match = SavedMatch(
      moves: chess.match.history.map((move) => move.uci),
      againstComputer: chess.practice,
      flipped: chess.flipped,
    );
    unawaited(
      _writeProgress(
        () => widget.store.saveMatch(widget.accountId, StudioGame.chess, match),
      ),
    );
  }

  void _saveDamas(DamasController damas) {
    final match = SavedMatch(
      moves: damas.playedPaths,
      againstComputer: damas.againstComputer,
    );
    unawaited(
      _writeProgress(
        () => widget.store.saveMatch(widget.accountId, StudioGame.damas, match),
      ),
    );
  }

  Future<void> _writeProgress(Future<void> Function() write) async {
    try {
      await write();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text(context.l10n.storageError)));
      }
    }
  }

  String get _language => Localizations.localeOf(context).languageCode == 'es'
      ? 'Spanish'
      : 'English';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _workspace?.chess.language = _language;
  }

  @override
  void dispose() {
    _workspace?.chess.removeListener(_onChessChanged);
    _workspace?.damas.removeListener(_onDamasChanged);
    _workspace?.math.removeListener(_onMathChanged);
    _workspace?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workspace = _workspace;
    if (workspace == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return StudioPage(
      workspace: workspace,
      toggleTheme: widget.onTheme,
      signOut: widget.signOut,
    );
  }
}
