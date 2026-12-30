import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/provenance_badge.dart';
import '../../../features/shared/data/mock_repository.dart';
import '../../../features/shared/domain/models.dart';
import '../../../l10n/app_localizations.dart';

/// S11 - Notification center.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _updating = false;

  Future<void> _markRead(String notificationId) async {
    setState(() => _updating = true);
    try {
      if (ref.read(useMockRepositoriesProvider)) {
        ref.read(demoNotificationsProvider.notifier).markRead(notificationId);
      } else {
        await ref
            .read(apiClaimRepositoryProvider)
            .markNotificationRead(notificationId);
      }
      ref.invalidate(notificationsProvider);
    } on DioException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update notification.')),
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _markAllRead() async {
    setState(() => _updating = true);
    try {
      if (ref.read(useMockRepositoriesProvider)) {
        ref.read(demoNotificationsProvider.notifier).markAllRead();
      } else {
        await ref.read(apiClaimRepositoryProvider).markAllNotificationsRead();
      }
      ref.invalidate(notificationsProvider);
    } on DioException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update notifications.')),
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final notificationsAsync = ref.watch(notificationsProvider);
    final notifications = notificationsAsync.asData?.value ?? const [];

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
                title: ta ? 'அறிவிப்பு மையம்' : 'Notification Center',
                subtitle: l10n.assistanceOnlyShort,
                trailing: OutlinedButton.icon(
                  onPressed:
                      _updating ||
                          notifications.isEmpty ||
                          notifications.every((item) => item.isRead)
                      ? null
                      : _markAllRead,
                  icon: const Icon(Icons.done_all, size: 18),
                  label: Text(
                    ta ? 'அனைத்தையும் படித்ததாக குறி' : 'Mark all as read',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (notificationsAsync.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (notificationsAsync.hasError)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ta
                            ? 'அறிவிப்புகளை ஏற்ற முடியவில்லை: ${notificationsAsync.error}'
                            : 'Could not load notifications: ${notificationsAsync.error}',
                      ),
                      TextButton(
                        onPressed: () => ref.invalidate(notificationsProvider),
                        child: Text(ta ? 'மீண்டும் முயற்சி' : 'Retry'),
                      ),
                    ],
                  ),
                )
              else if (notifications.isEmpty)
                AppCard(
                  child: Text(
                    ta ? 'அறிவிப்புகள் இல்லை.' : 'No notifications yet.',
                  ),
                )
              else
                for (final item in notifications)
                  _NotificationCard(
                    item: item,
                    isRead: item.isRead,
                    onRead: () => _markRead(item.id),
                    isUpdating: _updating,
                    ta: ta,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.isRead,
    required this.onRead,
    required this.isUpdating,
    required this.ta,
  });

  final AppNotificationItem item;
  final bool isRead;
  final VoidCallback onRead;
  final bool isUpdating;
  final bool ta;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        color: isRead ? AppColors.surface : AppColors.surfaceContainerLow,
        borderColor: isRead
            ? AppColors.outlineVariant
            : AppColors.primaryContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primaryNavy,
                      fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ProvenanceBadge(provenance: item.provenance),
              ],
            ),
            const SizedBox(height: 6),
            Text(item.subtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  item.timestampLabel,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.onSurfaceVariant),
                ),
                const Spacer(),
                if (!isRead)
                  TextButton(
                    onPressed: isUpdating ? null : onRead,
                    child: Text(ta ? 'படித்ததாக குறி' : 'Mark as read'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
