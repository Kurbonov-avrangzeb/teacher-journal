// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/personalization.dart';
import 'grade_cell_content.dart';

ThemeData journalTheme(
  Brightness brightness, [
  Personalization preferences = const Personalization(),
]) {
  final dark = brightness == Brightness.dark;
  final seed = ColorScheme.fromSeed(
    seedColor: preferenceColor(preferences.accent ?? preferences.preset.accent),
    brightness: brightness,
    surface: preferenceColor(
      dark ? preferences.preset.darkSurface : preferences.preset.lightSurface,
    ),
  );
  final classic = preferences.preset == JournalPreset.classic;
  final colors = seed.copyWith(
    surfaceContainerLowest: Color.lerp(
      seed.surface,
      seed.primary,
      dark ? .055 : .012,
    ),
    surfaceContainerLow: Color.lerp(
      seed.surface,
      seed.primary,
      dark ? .08 : .025,
    ),
    surfaceContainer: Color.lerp(
      seed.surface,
      seed.primary,
      dark ? .111 : .055,
    ),
    surfaceContainerHigh: Color.lerp(
      seed.surface,
      seed.primary,
      dark ? .14 : .085,
    ),
    surfaceContainerHighest: Color.lerp(
      seed.surface,
      seed.primary,
      dark ? .18 : .13,
    ),
    outlineVariant: Color.lerp(seed.surface, seed.onSurface, dark ? .22 : .25),
    onSurface: classic
        ? (dark ? const Color(0xffEDF3FA) : const Color(0xff192534))
        : null,
    onSurfaceVariant: classic
        ? (dark ? const Color(0xffB3C0CE) : const Color(0xff435466))
        : null,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(11));
  final outline = BorderSide(color: colors.outlineVariant);
  OutlineInputBorder fieldBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(11),
    borderSide: BorderSide(color: color),
  );
  final theme = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      border: fieldBorder(colors.outlineVariant),
      enabledBorder: fieldBorder(colors.outlineVariant),
      focusedBorder: fieldBorder(colors.primary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    dividerColor: colors.outlineVariant,
    listTileTheme: ListTileThemeData(
      minTileHeight: 52,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13),
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 15,
        color: colors.onSurface,
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 13,
        color: colors.onSurfaceVariant,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        minimumSize: const Size(48, 48),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: shape,
        minimumSize: const Size(48, 48),
        side: outline,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainer,
      shape: shape,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainerLow,
      indicatorColor: colors.primaryContainer,
      height: 66,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.primary
              : colors.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    ),
  );
  return theme.copyWith(
    textTheme: theme.textTheme.copyWith(
      headlineMedium: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
      ),
      titleLarge: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
