import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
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
    final userAsync = ref.watch(currentUserProvider);
    final ta = locale.languageCode == 'ta';
    final initials = userAsync.when(
      data: (user) => user.initials,
      loading: () => '',
      error: (error, stackTrace) => '',
    );
    final fullName = userAsync.when(
      data: (user) => user.fullName,
      loading: () => ta ? 'ஏற்றுகிறது...' : 'Loading...',
      error: (error, stackTrace) =>
          ta ? 'சுயவிவரத்தை ஏற்ற முடியவில்லை' : 'Unable to load profile',
    );
    final email = userAsync.when(
      data: (user) => user.email,
      loading: () => 'Not available',
      error: (error, stackTrace) => 'Not available',
    );
    final phone = userAsync.when(
      data: (user) => user.phone.trim().isEmpty ? 'Not available' : user.phone,
      loading: () => 'Not available',
      error: (error, stackTrace) => 'Not available',
    );
    final cityState = userAsync.when(
      data: (user) =>
          user.cityState.trim().isEmpty ? 'Not available' : user.cityState,
      loading: () => 'Not available',
      error: (error, stackTrace) => 'Not available',
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppTokens.maxContentWidth,
          ),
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
                        initials,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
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
                          Text(
                            fullName,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(email),
                          const SizedBox(height: 4),
                          Text(phone),
                          const SizedBox(height: 4),
                          Text(cityState),
                          const SizedBox(height: 10),
                          const ProvenanceBadge(
                            provenance: DataProvenance.syntheticDemo,
                          ),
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
                    label: Text(
                      ta ? 'தனியுரிமை & பாதுகாப்பு' : 'Privacy & Security',
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      if (!ref.read(useMockRepositoriesProvider)) {
                        try {
                          await ref.read(apiAuthRepositoryProvider).logout();
                        } on PlatformException {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ta
                                      ? 'வெளியேற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.'
                                      : 'Unable to sign out securely. Please try again.',
                                ),
                              ),
                            );
                          }
                          return;
                        } on MissingPluginException {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ta
                                      ? 'வெளியேற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.'
                                      : 'Unable to sign out securely. Please try again.',
                                ),
                              ),
                            );
                          }
                          return;
                        }
                      }
                      if (!context.mounted) return;
                      ref.read(isAuthenticatedProvider.notifier).signOut();
                      ref.invalidate(currentUserProvider);
                      ref.invalidate(accountPreferencesProvider);
                      ref.invalidate(notificationsProvider);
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
