import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local_access_repository.dart';

/// Constructs without initializing Firebase; restore and actions can retry setup.
Future<AccessRepository> createFirebaseAccessRepository() async =>
    FirebaseAccessRepository();

class FirebaseAccessRepository extends AccessRepository {
  static const _project = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _sender = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const _webClient = String.fromEnvironment(
    'FIREBASE_GOOGLE_WEB_CLIENT_ID',
  );
  static const _iosClient = String.fromEnvironment(
    'FIREBASE_GOOGLE_IOS_CLIENT_ID',
  );
  static const _webAppleEnabled = bool.fromEnvironment(
    'FIREBASE_WEB_APPLE_SIGN_IN',
  );
  static const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const _genericKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _androidKey = String.fromEnvironment('FIREBASE_ANDROID_API_KEY');
  static const _iosKey = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const _macosKey = String.fromEnvironment('FIREBASE_MACOS_API_KEY');
  static const _androidApp = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const _iosApp = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const _macosApp = String.fromEnvironment('FIREBASE_MACOS_APP_ID');
  static const _webApp = String.fromEnvironment('FIREBASE_WEB_APP_ID');
  Future<FirebaseAuth>? _pending;
  bool _googleInitialized = false;

  bool get _applePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);
  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  AccessCapabilities get capabilities => AccessCapabilities(
    emailPassword: true,
    passwordReset: true,
    google:
        kIsWeb ||
        (_android && _webClient.isNotEmpty) ||
        (_applePlatform && _webClient.isNotEmpty && _iosClient.isNotEmpty),
    apple: _applePlatform || (kIsWeb && _webAppleEnabled),
  );

  Future<FirebaseAuth> _auth() async {
    final pending = _pending ??= _initialize();
    try {
      return await pending;
    } catch (_) {
      if (identical(_pending, pending)) _pending = null;
      rethrow;
    }
  }

  Future<FirebaseAuth> _initialize() async {
    final appId = kIsWeb
        ? _webApp
        : switch (defaultTargetPlatform) {
            TargetPlatform.android => _androidApp,
            TargetPlatform.iOS => _iosApp,
            TargetPlatform.macOS => _macosApp,
            _ => '',
          };
    final platformKey = kIsWeb
        ? ''
        : switch (defaultTargetPlatform) {
            TargetPlatform.android => _androidKey,
            TargetPlatform.iOS => _iosKey,
            TargetPlatform.macOS => _macosKey,
            _ => '',
          };
    final key = platformKey.isEmpty ? _genericKey : platformKey;
    if (_project.isEmpty ||
        _sender.isEmpty ||
        appId.isEmpty ||
        key.isEmpty ||
        (kIsWeb && _authDomain.isEmpty)) {
      throw StateError('Firebase authentication configuration is missing.');
    }
    // A named app keeps authentication separate from the native AI bridge.
    const name = 'poketmaister-auth';
    final existing = Firebase.apps.where((app) => app.name == name);
    final app = existing.isNotEmpty
        ? existing.first
        : await Firebase.initializeApp(
            name: name,
            options: FirebaseOptions(
              apiKey: key,
              appId: appId,
              messagingSenderId: _sender,
              projectId: _project,
              authDomain: kIsWeb ? _authDomain : null,
            ),
          );
    return FirebaseAuth.instanceFor(app: app);
  }

  Future<LocalAccount> _account(User user) async {
    final hash = await Sha256().hash(utf8.encode('$_project\u0000${user.uid}'));
    final id =
        'firebase:${hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
    final prefs = await SharedPreferences.getInstance();
    return LocalAccount(
      id,
      user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : user.email?.split('@').first ?? 'Player',
      prefs.getBool('onboarding.$id') ?? false,
    );
  }

  Future<T> _handle<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (error) {
      switch (error.code) {
        case 'invalid-email':
        case 'weak-password':
          throw AccessFailure.invalidInput;
        case 'email-already-in-use':
          throw AccessFailure.usernameTaken;
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          throw AccessFailure.invalidCredentials;
        default:
          rethrow;
      }
    }
  }

  Future<LocalAccount> _credential(
    Future<UserCredential> Function(FirebaseAuth) action,
  ) => _handle(() async {
    final auth = await _auth();
    final credential = await action(auth);
    final user = credential.user;
    if (user == null) throw StateError('Authentication returned no user.');
    return _account(user);
  });

  @override
  Future<LocalAccount?> restoreSession() async {
    final auth = await _auth();
    final user = await auth.authStateChanges().first.timeout(
      const Duration(seconds: 12),
    );
    return user == null ? null : _account(user);
  }

  @override
  Stream<LocalAccount?> get authChanges async* {
    final auth = await _auth();
    yield* auth.authStateChanges().asyncMap(
      (user) async => user == null ? null : _account(user),
    );
  }

  @override
  Future<LocalAccount> signIn(String email, String password) => _credential(
    (auth) => auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  @override
  Future<LocalAccount> createAccount(String email, String password) =>
      _credential(
        (auth) => auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        ),
      );

  @override
  Future<void> sendPasswordReset(String email) => _handle(() async {
    try {
      await (await _auth()).sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found') rethrow;
    }
  });

  @override
  Future<LocalAccount> signInWithGoogle() async {
    if (!capabilities.google) {
      throw UnsupportedError('Google sign-in is not configured.');
    }
    if (kIsWeb) {
      return _credential((auth) => auth.signInWithPopup(GoogleAuthProvider()));
    }
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize(
        clientId: _applePlatform ? _iosClient : null,
        serverClientId: _webClient,
      );
      _googleInitialized = true;
    }
    final googleUser = await GoogleSignIn.instance.authenticate();
    final token = googleUser.authentication.idToken;
    if (token == null) throw StateError('Google did not return an ID token.');
    return _credential(
      (auth) => auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: token),
      ),
    );
  }

  @override
  Future<LocalAccount> signInWithApple() {
    if (!capabilities.apple) {
      throw UnsupportedError('Apple sign-in is unavailable.');
    }
    final provider = AppleAuthProvider();
    return _credential(
      (auth) => kIsWeb
          ? auth.signInWithPopup(provider)
          : auth.signInWithProvider(provider),
    );
  }

  @override
  Future<LocalAccount> completeOnboarding(LocalAccount account) async {
    final auth = await _auth();
    final user = auth.currentUser;
    if (user == null || (await _account(user)).id != account.id) {
      throw StateError('The authenticated account changed.');
    }
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool('onboarding.${account.id}', true)) {
      throw StateError('Unable to save onboarding status.');
    }
    return LocalAccount(account.id, account.name, true);
  }

  @override
  Future<void> signOut() async {
    await (await _auth()).signOut();
    if (_googleInitialized) await GoogleSignIn.instance.signOut();
  }
}
