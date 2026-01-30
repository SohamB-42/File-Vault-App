import 'package:flutter/material.dart';

class AppTheme {
  // Premium "Cosmic Glass" Palette
  static const Color background = Color(0xFF0F0F1E); // Deepest indigo/black
  static const Color surface = Color(0xFF1E1E2E);    // Fallback card bg
  static const Color accent = Color(0xFF6C63FF);     // Electric Violet
  static const Color accentSecondary = Color(0xFF00D4FF); // Cyan
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3C6);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: accent,
      // Define a gradient-ready color scheme
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accentSecondary,
        surface: surface,
      ),
      
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent, // For glass effect (handled in UI) or keep opaque if needed
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          fontFamily: 'Roboto', 
          letterSpacing: -0.5,
          color: textPrimary,
        ),
      ),

      cardTheme: CardThemeData(
        color: surface.withOpacity(0.5), // Semi-transparent default
        elevation: 0, // Glass usually flat with border/shadow
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
        ),
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32, 
          fontWeight: FontWeight.bold, 
          color: textPrimary,
          letterSpacing: -1.0,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          color: textSecondary,
          height: 1.5,
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 8,
        splashColor: accentSecondary,
      ),
      
      dividerColor: Colors.white10,
      
      // Input fields styling
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1A1A2E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accent, width: 2),
        ),
        hintStyle: TextStyle(color: textSecondary.withOpacity(0.5)),
        prefixIconColor: textSecondary,
      ),
    );
  }
}
