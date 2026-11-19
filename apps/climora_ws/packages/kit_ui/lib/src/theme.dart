import 'package:flutter/material.dart';
import 'package:kit_ui/src/colors.dart';

abstract final class ClimoraTheme {
  /// اللاتيني والأرقام: Plus Jakarta Sans. العربي: خط بديل (IBM Plex Sans Arabic مقترح).
  /// إن لم تُضَّمن ملفات الخطوط فسيستعمل Flutter خط النظام دون أي خطأ.
  static const latinFont = 'PlusJakartaSans';
  static const arabicFont = 'IBMPlexSansArabic';

  static const double cardRadius = 12;
  static const double fieldRadius = 8;
  static const double minTouch = 48;

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: ClimoraColors.deepNavy,
      onPrimary: Colors.white,
      secondary: ClimoraColors.darkTeal,
      onSecondary: Colors.white,
      tertiary: ClimoraColors.medicalTeal,
      onTertiary: Colors.white,
      error: ClimoraColors.danger,
      onError: Colors.white,
      surface: Colors.white,
      onSurface: ClimoraColors.slateText,
      surfaceContainerLowest: ClimoraColors.cloudWhite,
      secondaryContainer: ClimoraColors.softMint,
      onSecondaryContainer: ClimoraColors.deepNavy,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = _withHeight(
      base.textTheme.apply(
        fontFamily: latinFont,
        bodyColor: ClimoraColors.slateText,
        displayColor: ClimoraColors.deepNavy,
      ),
      1.5, // ارتفاع السطر العربي 1.5 على الأقل
    );

    return base.copyWith(
      scaffoldBackgroundColor: ClimoraColors.cloudWhite,
      textTheme: text,
      primaryTextTheme: text,
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: Color(0x14153B49)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: const BorderSide(color: Color(0x33153B49)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide:
              const BorderSide(color: ClimoraColors.darkTeal, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ClimoraColors.darkTeal,
          foregroundColor: Colors.white,
          minimumSize: const Size(minTouch, minTouch),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ClimoraColors.darkTeal,
          minimumSize: const Size(minTouch, minTouch),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ClimoraColors.darkTeal,
          minimumSize: const Size(minTouch, minTouch),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouch, minTouch),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: ClimoraColors.softMint,
        height: 68,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Colors.white,
        indicatorColor: ClimoraColors.softMint,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0x14153B49),
        space: 1,
      ),
    );
  }

  static TextTheme _withHeight(TextTheme t, double h) {
    TextStyle? s(TextStyle? x) => x?.copyWith(
          height: h,
          fontFamilyFallback: const [arabicFont],
        );
    return t.copyWith(
      displayLarge: s(t.displayLarge),
      displayMedium: s(t.displayMedium),
      displaySmall: s(t.displaySmall),
      headlineLarge: s(t.headlineLarge),
      headlineMedium: s(t.headlineMedium),
      headlineSmall: s(t.headlineSmall),
      titleLarge: s(t.titleLarge),
      titleMedium: s(t.titleMedium),
      titleSmall: s(t.titleSmall),
      bodyLarge: s(t.bodyLarge),
      bodyMedium: s(t.bodyMedium),
      bodySmall: s(t.bodySmall),
      labelLarge: s(t.labelLarge),
      labelMedium: s(t.labelMedium),
      labelSmall: s(t.labelSmall),
    );
  }
}
