import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AccessCapabilities {
  const AccessCapabilities({
    this.emailPassword = false,
    this.passwordReset = false,
    this.google = false,
    this.apple = false,
  });
  final bool emailPassword;
  final bool passwordReset;
  final bool google;
  final bool apple;
}

abstract class AccessRepository {
  Future<LocalAccount?> restoreSession();
  Future<LocalAccount> createAccount(String email, String password);
  Future<LocalAccount> signIn(String email, String password);
  Future<LocalAccount> completeOnboarding(LocalAccount account);
  Future<void> signOut();
  Future<void> sendPasswordReset(String email) =>
      Future.error(UnsupportedError('Password reset unavailable'));
  Future<LocalAccount> signInWithGoogle() =>
      Future.error(UnsupportedError('Google sign-in unavailable'));
  Future<LocalAccount> signInWithApple() =>
      Future.error(UnsupportedError('Apple sign-in unavailable'));
  Stream<LocalAccount?> get authChanges => const Stream.empty();
  AccessCapabilities get capabilities => const AccessCapabilities();
}

/// Device-local credentials and session. This is not an online identity service.
class LocalAccessRepository extends AccessRepository {
  LocalAccessRepository({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            mOptions: MacOsOptions(
              accountName: 'org.example.poketmaister',
              usesDataProtectionKeychain: false,
            ),
          );

  final FlutterSecureStorage _storage;
  static const _accountsKey = 'poketmaster.local_accounts.v1';
  static const _sessionKey = 'poketmaster.local_session.v1';
  static const _iterations = 210000;

  Future<Map<String, dynamic>> _accounts() async {
    final value = await _storage.read(key: _accountsKey);
    if (value == null) return {};
    return Map<String, dynamic>.from(jsonDecode(value) as Map);
  }

  String _normalize(String name) => name.trim().toLowerCase();

  Future<List<int>> _derive(String password, List<int> salt) async {
    final key = await Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: _iterations,
      bits: 256,
    ).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
    return key.extractBytes();
  }

  @override
  Future<LocalAccount?> restoreSession() async {
    final id = await _storage.read(key: _sessionKey);
    if (id == null) return null;
    final accounts = await _accounts();
    final record = accounts[id];
    if (record is! Map) {
      await _storage.delete(key: _sessionKey);
      return null;
    }
    return LocalAccount(
      id,
      record['name'] as String,
      record['onboarded'] == true,
    );
  }

  @override
  Future<LocalAccount> createAccount(String name, String password) async {
    final id = _normalize(name);
    if (id.isEmpty ||
        id.runes.length > 32 ||
        RegExp(r'[\x00-\x1f\x7f]').hasMatch(id) ||
        password.length < 8 ||
        password.length > 128) {
      throw AccessFailure.invalidInput;
    }
    final accounts = await _accounts();
    if (accounts.containsKey(id)) throw AccessFailure.usernameTaken;
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final hash = await _derive(password, salt);
    accounts[id] = {
      'name': name.trim(),
      'salt': base64Encode(salt),
      'hash': base64Encode(hash),
      'onboarded': false,
    };
    await _storage.write(key: _accountsKey, value: jsonEncode(accounts));
    await _storage.write(key: _sessionKey, value: id);
    return LocalAccount(id, name.trim(), false);
  }

  Future<LocalAccount> verifyCredentials(String name, String password) async {
    final id = _normalize(name);
    if (id.runes.length > 32 || password.length > 128) {
      throw AccessFailure.invalidCredentials;
    }
    final accounts = await _accounts();
    final record = accounts[id];
    if (record is! Map) throw AccessFailure.invalidCredentials;
    final expected = base64Decode(record['hash'] as String);
    final actual = await _derive(
      password,
      base64Decode(record['salt'] as String),
    );
    var difference = expected.length ^ actual.length;
    for (var i = 0; i < actual.length && i < expected.length; i++) {
      difference |= actual[i] ^ expected[i];
    }
    if (difference != 0) throw AccessFailure.invalidCredentials;
    return LocalAccount(
      id,
      record['name'] as String,
      record['onboarded'] == true,
    );
  }

  @override
  Future<LocalAccount> signIn(String name, String password) async {
    final account = await verifyCredentials(name, password);
    await _storage.write(key: _sessionKey, value: account.id);
    return account;
  }

  @override
  Future<LocalAccount> completeOnboarding(LocalAccount account) async {
    final accounts = await _accounts();
    final record = accounts[account.id];
    if (record is! Map) throw StateError('Account no longer exists');
    record['onboarded'] = true;
    await _storage.write(key: _accountsKey, value: jsonEncode(accounts));
    return LocalAccount(account.id, account.name, true);
  }

  @override
  Future<void> signOut() => _storage.delete(key: _sessionKey);
}

class LocalAccount {
  const LocalAccount(this.id, this.name, this.onboarded);
  final String id;
  final String name;
  final bool onboarded;
}

enum AccessFailure {
  invalidInput,
  usernameTaken,
  invalidCredentials,
  storageError,
}
