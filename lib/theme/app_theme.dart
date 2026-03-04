import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AnxietyReliefTheme {
  
  // Theme Names
  static const String calmBlue = 'Calm Blue';
  static const String meadowGreen = 'Meadow Green';
  static const String softLavander = 'Soft Lavander';
  static const String warmSand = 'Warm Sand';

  static Map<String, ThemeData> getThemes(bool isDark) {
    return {
      calmBlue: _buildTheme(
        isDark: isDark,
        primary: const Color(0xFF6495ED), 
        secondary: const Color(0xFFA6E3E9),
        backgroundLight: const Color(0xFFF0F8FF),
        backgroundDark: const Color(0xFF1A1F2C), 
        surfaceLight: Colors.white,
        surfaceDark: const Color(0xFF252A36),
      ),
      meadowGreen: _buildTheme(
        isDark: isDark,
        primary: const Color(0xFF88D8B0),
        secondary: const Color(0xFFFFCCAC),
        backgroundLight: const Color(0xFFF9FFF9),
        backgroundDark: const Color(0xFF1E2C22), 
        surfaceLight: Colors.white,
        surfaceDark: const Color(0xFF28382d),
      ),
      softLavander: _buildTheme(
        isDark: isDark,
        primary: const Color(0xFFB39BC8),
        secondary: const Color(0xFFF0E6EF),
        backgroundLight: const Color(0xFFFDFAFE),
        backgroundDark: const Color(0xFF2D2335), 
        surfaceLight: Colors.white,
        surfaceDark: const Color(0xFF382e40),
      ),
      warmSand: _buildTheme(
        isDark: isDark,
        primary: const Color(0xFFFFDAB9),
        secondary: const Color(0xFFFFB7B2),
        backgroundLight: const Color(0xFFFFFDF5),
        backgroundDark: const Color(0xFF2C241E), 
        surfaceLight: Colors.white,
        surfaceDark: const Color(0xFF382e28),
      ),
    };
  }

  static ThemeData _buildTheme({
    required bool isDark,
    required Color primary,
    required Color secondary,
    required Color backgroundLight,
    required Color backgroundDark,
    required Color surfaceLight,
    required Color surfaceDark,
  }) {
    final background = isDark ? backgroundDark : backgroundLight;
    final surface = isDark ? surfaceDark : surfaceLight;
    final textColor = isDark ? Colors.white : const Color(0xFF2D3142);
    final cardColor = isDark ? const Color(0xFF2C3040) : Colors.white;

    return ThemeData(
      useMaterial3: true,
      
      // Color Scheme
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primary,
        secondary: secondary,
        surface: surface,
        background: background,
        onSurface: textColor,
        onBackground: textColor,
      ),

      scaffoldBackgroundColor: background,
      cardColor: cardColor,
      canvasColor: surface, // For bottom sheets
      
      // Text Theme
      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),

      // App Bar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
        iconTheme: IconThemeData(color: textColor),
      ),

      // Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF3A4050) : const Color(0xFFF7F7F7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        hintStyle: TextStyle(
          color: textColor.withOpacity(0.5),
          fontWeight: FontWeight.w400,
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: isDark ? Colors.black87 : Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),

      // Icons
      iconTheme: IconThemeData(
        color: textColor,
      ),
      
      // Dialogs (Commented out to avoid type errors on some Flutter versions)
      /*
      dialogTheme: DialogTheme(
        backgroundColor: surface,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
      */
    );
  }
}
