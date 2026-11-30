import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:poketmaister/presentation/shared/design_system/theme/app_colors.dart';
import 'package:poketmaister/presentation/shared/design_system/theme/app_text_styles.dart';
import 'package:poketmaister/presentation/shared/design_system/theme/app_theme.dart';
import 'package:poketmaister/presentation/shared/design_system/theme/dimens.dart';

abstract class ThemeFactory {
  const ThemeFactory._();

  static SystemUiOverlayStyle lightSystemUIOverlayStyle =
      SystemUiOverlayStyle.dark.copyWith(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    systemStatusBarContrastEnforced: false,
  );
  static SystemUiOverlayStyle darkSystemUIOverlayStyle =
      SystemUiOverlayStyle.light.copyWith(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
    systemStatusBarContrastEnforced: false,
  );

  static ThemeData lightTheme() {
    const defaultTextColor = AppColors.black;

    // Basic Config
    final base = ThemeData.light().copyWith(
      disabledColor: AppColors.disabled,
      colorScheme: const ColorScheme(
        primary: AppColors.yellow,
        secondary: AppColors.accent,
        surface: AppColors.white,
        error: AppColors.error,
        onPrimary: AppColors.white,
        onSecondary: AppColors.black,
        onSurface: AppColors.black,
        onError: AppColors.white,
        brightness: Brightness.light,
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge(textColor: defaultTextColor),
        displayMedium: AppTextStyles.displayMedium(textColor: defaultTextColor),
        displaySmall: AppTextStyles.displaySmall(textColor: defaultTextColor),
        bodyLarge: AppTextStyles.bodyLarge(textColor: defaultTextColor),
        bodyMedium: AppTextStyles.bodyMedium(textColor: defaultTextColor),
        labelSmall: AppTextStyles.labelSmall(textColor: defaultTextColor),
        titleMedium: AppTextStyles.titleMedium(textColor: defaultTextColor),
      ),
    );

    // Other Configs
    return base.copyWith(
      brightness: base.colorScheme.brightness,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textSelectionTheme: base.textSelectionTheme.copyWith(
        cursorColor: base.colorScheme.secondary,
        selectionColor: base.colorScheme.secondary,
        selectionHandleColor: base.colorScheme.secondary,
      ),
      splashFactory: NoSplash.splashFactory,
      primaryColor: base.colorScheme.primary,
      primaryColorLight: base.colorScheme.primary,
      primaryColorDark: base.colorScheme.primary,
      scaffoldBackgroundColor: base.colorScheme.surface,
      appBarTheme: base.appBarTheme.copyWith(
        centerTitle: true,
        elevation: Dimens.zero,
        systemOverlayStyle: lightSystemUIOverlayStyle,
        iconTheme: base.iconTheme.copyWith(
          color: base.colorScheme.onSurface,
        ),
        actionsIconTheme: base.iconTheme.copyWith(
          color: base.colorScheme.onSurface,
        ),
        backgroundColor: base.colorScheme.surface,
        titleTextStyle: base.textTheme.displayMedium,
      ),
      dividerColor: base.disabledColor,
      snackBarTheme: base.snackBarTheme.copyWith(
        elevation: Dimens.zero,
        shape: const BeveledRectangleBorder(),
      ),
      inputDecorationTheme: AppTheme.inputDecorationTheme(
        base.inputDecorationTheme,
        floatingLabelStyle: base.textTheme.labelSmall,
        labelStyle: base.textTheme.bodyLarge,
        errorStyle: base.textTheme.labelSmall,
        errorColor: base.colorScheme.error,
        borderColor: base.colorScheme.onSurface,
        iconColor: base.colorScheme.surface,
      ),
      buttonTheme: AppTheme.buttonTheme(
        base.buttonTheme,
        borderColor: base.colorScheme.onSurface,
      ),
    );
  }

  static ThemeData darkTheme() {
    const defaultTextColor = AppColors.white;

    // Basic Config
    final base = ThemeData.dark().copyWith(
      disabledColor: AppColors.disabled,
      colorScheme: const ColorScheme(
        primary: AppColors.yellow,
        secondary: AppColors.accent,
        surface: AppColors.black,
        error: AppColors.error,
        onPrimary: AppColors.white,
        onSecondary: AppColors.black,
        onSurface: AppColors.white,
        onError: AppColors.white,
        brightness: Brightness.dark,
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge(textColor: defaultTextColor),
        displayMedium: AppTextStyles.displayMedium(textColor: defaultTextColor),
        displaySmall: AppTextStyles.displaySmall(textColor: defaultTextColor),
        bodyLarge: AppTextStyles.bodyLarge(textColor: defaultTextColor),
        bodyMedium: AppTextStyles.bodyMedium(textColor: defaultTextColor),
        labelSmall: AppTextStyles.labelSmall(textColor: defaultTextColor),
        titleMedium: AppTextStyles.titleMedium(textColor: defaultTextColor),
      ),
    );

    // Other Configs
    return base.copyWith(
      brightness: base.colorScheme.brightness,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textSelectionTheme: base.textSelectionTheme.copyWith(
        cursorColor: base.colorScheme.secondary,
        selectionColor: base.colorScheme.secondary,
        selectionHandleColor: base.colorScheme.secondary,
      ),
      splashFactory: NoSplash.splashFactory,
      primaryColor: base.colorScheme.primary,
      primaryColorLight: base.colorScheme.primary,
      primaryColorDark: base.colorScheme.primary,
      scaffoldBackgroundColor: base.colorScheme.surface,
      appBarTheme: base.appBarTheme.copyWith(
        centerTitle: true,
        elevation: Dimens.zero,
        systemOverlayStyle: darkSystemUIOverlayStyle,
        iconTheme: base.iconTheme.copyWith(
          color: base.colorScheme.onSurface,
        ),
        actionsIconTheme: base.iconTheme.copyWith(
          color: base.colorScheme.onSurface,
        ),
        backgroundColor: base.colorScheme.surface,
        titleTextStyle: base.textTheme.displayMedium,
      ),
      dividerColor: base.disabledColor,
      snackBarTheme: base.snackBarTheme.copyWith(
        elevation: Dimens.zero,
        shape: const BeveledRectangleBorder(),
      ),
      inputDecorationTheme: AppTheme.inputDecorationTheme(
        base.inputDecorationTheme,
        floatingLabelStyle: base.textTheme.labelSmall,
        labelStyle: base.textTheme.bodyLarge,
        errorStyle: base.textTheme.labelSmall,
        errorColor: base.colorScheme.error,
        borderColor: base.colorScheme.onSurface,
        iconColor: base.colorScheme.surface,
      ),
      buttonTheme: AppTheme.buttonTheme(
        base.buttonTheme,
        borderColor: base.colorScheme.onSurface,
      ),
    );
  }
}

// Pass to `@Preview(theme: previewTheme)` so a widget preview uses the app
// theme and follows the previewer's light/dark toggle. It is a top-level
// function because the Flutter 3.50 previewer cannot reference static methods
// such as `ThemeFactory.previewTheme` from an annotation.
PreviewThemeData previewTheme() => const _AppPreviewTheme();

final class _AppPreviewTheme extends PreviewThemeData {
  const _AppPreviewTheme();

  @override
  Widget apply(BuildContext context, Widget child) {
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final theme = isDark ? ThemeFactory.darkTheme() : ThemeFactory.lightTheme();
    // Paint the app background, as a Scaffold would, so the preview does not
    // show through the previewer's own colors.
    return Theme(
      data: theme,
      child: Material(color: theme.scaffoldBackgroundColor, child: child),
    );
  }
}
