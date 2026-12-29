import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/provenance_badge.dart';
import '../../../features/shared/data/mock_repository.dart';
import '../../../features/shared/domain/models.dart';
import '../../../l10n/app_localizations.dart';

/// S10 - Profile overview.
class ProfileOverviewScreen extends ConsumerWidget {
  const ProfileOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final user = ref.watch(currentUserProvider);
    final ta = locale.languageCode == 'ta';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTokens.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: ta ? 'சுயவிவரக் கண்ணோட்டம்' : 'Profile Overview',
                subtitle: l10n.assistanceOnlyShort,
              ),
              const SizedBox(height: 20),
              AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: AppColors.primaryContainer,
                      child: Text(
                        user.initials,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: AppColors.primaryNavy,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.fullName, style: Theme.of(context).textTheme.headlineSmall),
                          const SizedBox(height: 6),
                          Text(user.email),
                          const SizedBox(height: 4),
                          Text(user.phone),
                          const SizedBox(height: 4),
                          Text(user.cityState),
                          const SizedBox(height: 10),
                          const ProvenanceBadge(provenance: DataProvenance.syntheticDemo),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go(AppRoutes.accountSettings),
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(l10n.navAccountSettings),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go(AppRoutes.accountPrivacy),
                    icon: const Icon(Icons.shield_outlined),
                    label: Text(ta ? 'தனியுரிமை & பாதுகாப்பு' : 'Privacy & Security'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.read(isAuthenticatedProvider.notifier).signOut();
                      context.go(AppRoutes.welcome);
                    },
                    icon: const Icon(Icons.logout),
                    label: Text(ta ? 'வெளியேறு' : 'Sign Out'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
