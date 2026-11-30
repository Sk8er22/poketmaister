import 'package:poketmaister/app/config/constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test("apiKey is empty without NEWS_API_KEY", () {
    expect(Constants.apiKey, isEmpty);
  });
}
