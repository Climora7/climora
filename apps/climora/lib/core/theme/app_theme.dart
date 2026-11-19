import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: CColors.teal,
      brightness: Brightness.light,
    ).copyWith(
      primary: CColors.tealDark,
      onPrimary: Colors.white,
      secondary: CColors.teal,
      surface: Colors.white,
      onSurface: CColors.text,
      error: CColors.danger,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: CColors.cloud,
    );

    final text = GoogleFonts.ibmPlexSansArabicTextTheme(base.textTheme).apply(
      bodyColor: CColors.text,
      displayColor: CColors.navy,
    );

    OutlineInputBorder border(Color c, [double w = 1.5]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );

    return base.copyWith(
      textTheme: text,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        hintStyle: const TextStyle(color: Color(0xFF8A99A5)),
        border: border(CColors.border),
        enabledBorder: border(CColors.border),
        focusedBorder: border(CColors.teal, 2),
        errorBorder: border(CColors.danger),
        focusedErrorBorder: border(CColors.danger, 2),
        errorStyle: const TextStyle(color: CColors.danger, fontSize: 12.5),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: CColors.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
