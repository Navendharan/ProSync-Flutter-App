import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  static TextTheme _createScaledTextTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: GoogleFonts.nunito(
        fontSize: 54,
        fontWeight: FontWeight.bold,
      ),
      displayMedium: GoogleFonts.nunito(
        fontSize: 42,
        fontWeight: FontWeight.bold,
      ),
      displaySmall: GoogleFonts.nunito(
        fontSize: 34,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: GoogleFonts.nunito(
        fontSize: 26,
        fontWeight: FontWeight.bold,
      ),
      headlineSmall: GoogleFonts.nunito(
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: GoogleFonts.montserrat(
        fontSize: 20,
        fontWeight: FontWeight.w500,
      ),
      titleMedium: GoogleFonts.montserrat(
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      titleSmall: GoogleFonts.montserrat(
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: GoogleFonts.montserrat(fontSize: 15),
      bodyMedium: GoogleFonts.montserrat(fontSize: 13),
      bodySmall: GoogleFonts.montserrat(fontSize: 12),
      labelLarge: GoogleFonts.montserrat(
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // --- Light Theme ---
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF673AB7),
    scaffoldBackgroundColor: const Color(0xFFF4F6F8),
    cardColor: Colors.white,
    textTheme: _createScaledTextTheme(
      ThemeData.light().textTheme,
    ).apply(bodyColor: Colors.black87, displayColor: Colors.black),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF673AB7),
      secondary: Color(0xFFD81B60),
      surface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Colors.black87,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF673AB7).withOpacity(0.1),
        foregroundColor: const Color(0xFF673AB7),
        elevation: 2, // Added default elevation
        shadowColor: Colors.black.withOpacity(0.1), // Added subtle shadow
      ),
    ),
  );

  // --- Dark Theme ---
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF8E24AA),
    scaffoldBackgroundColor: const Color(0xFF121212),
    cardColor: const Color(0xFF1E1E1E),
    textTheme: _createScaledTextTheme(
      ThemeData.dark().textTheme,
    ).apply(
      bodyColor: Colors.white.withOpacity(0.9),
      displayColor: Colors.white,
    ),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF8E24AA),
      secondary: Color(0xFFEC407A),
      surface: Color(0xFF1E1E1E),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Colors.white70,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.9),
        foregroundColor: Colors.black,
        elevation: 2, // Added default elevation
        shadowColor: Colors.black.withOpacity(0.2), // Added subtle shadow
      ),
    ),
  );
}
