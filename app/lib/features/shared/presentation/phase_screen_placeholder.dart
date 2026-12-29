import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/disclaimer_banner.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../l10n/app_localizations.dart';

/// Structured placeholder for upcoming phased screens so every S01–S64 route
/// is already registered, navigable, localized, and deep-linkable.
class PhaseScreenPlaceholder extends StatelessWidget {
  const PhaseScreenPlaceholder({
    super.key,
    required this.screenId,
    required this.screenTitle,
    required this.moduleName,
    required this.phaseNumber,
  });

  final String screenId;
  final String screenTitle;
  final String moduleName;
  final int phaseNumber;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTokens.pageMargin),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusPill(
                          label: screenId,
                          tone: StatusPillTone.info,
                        ),
                        StatusPill(
                          label: moduleName,
                          tone: StatusPillTone.neutral,
                        ),
                        StatusPill(
                          label: 'Phase $phaseNumber',
                          tone: StatusPillTone.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      screenTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.phaseComingSoonTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.phaseComingSoonBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      GoRouterState.of(context).uri.toString(),
                      style: AppTypography.mono(
                        size: 12,
                        color: AppColors.secondaryBlue,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => context.go(AppRoutes.dashboard),
                          icon: const Icon(Icons.dashboard_outlined, size: 18),
                          label: Text(l10n.navDashboard),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => context.go(AppRoutes.welcome),
                          icon: const Icon(Icons.home_outlined, size: 18),
                          label: Text(l10n.actionBack),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const DisclaimerBanner(),
            ],
          ),
        ),
      ),
    );
  }
}
