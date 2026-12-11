import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../catalog/domain/service.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';

/// Full service search with debounce.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _ctrl;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _ctrl = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _query.trim().isEmpty
        ? null
        : ref.watch(servicesProvider(
            (categoryId: null, query: _query.trim(), popular: false, recommended: false)));

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          autofocus: widget.initialQuery.isEmpty,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Search services…',
            border: InputBorder.none,
            filled: false,
          ),
          onChanged: (v) => setState(() => _query = v),
          onSubmitted: (v) => setState(() => _query = v),
        ),
        actions: [
          if (_ctrl.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _ctrl.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body: _query.trim().isEmpty
          ? _recentSearches(context)
          : results!.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, __) => Center(child: Text('Search failed: $e')),
              data: (services) => services.isEmpty
                  ? Center(
                      child: Text('No services found for "$_query"',
                          style: Theme.of(context).textTheme.bodyMedium))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: services.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _SearchResultTile(service: services[i]),
                    ),
            ),
    );
  }

  Widget _recentSearches(BuildContext context) {
    // Backend may provide trending searches; show category shortcuts.
    final categories = ref.watch(categoriesProvider).value ?? [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Browse categories',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in categories.take(10))
              ActionChip(
                label: Text(c.name),
                onPressed: () =>
                    context.push('/category/${c.id}?name=${Uri.encodeComponent(c.name)}'),
              ),
          ],
        ),
      ],
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({required this.service});
  final Service service;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 64,
            height: 64,
            child: service.imageUrl != null
                ? Image.network(service.imageUrl!, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imgFallback(context))
                : _imgFallback(context),
          ),
        ),
        title: Text(service.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          [
            if (service.rating != null) '★ ${service.rating!.toStringAsFixed(1)}',
            if (service.estimatedDurationMins != null)
              '${service.estimatedDurationMins} min',
            if (service.distanceKm != null)
              '${service.distanceKm!.toStringAsFixed(1)} km',
          ].join('  ·  '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: service.basePrice != null
            ? Text('₹${service.basePrice!.toStringAsFixed(0)}',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.primary))
            : null,
        onTap: () => context.push('/service/${service.id}'),
      ),
    );
  }

  Widget _imgFallback(BuildContext context) => Container(
        color: Theme.of(context)
            .colorScheme
            .primary
            .withValues(alpha: 0.08),
        child: Icon(Icons.home_repair_service_rounded,
            color: Theme.of(context).colorScheme.primary),
      );
}
