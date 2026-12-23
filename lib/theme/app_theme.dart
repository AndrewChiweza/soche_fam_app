import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ------------------ CORE PALETTE (SINGLE SOURCE OF TRUTH) ------------------
  static const Color moss = Color(0xFF2E6B4E); // Primary brand green
  static const Color mossDark = Color(0xFF1F4D37); // Deep forest green
  static const Color mint = Color(0xFFF1F1EF); // Soft mint tint / badges
  static const Color coral = Color(0xFFF26B4D); // Destructive / alerts / badges
  static const Color sun = Color(0xFFF5C451); // Warm gold accent / highlights
  static const Color ink = Color(0xFF15181E); // Primary dark ink

  // Backward-compatible aliases for existing screens
  static const Color primaryGreen = moss;
  static const Color secondaryGreen = sun;

  // ------------------ SURFACES & NEUTRALS ------------------
  static final Color lightBackground = AppTheme.mint.withValues(
    alpha: 0.55,
  ); // Warm off-white canvas
  static const Color lightCard = mint; // Crisp white cards
  static const Color darkBackground = Color(
    0xFF101317,
  ); // Deep ink-charcoal canvas
  static const Color darkCard = Color(0xFF191D24); // Elevated dark surface

  static const Color lightTextPrimary = ink;
  static const Color lightTextSecondary = Color(0xFF5A606B);
  static const Color darkTextPrimary = mint;
  static const Color darkTextSecondary = Color(0xFFA0A7B4);

  // ------------------ SPACING & RADIUS TOKENS ------------------
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space24 = 24.0;

  static const double radiusSmall = 10.0;
  static const double radiusMedium = 14.0;
  static const double radiusLarge = 20.0;
  static const double radiusPill = 999.0;

  // ------------------ TYPOGRAPHY (INTER) ------------------
  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      // Display 34 / 800
      displaySmall: GoogleFonts.nunito(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        color: primary,
      ),
      // Screen Headlines
      headlineMedium: GoogleFonts.nunito(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: primary,
      ),
      // Title 17 / 700
      titleMedium: GoogleFonts.nunito(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: primary,
      ),
      // Body 15 / 500
      bodyMedium: GoogleFonts.nunito(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: primary,
      ),
      // Caption 13 / 500
      bodySmall: GoogleFonts.nunito(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: secondary,
      ),
    );
  }

  // ---------------- LIGHT THEME ----------------
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: moss,
    scaffoldBackgroundColor: lightBackground,
    cardColor: lightCard,
    dividerColor: ink.withValues(alpha: 0.08),
    textTheme: _buildTextTheme(lightTextPrimary, lightTextSecondary),
    appBarTheme: AppBarTheme(
      backgroundColor: lightBackground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      iconTheme: const IconThemeData(color: ink),
      titleTextStyle: GoogleFonts.inter(
        color: ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: lightCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusLarge),
        side: BorderSide(color: ink.withValues(alpha: 0.06)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: moss,
        foregroundColor: mint,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusPill),
        ),
        textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: mint,
      labelStyle: GoogleFonts.inter(
        color: mossDark,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusPill),
      ),
    ),
    colorScheme: const ColorScheme.light(
      primary: moss,
      onPrimary: Colors.white,
      primaryContainer: mint,
      onPrimaryContainer: mossDark,
      secondary: sun,
      onSecondary: ink,
      error: coral,
      onError: Colors.white,
      surface: lightCard,
      onSurface: ink,
    ),
  );

  // ---------------- DARK THEME ----------------
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: moss,
    scaffoldBackgroundColor: darkBackground,
    cardColor: darkCard,
    dividerColor: Colors.white.withValues(alpha: 0.08),
    textTheme: _buildTextTheme(darkTextPrimary, darkTextSecondary),
    appBarTheme: AppBarTheme(
      backgroundColor: darkBackground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      iconTheme: const IconThemeData(color: darkTextPrimary),
      titleTextStyle: GoogleFonts.inter(
        color: darkTextPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: darkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusLarge),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: moss,
        foregroundColor: mint,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusPill),
        ),
        textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: mossDark,
      labelStyle: GoogleFonts.inter(
        color: mint,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusPill),
      ),
    ),
    colorScheme: const ColorScheme.dark(
      primary: moss,
      onPrimary: mint,
      primaryContainer: mossDark,
      onPrimaryContainer: mint,
      secondary: sun,
      onSecondary: ink,
      error: coral,
      onError: mint,
      surface: darkCard,
      onSurface: darkTextPrimary,
    ),
  );
}
