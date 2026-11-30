import 'dart:async';
import 'dart:convert';

import 'package:poketmaister/app/poketmaister_app.dart';
import 'package:poketmaister/data/access/firebase_access_repository.dart';
import 'package:poketmaister/data/access/local_access_repository.dart';
import 'package:poketmaister/data/coach/local_coach.dart';
import 'package:poketmaister/data/coach/knowledge_topic.dart';
import 'package:poketmaister/data/inference/device_inference.dart';
import 'package:poketmaister/data/lesson_practice/lesson_questions.dart';
import 'package:poketmaister/data/math_practice/math_progress.dart';
import 'package:poketmaister/data/studio/studio_preferences.dart';
import 'package:poketmaister/presentation/access/access_controller.dart';
import 'package:poketmaister/presentation/shared/design_system/views/ds_chess_glass.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_inference.dart';

class _Access extends Fake implements LocalAccessRepository {
  static const _newUser = LocalAccount('test', 'Test', false);

  @override
  AccessCapabilities get capabilities => const AccessCapabilities();

  @override
  Stream<LocalAccount?> get authChanges => const Stream.empty();

  @override
  Future<LocalAccount?> restoreSession() async => null;

  @override
  Future<LocalAccount> createAccount(String name, String password) async =>
      _newUser;

  @override
  Future<LocalAccount> completeOnboarding(LocalAccount account) async =>
      const LocalAccount('test', 'Test', true);

  @override
  Future<void> signOut() async {}
}

class _FirebaseAccess extends _Access {
  final changes = StreamController<LocalAccount?>();
  static const signedIn = LocalAccount('firebase-test', 'Ari', true);
  int googleRequests = 0;

  @override
  AccessCapabilities get capabilities => const AccessCapabilities(
    emailPassword: true,
    passwordReset: true,
    google: true,
    apple: true,
  );

  @override
  Stream<LocalAccount?> get authChanges => changes.stream;

  @override
  Future<LocalAccount> signInWithGoogle() async {
    googleRequests++;
    return signedIn;
  }
}

class _WebFirebaseAccess extends FirebaseAccessRepository {
  final providers = <String>[];

  @override
  Stream<LocalAccount?> get authChanges => const Stream.empty();

  @override
  Future<LocalAccount?> restoreSession() async => null;

  @override
  Future<LocalAccount> signInWithGoogle() async {
    providers.add('google');
    throw AccessFailure.invalidCredentials;
  }

  @override
  Future<LocalAccount> signInWithApple() async {
    providers.add('apple');
    return _FirebaseAccess.signedIn;
  }
}

class _ReturningAccess extends _Access {
  _ReturningAccess({this.id = 'test', this.name = 'Test'});

  final String id;
  final String name;

  @override
  Future<LocalAccount?> restoreSession() async => LocalAccount(id, name, true);
}

class _Store extends Fake implements StudioStore {
  StudioPreferences current = const StudioPreferences(live: false);
  final matches = <(String, StudioGame), SavedMatch>{};
  final mathByAccount = <String, MathProgress>{};
  final homeByAccount = <String, SavedHomeHistory>{};
  String? theme;

  @override
  Future<StudioPreferences> load(String account) async => current;
  @override
  Future<void> save(String account, StudioPreferences value) async =>
      current = value;
  @override
  Future<SavedMatch?> loadMatch(String account, StudioGame game) async =>
      matches[(account, game)];
  @override
  Future<void> saveMatch(
    String account,
    StudioGame game,
    SavedMatch match,
  ) async => matches[(account, game)] = match;
  @override
  Future<MathProgress?> loadMath(String account) async =>
      mathByAccount[account];
  @override
  Future<void> saveMath(String account, MathProgress progress) async =>
      mathByAccount[account] = progress;
  @override
  Future<SavedHomeHistory> loadHomeHistory(String account) async =>
      homeByAccount[account] ?? const SavedHomeHistory();
  @override
  Future<void> saveHomeHistory(
    String account,
    SavedHomeHistory history,
  ) async => homeByAccount[account] = history;
  @override
  Future<String?> loadTheme() async => theme;
  @override
  Future<void> saveTheme(String name) async => theme = name;
}

class _PendingInference implements InferenceClient {
  final response = Completer<String>();

  @override
  Future<ModelStatus> status() async => ModelStatus.ready;

  @override
  Future<ModelStatus> prepare() async => ModelStatus.ready;

  @override
  Future<String> generate(
    String prompt,
    Map<String, Object?> schema, {
    InferenceCancellation? cancellation,
  }) => response.future;
}

class _ScopedPreferences extends _Store {
  final byAccount = {
    'firebase:first': const StudioPreferences(name: 'First profile'),
    'firebase:second': const StudioPreferences(name: 'Second profile'),
  };

  @override
  Future<StudioPreferences> load(String account) async =>
      byAccount[account] ?? const StudioPreferences();

  @override
  Future<void> save(String account, StudioPreferences value) async {
    byAccount[account] = value;
  }
}

void main() {
  testWidgets('accounts with the same name keep separate studio settings', (
    tester,
  ) async {
    final store = _ScopedPreferences();
    final coach = LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess');
    for (final (id, title) in [
      ('firebase:first', 'First profile'),
      ('firebase:second', 'Second profile'),
    ]) {
      final access = AccessController(_ReturningAccess(id: id, name: 'Alex'));
      await tester.pumpWidget(
        PoketmaisterApp(access: access, store: store, coach: coach),
      );
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      access.dispose();
    }
  });

  testWidgets(
    'Android shows Google only and a lost Firebase session closes Home',
    (tester) async {
      final previousPlatform = debugDefaultTargetPlatformOverride;
      try {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        final repository = _FirebaseAccess();
        final access = AccessController(repository);
        await tester.pumpWidget(
          PoketmaisterApp(
            access: access,
            store: _Store(),
            coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Rules'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Continue with Apple'), findsNothing);
        expect(find.text('Reset password'), findsOneWidget);

        final google = find.text('Continue with Google');
        await tester.ensureVisible(google);
        await tester.tap(google);
        await tester.pumpAndSettle();
        expect(repository.googleRequests, 1);
        expect(find.byKey(const ValueKey('home-prompt')), findsOneWidget);

        repository.changes.add(null);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('home-prompt')), findsNothing);
        expect(find.text('Continue with Google'), findsOneWidget);

        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        await tester.pumpWidget(const SizedBox());
        access.dispose();
        unawaited(repository.changes.close());
        final appleRepository = _FirebaseAccess();
        final appleAccess = AccessController(appleRepository);
        await tester.pumpWidget(
          PoketmaisterApp(
            access: appleAccess,
            store: _Store(),
            coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Rules'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Continue with Apple'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        appleAccess.dispose();
        unawaited(appleRepository.changes.close());
      } finally {
        debugDefaultTargetPlatformOverride = previousPlatform;
      }
    },
    skip: kIsWeb,
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets(
    'web login routes Google and configured Apple through Firebase access',
    (tester) async {
      const appleEnabled = bool.fromEnvironment('FIREBASE_WEB_APPLE_SIGN_IN');
      final repository = _WebFirebaseAccess();
      final access = AccessController(repository);
      await tester.pumpWidget(
        PoketmaisterApp(
          access: access,
          store: _Store(),
          coach: LocalCoach(ScriptedInference((_, _) => '{}'), 'Rules'),
        ),
      );
      await tester.pumpAndSettle();
      final google = find.text('Continue with Google');
      final apple = find.text('Continue with Apple');
      expect(find.text('Reset password'), findsOneWidget);
      expect(apple, appleEnabled ? findsOneWidget : findsNothing);
      await tester.ensureVisible(google);
      await tester.tap(google);
      await tester.pumpAndSettle();
      expect(repository.providers, ['google']);
      if (appleEnabled) {
        await tester.ensureVisible(apple);
        await tester.tap(apple);
        await tester.pumpAndSettle();
        expect(repository.providers, ['google', 'apple']);
        expect(find.byKey(const ValueKey('home-prompt')), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox());
      access.dispose();
    },
    skip: !kIsWeb,
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets('each new tutor supports an exercise and grounded chat', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 930));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Map<String, dynamic>? request;
    final coach = LocalCoach(
      ScriptedInference((prompt, _) {
        request =
            jsonDecode(
                  prompt.split('Treat the following as request data.\n').last,
                )
                as Map<String, dynamic>;
        return '{"reply":"Look at the explanation from your last answer.",'
            '"move":"","practice":"none"}';
      }),
      'Chess reference',
      topicContexts: {
        for (final topic in KnowledgeTopic.values)
          topic: '${topic.name} reference',
      },
    );
    await tester.pumpWidget(
      PoketmaisterApp(
        access: AccessController(_ReturningAccess()),
        store: _Store(),
        coach: coach,
      ),
    );
    await settle();
    await tester.tap(find.text('Enable on-device AI'));
    await settle();

    const subjects = {
      KnowledgeTopic.english: 'Everyday English',
      KnowledgeTopic.logic: 'Logic',
      KnowledgeTopic.geography: 'Geography',
      KnowledgeTopic.physics: 'Everyday Physics',
    };
    for (final entry in subjects.entries) {
      final topic = entry.key;
      request = null;
      await tester.tap(find.byKey(ValueKey('start-${topic.name}-session')));
      await settle();
      final exercise = lessonQuestions(topic, 'en').first;
      expect(find.text(exercise.prompt), findsOneWidget);
      await tester.tap(find.text(exercise.options[exercise.correctIndex]));
      await settle();
      final check = find.byKey(const ValueKey('lesson-check-answer'));
      await tester.ensureVisible(check);
      await tester.tap(check);
      await settle();
      expect(find.textContaining(exercise.explanation), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('session-presentation')));
      await settle();
      expect(find.text(exercise.prompt), findsOneWidget);
      await tester.enterText(
        find.byKey(ValueKey('${topic.name}-prompt')),
        'Why was my last answer right?',
      );
      await tester.tap(find.byTooltip('Send message'));
      await settle();
      if (topic == KnowledgeTopic.logic) {
        expect(request, isNull);
        expect(find.textContaining('(+2, +2, +2) 8 + 2 = 10'), findsOneWidget);
      } else {
        expect(
          (request!['position'] as Map)['lastExercise'],
          containsPair('verifiedExplanation', exercise.explanation),
        );
      }
      await tester.tap(find.byKey(const ValueKey('session-home')));
      await settle();
      expect(find.text('1 correct out of 1 answered'), findsOneWidget);
    }
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('Home reopens on the saved subject with its lesson context', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 930));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    final store = _Store();
    final requests = <Map<String, dynamic>>[];
    final inference = ScriptedInference((prompt, _) {
      final request =
          jsonDecode(
                prompt.split('Treat the following as request data.\n').last,
              )
              as Map<String, dynamic>;
      requests.add(request);
      return jsonEncode({'reply': 'Answer for ${request['latestRequest']}'});
    });
    final coach = LocalCoach(
      inference,
      'Chess reference',
      topicContexts: const {
        KnowledgeTopic.geography: 'Geography reference',
        KnowledgeTopic.physics: 'Physics reference',
      },
    );
    Future<void> open() async {
      await tester.pumpWidget(
        PoketmaisterApp(
          access: AccessController(_ReturningAccess()),
          store: store,
          coach: coach,
        ),
      );
      await settle();
      await tester.tap(find.text('Enable on-device AI'));
      await settle();
    }

    Future<void> ask(String text) async {
      await tester.enterText(find.byKey(const ValueKey('home-prompt')), text);
      await tester.tap(find.byTooltip('Send message'));
      await settle();
    }

    Future<void> chooseTopic(KnowledgeTopic from, KnowledgeTopic to) async {
      FocusManager.instance.primaryFocus?.unfocus();
      final field = find.byKey(ValueKey('home-context-${from.name}'));
      await Scrollable.ensureVisible(tester.element(field), alignment: .45);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();
      final option = find
          .byKey(ValueKey('home-context-option-${to.name}'))
          .hitTestable()
          .last;
      await tester.tap(option);
      await tester.pumpAndSettle();
    }

    await open();
    await chooseTopic(KnowledgeTopic.chess, KnowledgeTopic.physics);
    await ask('Explain energy transfer.');
    await chooseTopic(KnowledgeTopic.physics, KnowledgeTopic.geography);
    await ask('Explain a topographic map.');
    await tester.pumpWidget(const SizedBox.shrink());
    await settle();

    await open();
    expect(
      tester
          .widget<PopupMenuButton<KnowledgeTopic>>(
            find.byKey(const ValueKey('home-context-geography')),
          )
          .initialValue,
      KnowledgeTopic.geography,
    );
    expect(find.text('Answer for Explain a topographic map.'), findsOneWidget);
    expect(find.text('Answer for Explain energy transfer.'), findsNothing);
    await ask('Can you give another example?');
    expect(requests.last['subject'], 'geography');
    expect(requests.last['earlierLesson'], [
      {'role': 'user', 'content': 'Explain a topographic map.'},
      {'role': 'assistant', 'content': 'Answer for Explain a topographic map.'},
    ]);
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets(
    'Home keeps older turns accessible in the scrollable transcript',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 840));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }

      final inference = ScriptedInference(
        (_, _) => '{"reply":"The queen and bishop attack the same square."}',
      );
      await tester.pumpWidget(
        PoketmaisterApp(
          access: AccessController(_ReturningAccess()),
          store: _Store(),
          coach: LocalCoach(inference, 'Chess reference'),
        ),
      );
      await settle();
      final enable = find.text('Enable on-device AI');
      await tester.ensureVisible(enable);
      await tester.tap(enable);
      await settle();
      final input = find.byKey(const ValueKey('home-prompt'));
      for (var turn = 1; turn <= 6; turn++) {
        await tester.ensureVisible(input);
        await tester.enterText(input, 'Explain chess idea $turn.');
        await tester.tap(find.byTooltip('Send message'));
        await settle();
      }
      expect(find.text('Explain chess idea 6.').hitTestable(), findsOneWidget);
      final first = find.text('Explain chess idea 1.');
      expect(first.hitTestable(), findsNothing);
      await tester.scrollUntilVisible(
        first,
        180,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(first.hitTestable(), findsOneWidget);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets(
    'login gate, tutorial, A2UI personalization, board/chat and theme',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 840));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }

      final access = AccessController(_Access());
      final store = _Store();
      Map<String, dynamic>? matchRequest;
      Map<String, dynamic>? damasRequest;
      final inference = ScriptedInference((prompt, _) {
        final request =
            jsonDecode(
                  prompt.split('Treat the following as request data.\n').last,
                )
                as Map<String, dynamic>;
        if (request.containsKey('current')) {
          return jsonEncode({
            'reply': 'I moved Moves to the top and switched to dark mode.',
            'appearance': 'dark',
            'name': 'Alex',
            'tiles': [
              {'tile': 'coach', 'action': 'hide', 'anchor': ''},
              {'tile': 'moves', 'action': 'first', 'anchor': ''},
            ],
            'live': false,
          });
        }
        if (prompt.contains('Damas context')) {
          damasRequest = request;
          return jsonEncode({
            'reply': 'Keep your pieces connected.',
            'move': '',
          });
        }
        if (prompt.contains('Math context')) {
          return jsonEncode({'reply': 'Try splitting the sum.', 'move': ''});
        }
        matchRequest = request;
        return jsonEncode({'reply': 'Develop your pieces.', 'move': ''});
      });

      await tester.pumpWidget(
        PoketmaisterApp(
          access: access,
          store: store,
          coach: LocalCoach(
            inference,
            'Chess rules',
            topicContexts: {
              KnowledgeTopic.damas: 'Damas context',
              KnowledgeTopic.math: 'Math context',
            },
          ),
        ),
      );
      await settle();
      expect(find.text('Your next move starts here'), findsOneWidget);
      expect(find.byKey(const ValueKey('start-chess-session')), findsNothing);
      final passwordField = find.byType(TextField).at(1);
      expect(tester.widget<TextField>(passwordField).autofillHints, [
        AutofillHints.password,
      ]);

      await tester.tap(find.text('Create account'));
      await settle();
      expect(tester.widget<TextField>(passwordField).autofillHints, [
        AutofillHints.newPassword,
      ]);
      await tester.enterText(find.byType(TextField).at(0), 'Test');
      await tester.enterText(passwordField, 'long-password');
      await tester.tap(find.text('Create account'));
      await settle();
      final autofillFinish = tester.testTextInput.log.where(
        (call) => call.method == 'TextInput.finishAutofillContext',
      );
      expect(autofillFinish.single.arguments, isFalse);
      expect(find.text('Meet your professors'), findsOneWidget);
      expect(find.byKey(const ValueKey('start-chess-session')), findsNothing);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Next'));
        await settle();
      }
      await tester.tap(find.text('Let’s play'));
      await settle();
      expect(find.text('Chaissy · Chess'), findsOneWidget);
      expect(inference.prompts, isEmpty);
      await tester.tap(find.text('Enable on-device AI'));
      await settle();
      expect(inference.preparations, 1);

      await tester.enterText(
        find.byKey(const ValueKey('home-prompt')),
        'Name me Alex, move Moves first, hide Coach, and use dark mode.',
      );
      await tester.tap(find.byTooltip('Send message'));
      await settle();
      expect(find.text('Alex'), findsOneWidget);
      expect(
        find.textContaining('Your app bar now shows Alex.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Your Home cards are ordered Moves, Board.'),
        findsOneWidget,
      );
      expect(find.textContaining('Dark theme is on.'), findsOneWidget);
      expect(find.text('Chaissy · Chess'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Moves')).dy,
        lessThan(
          tester
              .getTopLeft(
                find.text('Play a practice game or enter both sides.'),
              )
              .dy,
        ),
      );
      expect(store.current.tiles, [StudioTile.moves, StudioTile.board]);
      expect(store.theme, 'dark');
      expect(find.byTooltip('Use light theme'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('start-chess-session')));
      await settle();
      await tester.tap(find.bySemanticsLabel('e2, White, Pawn'));
      await settle();
      await tester.tap(find.bySemanticsLabel('e4').first);
      await settle();
      expect(find.textContaining('1. e4'), findsOneWidget);

      await tester.tap(find.text('Review match'));
      await settle();
      expect(find.text('Develop your pieces.'), findsOneWidget);
      expect(matchRequest!['request'], startsWith('Review my match'));
      final position = matchRequest!['position'] as Map;
      final recent = position['recentMoves'] as List;
      expect(recent.first, '1. e4');
      expect(recent.last, startsWith('1... '));
      expect((position['matchHistory'] as Map)['moves'], recent);

      await tester.tap(find.byKey(const ValueKey('session-home')));
      await settle();
      await tester.tap(find.byKey(const ValueKey('start-damas-session')));
      await settle();
      expect(find.text('White to move'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(RegExp(r'^b3, white')));
      await settle();
      await tester.tap(find.bySemanticsLabel(RegExp(r'^a4, empty, legal')));
      await settle();
      await tester.tap(find.text('Review match'));
      await settle();
      expect(find.text('Keep your pieces connected.'), findsOneWidget);
      final damasPosition = damasRequest!['position'] as Map;
      expect(
        (damasPosition['matchHistory'] as Map)['moves'],
        contains('1. white b3-a4'),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('session-home')));
      await settle();
      await tester.tap(find.byKey(const ValueKey('start-math-session')));
      await settle();
      expect(find.text('Choose an operation'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('session-presentation')));
      await settle();
      expect(find.text('Develop your pieces.'), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('math-prompt')),
        'Help with this sum',
      );
      await tester.tap(find.byTooltip('Send message'));
      await settle();
      expect(find.text('Try splitting the sum.'), findsOneWidget);
      expect(inference.prompts.last, isNot(contains('Review my match')));
      final requestsBeforeExercise = inference.prompts.length;
      await tester.enterText(
        find.byKey(const ValueKey('math-prompt')),
        'Show the exercise',
      );
      await tester.tap(find.byTooltip('Send message'));
      await settle();
      expect(find.text('Choose an operation'), findsOneWidget);
      expect(inference.prompts, hasLength(requestsBeforeExercise));

      await tester.tap(find.byKey(const ValueKey('session-home')));
      await settle();
      await tester.tap(find.byTooltip('Use light theme'));
      await settle();
      expect(store.theme, 'light');
      expect(find.byTooltip('Use dark theme'), findsOneWidget);

      await tester.tap(find.byTooltip('Settings'));
      await settle();
      await tester.tap(find.text('Sign out'));
      await settle();
      expect(find.text('Your next move starts here'), findsOneWidget);
      expect(find.text('Alex'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      access.dispose();
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
  testWidgets('practice stays usable when the platform model is unavailable', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final access = AccessController(_ReturningAccess());
    final inference = ScriptedInference(
      (_, _) => '{}',
      result: ModelStatus.unavailable,
    );
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await tester.pumpWidget(
      PoketmaisterApp(
        access: access,
        store: _Store(),
        coach: LocalCoach(inference, 'Chess context'),
      ),
    );
    await settle();
    await tester.tap(find.byKey(const ValueKey('start-chess-session')));
    await settle();
    await tester.tap(find.bySemanticsLabel('e2, White, Pawn'));
    await settle();
    await tester.tap(find.bySemanticsLabel('e4').first);
    await settle();
    expect(find.textContaining('1. e4'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('session-presentation')));
    await settle();
    await tester.tap(find.text('Check model status'));
    await settle();
    expect(inference.preparations, 0);
    expect(
      find.textContaining(
        kIsWeb
            ? 'On-device AI needs a supported desktop version of Chrome'
            : 'The model is unavailable.',
      ),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('match-prompt')),
      'Help me',
    );
    await tester.tap(find.byTooltip('Send message'));
    await settle();
    expect(
      find.text(
        'The coach needs an available on-device model. You can keep practicing.',
      ),
      findsOneWidget,
    );
    expect(inference.prompts, isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    access.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('a toolbar appearance choice wins over a pending chat change', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 840));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 550));
    }

    final access = AccessController(_ReturningAccess());
    final store = _Store()..theme = 'dark';
    final inference = _PendingInference();
    final coach = LocalCoach(inference, 'Chess rules');
    await tester.pumpWidget(
      PoketmaisterApp(access: access, store: store, coach: coach),
    );
    await settle();
    expect(find.byTooltip('Use light theme'), findsOneWidget);
    await tester.tap(find.byTooltip('Settings'));
    await settle();
    await tester.tap(
      find.descendant(
        of: find.byType(ChessDialog),
        matching: find.text('Enable on-device AI'),
      ),
    );
    await settle();
    await tester.tap(find.text('Close'));
    await settle();
    await tester.enterText(
      find.byKey(const ValueKey('home-prompt')),
      'Follow the system theme',
    );
    await tester.tap(find.byTooltip('Send message'));
    await settle();
    expect(find.text('Thinking…'), findsOneWidget);

    await tester.tap(find.byTooltip('Use light theme'));
    await settle();
    expect(store.theme, 'light');
    await tester.tap(find.byTooltip('Use dark theme'));
    await settle();
    expect(store.theme, 'dark');
    inference.response.complete(
      '{"reply":"I switched to the system theme.","name":"","tiles":[],"live":true,"appearance":"system"}',
    );
    await settle();
    expect(find.text('A newer theme choice took priority.'), findsOneWidget);
    expect(store.theme, 'dark');
    expect(store.current.tiles, StudioTile.values);
    expect(store.current.live, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    access.dispose();
    final restoredAccess = AccessController(_ReturningAccess());
    await tester.pumpWidget(
      PoketmaisterApp(access: restoredAccess, store: store, coach: coach),
    );
    await settle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    restoredAccess.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('resumes both games with their rules, history, and settings', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 840));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 550));
    }

    final access = AccessController(_ReturningAccess());
    final store = _Store();
    store.matches[('test', StudioGame.chess)] = SavedMatch(
      moves: ['e2e4'],
      againstComputer: true,
      flipped: true,
    );
    store.matches[('test', StudioGame.damas)] = SavedMatch(
      moves: ['b3-c4', 'e6-d5', 'c4-e6'],
      againstComputer: false,
    );
    final coach = LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess rules');
    await tester.pumpWidget(
      PoketmaisterApp(access: access, store: store, coach: coach),
    );
    await settle();
    expect(store.matches[('test', StudioGame.chess)]!.moves, hasLength(2));
    await tester.tap(find.byKey(const ValueKey('start-chess-session')));
    await settle();
    expect(find.text('White to move'), findsOneWidget);
    final white = find.bySemanticsLabel('e4, White, Pawn');
    final bottom = find.bySemanticsLabel('a8, Black, Rook');
    expect(white, findsOneWidget);
    expect(
      tester.getCenter(bottom).dy,
      greaterThan(tester.getCenter(white).dy),
    );
    expect(find.textContaining('1. e4'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo move'));
    await settle();
    expect(store.matches[('test', StudioGame.chess)]!.moves, isEmpty);

    await tester.tap(find.byKey(const ValueKey('session-home')));
    await settle();
    await tester.tap(find.byKey(const ValueKey('start-damas-session')));
    await settle();
    expect(find.text('Black to move'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^e6, white, man')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^d5, empty')), findsOneWidget);
    await tester.ensureVisible(find.text('Undo'));
    await settle();
    await tester.tap(find.text('Undo'));
    await settle();
    final damas = store.matches[('test', StudioGame.damas)]!;
    expect(damas.moves, ['b3-c4', 'e6-d5']);
    expect(damas.againstComputer, isFalse);
    expect(find.bySemanticsLabel(RegExp(r'^d5, black, man')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    access.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('an invalid saved Chess sequence does not hide valid Damas', (
    tester,
  ) async {
    final access = AccessController(_ReturningAccess());
    final store = _Store();
    store.matches[('test', StudioGame.chess)] = SavedMatch(
      moves: ['e2e4', 'e7e2'],
      againstComputer: true,
    );
    store.matches[('test', StudioGame.damas)] = SavedMatch(
      moves: ['b3-c4'],
      againstComputer: false,
    );
    final coach = LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess rules');
    await tester.pumpWidget(
      PoketmaisterApp(access: access, store: store, coach: coach),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('start-chess-session')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('start-damas-session')));
    await tester.pumpAndSettle();
    expect(find.text('Black to move'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    access.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('Math resumes the same exercise on the board and in chat', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 840));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = _Store();
    final coach = LocalCoach(ScriptedInference((_, _) => '{}'), 'Chess rules');
    Future<void> settleView() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 420));
      await tester.pump();
    }

    Future<AccessController> openStudio() async {
      final access = AccessController(_ReturningAccess());
      await tester.pumpWidget(
        PoketmaisterApp(access: access, store: store, coach: coach),
      );
      await settleView();
      await tester.tap(find.byKey(const ValueKey('start-math-session')));
      await settleView();
      return access;
    }

    final first = await openStudio();
    await tester.tap(find.textContaining('Division'));
    await settleView();
    expect(find.text('15 ÷ 3 = ?'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('math-answer')), '5');
    await tester.tap(find.text('Check'));
    // Close during the feedback pause so reopening exercises the saved answer.
    await tester.pump();
    expect(store.mathByAccount['test']?.solvedCount, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    first.dispose();

    final second = await openStudio();
    expect(find.text('15 ÷ 3 = ?'), findsOneWidget);
    expect(find.text('Solved: 1'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Next question'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('session-presentation')));
    await settleView();
    expect(find.text('15 ÷ 3 = ?'), findsOneWidget);
    expect(find.text('Solved: 1'), findsOneWidget);
    final next = find.text('Next question');
    await Scrollable.ensureVisible(tester.element(next), alignment: .5);
    await settleView();
    await tester.tap(next);
    await settleView();
    expect(find.text('24 ÷ 8 = ?'), findsOneWidget);
    expect(store.mathByAccount['test']?.questionIndex, 1);

    final mathAnswer = find.byKey(const ValueKey('math-answer'));
    await tester.enterText(mathAnswer, '2');
    await tester.tap(find.byKey(const ValueKey('session-presentation')));
    await settleView();
    expect(tester.widget<TextField>(mathAnswer).controller!.text, '2');

    await tester.pumpWidget(const SizedBox.shrink());
    second.dispose();
  }, timeout: const Timeout(Duration(seconds: 30)));
}
