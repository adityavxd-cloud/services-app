import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../catalog/presentation/providers/catalog_providers.dart';

/// Service detail: media, description, inclusions/exclusions,
/// price, duration, ratings & reviews, availability — then Book Now.
class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(serviceDetailProvider(serviceId));

    return detail.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator())),
      error: (e, __) => Scaffold(
          body: Center(child: Text('Could not load service: $e'))),
      data: (s) => Scaffold(
      body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: s.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: s.imageUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => _imgFallback(context))
                    : _imgFallback(context),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.favorite_border_rounded),
                  tooltip: 'Save to favourites',
                  onPressed: () => ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(
                          content: Text('Added to favourites'))),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(s.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                        ),
                        if (s.rating != null)
                          Chip(
                            avatar: const Icon(Icons.star_rounded,
                                size: 16, color: Colors.amber),
                            label: Text(
                                '${s.rating!.toStringAsFixed(1)} (${s.reviewCount})'),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (s.estimatedDurationMins != null)
                          _metaChip(context,
                              Icons.schedule_rounded,
                              '~${s.estimatedDurationMins} min'),
                        if (s.distanceKm != null)
                          _metaChip(context, Icons.near_me_rounded,
                              '${s.distanceKm!.toStringAsFixed(1)} km away'),
                        for (final offer in s.offers)
                          _metaChip(context, Icons.local_offer_rounded, offer,
                              color: Colors.green),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (s.basePrice != null)
                      Text(
                        '₹${s.basePrice!.toStringAsFixed(0)}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w800),
                      ),
                    if (s.description != null) ...[
                      const SizedBox(height: 16),
                      Text('About this service',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(s.description!,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                    if (s.inclusions.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text('What\'s included',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      for (final i in s.inclusions)
                        _bullet(context, Icons.check_circle_outline_rounded,
                            i),
                    ],
                    if (s.exclusions.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text('Not included',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      for (final e in s.exclusions)
                        _bullet(context, Icons.cancel_outlined, e,
                            color: Colors.red.shade400),
                    ],
                    if (s.availableSlots.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text('Available slots',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final slot in s.availableSlots)
                            Chip(label: Text(slot)),
                        ],
                      ),
                    ],
                    if (s.reviews.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text('Reviews',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      for (final r in s.reviews.take(5)) _reviewTile(context, r),
                    ],
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.calendar_month_rounded),
              label: const Text('Book now'),
              onPressed: () => context.push('/booking/${s.id}'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _metaChip(BuildContext context, IconData icon, String label,
      {Color? color}) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _bullet(BuildContext context, IconData icon, String text,
      {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color ?? Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }

  Widget _reviewTile(BuildContext context, dynamic r) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        dense: true,
        leading: CircleAvatar(child: Text((r.customerName ?? 'C')[0])),
        title: Row(
          children: [
            Expanded(child: Text(r.customerName ?? 'Customer')),
            Row(
              children: List.generate(
                5,
                (i) => Icon(Icons.star_rounded,
                    size: 14,
                    color: i < r.rating ? Colors.amber : Colors.grey.shade300),
              ),
            ),
          ],
        ),
        subtitle: r.comment != null ? Text(r.comment!) : null,
      ),
    );
  }

  Widget _imgFallback(BuildContext context) => Container(
        color: Theme.of(context)
            .colorScheme
            .primary
            .withValues(alpha: 0.08),
        child: Icon(Icons.home_repair_service_rounded,
            size: 64, color: Theme.of(context).colorScheme.primary),
      );
}
