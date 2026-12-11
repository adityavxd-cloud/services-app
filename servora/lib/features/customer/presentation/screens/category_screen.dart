import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../widgets/service_card.dart';

/// Services within one category.
class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key, required this.categoryId, this.name});

  final String categoryId;
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesProvider(
        (categoryId: categoryId, query: null, popular: false, recommended: false)));

    return Scaffold(
      appBar: AppBar(title: Text(name ?? 'Category')),
      body: services.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => Center(child: Text('Failed to load: $e')),
        data: (list) => list.isEmpty
            ? Center(
                child: Text('No services in this category yet',
                    style: Theme.of(context).textTheme.bodyMedium))
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: list.length,
                itemBuilder: (_, i) => ServiceCard(service: list[i]),
              ),
      ),
    );
  }
}
