import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../features/shared/data/mock_repository.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Segmented EN | தமிழ் switcher that live-switches app locale and font family.
class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context);
    final isEnglish = locale.languageCode == 'en';

    Future<void> setLanguage(String language) async {
      try {
        await ref.read(accountPreferencesProvider.future);
        await ref
            .read(accountPreferencesProvider.notifier)
            .savePreferences(language: language);
      } on DioException {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                locale.languageCode == 'ta'
                    ? 'மொழி விருப்பத்தைச் சேமிக்க முடியவில்லை'
                    : 'Could not save language preference',
              ),
            ),
          );
        }
      } on FormatException {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                locale.languageCode == 'ta'
                    ? 'மொழி விருப்பத்தைச் சேமிக்க முடியவில்லை'
                    : 'Could not save language preference',
              ),
            ),
          );
        }
      }
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SegmentButton(
            label: l10n.langEnglish,
            selected: isEnglish,
            onTap: () => setLanguage('en'),
          ),
          _SegmentButton(
            label: l10n.langTamil,
            selected: !isEnglish,
            onTap: () => setLanguage('ta'),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: AnimatedContainer(
        duration: AppTokens.stateChangeDuration,
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: selected ? Border.all(color: AppColors.outlineVariant) : null,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: selected
                ? AppColors.primaryNavy
                : AppColors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
