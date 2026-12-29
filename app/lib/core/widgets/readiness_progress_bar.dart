import 'package:flutter/material.dart';

import '../../features/shared/domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Deterministic preparation completeness progress bar (0–100).
/// Explicitly qualified as preparation completeness — never approval probability.
class ReadinessProgressBar extends StatelessWidget {
  const ReadinessProgressBar({
    super.key,
    required this.readiness,
    this.showDisclaimer = false,
  });

  final ReadinessBreakdown readiness;
  final bool showDisclaimer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final score = readiness.totalScore.clamp(0, 100);
    final ratio = score / 100;

    final (bandLabel, barColor) = switch (readiness.band) {
      ReadinessBand.readyForReview => (
          l10n.bandReadyForReview,
          AppColors.success,
        ),
      ReadinessBand.moreEvidenceNeeded => (
          l10n.bandMoreEvidenceNeeded,
          AppColors.tealAccent,
        ),
      ReadinessBand.incomplete => (
          l10n.bandIncomplete,
          AppColors.warning,
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final scoreText = '$score / 100 — $bandLabel';
            if (constraints.maxWidth < 420) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.readinessScoreLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    scoreText,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: barColor,
                    ),
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.readinessScoreLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
                Text(
                  scoreText,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: barColor,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: AppColors.surfaceContainerHigh,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
        if (showDisclaimer) ...[
          const SizedBox(height: 6),
          Text(
            l10n.readinessDisclaimer,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
