import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/kpi_metric_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/provenance_badge.dart';
import '../../../core/widgets/readiness_progress_bar.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/domain/models.dart';

/// S09 — Main Dashboard Screen (canonical DEMO DATA: CFA-2026-000123,
/// rejected 14 Mar 2026, readiness 68/100, Active Claims: 2 matching both rows).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final userAsync = ref.watch(currentUserProvider);
    final userName = userAsync.when(
      data: (user) => user.fullName,
      loading: () => '',
      error: (error, stackTrace) => '',
    );
    final claimsAsync = ref.watch(claimsListProvider);
    final claims = claimsAsync.asData?.value ?? const <ClaimRecord>[];
    final primaryClaim = claims.firstOrNull;
    final primaryAnalysisAsync = primaryClaim == null
        ? null
        : ref.watch(claimAnalysisProvider(primaryClaim.id));
    final primaryReadiness = primaryAnalysisAsync?.asData?.value.readiness;
    ref.listen(claimsListProvider, (previous, next) {
      final firstClaim = next.asData?.value.firstOrNull;
      if (firstClaim != null && ref.read(activeClaimIdProvider).isEmpty) {
        ref.read(activeClaimIdProvider.notifier).select(firstClaim.id);
      }
    });

    void openWorkspace(String claimId, String route) {
      ref.read(activeClaimIdProvider.notifier).select(claimId);
      context.go(route);
    }

    final sizeClass = Breakpoints.of(context);
    final isDesktop = sizeClass == ScreenSizeClass.desktop;

    final rejectedCount = claims
        .where((c) => c.status == ClaimStatus.rejected)
        .length;
    final draftCount = claims
        .where((c) => c.status == ClaimStatus.draft)
        .length;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppTokens.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: userName.isEmpty
                    ? l10n.navDashboard
                    : '${l10n.navDashboard} — $userName',
                subtitle: l10n.assistanceOnlyShort,
                trailing: ElevatedButton.icon(
                  onPressed: () => context.go(AppRoutes.newClaimIntro),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l10n.actionCreateNewClaim),
                ),
              ),
              const SizedBox(height: 20),
              if (claimsAsync.isLoading && claims.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (claimsAsync.hasError && claims.isEmpty)
                AppCard(
                  child: Text(
                    'Unable to load claims: ${claimsAsync.error}',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.error),
                  ),
                ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 900
                      ? 4
                      : (constraints.maxWidth >= 520 ? 2 : 1);
                  final spacing = 16.0;
                  final tileWidth =
                      (constraints.maxWidth - (spacing * (cols - 1))) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      SizedBox(
                        width: tileWidth,
                        child: KpiMetricCard(
                          label: l10n.navMyClaims,
                          value: '${claims.length}',
                          caption:
                              '$rejectedCount ${l10n.statusRejected.toLowerCase()}, $draftCount ${l10n.statusDraft.toLowerCase()}',
                          icon: Icons.folder_open_outlined,
                          onTap: () => context.go(AppRoutes.claims),
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: KpiMetricCard(
                          label: l10n.statusMissing,
                          value: primaryClaim == null
                              ? '—'
                              : '${primaryClaim.missingDocumentsCount}',
                          caption: primaryClaim?.id ?? '',
                          icon: Icons.warning_amber_outlined,
                          iconColor: AppColors.warning,
                          onTap: primaryClaim == null
                              ? () => context.go(AppRoutes.claims)
                              : () => openWorkspace(
                                  primaryClaim.id,
                                  AppRoutes.docUploadCenter(primaryClaim.id),
                                ),
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: KpiMetricCard(
                          label: l10n.navDocumentCenter,
                          value: primaryClaim == null
                              ? '—'
                              : '${primaryClaim.coreUploadedCount} / ${primaryClaim.coreDocumentsCount}',
                          caption: l10n.statusUploaded,
                          icon: Icons.description_outlined,
                          onTap: primaryClaim == null
                              ? () => context.go(AppRoutes.claims)
                              : () => openWorkspace(
                                  primaryClaim.id,
                                  AppRoutes.docLibrary(primaryClaim.id),
                                ),
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: KpiMetricCard(
                          label: l10n.readinessScoreLabel,
                          value: primaryClaim == null
                              ? '—'
                              : primaryAnalysisAsync?.hasError == true
                              ? 'Unavailable'
                              : primaryReadiness == null
                              ? '—'
                              : '${primaryReadiness.score} / ${primaryReadiness.maxScore}',
                          caption:
                              'Preparation Readiness, Not Chance of Approval',
                          icon: Icons.fact_check_outlined,
                          onTap: primaryClaim == null
                              ? () => context.go(AppRoutes.claims)
                              : () => openWorkspace(
                                  primaryClaim.id,
                                  AppRoutes.analysisOverview(primaryClaim.id),
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.navMyClaims,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: AppColors.primaryNavy),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.claims),
                    child: Text(l10n.actionViewAll),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (claims.isEmpty && !claimsAsync.isLoading)
                AppCard(
                  child: Text(
                    claimsAsync.hasError
                        ? 'Claims are unavailable. Please try again.'
                        : 'No claims yet. Create a claim to get started.',
                  ),
                )
              else
                for (final claim in claims) ...[
                  _ClaimOverviewCard(claim: claim),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ClaimOverviewCard extends ConsumerWidget {
  const _ClaimOverviewCard({required this.claim});

  final ClaimRecord claim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isRejected = claim.status == ClaimStatus.rejected;
    final analysisAsync = ref.watch(claimAnalysisProvider(claim.id));
    final readiness = analysisAsync.asData?.value.readiness;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                claim.id,
                style: AppTypography.mono(
                  size: 13,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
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
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.primaryNavy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            claim.rejectionDate != null
                ? '${l10n.claimedAmountLabel}: ${AppFormatters.currency(claim.claimedAmount)} • ${l10n.rejectionDateLabel}: ${AppFormatters.date(claim.rejectionDate!)}'
                : '${l10n.claimedAmountLabel}: ${AppFormatters.currency(claim.claimedAmount)}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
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
                  claim.rejectionReasonTitle,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  claim.rejectionReasonSummary,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (isRejected) ...[
            const SizedBox(height: 14),
            if (readiness != null)
              ReadinessProgressBar(
                readiness: readiness.toBreakdown(),
                showDisclaimer: true,
              )
            else
              Text(
                analysisAsync.hasError
                    ? 'Preparation readiness is unavailable.'
                    : analysisAsync.asData?.value.isDemo == true
                    ? 'Demo data — readiness is not calculated from real documents.'
                    : 'Calculating preparation readiness…',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
          ],
          const SizedBox(height: 14),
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
