import 'package:flutter/material.dart';

import '../../widgets/brand/rentloop_brand.dart';

class AppTheme {
  AppTheme._();

  static const _green = brandForest;
  static const _canvas = brandCanvas;

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: _green, surface: _canvas);

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: Typography.material2021().black.apply(
        bodyColor: brandInk,
        displayColor: brandInk,
      ).copyWith(
        headlineSmall: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -.8, height: 1.12),
        titleLarge: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.55),
        titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -.15),
        bodyMedium: const TextStyle(fontSize: 14, height: 1.4),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: brandInk,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(color: brandForest, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -.45),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFE5E5DA)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFFF9F7F0),
        indicatorColor: const Color(0xFFDCE8D9),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
            color: states.contains(WidgetState.selected)
                ? brandForest
                : const Color(0xFF667267),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _green,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brandPine,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: brandForest,
          side: const BorderSide(color: Color(0xFF9AAB96)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFFFFEFB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
        labelStyle: const TextStyle(color: Color(0xFF637268), fontWeight: FontWeight.w600),
        hintStyle: const TextStyle(color: Color(0xFF8A9389)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: Color(0xFFE2E4D9)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: Color(0xFFE2E4D9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: brandPine, width: 1.7),
        ),
      ),
    );
  }
}
