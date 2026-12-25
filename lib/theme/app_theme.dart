import 'package:flutter/material.dart';

class AppTheme {
  // Palet utama MonDéx
  static const Color primary = Color(0xFF172554);
  static const Color brandAccent = Color(0xFFB91A24);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F9);
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color outline = Color(0xFFE2E8F0);
  static const Color selectedSurface = Color(0xFFEFF0FF);
  static const Color navActivePill = Color(0xFFFDE8E8);

  // Radius
  static const double radiusSearch = 16;
  static const double radiusCard = 20;
  static const double radiusBanner = 24;

  // Font families
  static const String displayFont = 'Wix Madefor Display';
  static const String bodyFont = 'Instrument Sans';
  static const String monoFont = 'Spline Sans Mono';

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: outline,
      primaryContainer: selectedSurface,
      onPrimaryContainer: primary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      fontFamily: displayFont,
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          fontFamily: displayFont,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: displayFont,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: displayFont,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: bodyFont,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: textPrimary,
        ),
        bodySmall: TextStyle(
          fontFamily: bodyFont,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: textSecondary,
        ),
        labelLarge: TextStyle(
          fontFamily: bodyFont,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        labelMedium: TextStyle(
          fontFamily: bodyFont,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: const BorderSide(color: outline),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusCard),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: const TextStyle(
          fontFamily: bodyFont,
          fontSize: 14,
          color: textSecondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSearch),
          borderSide: const BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSearch),
          borderSide: const BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSearch),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: navActivePill,
        indicatorShape: const StadiumBorder(),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? brandAccent : textSecondary,
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: bodyFont,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? brandAccent : textSecondary,
          );
        }),
      ),
    );
  }
}

/// Palet status jawaban di Quiz Gameplay.
class AppQuizColors {
  static const Color correctBg = Color(0xFFDCFCE7);
  static const Color correctBorder = Color(0xFF22C55E);
  static const Color correctText = Color(0xFF0B1C30);

  static const Color wrongBg = Color(0xFFFFEDEA);
  static const Color wrongBorder = Color(0xFFEF4444);
  static const Color wrongText = Color(0xFFB91A24);

  static const Color defaultBg = Color(0xFFFFFFFF);
  static const Color defaultBorder = Color(0xFFE2E8F0);
  static const Color defaultText = Color(0xFF1E293B);
}

/// Palet warna tipe Pokémon (terpisah dari warna utama tema).
class AppTypeColors {
  static const Map<String, Color> colors = {
    'Fire': Color(0xFFF08030),
    'Water': Color(0xFF6890F0),
    'Grass': Color(0xFF78C850),
    'Electric': Color(0xFFF8D030),
    'Psychic': Color(0xFFF85888),
    'Ice': Color(0xFF98D8D8),
    'Dragon': Color(0xFF7038F8),
    'Dark': Color(0xFF705848),
    'Fairy': Color(0xFFEE99AC),
    'Normal': Color(0xFFA8A878),
  };

  static Color labelColor(String type) {
    if (type == 'Dragon' || type == 'Dark') {
      return Colors.white;
    }
    return AppTheme.textPrimary;
  }
}
