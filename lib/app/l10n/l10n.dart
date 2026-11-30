import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';
import 'package:poketmaister/app/l10n/strings.dart';

export 'package:poketmaister/app/l10n/strings.dart';

extension StringsX on BuildContext {
  Strings get l10n => Strings.of(this)!;
}

// Pass to `@Preview(localizations: previewLocalizations)` so widgets that read
// `context.l10n` work inside a widget preview.
PreviewLocalizationsData previewLocalizations() =>
    const PreviewLocalizationsData(
      localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...Strings.localizationsDelegates],
      supportedLocales: Strings.supportedLocales,
    );
