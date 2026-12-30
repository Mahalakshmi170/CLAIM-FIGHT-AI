import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/demo/demo_seed_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_brand_mark.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/citation_chip.dart';
import '../../../core/widgets/disclaimer_banner.dart';
import '../../../core/widgets/language_switcher.dart';
import '../../../core/widgets/provenance_badge.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/data/mock_repository.dart';
import '../../shared/domain/models.dart';

/// S01 — Welcome / Landing Screen (full Stitch parity, responsive Android & Web).
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _scrollController = ScrollController();
  final _workflowKey = GlobalKey();
  final _trustKey = GlobalKey();
  final _sampleKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: AppTokens.surfaceEnterDuration,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final claim = DemoSeedData.primaryClaim;
    final sizeClass = Breakpoints.of(context);
    final isDesktop = sizeClass == ScreenSizeClass.desktop;
    final isMobile = sizeClass == ScreenSizeClass.mobile;

    void openDemoDashboard() {
      ref.read(useMockRepositoriesProvider.notifier).enableDemoMode();
      ref.read(isAuthenticatedProvider.notifier).signInDemo();
      context.go(AppRoutes.dashboard);
    }

    void openLiveSignIn(String route) {
      ref.read(useMockRepositoriesProvider.notifier).useConfiguredMode();
      context.go(route);
    }

    void openDemoClause(String claimId) {
      ref.read(useMockRepositoriesProvider.notifier).enableDemoMode();
      ref.read(isAuthenticatedProvider.notifier).signInDemo();
      ref.read(activeClaimIdProvider.notifier).select(claimId);
      context.go(AppRoutes.policyPageViewer(claimId));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _LandingHeader(
            onHowItWorks: () => _scrollTo(_workflowKey),
            onPrivacyTrust: () => _scrollTo(_trustKey),
            onSampleCase: () => _scrollTo(_sampleKey),
            onSignIn: () => openLiveSignIn(AppRoutes.login),
            onGetStarted: () => openLiveSignIn(AppRoutes.register),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  // Hero Section
                  Container(
                    width: double.infinity,
                    color: AppColors.surface,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 32 : 20,
                      vertical: isDesktop ? 48 : 28,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTokens.maxContentWidth,
                        ),
                        child: isDesktop
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: _HeroSection(
                                      trustKey: _trustKey,
                                      onAnalyze: () =>
                                          openLiveSignIn(AppRoutes.register),
                                      onSignIn: () =>
                                          openLiveSignIn(AppRoutes.login),
                                      onViewDemo: openDemoDashboard,
                                    ),
                                  ),
                                  const SizedBox(width: 40),
                                  Expanded(
                                    flex: 5,
                                    child: Container(
                                      key: _sampleKey,
                                      child: _DemoClaimPreviewCard(
                                        claim: claim,
                                        onSignIn: () =>
                                            openLiveSignIn(AppRoutes.login),
                                        onOpenClause: () =>
                                            openDemoClause(claim.id),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _HeroSection(
                                    trustKey: _trustKey,
                                    onAnalyze: () =>
                                        openLiveSignIn(AppRoutes.register),
                                    onSignIn: () =>
                                        openLiveSignIn(AppRoutes.login),
                                    onViewDemo: openDemoDashboard,
                                  ),
                                  const SizedBox(height: 28),
                                  Container(
                                    key: _sampleKey,
                                    child: _DemoClaimPreviewCard(
                                      claim: claim,
                                      onSignIn: () =>
                                          openLiveSignIn(AppRoutes.login),
                                      onOpenClause: () =>
                                          openDemoClause(claim.id),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  // 4-Step Workflow Section
                  Container(
                    key: _workflowKey,
                    width: double.infinity,
                    color: AppColors.background,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 32 : 20,
                      vertical: isDesktop ? 44 : 32,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTokens.maxContentWidth,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.workflowHeading,
                              style:
                                  (isMobile
                                          ? theme.textTheme.headlineMedium
                                          : theme.textTheme.headlineLarge)
                                      ?.copyWith(color: AppColors.primaryNavy),
                            ),
                            const SizedBox(height: 8),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 680),
                              child: Text(
                                l10n.workflowSubheading,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final cols = constraints.maxWidth >= 960
                                    ? 4
                                    : (constraints.maxWidth >= 560 ? 2 : 1);
                                const gap = 16.0;
                                final width =
                                    (constraints.maxWidth - gap * (cols - 1)) /
                                    cols;
                                final steps = [
                                  (
                                    Icons.description_outlined,
                                    AppColors.primaryContainer,
                                    AppColors.primaryNavy,
                                    l10n.workflowStep1Title,
                                    l10n.workflowStep1Desc,
                                  ),
                                  (
                                    Icons.troubleshoot_outlined,
                                    AppColors.mint,
                                    AppColors.deepTeal,
                                    l10n.workflowStep2Title,
                                    l10n.workflowStep2Desc,
                                  ),
                                  (
                                    Icons.fact_check_outlined,
                                    AppColors.tertiaryContainer,
                                    AppColors.secondaryBlue,
                                    l10n.workflowStep3Title,
                                    l10n.workflowStep3Desc,
                                  ),
                                  (
                                    Icons.edit_document,
                                    AppColors.successContainer,
                                    AppColors.deepTeal,
                                    l10n.workflowStep4Title,
                                    l10n.workflowStep4Desc,
                                  ),
                                ];
                                return Wrap(
                                  spacing: gap,
                                  runSpacing: gap,
                                  children: [
                                    for (final s in steps)
                                      SizedBox(
                                        width: width,
                                        child: AppCard(
                                          padding: const EdgeInsets.all(20),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                width: 40,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  color: s.$2,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        AppTokens.radiusDefault,
                                                      ),
                                                ),
                                                child: Icon(
                                                  s.$1,
                                                  color: s.$3,
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(height: 14),
                                              Text(
                                                s.$4,
                                                style: theme
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      color:
                                                          AppColors.primaryNavy,
                                                    ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                s.$5,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: AppColors
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 28),
                            const DisclaimerBanner(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Footer
                  Container(
                    width: double.infinity,
                    color: AppColors.surface,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 32 : 20,
                      vertical: 16,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTokens.maxContentWidth,
                        ),
                        child: Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.assistanceOnlyShort,
                              style: theme.textTheme.bodySmall,
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      context.go(AppRoutes.accountLegal),
                                  child: Text(l10n.footerPrivacyPolicy),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      context.go(AppRoutes.accountLegal),
                                  child: Text(l10n.footerTerms),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LandingHeader extends StatelessWidget {
  const _LandingHeader({
    required this.onHowItWorks,
    required this.onPrivacyTrust,
    required this.onSampleCase,
    required this.onSignIn,
    required this.onGetStarted,
  });

  final VoidCallback onHowItWorks;
  final VoidCallback onPrivacyTrust;
  final VoidCallback onSampleCase;
  final VoidCallback onSignIn;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTamil = Localizations.localeOf(context).languageCode == 'ta';
    final isMobile = Breakpoints.of(context) == ScreenSizeClass.mobile;

    return Container(
      height: AppTokens.topBarHeight,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppTokens.maxContentWidth,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              // Account for wider Tamil labels so no Row overflow can occur.
              final showFullDesktopNav = width >= (isTamil ? 1240 : 1040);
              final showCompactTabletAuth = width >= (isTamil ? 760 : 620);
              final showTagline = width >= 380;

              if (showFullDesktopNav) {
                return Row(
                  children: [
                    Flexible(child: AppBrandMark(showTagline: showTagline)),
                    const SizedBox(width: 16),
                    TextButton(
                      onPressed: onHowItWorks,
                      child: Text(l10n.navHowItWorks),
                    ),
                    TextButton(
                      onPressed: onPrivacyTrust,
                      child: Text(l10n.navPrivacyTrust),
                    ),
                    TextButton(
                      onPressed: onSampleCase,
                      child: Text(l10n.navSampleCase),
                    ),
                    const SizedBox(width: 12),
                    const LanguageSwitcher(),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: onSignIn,
                      child: Text(l10n.actionSignIn),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: onGetStarted,
                      child: Text(l10n.actionGetStarted),
                    ),
                  ],
                );
              }

              if (showCompactTabletAuth) {
                return Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AppBrandMark(showTagline: showTagline),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const LanguageSwitcher(),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: onSignIn,
                      child: Text(l10n.actionSignIn),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: onGetStarted,
                      child: Text(l10n.actionGetStarted),
                    ),
                    const SizedBox(width: 4),
                    _HeaderOverflowMenu(
                      includeAuthActions: false,
                      onHowItWorks: onHowItWorks,
                      onPrivacyTrust: onPrivacyTrust,
                      onSampleCase: onSampleCase,
                      onSignIn: onSignIn,
                      onGetStarted: onGetStarted,
                    ),
                  ],
                );
              }

              // Mobile / narrow layout: logo + language switcher + menu
              return Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AppBrandMark(showTagline: showTagline),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const LanguageSwitcher(),
                  const SizedBox(width: 4),
                  _HeaderOverflowMenu(
                    includeAuthActions: true,
                    onHowItWorks: onHowItWorks,
                    onPrivacyTrust: onPrivacyTrust,
                    onSampleCase: onSampleCase,
                    onSignIn: onSignIn,
                    onGetStarted: onGetStarted,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

enum _HeaderMenuAction {
  howItWorks,
  privacyTrust,
  sampleCase,
  signIn,
  getStarted,
}

class _HeaderOverflowMenu extends StatelessWidget {
  const _HeaderOverflowMenu({
    required this.includeAuthActions,
    required this.onHowItWorks,
    required this.onPrivacyTrust,
    required this.onSampleCase,
    required this.onSignIn,
    required this.onGetStarted,
  });

  final bool includeAuthActions;
  final VoidCallback onHowItWorks;
  final VoidCallback onPrivacyTrust;
  final VoidCallback onSampleCase;
  final VoidCallback onSignIn;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopupMenuButton<_HeaderMenuAction>(
      tooltip: l10n.navHowItWorks,
      icon: const Icon(Icons.menu, color: AppColors.primaryNavy),
      color: AppColors.surface,
      onSelected: (action) {
        switch (action) {
          case _HeaderMenuAction.howItWorks:
            onHowItWorks();
          case _HeaderMenuAction.privacyTrust:
            onPrivacyTrust();
          case _HeaderMenuAction.sampleCase:
            onSampleCase();
          case _HeaderMenuAction.signIn:
            onSignIn();
          case _HeaderMenuAction.getStarted:
            onGetStarted();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _HeaderMenuAction.howItWorks,
          child: Text(l10n.navHowItWorks),
        ),
        PopupMenuItem(
          value: _HeaderMenuAction.privacyTrust,
          child: Text(l10n.navPrivacyTrust),
        ),
        PopupMenuItem(
          value: _HeaderMenuAction.sampleCase,
          child: Text(l10n.navSampleCase),
        ),
        if (includeAuthActions) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: _HeaderMenuAction.signIn,
            child: Text(l10n.actionSignIn),
          ),
          PopupMenuItem(
            value: _HeaderMenuAction.getStarted,
            child: Text(l10n.actionGetStarted),
          ),
        ],
      ],
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.trustKey,
    required this.onAnalyze,
    required this.onSignIn,
    required this.onViewDemo,
  });

  final GlobalKey trustKey;
  final VoidCallback onAnalyze;
  final VoidCallback onSignIn;
  final VoidCallback onViewDemo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isMobile = Breakpoints.of(context) == ScreenSizeClass.mobile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusPill(
          label: l10n.heroBadge,
          tone: StatusPillTone.success,
          icon: Icons.verified_outlined,
        ),
        const SizedBox(height: 18),
        Text(
          l10n.heroHeadline,
          style:
              (isMobile
                      ? theme.textTheme.displayMedium
                      : theme.textTheme.displayLarge)
                  ?.copyWith(color: AppColors.primaryNavy),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.heroSubheadline,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: onAnalyze,
              icon: const Icon(Icons.description_outlined, size: 18),
              label: Text(l10n.heroCtaAnalyze),
            ),
            OutlinedButton(
              onPressed: onViewDemo,
              child: Text(l10n.heroCtaDemo),
            ),
            if (isMobile)
              TextButton(onPressed: onSignIn, child: Text(l10n.actionSignIn)),
          ],
        ),
        const SizedBox(height: 28),
        Container(
          key: trustKey,
          child: Wrap(
            spacing: 20,
            runSpacing: 14,
            children: [
              _TrustItem(
                icon: Icons.find_in_page_outlined,
                title: l10n.trustCitationsTitle,
                desc: l10n.trustCitationsDesc,
              ),
              _TrustItem(
                icon: Icons.lock_outline,
                title: l10n.trustPrivacyTitle,
                desc: l10n.trustPrivacyDesc,
              ),
              _TrustItem(
                icon: Icons.balance_outlined,
                title: l10n.trustHonestTitle,
                desc: l10n.trustHonestDesc,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem({
    required this.icon,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 190),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.deepTeal),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(desc, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoClaimPreviewCard extends StatelessWidget {
  const _DemoClaimPreviewCard({
    required this.claim,
    required this.onSignIn,
    required this.onOpenClause,
  });

  final ClaimRecord claim;
  final VoidCallback onSignIn;
  final VoidCallback onOpenClause;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      claim.id,
                      style: AppTypography.mono(
                        size: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      claim.hospitalName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ],
                ),
              ),
              ProvenanceBadge(provenance: claim.provenance),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  color: AppColors.surfaceContainerLow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.claimedAmountLabel,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppFormatters.currency(claim.claimedAmount),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.primaryNavy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  color: AppColors.surfaceContainerLow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preparation Readiness, Not Chance of Approval',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'No calculated score in the demo preview',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.all(14),
            color: AppColors.surfaceContainerLow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        claim.rejectionReasonTitle,
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                    StatusPill(
                      label: l10n.statusRejected,
                      tone: StatusPillTone.error,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  claim.rejectionReasonSummary,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (claim.citedClause != null) ...[
            const SizedBox(height: 12),
            CitationChip(clause: claim.citedClause!, onTap: onOpenClause),
          ],
        ],
      ),
    );
  }
}
