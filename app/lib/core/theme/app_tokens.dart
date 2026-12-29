import 'package:flutter/material.dart';

/// Spacing, radius, layout, and motion tokens from the CLAIM FIGHT AI
/// design system specification.
abstract final class AppTokens {
  // Spacing scale
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double section = 40;
  static const double pageMargin = 24;

  // Shape radii
  static const double radiusSm = 4;
  static const double radiusDefault = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusFull = 9999;

  // Shell dimensions
  static const double sidebarWidth = 260;
  static const double navigationRailWidth = 76;
  static const double topBarHeight = 64;
  static const double bottomNavHeight = 64;
  static const double maxContentWidth = 1280;
  static const double minTapTarget = 44;

  // Breakpoints
  static const double mobileBreakpoint = 768;
  static const double desktopBreakpoint = 1024;

  // Motion durations
  static const Duration stateChangeDuration = Duration(milliseconds: 120);
  static const Duration surfaceEnterDuration = Duration(milliseconds: 220);
  static const Duration surfaceExitDuration = Duration(milliseconds: 150);

  // Subtle ambient shadow for modals/menus only
  static const List<BoxShadow> ambientShadow = [
    BoxShadow(
      color: Color(0x1417324D), // rgba(23, 50, 77, 0.08)
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];
}
