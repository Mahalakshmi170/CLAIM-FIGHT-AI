import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/provenance_badge.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../features/shared/data/mock_repository.dart';
import '../../../features/shared/domain/models.dart';
import '../../../l10n/app_localizations.dart';

/// S13 - My Claims list.
class ClaimsListScreen extends ConsumerStatefulWidget {
  const ClaimsListScreen({super.key});

  @override
  ConsumerState<ClaimsListScreen> createState() => _ClaimsListScreenState();
}

class _ClaimsListScreenState extends ConsumerState<ClaimsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _status = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final searchQuery = ref.watch(claimSearchProvider).trim().toLowerCase();
    final claimsAsync = ref.watch(claimsListProvider);
    final allClaims = claimsAsync.asData?.value ?? const <ClaimRecord>[];
    final claims = allClaims.where((claim) {
      final matchesQuery =
          searchQuery.isEmpty ||
          claim.id.toLowerCase().contains(searchQuery) ||
          claim.hospitalName.toLowerCase().contains(searchQuery) ||
          claim.insurerName.toLowerCase().contains(searchQuery) ||
          claim.policyName.toLowerCase().contains(searchQuery) ||
          claim.policyNumber.toLowerCase().contains(searchQuery);
      final matchesStatus =
          _status == 'all' ||
          (_status == 'rejected' && claim.status == ClaimStatus.rejected) ||
          (_status == 'draft' && claim.status == ClaimStatus.draft);
      return matchesQuery && matchesStatus;
    }).toList();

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
                title: ta ? 'எனது கோரிக்கைகள்' : 'My Claims',
                subtitle: l10n.assistanceOnlyShort,
                trailing: ElevatedButton.icon(
                  onPressed: () => context.go(AppRoutes.newClaimIntro),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.actionCreateNewClaim),
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final search = TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      ref.read(claimSearchProvider.notifier).setQuery(value);
                    },
                    decoration: InputDecoration(
                      hintText: l10n.searchPlaceholder,
                      prefixIcon: const Icon(Icons.search),
                      fillColor: AppColors.surface,
                    ),
                  );
                  final filter = DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: InputDecoration(
                      labelText: ta ? 'நிலை' : 'Status',
                      fillColor: AppColors.surface,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(ta ? 'அனைத்தும்' : 'All'),
                      ),
                      DropdownMenuItem(
                        value: 'rejected',
                        child: Text(l10n.statusRejected),
                      ),
                      DropdownMenuItem(
                        value: 'draft',
                        child: Text(l10n.statusDraft),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _status = value ?? 'all'),
                  );
                  if (constraints.maxWidth < 600) {
                    return Column(
                      children: [search, const SizedBox(height: 12), filter],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: search),
                      const SizedBox(width: 12),
                      SizedBox(width: 220, child: filter),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              if (claimsAsync.isLoading && allClaims.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (claimsAsync.hasError && allClaims.isEmpty)
                AppCard(
                  child: Text(
                    'Unable to load claims: ${claimsAsync.error}',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.error),
                  ),
                )
              else if (claims.isEmpty)
                AppCard(
                  child: Center(
                    child: Text(
                      ta
                          ? 'கோரிக்கைகள் கிடைக்கவில்லை.'
                          : allClaims.isEmpty
                          ? 'No claims yet. Create a claim to get started.'
                          : 'No claims match your filters.',
                    ),
                  ),
                )
              else
                for (final claim in claims) ...[
                  _ClaimListCard(claim: claim),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ClaimListCard extends ConsumerWidget {
  const _ClaimListCard({required this.claim});

  final ClaimRecord claim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isRejected = claim.status == ClaimStatus.rejected;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(claim.id, style: Theme.of(context).textTheme.labelLarge),
              ProvenanceBadge(provenance: claim.provenance),
              StatusPill(
                label: claim.status.displayLabel,
                tone: isRejected ? StatusPillTone.error : StatusPillTone.info,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            claim.hospitalName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.claimedAmountLabel}: ${AppFormatters.currency(claim.claimedAmount)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton(
                onPressed: () {
                  ref.read(activeClaimIdProvider.notifier).select(claim.id);
                  context.go(AppRoutes.analysisOverview(claim.id));
                },
                child: Text(l10n.actionViewAnalysis),
              ),
              ElevatedButton(
                onPressed: () {
                  ref.read(activeClaimIdProvider.notifier).select(claim.id);
                  context.go(AppRoutes.claimDetail(claim.id));
                },
                child: Text(l10n.actionOpenClaim),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
