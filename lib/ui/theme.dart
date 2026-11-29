// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/personalization.dart';
import 'grade_cell_content.dart';

ThemeData journalTheme(
  Brightness brightness, [
  Personalization preferences = const Personalization(),
]) {
  final dark = brightness == Brightness.dark;
  final classic = preferences.preset == JournalPreset.classic;
  final standardAccent = classic && preferences.accent == null;
  final background = classic
      ? (dark ? const Color(0xff11151C) : const Color(0xffF6F8FC))
      : preferenceColor(
          dark
              ? preferences.preset.darkSurface
              : preferences.preset.lightSurface,
        );
  final seed = ColorScheme.fromSeed(
    seedColor: preferenceColor(preferences.accent ?? preferences.preset.accent),
    brightness: brightness,
    surface: background,
  );
  final colors = seed.copyWith(
    primary: standardAccent
        ? (dark ? const Color(0xff86B6FF) : const Color(0xff245DAD))
        : null,
    onPrimary: standardAccent
        ? (dark ? const Color(0xff11151C) : Colors.white)
        : null,
    surfaceContainerLowest: classic
        ? (dark ? const Color(0xff1B2230) : Colors.white)
        : Color.lerp(seed.surface, seed.primary, dark ? .055 : .012),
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
    outlineVariant: classic
        ? (dark ? const Color(0xff303B4C) : const Color(0xffDCE3ED))
        : Color.lerp(seed.surface, seed.onSurface, dark ? .22 : .25),
    onSurface: classic
        ? (dark ? const Color(0xffF3F5F8) : const Color(0xff182233))
        : null,
    onSurfaceVariant: classic
        ? (dark ? const Color(0xffAAB5C5) : const Color(0xff435466))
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
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: colors.surface,
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(LucideIcons.arrowLeft),
      closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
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
        fontFamily: 'Roboto',
        fontWeight: FontWeight.w600,
        fontSize: 15,
        color: colors.onSurface,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 13,
        color: colors.onSurfaceVariant,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        minimumSize: const Size(48, 48),
        backgroundColor: journalControlFill(colors),
        foregroundColor: journalControlInk(colors),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(shape: shape),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: shape.copyWith(side: outline),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      backgroundColor: colors.surfaceContainerLow,
      selectedColor: colors.primaryContainer,
      side: outline,
      shape: shape,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) &&
                !states.contains(WidgetState.disabled)
            ? Colors.white
            : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) &&
                !states.contains(WidgetState.disabled)
            ? journalControlFill(colors)
            : null,
      ),
    ),
    sliderTheme: SliderThemeData(tickMarkShape: SliderTickMarkShape.noTickMark),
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
      indicatorColor: Colors.transparent,
      height: 60,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.primary
              : colors.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Roboto',
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? colors.primary
              : colors.onSurfaceVariant,
        ),
      ),
    ),
  );
  return theme.copyWith(
    textTheme: theme.textTheme.copyWith(
      bodyMedium: theme.textTheme.bodyMedium?.copyWith(fontSize: 15),
      titleMedium: theme.textTheme.titleMedium?.copyWith(fontSize: 18),
      headlineMedium: theme.textTheme.headlineMedium?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
      ),
      titleLarge: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

Color journalScheduleGreen(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xff75D88C)
    : const Color(0xff237A42);

LinearGradient journalActionGradient(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  final blue = colors.primary == const Color(0xff86B6FF);
  final top = blue ? const Color(0xff4395EF) : colors.primary;
  final bottom = blue
      ? const Color(0xff3382D7)
      : Color.alphaBlend(
          colors.onPrimary.withValues(alpha: .11),
          colors.primary,
        );
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [top, bottom],
  );
}

Color journalActionForeground(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  return colors.primary == const Color(0xff86B6FF)
      ? const Color(0xff061528)
      : colors.onPrimary;
}

Color journalControlFill(ColorScheme colors) =>
    colors.primary == const Color(0xff86B6FF)
    ? const Color(0xff559FF5)
    : colors.primary;

Color journalControlInk(ColorScheme colors) =>
    colors.primary == const Color(0xff86B6FF)
    ? const Color(0xff08182B)
    : colors.onPrimary;

Color journalLessonNumber(ColorScheme colors) =>
    colors.brightness == Brightness.dark
    ? const Color(0xffFFAB72)
    : const Color(0xff9A4716);
