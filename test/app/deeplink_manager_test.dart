import 'package:flutter_test/flutter_test.dart';
import 'package:poketmaister/app/navigation/deeplink_manager.dart';

void main() {
  test('a pending app link survives inspection and is consumed once', () async {
    final links = DeepLinkManager(uriScheme: 'fixture');
    addTearDown(links.dispose);
    expect(links.getCurrentDeeplink(consume: false), isNull);

    await links.handleDeepLink(Uri.parse('fixture://lesson/2?topic=math'));
    const path = '/lesson/2?topic=math';
    expect(links.getCurrentDeeplink(consume: false), path);
    expect(links.getCurrentDeeplink(consume: true), path);
    expect(links.getCurrentDeeplink(consume: true), isNull);
  });
}
