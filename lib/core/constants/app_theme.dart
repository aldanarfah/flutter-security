// lib/core/constants/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ── Warna Utama ─────────────────────────────────────────────────────────────
  static const Color primary     = Color(0xFF1A237E); // Biru tua profesional
  static const Color primaryLight = Color(0xFF3949AB);
  static const Color accent      = Color(0xFF00BFA5); // Teal aksen
  static const Color danger      = Color(0xFFE53935);
  static const Color warning     = Color(0xFFF9A825);
  static const Color success     = Color(0xFF43A047);
  static const Color surface     = Color(0xFFF8F9FD);
  static const Color cardColor   = Colors.white;
  static const Color textDark    = Color(0xFF1A1A2E);
  static const Color textGrey    = Color(0xFF6B7280);

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: primary,
      secondary: accent,
      surface: surface,
      error: danger,
    ),
    textTheme: GoogleFonts.nunitoTextTheme().copyWith(
      displayLarge: GoogleFonts.montserrat(
        fontSize: 32, fontWeight: FontWeight.w700, color: textDark,
      ),
      headlineMedium: GoogleFonts.montserrat(
        fontSize: 24, fontWeight: FontWeight.w600, color: textDark,
      ),
      titleLarge: GoogleFonts.montserrat(
        fontSize: 18, fontWeight: FontWeight.w600, color: textDark,
      ),
      bodyLarge: GoogleFonts.nunito(
        fontSize: 16, color: textDark,
      ),
      bodyMedium: GoogleFonts.nunito(
        fontSize: 14, color: textGrey,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: danger),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.montserrat(
          fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.5,
        ),
        elevation: 0,
      ),
    ),
    // PERBAIKAN DI SINI: Menggunakan CardThemeData, bukan CardTheme
    cardTheme: CardThemeData(
      color: cardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFEEEEEE)),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.montserrat(
        fontSize: 18, fontWeight: FontWeight.w700, color: textDark,
      ),
      iconTheme: const IconThemeData(color: textDark),
    ),
    scaffoldBackgroundColor: surface,
  );
}