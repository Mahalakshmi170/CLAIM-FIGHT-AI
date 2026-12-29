import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography pairing:
/// - Inter for English UI & financial figures
/// - Noto Sans Tamil for Tamil localization
/// - JetBrains Mono for claim IDs, policy clauses, and reference codes
abstract final class AppTypography {
  static TextTheme buildTextTheme({required Locale locale}) {
    final isTamil = locale.languageCode == 'ta';

    return TextTheme(
      displayLarge: _style(
        isTamil: isTamil,
        size: 40,
        weight: FontWeight.w700,
        height: 48 / 40,
        letterSpacing: isTamil ? 0 : -0.5,
      ),
      displayMedium: _style(
        isTamil: isTamil,
        size: 30,
        weight: FontWeight.w700,
        height: 36 / 30,
        letterSpacing: isTamil ? 0 : -0.25,
      ),
      headlineLarge: _style(
        isTamil: isTamil,
        size: 28,
        weight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: isTamil ? 0 : -0.25,
      ),
      headlineMedium: _style(
        isTamil: isTamil,
        size: 22,
        weight: FontWeight.w600,
        height: 28 / 22,
        letterSpacing: isTamil ? 0 : -0.15,
      ),
      headlineSmall: _style(
        isTamil: isTamil,
        size: 18,
        weight: FontWeight.w600,
        height: 24 / 18,
      ),
      titleMedium: _style(
        isTamil: isTamil,
        size: 16,
        weight: FontWeight.w600,
        height: 22 / 16,
      ),
      bodyLarge: _style(
        isTamil: isTamil,
        size: 16,
        weight: FontWeight.w400,
        height: 24 / 16,
      ),
      bodyMedium: _style(
        isTamil: isTamil,
        size: 14,
        weight: FontWeight.w400,
        height: isTamil ? 22 / 14 : 21 / 14,
      ),
      bodySmall: _style(
        isTamil: isTamil,
        size: 12,
        weight: FontWeight.w400,
        height: 18 / 12,
        letterSpacing: isTamil ? 0 : 0.1,
        color: AppColors.onSurfaceVariant,
      ),
      labelLarge: _style(
        isTamil: isTamil,
        size: 14,
        weight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: isTamil ? 0 : 0.1,
      ),
      labelMedium: _style(
        isTamil: isTamil,
        size: 12,
        weight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: isTamil ? 0 : 0.2,
      ),
      labelSmall: _style(
        isTamil: isTamil,
        size: 12,
        weight: FontWeight.w600,
        height: 14 / 12,
        letterSpacing: isTamil ? 0 : 0.3,
      ),
    );
  }

  static TextStyle mono({
    double size = 13,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.onSurface,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      height: 18 / size,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle _style({
    required bool isTamil,
    required double size,
    required FontWeight weight,
    required double height,
    double letterSpacing = 0,
    Color color = AppColors.onSurface,
  }) {
    const tabular = [FontFeature.tabularFigures()];
    return isTamil
        ? GoogleFonts.notoSansTamil(
            fontSize: size,
            fontWeight: weight,
            height: height,
            letterSpacing: letterSpacing,
            color: color,
            fontFeatures: tabular,
          )
        : GoogleFonts.inter(
            fontSize: size,
            fontWeight: weight,
            height: height,
            letterSpacing: letterSpacing,
            color: color,
            fontFeatures: tabular,
          );
  }
}
