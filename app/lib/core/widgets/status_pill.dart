import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

enum StatusPillTone { success, warning, error, info, neutral }

/// Pill-shaped semantic status badge (`9999px` radius).
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = StatusPillTone.neutral,
    this.icon,
  });

  final String label;
  final StatusPillTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      StatusPillTone.success => (
          AppColors.successContainer,
          AppColors.onSuccessContainer,
        ),
      StatusPillTone.warning => (
          AppColors.warningContainer,
          AppColors.onWarningContainer,
        ),
      StatusPillTone.error => (
          AppColors.errorContainer,
          AppColors.onErrorContainer,
        ),
      StatusPillTone.info => (
          AppColors.primaryContainer,
          AppColors.onPrimaryContainer,
        ),
      StatusPillTone.neutral => (
          AppColors.surfaceContainer,
          AppColors.onSurfaceVariant,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontSize: 11,
                ),
          ),
        ],
      ),
    );
  }
}
