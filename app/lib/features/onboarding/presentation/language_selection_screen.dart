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

/// S08 — English / Tamil Language Selection Screen (Step 2 of 2).
class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider);
    final isEnglish = locale.languageCode == 'en';
    final isMobile = Breakpoints.of(context) == ScreenSizeClass.mobile;

    void finish() {
      ref.read(isAuthenticatedProvider.notifier).signInDemo();
      context.go(AppRoutes.dashboard);
    }

    return AuthPageShell(
      footerLabel: l10n.languageFooter,
      maxContentWidth: 820,
      showLanguageSwitcher: false,
      onBrandTap: () => context.go(AppRoutes.welcome),
      trailingAction: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusPill(
            label: l10n.onboardingStepBadge(2, 2),
            tone: StatusPillTone.info,
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: finish,
            child: Text(l10n.actionSkip),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            l10n.languageTitle,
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
              l10n.languageSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCol = constraints.maxWidth >= 660;
              final enCard = _LanguageOptionCard(
                title: l10n.languageEnglishTitle,
                description: l10n.languageEnglishDesc,
                sampleLabel: l10n.languageEnglishSampleLabel,
                sampleBody: l10n.languageEnglishSampleBody,
                badgeLabel: isEnglish
                    ? l10n.languageSelectedBadge
                    : l10n.languageAvailableBadge,
                selected: isEnglish,
                onTap: () => ref
                    .read(localeProvider.notifier)
                    .setLocale(const Locale('en')),
              );
              final taCard = _LanguageOptionCard(
                title: l10n.languageTamilTitle,
                description: l10n.languageTamilDesc,
                sampleLabel: l10n.languageTamilSampleLabel,
                sampleBody: l10n.languageTamilSampleBody,
                badgeLabel: !isEnglish
                    ? l10n.languageSelectedBadge
                    : l10n.languageAvailableBadge,
                selected: !isEnglish,
                onTap: () => ref
                    .read(localeProvider.notifier)
                    .setLocale(const Locale('ta')),
              );

              if (!twoCol) {
                return Column(
                  children: [
                    enCard,
                    const SizedBox(height: 16),
                    taCard,
                  ],
                );
              }

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: enCard),
                    const SizedBox(width: 20),
                    Expanded(child: taCard),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () => context.go(AppRoutes.onboarding),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: Text(l10n.actionBack),
              ),
              ElevatedButton.icon(
                onPressed: finish,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(l10n.languageSaveAndOpen),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    required this.title,
    required this.description,
    required this.sampleLabel,
    required this.sampleBody,
    required this.badgeLabel,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String description;
  final String sampleLabel;
  final String sampleBody;
  final String badgeLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(22),
      borderColor: selected ? AppColors.primaryNavy : AppColors.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.primaryNavy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primaryNavy
                      : AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      const Icon(Icons.check, size: 13, color: Colors.white),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      badgeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? Colors.white
                            : AppColors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sampleLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  sampleBody,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
