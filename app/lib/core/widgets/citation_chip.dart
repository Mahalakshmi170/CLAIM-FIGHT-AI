import 'package:flutter/material.dart';

import '../../features/shared/domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

/// Clickable source citation callout linking directly to a specific policy clause & page.
class CitationChip extends StatelessWidget {
  const CitationChip({
    super.key,
    required this.clause,
    this.onTap,
  });

  final PolicyClauseRef clause;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Material(
      color: AppColors.mint,
      borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
            border: Border.all(
              color: AppColors.tealAccent.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.verified_outlined,
                color: AppColors.deepTeal,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${l10n.policyClauseLabel} ${clause.clauseNumber}',
                          style: AppTypography.mono(
                            size: 12,
                            weight: FontWeight.w600,
                            color: AppColors.onMint,
                          ),
                        ),
                        Text(
                          '(${l10n.pageReferenceFormat(clause.pageNumber)})',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.deepTeal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      clause.title,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.onMint,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.deepTeal,
                  size: 18,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
