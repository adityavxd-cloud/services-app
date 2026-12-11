import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/notification_providers.dart';

/// Notification centre — booking updates, payment alerts, offers.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notifications.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => Center(
            child: Text('Could not load notifications',
                style: Theme.of(context).textTheme.bodyMedium)),
        data: (list) => list.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.notifications_none_rounded,
                        size: 56,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text('No notifications yet',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('Booking updates and offers will appear here.',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(notificationsProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _NotificationTile(n: list[i]),
                ),
              ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.n});
  final dynamic n;

  IconData get _icon => switch ((n.type ?? '').toLowerCase()) {
        'booking' => Icons.calendar_month_rounded,
        'payment' => Icons.payment_rounded,
        'offer' => Icons.local_offer_rounded,
        _ => Icons.notifications_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      color: n.read
          ? null
          : Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context)
              .colorScheme
              .primary
              .withValues(alpha: 0.1),
          child: Icon(_icon,
              size: 20, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(n.title,
            style: TextStyle(
                fontWeight: n.read ? FontWeight.w500 : FontWeight.w700)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (n.body != null) Text(n.body!),
            if (n.createdAt != null)
              Text(
                DateFormat('d MMM, h:mm a')
                    .format(DateTime.tryParse(n.createdAt!) ??
                        DateTime.now()),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        isThreeLine: n.body != null,
      ),
    );
  }
}
