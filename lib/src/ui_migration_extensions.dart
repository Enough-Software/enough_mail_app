import 'package:cupertino_ui/cupertino_ui.dart' as cupertino_ui;
import 'package:cupertino_ui/cupertino_ui.dart' as flutter_cupertino;
import 'package:material_ui/material_ui.dart' as flutter_material;
import 'package:material_ui/material_ui.dart';

/// Extension to convert InputDecoration to material InputDecoration
extension InputDecorationExtension on InputDecoration {
  /// Converts this InputDecoration to a material InputDecoration
  flutter_material.InputDecoration map() => flutter_material.InputDecoration(
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    suffix: suffix,
    labelText: labelText,
    hintText: hintText,
  );
}

extension TimeOfDayExtension1 on TimeOfDay {
  flutter_material.TimeOfDay map() =>
      flutter_material.TimeOfDay(hour: hour, minute: minute);
}

extension TimeOfDayExtension2 on flutter_material.TimeOfDay {
  TimeOfDay map() => TimeOfDay(hour: hour, minute: minute);
}

/// Extension to convert ThemeData to the Flutter material ThemeData expected
/// by `package:adaptive_platform_ui`.
extension ThemeDataExtension on ThemeData {
  /// Converts this [ThemeData] from `package:material_ui` to the equivalent
  /// legacy Flutter material [flutter_material.ThemeData].
  flutter_material.ThemeData map() {
    final colorScheme = this.colorScheme;
    final textTheme = this.textTheme;

    return flutter_material.ThemeData(
      brightness: brightness,
      useMaterial3: useMaterial3,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      colorScheme: flutter_material.ColorScheme(
        brightness: colorScheme.brightness,
        primary: colorScheme.primary,
        onPrimary: colorScheme.onPrimary,
        primaryContainer: colorScheme.primaryContainer,
        onPrimaryContainer: colorScheme.onPrimaryContainer,
        primaryFixed: colorScheme.primaryFixed,
        primaryFixedDim: colorScheme.primaryFixedDim,
        onPrimaryFixed: colorScheme.onPrimaryFixed,
        onPrimaryFixedVariant: colorScheme.onPrimaryFixedVariant,
        secondary: colorScheme.secondary,
        onSecondary: colorScheme.onSecondary,
        secondaryContainer: colorScheme.secondaryContainer,
        onSecondaryContainer: colorScheme.onSecondaryContainer,
        secondaryFixed: colorScheme.secondaryFixed,
        secondaryFixedDim: colorScheme.secondaryFixedDim,
        onSecondaryFixed: colorScheme.onSecondaryFixed,
        onSecondaryFixedVariant: colorScheme.onSecondaryFixedVariant,
        tertiary: colorScheme.tertiary,
        onTertiary: colorScheme.onTertiary,
        tertiaryContainer: colorScheme.tertiaryContainer,
        onTertiaryContainer: colorScheme.onTertiaryContainer,
        tertiaryFixed: colorScheme.tertiaryFixed,
        tertiaryFixedDim: colorScheme.tertiaryFixedDim,
        onTertiaryFixed: colorScheme.onTertiaryFixed,
        onTertiaryFixedVariant: colorScheme.onTertiaryFixedVariant,
        error: colorScheme.error,
        onError: colorScheme.onError,
        errorContainer: colorScheme.errorContainer,
        onErrorContainer: colorScheme.onErrorContainer,
        surface: colorScheme.surface,
        onSurface: colorScheme.onSurface,
        surfaceDim: colorScheme.surfaceDim,
        surfaceBright: colorScheme.surfaceBright,
        surfaceContainerLowest: colorScheme.surfaceContainerLowest,
        surfaceContainerLow: colorScheme.surfaceContainerLow,
        surfaceContainer: colorScheme.surfaceContainer,
        surfaceContainerHigh: colorScheme.surfaceContainerHigh,
        surfaceContainerHighest: colorScheme.surfaceContainerHighest,
        onSurfaceVariant: colorScheme.onSurfaceVariant,
        outline: colorScheme.outline,
        outlineVariant: colorScheme.outlineVariant,
        shadow: colorScheme.shadow,
        scrim: colorScheme.scrim,
        inverseSurface: colorScheme.inverseSurface,
        onInverseSurface: colorScheme.onInverseSurface,
        inversePrimary: colorScheme.inversePrimary,
        surfaceTint: colorScheme.surfaceTint,
      ),
      textTheme: flutter_material.TextTheme(
        displayLarge: textTheme.displayLarge,
        displayMedium: textTheme.displayMedium,
        displaySmall: textTheme.displaySmall,
        headlineLarge: textTheme.headlineLarge,
        headlineMedium: textTheme.headlineMedium,
        headlineSmall: textTheme.headlineSmall,
        titleLarge: textTheme.titleLarge,
        titleMedium: textTheme.titleMedium,
        titleSmall: textTheme.titleSmall,
        bodyLarge: textTheme.bodyLarge,
        bodyMedium: textTheme.bodyMedium,
        bodySmall: textTheme.bodySmall,
        labelLarge: textTheme.labelLarge,
        labelMedium: textTheme.labelMedium,
        labelSmall: textTheme.labelSmall,
      ),
    );
  }
}

/// Extension to convert ThemeMode to the Flutter material ThemeMode expected
/// by `package:adaptive_platform_ui`.
extension ThemeModeExtension on ThemeMode {
  /// Converts this [ThemeMode] from `package:material_ui` to the equivalent
  /// legacy Flutter material [flutter_material.ThemeMode].
  flutter_material.ThemeMode map() => switch (this) {
    ThemeMode.system => flutter_material.ThemeMode.system,
    ThemeMode.light => flutter_material.ThemeMode.light,
    ThemeMode.dark => flutter_material.ThemeMode.dark,
  };
}

/// Extension to convert CupertinoThemeData to the Flutter Cupertino theme data
/// expected by `package:adaptive_platform_ui`.
extension CupertinoThemeDataExtension on cupertino_ui.CupertinoThemeData {
  /// Converts this [CupertinoThemeData] from `package:cupertino_ui` to the
  /// equivalent legacy Flutter Cupertino
  /// [flutter_cupertino.CupertinoThemeData].
  flutter_cupertino.CupertinoThemeData map() {
    final textTheme = this.textTheme;

    return flutter_cupertino.CupertinoThemeData(
      brightness: brightness,
      primaryColor: primaryColor,
      primaryContrastingColor: primaryContrastingColor,
      barBackgroundColor: barBackgroundColor,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      selectionHandleColor: selectionHandleColor,
      applyThemeToAll: applyThemeToAll,
      textTheme: flutter_cupertino.CupertinoTextThemeData(
        primaryColor: primaryColor,
        textStyle: textTheme.textStyle,
        actionTextStyle: textTheme.actionTextStyle,
        actionSmallTextStyle: textTheme.actionSmallTextStyle,
        tabLabelTextStyle: textTheme.tabLabelTextStyle,
        navTitleTextStyle: textTheme.navTitleTextStyle,
        navLargeTitleTextStyle: textTheme.navLargeTitleTextStyle,
        navActionTextStyle: textTheme.navActionTextStyle,
        pickerTextStyle: textTheme.pickerTextStyle,
        dateTimePickerTextStyle: textTheme.dateTimePickerTextStyle,
      ),
    );
  }
}
