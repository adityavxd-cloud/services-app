import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../catalog/domain/service.dart';
import '../../../catalog/domain/service_category.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../widgets/service_card.dart';

/// Customer home: location bar, search, dynamic categories, offers,
/// popular / recommended / nearby services — all backend-driven.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(selectedLocationProvider);
    final categories = ref.watch(categoriesProvider);
    final popular = ref.watch(popularServicesProvider);
    final recommended = ref.watch(recommendedServicesProvider);
    final nearby = ref.watch(nearbyServicesProvider);
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(categoriesProvider);
          ref.invalidate(popularServicesProvider);
          ref.invalidate(recommendedServicesProvider);
          ref.invalidate(nearbyServicesProvider);
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              title: _LocationBar(location: location),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => context.go('/notifications'),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hi${user != null && user.name != null ? ', ${user.name}' : ''} 👋',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 12),
                    _SearchBar(),
                    const SizedBox(height: 20),
                    _OffersStrip(),
                    const SizedBox(height: 24),
                    _SectionHeader(
                      title: 'Categories',
                      onSeeAll: () {},
                    ),
                    const SizedBox(height: 12),
                    categories.when(
                      loading: () => const _CategorySkeleton(),
                      error: (_, __) => const _CategoryFallback(),
                      data: (cats) => _CategoryGrid(categories: cats),
                    ),
                  ],
                ),
              ),
            ),
            _ServiceSection(
              title: 'Popular services',
              async: popular,
              emptyText: 'No popular services yet',
            ),
            _ServiceSection(
              title: 'Recommended for you',
              async: recommended,
              emptyText: 'Recommendations will appear here',
            ),
            _ServiceSection(
              title: 'Nearby services',
              async: nearby,
              emptyText: location == null
                  ? 'Enable location to see nearby services'
                  : 'No services nearby right now',
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _LocationBar extends ConsumerWidget {
  const _LocationBar({required this.location});
  final SelectedLocation? location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push('/location-picker'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on_rounded,
                color: Colors.red, size: 20),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                location?.label ?? 'Set location',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => context.push('/search'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest
              .withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Text('Search services, categories…',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _OffersStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Promo banners come from backend config; static fallback for now.
    return SizedBox(
      height: 120,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _Banner(
            gradient: const [Color(0xFF4F46E5), Color(0xFF7C3AED)],
            title: 'Flat 20% off',
            subtitle: 'on home cleaning services',
          ),
          const SizedBox(width: 12),
          _Banner(
            gradient: const [Color(0xFF059669), Color(0xFF0D9488)],
            title: 'Monsoon Special',
            subtitle: 'AC & appliance repair',
          ),
          const SizedBox(width: 12),
          _Banner(
            gradient: const [Color(0xFFD97706), Color(0xFFDC2626)],
            title: 'New users',
            subtitle: 'extra ₹100 off first booking',
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.gradient, required this.title, required this.subtitle});
  final List<Color> gradient;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradient),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onSeeAll});
  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        if (onSeeAll != null)
          TextButton(onPressed: onSeeAll, child: const Text('See all')),
      ],
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories});
  final List<ServiceCategory> categories;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: categories.length,
      itemBuilder: (_, i) {
        final c = categories[i];
        return _CategoryTile(category: c);
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});
  final ServiceCategory category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/category/${category.id}?name=${Uri.encodeComponent(category.name)}'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(categoryIcon(category.icon),
                color: Theme.of(context).colorScheme.primary, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            category.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Maps backend icon names to Material icons.
IconData categoryIcon(String name) => switch (name.toLowerCase()) {
      'cleaning' => Icons.cleaning_services_rounded,
      'electrical' => Icons.electrical_services_rounded,
      'plumbing' => Icons.plumbing_rounded,
      'painting' => Icons.palette_rounded,
      'beauty' || 'wellness' => Icons.spa_rounded,
      'healthcare' || 'health' => Icons.local_hospital_rounded,
      'education' => Icons.school_rounded,
      'transport' || 'transportation' => Icons.local_taxi_rounded,
      'events' || 'event' => Icons.celebration_rounded,
      'professional' => Icons.work_outline_rounded,
      'automotive' || 'car' => Icons.directions_car_rounded,
      'pet' => Icons.pets_rounded,
      'construction' => Icons.construction_rounded,
      'appliance' || 'repair' => Icons.build_rounded,
      'home' => Icons.home_repair_service_rounded,
      _ => Icons.grid_view_rounded,
    };

class _CategorySkeleton extends StatelessWidget {
  const _CategorySkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.85,
      children: List.generate(
          8, (_) => const Card(child: SizedBox.expand())),
    );
  }
}

/// Shown when backend categories are unreachable — keeps app usable.
class _CategoryFallback extends StatelessWidget {
  const _CategoryFallback();

  static const _fallback = [
    ('Home Services', Icons.home_repair_service_rounded),
    ('Cleaning', Icons.cleaning_services_rounded),
    ('Appliance Repair', Icons.build_rounded),
    ('Beauty & Wellness', Icons.spa_rounded),
    ('Healthcare', Icons.local_hospital_rounded),
    ('Education', Icons.school_rounded),
    ('Transportation', Icons.local_taxi_rounded),
    ('Events', Icons.celebration_rounded),
    ('Professional', Icons.work_outline_rounded),
    ('Automotive', Icons.directions_car_rounded),
    ('Pet Care', Icons.pets_rounded),
    ('Construction', Icons.construction_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.85,
      children: [
        for (final (label, icon) in _fallback)
          _FallbackTile(label: label, icon: icon),
      ],
    );
  }
}

class _FallbackTile extends StatelessWidget {
  const _FallbackTile({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/search?q=${Uri.encodeComponent(label)}'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon,
                color: Theme.of(context).colorScheme.primary, size: 26),
          ),
          const SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ServiceSection extends StatelessWidget {
  const _ServiceSection({
    required this.title,
    required this.async,
    required this.emptyText,
  });

  final String title;
  final AsyncValue<List<Service>> async;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return async.when(
      loading: () => const SliverToBoxAdapter(
          child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()))),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
      data: (services) {
        if (services.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(emptyText,
                  style: Theme.of(context).textTheme.bodySmall),
            ),
          );
        }
        return SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: _SectionHeader(title: title),
              ),
              SizedBox(
                height: 190,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: services.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => ServiceCard(service: services[i]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
