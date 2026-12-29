import 'package:flutter/widgets.dart';

import '../theme/app_tokens.dart';

enum ScreenSizeClass { mobile, tablet, desktop }

abstract final class Breakpoints {
  static ScreenSizeClass ofWidth(double width) {
    if (width >= AppTokens.desktopBreakpoint) return ScreenSizeClass.desktop;
    if (width >= AppTokens.mobileBreakpoint) return ScreenSizeClass.tablet;
    return ScreenSizeClass.mobile;
  }

  static ScreenSizeClass of(BuildContext context) =>
      ofWidth(MediaQuery.sizeOf(context).width);
}
