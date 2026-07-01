import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const background      = Color(0xFF0A1628);
  static const surface         = Color(0xFF0F1E38);
  static const surfaceElevated = Color(0xFF142240);
  static const card            = Color(0xFF101E35);
  static const cardBorder      = Color(0xFF1E3050);
  static const gold            = Color(0xFFD4AF37);
  static const goldLight       = Color(0xFFF0D060);
  static const quranGreen      = Color(0xFF5A9A6A);
  static const hadithBlue      = Color(0xFF7A90C4);
  static const textPrimary     = Color(0xFFF5EAD6);
  static const textSecondary   = Color(0xFFC4B898);
  static const textMuted       = Color(0xFF8A7D6A);
  static const textDisabled    = Color(0xFF4A4030);
  static const arabicText      = Color(0xFFE8D5A0);
  static const error           = Color(0xFFE08080);
}

TextStyle arabicStyle({double size = 24, Color color = AppColors.arabicText, double height = 2.2}) =>
    TextStyle(fontFamily: 'Scheherazade New', fontSize: size, color: color, height: height, decoration: TextDecoration.none);

TextStyle quranArabicStyle({double size = 24, Color color = const Color.fromARGB(255, 11, 28, 44), double height = 2.2}) => TextStyle(
  fontFamily: 'Scheherazade New',
  fontSize: size,
  color: color,
  height: height,
  decoration: TextDecoration.none,
  fontWeight: FontWeight.w600,
);

TextStyle urduStyle({double size = 18, Color color = AppColors.textPrimary, double height = 2.4}) =>
    TextStyle(fontFamily: 'Noto Nastaliq Urdu', fontSize: size, color: color, height: height, decoration: TextDecoration.none);

class AppTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.gold,
      secondary: AppColors.quranGreen,
      tertiary: AppColors.hadithBlue,
      surface: AppColors.surface,
      onPrimary: AppColors.background,
      onSurface: AppColors.textPrimary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      elevation: 0, centerTitle: true,
      titleTextStyle: GoogleFonts.cinzel(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary, letterSpacing: 2),
      iconTheme: const IconThemeData(color: AppColors.gold),
    ),
    textTheme: TextTheme(
      displayLarge:   GoogleFonts.cinzel(fontSize: 48, color: AppColors.textPrimary),
      headlineLarge:  GoogleFonts.cinzel(fontSize: 26, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
      headlineMedium: GoogleFonts.cinzel(fontSize: 20, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
      headlineSmall:  GoogleFonts.cinzel(fontSize: 16, color: AppColors.textPrimary),
      titleLarge:     GoogleFonts.merriweather(fontSize: 17, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
      titleMedium:    GoogleFonts.merriweather(fontSize: 15, color: AppColors.textPrimary),
      bodyLarge:      GoogleFonts.merriweather(fontSize: 16, color: AppColors.textSecondary, height: 1.9),
      bodyMedium:     GoogleFonts.merriweather(fontSize: 14, color: AppColors.textSecondary, height: 1.8),
      bodySmall:      GoogleFonts.lato(fontSize: 12, color: AppColors.textMuted, letterSpacing: 0.3),
      labelLarge:     GoogleFonts.lato(fontSize: 13, color: AppColors.textSecondary, letterSpacing: 1.5, fontWeight: FontWeight.w700),
      labelSmall:     GoogleFonts.lato(fontSize: 11, color: AppColors.textMuted, letterSpacing: 2, fontWeight: FontWeight.w600),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: AppColors.cardBorder)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: AppColors.surfaceElevated,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.gold, width: 1.5)),
      hintStyle: GoogleFonts.merriweather(color: AppColors.textDisabled, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.cardBorder, thickness: 1),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.gold,
      unselectedItemColor: AppColors.textMuted,
      elevation: 0, type: BottomNavigationBarType.fixed,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.background,
        textStyle: GoogleFonts.lato(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    ),
  );
}
