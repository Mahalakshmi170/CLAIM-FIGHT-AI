import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../authentication/presentation/widgets/auth_page_shell.dart';
import '../../shared/data/mock_repository.dart';

/// S07 — Onboarding Screen (Step 1 of 2).
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isMobile = Breakpoints.of(context) == ScreenSizeClass.mobile;

    void skipToDashboard() {
      ref.read(isAuthenticatedProvider.notifier).signInDemo();
      context.go(AppRoutes.dashboard);
    }

    return AuthPageShell(
      footerLabel: l10n.onboardingFooter,
      maxContentWidth: 880,
      onBrandTap: () => context.go(AppRoutes.welcome),
      showLanguageSwitcher: false,
      trailingAction: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusPill(
            label: l10n.onboardingStepBadge(1, 2),
            tone: StatusPillTone.info,
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: skipToDashboard,
            child: Text(l10n.actionSkipSetup),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            l10n.onboardingTitle,
            textAlign: TextAlign.center,
            style: (isMobile
                    ? theme.textTheme.headlineMedium
                    : theme.textTheme.headlineLarge)
                ?.copyWith(color: AppColors.primaryNavy),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              l10n.onboardingSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 700 ? 3 : 1;
              const gap = 16.0;
              final width =
                  (constraints.maxWidth - gap * (cols - 1)) / cols;
              final items = [
                (
                  Icons.description_outlined,
                  AppColors.primaryContainer,
                  AppColors.primaryNavy,
                  l10n.onboardingCard1Title,
                  l10n.onboardingCard1Desc,
                ),
                (
                  Icons.verified_user_outlined,
                  AppColors.mint,
                  AppColors.deepTeal,
                  l10n.onboardingCard2Title,
                  l10n.onboardingCard2Desc,
                ),
                (
                  Icons.edit_document,
                  AppColors.tertiaryContainer,
                  AppColors.secondaryBlue,
                  l10n.onboardingCard3Title,
                  l10n.onboardingCard3Desc,
                ),
              ];
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final item in items)
                    SizedBox(
                      width: width,
                      child: AppCard(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: item.$2,
                                borderRadius: BorderRadius.circular(
                                  AppTokens.radiusDefault,
                                ),
                              ),
                              child: Icon(
                                item.$1,
                                color: item.$3,
                                size: 20,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              item.$4,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.primaryNavy,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.$5,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warningContainer,
              borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppColors.onWarningContainer,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.onboardingImportantNotice,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onWarningContainer,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton(
                onPressed: skipToDashboard,
                child: Text(l10n.actionSkipToDashboard),
              ),
              ElevatedButton.icon(
                onPressed: () => context.go(AppRoutes.languageSelect),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(l10n.onboardingChooseLanguage),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
