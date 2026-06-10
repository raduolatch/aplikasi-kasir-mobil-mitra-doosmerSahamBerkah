import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFF0F1117);
  static const bg2 = Color(0xFF161B27);
  static const surface = Color(0xFF1E2535);
  static const surface2 = Color(0xFF252D40);
  static const surface3 = Color(0xFF2D3650);

  static const border = Color(0xFF2E3A52);
  static const border2 = Color(0xFF3D4F6E);

  static const text = Color(0xFFE8EDF5);
  static const text2 = Color(0xFF8FA0BF);
  static const text3 = Color(0xFF5A6E8A);

  static const accent = Color(0xFF3B82F6);
  static const accentBg = Color(0x1F3B82F6);
  static const accentB = Color(0x4D3B82F6);

  static const green = Color(0xFF10B981);
  static const greenBg = Color(0x1F10B981);
  static const greenB = Color(0x4D10B981);

  static const red = Color(0xFFEF4444);
  static const redBg = Color(0x1FEF4444);
  static const redB = Color(0x4DEF4444);

  static const amber = Color(0xFFF59E0B);
  static const amberBg = Color(0x1FF59E0B);
  static const amberB = Color(0x4DF59E0B);

  static const cyan = Color(0xFF06B6D4);
  static const cyanBg = Color(0x1F06B6D4);
  static const cyanB = Color(0x4D06B6D4);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          secondary: AppColors.cyan,
          surface: AppColors.surface,
          error: AppColors.red,
        ),
        textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme).copyWith(
          bodySmall: GoogleFonts.dmSans(fontSize: 11, color: AppColors.text3),
          bodyMedium: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text),
          bodyLarge: GoogleFonts.dmSans(fontSize: 15, color: AppColors.text),
          labelSmall: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.text2),
          labelMedium: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text),
          titleSmall: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w700),
          titleMedium: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w700),
          titleLarge: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.bg2,
          foregroundColor: AppColors.text,
          elevation: 0,
          titleTextStyle: GoogleFonts.dmSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface2,
          contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
          ),
          hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text3),
          isDense: true,
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.border,
          thickness: 1,
          space: 0,
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
          margin: EdgeInsets.zero,
        ),
      );

  static TextStyle mono({
    double size = 12,
    Color color = AppColors.text,
    FontWeight weight = FontWeight.w400,
  }) {
    return GoogleFonts.spaceMono(fontSize: size, color: color, fontWeight: weight);
  }
}

class TagVariant {
  final Color bg;
  final Color textColor;
  final Color border;

  const TagVariant({required this.bg, required this.textColor, required this.border});

  static const green = TagVariant(bg: AppColors.greenBg, textColor: AppColors.green, border: AppColors.greenB);
  static const red = TagVariant(bg: AppColors.redBg, textColor: AppColors.red, border: AppColors.redB);
  static const blue = TagVariant(bg: AppColors.accentBg, textColor: AppColors.accent, border: AppColors.accentB);
  static const amber = TagVariant(bg: AppColors.amberBg, textColor: AppColors.amber, border: AppColors.amberB);
  static const cyan = TagVariant(bg: AppColors.cyanBg, textColor: AppColors.cyan, border: AppColors.cyanB);
  static const neutral = TagVariant(bg: AppColors.surface2, textColor: AppColors.text2, border: AppColors.border);
}
