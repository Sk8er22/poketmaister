import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:poketmaister/data/access/local_access_repository.dart';

enum AccessStatus { loading, signedOut, onboarding, ready }

class AccessController extends ChangeNotifier {
  AccessController(this.repository, {this.importLegacy});

  final Future<void> Function(String account, String username, String password)?
  importLegacy;

  final AccessRepository repository;
  AccessStatus status = AccessStatus.loading;
  LocalAccount? account;
  AccessFailure? error;
  bool busy = false;
  bool passwordResetSent = false;
  bool legacyImported = false;
  AccessFailure? legacyError;
  bool _disposed = false;
  StreamSubscription<LocalAccount?>? _session;
  String? get username => account?.name;
  AccessCapabilities get capabilities => repository.capabilities;

  Future<void> initialize() => _run(() async {
    final restored = await repository.restoreSession();
    if (_disposed) return;
    _setAccount(restored);
    _listen();
  });

  void _listen() {
    _session ??= repository.authChanges.listen(
      (next) {
        if (_disposed) return;
        _setAccount(next);
        notifyListeners();
      },
      onError: (Object error, StackTrace _) {
        if (_disposed) return;
        _setAccount(null);
        this.error = AccessFailure.storageError;
        notifyListeners();
      },
    );
  }

  Future<void> createAccount(String username, String password) =>
      _authenticate(() => repository.createAccount(username, password));

  Future<void> signIn(String username, String password) =>
      _authenticate(() => repository.signIn(username, password));

  Future<void> signInWithGoogle() => _authenticate(repository.signInWithGoogle);

  Future<void> signInWithApple() => _authenticate(repository.signInWithApple);

  Future<void> sendPasswordReset(String email) => _run(() async {
    await repository.sendPasswordReset(email);
    passwordResetSent = true;
  });

  Future<void> completeOnboarding() => _run(() async {
    final current = account;
    if (current == null) return;
    final updated = await repository.completeOnboarding(current);
    if (account?.id == current.id) _setAccount(updated);
  });

  Future<void> signOut() => _run(() async {
    await repository.signOut();
    _setAccount(null);
  });

  Future<void> _authenticate(Future<LocalAccount> Function() action) =>
      _run(() async {
        _setAccount(await action());
        if (!_disposed) _listen();
      });

  Future<void> importLegacyProfile(String username, String password) async {
    final active = account;
    final import = importLegacy;
    if (active == null || status != AccessStatus.onboarding || import == null) {
      return;
    }
    await _run(() async {
      legacyError = null;
      try {
        await import(active.id, username, password);
        legacyImported = account?.id == active.id;
      } on AccessFailure catch (failure) {
        legacyError = failure;
      }
    });
  }

  void _setAccount(LocalAccount? next) {
    if (next != null && next.id == account?.id && account!.onboarded) {
      next = LocalAccount(next.id, next.name, true);
    }
    if (account?.id != next?.id) {
      legacyImported = false;
      legacyError = null;
    }
    account = next;
    status = next == null
        ? AccessStatus.signedOut
        : next.onboarded
        ? AccessStatus.ready
        : AccessStatus.onboarding;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (busy || _disposed) return;
    busy = true;
    error = null;
    passwordResetSent = false;
    notifyListeners();
    try {
      await action();
    } on AccessFailure catch (failure) {
      error = failure;
      if (status == AccessStatus.loading) _setAccount(null);
    } catch (_) {
      error = AccessFailure.storageError;
      if (status == AccessStatus.loading) _setAccount(null);
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_session?.cancel());
    super.dispose();
  }
}
