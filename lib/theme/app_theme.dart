import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Color System
  static const Color primary = Color(0xFF705D00);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFF3D03E);
  static const Color onPrimaryContainer = Color(0xFF6B5900);
  static const Color primaryFixed = Color(0xFFFFE170);
  static const Color primaryFixedDim = Color(0xFFE6C432);
  static const Color onPrimaryFixed = Color(0xFF221B00);
  static const Color onPrimaryFixedVariant = Color(0xFF544600);

  static const Color secondary = Color(0xFF7B5455);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFECBCB);
  static const Color onSecondaryContainer = Color(0xFF7A5354);
  static const Color secondaryFixed = Color(0xFFFFDAD9);
  static const Color secondaryFixedDim = Color(0xFFECBABA);
  static const Color onSecondaryFixed = Color(0xFF2F1314);
  static const Color onSecondaryFixedVariant = Color(0xFF613D3E);

  static const Color tertiary = Color(0xFF5E5E5E);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFD2D2D2);
  static const Color onTertiaryContainer = Color(0xFF5A5A5A);
  static const Color tertiaryFixed = Color(0xFFE2E2E2);
  static const Color tertiaryFixedDim = Color(0xFFC6C6C6);
  static const Color onTertiaryFixed = Color(0xFF1B1B1B);
  static const Color onTertiaryFixedVariant = Color(0xFF474747);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color surface = Color(0xFFF9F9F9);
  static const Color onSurface = Color(0xFF1A1C1C);
  static const Color surfaceVariant = Color(0xFFE2E2E2);
  static const Color onSurfaceVariant = Color(0xFF4C4634);
  static const Color surfaceBright = Color(0xFFF9F9F9);
  static const Color surfaceDim = Color(0xFFDADADA);
  static const Color surfaceContainer = Color(0xFFEEEEEE);
  static const Color surfaceContainerLow = Color(0xFFF3F3F4);
  static const Color surfaceContainerHigh = Color(0xFFE8E8E8);
  static const Color surfaceContainerHighest = Color(0xFFE2E2E2);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceTint = Color(0xFF705D00);

  static const Color background = Color(0xFFF9F9F9);
  static const Color onBackground = Color(0xFF1A1C1C);

  static const Color outline = Color(0xFF7E7762);
  static const Color outlineVariant = Color(0xFFCFC6AE);

  static const Color inverseSurface = Color(0xFF2F3131);
  static const Color inverseOnSurface = Color(0xFFF0F1F1);
  static const Color inversePrimary = Color(0xFFE6C432);

  // Typography
  static TextStyle get displayLg => GoogleFonts.bodoniModa(
    fontSize: 48,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.96,
    height: 56 / 48,
  );

  static TextStyle get headlineLg => GoogleFonts.bodoniModa(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 40 / 32,
  );

  static TextStyle get headlineLgMobile => GoogleFonts.bodoniModa(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 34 / 28,
  );

  static TextStyle get bodyMd => GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  static TextStyle get bodySm => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
  );

  static TextStyle get buttonText => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 20 / 14,
  );

  static TextStyle get labelCaps => GoogleFonts.spaceGrotesk(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    height: 16 / 12,
  );

  // Spacing Constants
  static const double unit = 8.0;
  static const double gutter = 16.0;
  static const double containerPadding = 24.0;
  static const double sectionMargin = 40.0;
  static const double stackGap = 12.0;

  // Theme Data
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.light(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: tertiary,
      onTertiary: onTertiary,
      tertiaryContainer: tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer,
      error: error,
      onError: onError,
      errorContainer: errorContainer,
      onErrorContainer: onErrorContainer,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: surfaceContainerHighest,
      outline: outline,
      outlineVariant: outlineVariant,
      inverseSurface: inverseSurface,
      inversePrimary: inversePrimary,
    ),
    textTheme: TextTheme(
      displayLarge: displayLg,
      headlineLarge: headlineLg,
      headlineMedium: headlineLgMobile,
      bodyMedium: bodyMd,
      bodySmall: bodySm,
      labelLarge: buttonText,
      labelSmall: labelCaps,
    ),
  );
}