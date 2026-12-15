// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';

import '../widgets/lanna_menu.dart';
import 'tokens.dart';

abstract final class LannaColors {
  static const Color bg = Color(0xFF0D0D10);
  static const Color surface = Color(0xFF17161B);
  static const Color surfaceHigh = Color(0xFF1C1B21);
  static const Color surfaceActive = Color(0xFF26242C);
  static const Color border = Color(0xFF2A2831);
  static const Color borderSubtle = Color(0xFF211F27);

  static const Color text = Color(0xFFE9E4DA);
  static const Color textStrong = Color(0xFFF4EFE5);
  static const Color textMuted = Color(0xFF9A9488);

  static const Color accent = Color(0xFFD9756A);
  static const Color accentStrong = Color(0xFFE8968D);
  static const Color accentTint = Color(0x22D9756A);

  static const Color success = Color(0xFF6FAE86);
  static const Color warning = Color(0xFFD9A441);
  static const Color danger = Color(0xFFE5686B);

  static const Color shadow = Color(0xFF000000);
  static const Color onCover = Color(0xFFF0E6DF);
  static const Color coverEdge = Color(0x14FFFFFF);
  static const Color switchThumbOn = Color(0xFFFFFFFF);
  static const Color switchThumbOff = Color(0xFF6D6A63);
  static const Color calendarEmpty = Color(0xFF222027);
  static const Color chartRest = Color(0xFF34313B);
  static const Color chartMet = Color(0xFF8B8579);
  static const Color brokenImage = Color(0x61FFFFFF);
  static const Color pdfSelection = Color(0x552F6FE0);
}

abstract final class AppFonts {
  static const String ui = 'Manrope';

  static const String serif = 'Newsreader';
}

abstract final class AppTheme {
  static TextStyle reading({
    double? fontSize,
    double? height,
    FontWeight? fontWeight,
    Color? color,
  }) => TextStyle(
    fontFamily: AppFonts.serif,
    fontSize: fontSize,
    height: height,
    fontWeight: fontWeight,
    color: color,
  );

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: LannaColors.accent,
      onPrimary: LannaColors.surface,
      secondary: LannaColors.accentStrong,
      onSecondary: LannaColors.surface,
      surface: LannaColors.surface,
      onSurface: LannaColors.text,
      surfaceContainerLowest: LannaColors.bg,
      surfaceContainerLow: LannaColors.surface,
      surfaceContainer: LannaColors.surfaceHigh,
      surfaceContainerHigh: LannaColors.surfaceHigh,
      surfaceContainerHighest: LannaColors.surfaceActive,
      onSurfaceVariant: LannaColors.textMuted,
      outline: LannaColors.border,
      outlineVariant: LannaColors.borderSubtle,
      error: LannaColors.danger,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: AppFonts.ui,
      scaffoldBackgroundColor: LannaColors.bg,
    );

    return base.copyWith(
      textTheme: _serifHeadlines(base.textTheme),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: LannaColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      popupMenuTheme: lannaPopupMenuTheme,
      dividerTheme: const DividerThemeData(
        color: LannaColors.border,
        thickness: 1,
        space: 1,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: LannaColors.surfaceHigh,
        indicatorColor: LannaColors.surfaceActive,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 62,
        backgroundColor: LannaColors.surfaceHigh,
        indicatorColor: LannaColors.surfaceActive,
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? LannaColors.accent
                : LannaColors.textMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.all(
          LannaType.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: LannaColors.text,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LannaColors.accent,
          foregroundColor: LannaColors.surface,
          textStyle: const TextStyle(
            fontFamily: AppFonts.ui,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(seedColor: LannaColors.accent),
      fontFamily: AppFonts.ui,
    );
    return base.copyWith(textTheme: _serifHeadlines(base.textTheme));
  }

  static TextTheme _serifHeadlines(TextTheme base) => base.copyWith(
    displayLarge: base.displayLarge?.copyWith(fontFamily: AppFonts.serif),
    displayMedium: base.displayMedium?.copyWith(fontFamily: AppFonts.serif),
    displaySmall: base.displaySmall?.copyWith(fontFamily: AppFonts.serif),
    headlineMedium: base.headlineMedium?.copyWith(
      fontFamily: AppFonts.serif,
      fontWeight: FontWeight.w600,
    ),
    headlineSmall: base.headlineSmall?.copyWith(
      fontFamily: AppFonts.serif,
      fontWeight: FontWeight.w600,
    ),
    titleLarge: base.titleLarge?.copyWith(
      fontFamily: AppFonts.serif,
      fontWeight: FontWeight.w600,
    ),
  );
}
