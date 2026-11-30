import 'package:poketmaister/data/access/local_access_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

void main() {
  test('accounts, onboarding and session persist per user', () async {
    final values = <String, String>{};
    final storage = _Storage();
    when(() => storage.read(key: any(named: 'key'))).thenAnswer(
      (invocation) async => values[invocation.namedArguments[#key] as String],
    );
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      values[invocation.namedArguments[#key] as String] =
          invocation.namedArguments[#value] as String;
    });
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((
      invocation,
    ) async {
      values.remove(invocation.namedArguments[#key]);
    });
    final repo = LocalAccessRepository(storage: storage);
    final first = await repo.createAccount('Ada', 'long-password');
    expect(first.onboarded, isFalse);
    expect(values.values.join(), isNot(contains('long-password')));
    await repo.completeOnboarding(first);
    await repo.signOut();
    expect(await repo.restoreSession(), isNull);
    await expectLater(
      repo.signIn('ada', 'wrong-password'),
      throwsA(AccessFailure.invalidCredentials),
    );
    final verified = await repo.verifyCredentials(' ADA ', 'long-password');
    expect(verified.onboarded, isTrue);
    expect(await repo.restoreSession(), isNull);
    final returning = await repo.signIn(' ADA ', 'long-password');
    expect(returning.onboarded, isTrue);
    expect((await repo.restoreSession())?.name, 'Ada');
    await expectLater(
      repo.createAccount('ada', 'long-password'),
      throwsA(AccessFailure.usernameTaken),
    );
    await repo.signOut();
    final second = await repo.createAccount('Grace', 'another-password');
    expect(second.onboarded, isFalse);
  }, timeout: const Timeout(Duration(seconds: 30)));
}
