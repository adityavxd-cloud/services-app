import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/booking.dart';
import '../providers/booking_providers.dart';

/// Booking detail with the full status timeline and actions
/// (pay online, cancel, invoice).
class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingDetailProvider(bookingId));

    return Scaffold(
      appBar: AppBar(title: const Text('Booking details')),
      body: booking.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => Center(child: Text('Could not load booking')),
        data: (b) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _StatusCard(booking: b),
            const SizedBox(height: 16),
            _Timeline(booking: b),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Details',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    _row('Service', b.serviceTitle),
                    if (b.scheduledAt != null)
                      _row('Scheduled', _fmt(b.scheduledAt!)),
                    if (b.address != null) _row('Address', b.address!),
                    if (b.providerName != null)
                      _row('Provider', b.providerName!),
                    if (b.instructions != null &&
                        b.instructions!.isNotEmpty)
                      _row('Instructions', b.instructions!),
                    _row('Payment',
                        b.paymentMethod == 'online'
                            ? 'Online'
                            : 'Cash after service'),
                    if (b.amount != null)
                      _row('Amount', '₹${b.amount!.toStringAsFixed(0)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (b.paymentMethod == 'online' &&
                b.paymentStatus != 'paid' &&
                b.paymentStatus != 'refunded')
              ElevatedButton.icon(
                icon: const Icon(Icons.payment_rounded),
                label: const Text('Pay now (Razorpay)'),
                onPressed: () =>
                    context.push('/booking-success-pay', extra: b),
              ),
            if (b.isCancellable) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.cancel_outlined,
                    color: Colors.red),
                label: const Text('Cancel booking',
                    style: TextStyle(color: Colors.red)),
                onPressed: () => _confirmCancel(context, ref, b),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _fmt(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    return DateFormat('EEE, d MMM yyyy, h:mm a').format(d);
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(label,
                  style: TextStyle(color: Colors.grey.shade600)),
            ),
            Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  Future<void> _confirmCancel(
      BuildContext context, WidgetRef ref, Booking b) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final ctrl = TextEditingController();
        return AlertDialog(
          title: const Text('Cancel booking?'),
          content: TextField(
            controller: ctrl,
            decoration:
                const InputDecoration(hintText: 'Reason (optional)'),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Keep')),
            FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.red),
                onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                child: const Text('Cancel booking')),
          ],
        );
      },
    );
    if (reason == null || !context.mounted) return;
    try {
      await ref
          .read(bookingActionsProvider)
          .cancel(b.id, reason: reason.isEmpty ? null : reason);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking cancelled')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not cancel: $e')));
    }
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.confirmation_number_rounded,
                size: 40,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('#${booking.id}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  Text(booking.status.label,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical timeline of the booking lifecycle.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final cancelled = booking.status == BookingStatus.cancelled ||
        booking.status == BookingStatus.disputed;
    final steps = cancelled
        ? [BookingStatus.requested, booking.status]
        : BookingStatusX.activeFlow;
    final currentIndex = steps.indexOf(booking.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Progress', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            for (var i = 0; i < steps.length; i++)
              _TimelineTile(
                label: steps[i].label,
                state: i < currentIndex
                    ? _TileState.done
                    : i == currentIndex
                        ? _TileState.current
                        : _TileState.upcoming,
                isLast: i == steps.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

enum _TileState { done, current, upcoming }

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.label,
    required this.state,
    required this.isLast,
  });

  final String label;
  final _TileState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (state) {
      _TileState.done => (Icons.check_circle_rounded, Colors.green),
      _TileState.current => (Icons.radio_button_checked_rounded, scheme.primary),
      _TileState.upcoming => (
          Icons.radio_button_off_rounded,
          scheme.onSurfaceVariant.withValues(alpha: 0.4)
        ),
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(icon, color: color, size: 22),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: state == _TileState.done
                        ? Colors.green.withValues(alpha: 0.5)
                        : scheme.outlineVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
            child: Text(
              label,
              style: TextStyle(
                fontWeight:
                    state == _TileState.current ? FontWeight.w700 : FontWeight.w500,
                color: state == _TileState.upcoming
                    ? scheme.onSurfaceVariant
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
