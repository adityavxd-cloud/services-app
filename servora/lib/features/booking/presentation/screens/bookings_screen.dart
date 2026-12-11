import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/booking.dart';
import '../providers/booking_providers.dart';

/// Booking list with status chips; tap → detail with progress timeline.
class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: bookings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => Center(child: Text('Failed to load bookings')),
        data: (list) => list.isEmpty
            ? _empty(context)
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(bookingsProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _BookingTile(booking: list[i]),
                ),
              ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_month_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text('No bookings yet',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('Book a service and track it here.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          FilledButton.tonal(
            onPressed: () => context.go('/home'),
            child: const Text('Explore services'),
          ),
        ],
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({required this.booking});
  final Booking booking;

  Color _statusColor(BookingStatus s) => switch (s) {
        BookingStatus.completed => Colors.green,
        BookingStatus.cancelled || BookingStatus.disputed => Colors.red,
        BookingStatus.inProgress || BookingStatus.providerOnTheWay =>
          Colors.blue,
        _ => Colors.orange,
      };

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(booking.status);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/bookings/${booking.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('#${booking.id} · ${booking.serviceTitle}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(booking.status.label,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: color)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                [
                  if (booking.scheduledAt != null)
                    DateFormat('d MMM, h:mm a')
                        .tryFormat(DateTime.tryParse(booking.scheduledAt!) ??
                            DateTime.now()),
                  if (booking.amount != null)
                    '₹${booking.amount!.toStringAsFixed(0)}',
                  if (booking.providerName != null)
                    booking.providerName!,
                ].join('  ·  '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension on DateFormat {
  String tryFormat(DateTime d) {
    try {
      return format(d);
    } catch (_) {
      return '';
    }
  }
}
