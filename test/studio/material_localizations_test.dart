import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/strings.dart';

void main() {
  testWidgets('Material controls use Spanish localization', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...Strings.localizationsDelegates,
        ],
        supportedLocales: Strings.supportedLocales,
        home: Builder(
          builder: (context) =>
              Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cancelar'), findsOneWidget);
  });
}
