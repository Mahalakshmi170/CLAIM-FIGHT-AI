import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Brand shield badge paired with app title (and optional subtitle).
class AppBrandMark extends StatelessWidget {
  const AppBrandMark({
    super.key,
    this.darkSurface = false,
    this.showTagline = false,
    this.compact = false,
  });

  final bool darkSurface;
  final bool showTagline;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final badgeColor = darkSurface ? AppColors.tealAccent : AppColors.primaryNavy;
    final titleColor = darkSurface ? Colors.white : AppColors.primaryNavy;
    final subColor =
        darkSurface ? AppColors.sidebarMutedText : AppColors.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 34 : 36,
          height: compact ? 34 : 36,
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.shield_outlined,
            color: Colors.white,
            size: 20,
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.appName,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                if (showTagline)
                  Text(
                    l10n.appTagline,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: subColor,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
