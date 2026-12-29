import 'package:flutter/material.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_brand_mark.dart';
import '../../../../core/widgets/language_switcher.dart';

/// Shared header + centered canvas + footer shell used across S02–S08
/// to mirror the Google Stitch auth & onboarding layout system.
class AuthPageShell extends StatelessWidget {
  const AuthPageShell({
    super.key,
    required this.child,
    required this.footerLabel,
    this.trailingAction,
    this.showLanguageSwitcher = true,
    this.maxContentWidth = 480,
    this.onBrandTap,
  });

  final Widget child;
  final String footerLabel;
  final Widget? trailingAction;
  final bool showLanguageSwitcher;
  final double maxContentWidth;
  final VoidCallback? onBrandTap;

  @override
  Widget build(BuildContext context) {
    final isMobile = Breakpoints.of(context) == ScreenSizeClass.mobile;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            height: AppTokens.topBarHeight,
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: onBrandTap,
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: AppBrandMark(),
                      ),
                    ),
                  ),
                ),
                if (showLanguageSwitcher) ...[
                  const LanguageSwitcher(),
                  if (trailingAction != null) const SizedBox(width: 12),
                ],
                ?trailingAction,
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 24,
                  vertical: isMobile ? 20 : 36,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: child,
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 32,
              vertical: 14,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Text(
              footerLabel,
              textAlign: isMobile ? TextAlign.center : TextAlign.end,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
