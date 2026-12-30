import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/shared/data/mock_repository.dart';
import '../../l10n/app_localizations.dart';
import '../router/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_brand_mark.dart';
import '../widgets/disclaimer_banner.dart';
import '../widgets/language_switcher.dart';
import 'breakpoints.dart';

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.location,
    this.matchPrefix,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final String location;
  final String? matchPrefix;
  final int badgeCount;

  bool isSelected(String currentPath) {
    if (matchPrefix != null) return currentPath.startsWith(matchPrefix!);
    return currentPath == location || currentPath.startsWith('$location/');
  }
}

/// Adaptive authenticated application shell:
/// - Desktop (>=1024px): Persistent 260px dark navy sidebar + sticky 64px top bar
/// - Tablet (768–1023px): Compact NavigationRail + top bar
/// - Mobile (<768px): Compact AppBar + Drawer + fixed bottom NavigationBar
class AdaptiveScaffold extends ConsumerWidget {
  const AdaptiveScaffold({
    super.key,
    required this.child,
    required this.currentPath,
  });

  final Widget child;
  final String currentPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final activeClaimId = ref.watch(activeClaimIdProvider);
    final workspaceLocation = activeClaimId.isEmpty ? AppRoutes.claims : null;
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final userAsync = ref.watch(currentUserProvider);
    final userInitials = userAsync.when(
      data: (user) => user.initials,
      loading: () => '',
      error: (error, stackTrace) => '',
    );
    final userName = userAsync.when(
      data: (user) => user.fullName,
      loading: () => '',
      error: (error, stackTrace) => '',
    );
    final sizeClass = Breakpoints.of(context);

    final navItems = [
      _NavItem(
        icon: Icons.dashboard_outlined,
        label: l10n.navDashboard,
        location: AppRoutes.dashboard,
      ),
      _NavItem(
        icon: Icons.folder_open_outlined,
        label: l10n.navMyClaims,
        location: AppRoutes.claims,
      ),
      _NavItem(
        icon: Icons.description_outlined,
        label: l10n.navDocumentCenter,
        location: workspaceLocation ?? AppRoutes.docUploadCenter(activeClaimId),
        matchPrefix: activeClaimId.isEmpty
            ? null
            : '/claims/$activeClaimId/documents',
      ),
      _NavItem(
        icon: Icons.troubleshoot_outlined,
        label: l10n.navAiAnalysis,
        location:
            workspaceLocation ?? AppRoutes.analysisOverview(activeClaimId),
        matchPrefix: activeClaimId.isEmpty
            ? null
            : '/claims/$activeClaimId/analysis',
      ),
      _NavItem(
        icon: Icons.edit_document,
        label: l10n.navAppealWorkspace,
        location: workspaceLocation ?? AppRoutes.appealOverview(activeClaimId),
        matchPrefix: activeClaimId.isEmpty
            ? null
            : '/claims/$activeClaimId/appeal',
      ),
      _NavItem(
        icon: Icons.timeline_outlined,
        label: l10n.navAppealTracker,
        location: workspaceLocation ?? AppRoutes.tracking(activeClaimId),
        matchPrefix: activeClaimId.isEmpty
            ? null
            : '/claims/$activeClaimId/tracking',
      ),
      _NavItem(
        icon: Icons.notifications_outlined,
        label: l10n.navNotifications,
        location: AppRoutes.notifications,
        badgeCount: unreadCount,
      ),
      _NavItem(
        icon: Icons.settings_outlined,
        label: l10n.navAccountSettings,
        location: AppRoutes.accountProfile,
        matchPrefix: '/account',
      ),
    ];

    final topBar = _TopBar(
      userInitials: userInitials,
      userName: userName,
      unreadCount: unreadCount,
      showMenuButton: sizeClass == ScreenSizeClass.mobile,
      showSearchField: sizeClass == ScreenSizeClass.desktop,
      currentPath: currentPath,
    );

    if (sizeClass == ScreenSizeClass.desktop) {
      return Scaffold(
        body: Row(
          children: [
            _DesktopSidebar(
              items: navItems,
              currentPath: currentPath,
              faqLabel: l10n.navHelpFaq,
            ),
            Expanded(
              child: Column(
                children: [
                  topBar,
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (sizeClass == ScreenSizeClass.tablet) {
      final selectedIndex = _findSelectedIndex(navItems, currentPath);
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: AppTokens.navigationRailWidth,
              color: AppColors.sidebarBackground,
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    const AppBrandMark(darkSurface: true, compact: true),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: navItems.length,
                        itemBuilder: (context, index) {
                          final item = navItems[index];
                          final selected = index == selectedIndex;
                          return Tooltip(
                            message: item.label,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: IconButton(
                                onPressed: () => context.go(item.location),
                                style: IconButton.styleFrom(
                                  backgroundColor: selected
                                      ? AppColors.sidebarActiveItem
                                      : Colors.transparent,
                                  foregroundColor: selected
                                      ? Colors.white
                                      : AppColors.sidebarText,
                                  minimumSize: const Size(48, 44),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: Badge(
                                  isLabelVisible: item.badgeCount > 0,
                                  label: Text('${item.badgeCount}'),
                                  child: Icon(item.icon, size: 22),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  topBar,
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Mobile (<768px): compact top bar + drawer + bottom NavigationBar (top 5 tabs)
    final mobileTabs = navItems.take(5).toList();
    final mobileIndex = _findSelectedIndex(mobileTabs, currentPath).clamp(0, 4);

    return Scaffold(
      drawer: Drawer(
        backgroundColor: AppColors.sidebarBackground,
        child: _DesktopSidebar(
          items: navItems,
          currentPath: currentPath,
          faqLabel: l10n.navHelpFaq,
          closeDrawerOnTap: true,
        ),
      ),
      body: Column(
        children: [
          topBar,
          Expanded(child: child),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: mobileIndex,
          onDestinationSelected: (index) =>
              context.go(mobileTabs[index].location),
          destinations: [
            for (final item in mobileTabs)
              NavigationDestination(
                icon: Icon(item.icon),
                label: item.label.split(' ').first,
              ),
          ],
        ),
      ),
    );
  }

  int _findSelectedIndex(List<_NavItem> items, String path) {
    final idx = items.indexWhere((i) => i.isSelected(path));
    return idx >= 0 ? idx : 0;
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.items,
    required this.currentPath,
    required this.faqLabel,
    this.closeDrawerOnTap = false,
  });

  final List<_NavItem> items;
  final String currentPath;
  final String faqLabel;
  final bool closeDrawerOnTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppTokens.sidebarWidth,
      color: AppColors.sidebarBackground,
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppBrandMark(darkSurface: true),
              ),
            ),
            const Divider(color: AppColors.sidebarDivider, height: 1),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final selected = item.isSelected(currentPath);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Material(
                      color: selected
                          ? AppColors.sidebarActiveItem
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          if (closeDrawerOnTap) {
                            Navigator.of(context).pop();
                          }
                          context.go(item.location);
                        },
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: AppTokens.minTapTarget,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item.icon,
                                size: 20,
                                color: selected
                                    ? Colors.white
                                    : AppColors.sidebarMutedText,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: selected
                                            ? Colors.white
                                            : AppColors.sidebarText,
                                        fontWeight: selected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                      ),
                                ),
                              ),
                              if (item.badgeCount > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.tealAccent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${item.badgeCount}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontSize: 11,
                                        ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: DisclaimerBanner(compact: true),
            ),
            const Divider(color: AppColors.sidebarDivider, height: 1),
            InkWell(
              onTap: () {
                if (closeDrawerOnTap) Navigator.of(context).pop();
                context.go(AppRoutes.accountFaq);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      faqLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.sidebarMutedText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerStatefulWidget {
  const _TopBar({
    required this.userInitials,
    required this.userName,
    required this.unreadCount,
    required this.showMenuButton,
    required this.showSearchField,
    required this.currentPath,
  });

  final String userInitials;
  final String userName;
  final int unreadCount;
  final bool showMenuButton;
  final bool showSearchField;
  final String currentPath;

  @override
  ConsumerState<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends ConsumerState<_TopBar> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: AppTokens.topBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          if (widget.showMenuButton)
            Builder(
              builder: (context) => IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu),
              ),
            ),
          if (widget.showSearchField)
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: TextField(
                  key: const ValueKey('global-claim-search'),
                  controller: _searchController,
                  onChanged: (value) {
                    ref.read(claimSearchProvider.notifier).setQuery(value);
                    if (widget.currentPath != AppRoutes.claims &&
                        value.trim().isNotEmpty) {
                      context.go(AppRoutes.claims);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: l10n.searchPlaceholder,
                    prefixIcon: const Icon(Icons.search, size: 18),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    fillColor: AppColors.surfaceContainerLow,
                  ),
                ),
              ),
            )
          else
            const Expanded(child: AppBrandMark(compact: false)),
          const SizedBox(width: 12),
          if (!widget.showMenuButton) ...[
            const LanguageSwitcher(),
            const SizedBox(width: 8),
          ],
          IconButton(
            onPressed: () => context.go(AppRoutes.notifications),
            icon: Badge(
              isLabelVisible: widget.unreadCount > 0,
              label: Text('${widget.unreadCount}'),
              child: const Icon(Icons.notifications_outlined, size: 22),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () => context.go(AppRoutes.profileOverview),
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.surfaceContainer,
                    child: Text(
                      widget.userInitials,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.primaryNavy),
                    ),
                  ),
                  if (widget.showSearchField) ...[
                    const SizedBox(width: 8),
                    Text(
                      widget.userName,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
