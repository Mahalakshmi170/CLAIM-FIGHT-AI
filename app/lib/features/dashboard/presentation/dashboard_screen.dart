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
    final claims = ref.watch(claimsListProvider);
    final primaryClaim = claims.first;
    final sizeClass = Breakpoints.of(context);
    final isDesktop = sizeClass == ScreenSizeClass.desktop;

    final rejectedCount =
        claims.where((c) => c.status == ClaimStatus.rejected).length;
    final draftCount =
        claims.where((c) => c.status == ClaimStatus.draft).length;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTokens.maxContentWidth),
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
                          value: '${primaryClaim.missingDocumentsCount}',
                          caption: primaryClaim.id,
                          icon: Icons.warning_amber_outlined,
                          iconColor: AppColors.warning,
                          onTap: () => context.go(
                            AppRoutes.docUploadCenter(primaryClaim.id),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: KpiMetricCard(
                          label: l10n.navDocumentCenter,
                          value:
                              '${primaryClaim.coreUploadedCount} / ${primaryClaim.coreDocumentsCount}',
                          caption: l10n.statusUploaded,
                          icon: Icons.description_outlined,
                          onTap: () => context.go(
                            AppRoutes.docLibrary(primaryClaim.id),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        child: KpiMetricCard(
                          label: l10n.readinessScoreLabel,
                          value: '${primaryClaim.readiness.totalScore} / 100',
                          caption: l10n.readinessDisclaimer,
                          icon: Icons.fact_check_outlined,
                          onTap: () => context.go(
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
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppColors.primaryNavy,
                          ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.claims),
                    child: Text(l10n.actionViewAll),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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

class _ClaimOverviewCard extends StatelessWidget {
  const _ClaimOverviewCard({required this.claim});

  final ClaimRecord claim;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isRejected = claim.status == ClaimStatus.rejected;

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
                label: isRejected ? l10n.statusRejected : l10n.statusDraft,
                tone: isRejected
                    ? StatusPillTone.error
                    : StatusPillTone.neutral,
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
            ReadinessProgressBar(
              readiness: claim.readiness,
              showDisclaimer: true,
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton(
                onPressed: () =>
                    context.go(AppRoutes.analysisOverview(claim.id)),
                child: Text(l10n.actionViewAnalysis),
              ),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.claimDetail(claim.id)),
                child: Text(l10n.actionOpenClaim),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
