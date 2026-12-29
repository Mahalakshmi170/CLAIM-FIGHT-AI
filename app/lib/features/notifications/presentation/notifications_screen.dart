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
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final Set<String> _readIds = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ta = ref.watch(localeProvider).languageCode == 'ta';
    final notifications = ref.watch(notificationsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTokens.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: ta ? 'அறிவிப்பு மையம்' : 'Notification Center',
                subtitle: l10n.assistanceOnlyShort,
                trailing: OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _readIds
                      ..clear()
                      ..addAll(notifications.map((item) => item.id));
                  }),
                  icon: const Icon(Icons.done_all, size: 18),
                  label: Text(ta ? 'அனைத்தையும் படித்ததாக குறி' : 'Mark all as read'),
                ),
              ),
              const SizedBox(height: 20),
              for (final item in notifications) _NotificationCard(
                item: item,
                isRead: item.isRead || _readIds.contains(item.id),
                onRead: () => setState(() => _readIds.add(item.id)),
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
    required this.ta,
  });

  final AppNotificationItem item;
  final bool isRead;
  final VoidCallback onRead;
  final bool ta;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        color: isRead ? AppColors.surface : AppColors.surfaceContainerLow,
        borderColor: isRead ? AppColors.outlineVariant : AppColors.primaryContainer,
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
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),
                const Spacer(),
                if (!isRead)
                  TextButton(
                    onPressed: onRead,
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
