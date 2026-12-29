import 'package:flutter/material.dart';

/// Design system color tokens derived from the inspected CLAIM FIGHT AI
/// Google Stitch design system (light mode only).
abstract final class AppColors {
  // Core brand colors
  static const Color primaryNavy = Color(0xFF17324D);
  static const Color secondaryBlue = Color(0xFF245B80);
  static const Color tealAccent = Color(0xFF0D9488);
  static const Color deepTeal = Color(0xFF006A61);
  static const Color mint = Color(0xFFD9F3EC);
  static const Color onMint = Color(0xFF00201D);

  // Neutral canvas & surfaces
  static const Color background = Color(0xFFF6F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF6F8FA);
  static const Color surfaceContainer = Color(0xFFEEF1F8);
  static const Color surfaceContainerHigh = Color(0xFFE2E8EF);
  static const Color onBackground = Color(0xFF182B3A);
  static const Color onSurface = Color(0xFF182B3A);
  static const Color onSurfaceVariant = Color(0xFF4F606F);
  static const Color outline = Color(0xFF657786);
  static const Color outlineVariant = Color(0xFFE2E8EF);

  // Containers
  static const Color primaryContainer = Color(0xFFD1E4FF);
  static const Color onPrimaryContainer = Color(0xFF001D36);
  static const Color tertiaryContainer = Color(0xFFCBE6FF);
  static const Color onTertiaryContainer = Color(0xFF001E30);

  // Semantic status tokens
  static const Color success = Color(0xFF19866C);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFD9F3EC);
  static const Color onSuccessContainer = Color(0xFF002118);

  static const Color warning = Color(0xFFD99A32);
  static const Color onWarning = Color(0xFF291800);
  static const Color warningContainer = Color(0xFFFFEEDC);
  static const Color onWarningContainer = Color(0xFF624000);

  static const Color error = Color(0xFFAF2D31);
  static const Color dangerAccent = Color(0xFFD94C4C);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFEDEB);
  static const Color onErrorContainer = Color(0xFF68000D);

  // Sidebar surface helpers (dark navy shell matching desktop screenshots)
  static const Color sidebarBackground = primaryNavy;
  static const Color sidebarActiveItem = Color(0xFF245B80);
  static const Color sidebarDivider = Color(0xFF264666);
  static const Color sidebarText = Color(0xFFDCE6F0);
  static const Color sidebarMutedText = Color(0xFF9EB3C7);
}
