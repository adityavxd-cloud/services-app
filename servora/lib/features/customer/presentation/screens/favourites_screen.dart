import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../catalog/domain/service.dart';

/// Favourite services saved by the customer.
final favouritesProvider = FutureProvider<List<Service>>((ref) async {
  final res = await ApiClient.dio.get('/favorites');
  final list = res.data is Map
      ? (res.data['data'] ?? res.data['items'] ?? []) as List
      : res.data as List;
  return list
      .map((e) => Service.fromJson(
          e is Map && e['service'] is Map
              ? e['service'] as Map<String, dynamic>
              : e as Map<String, dynamic>))
      .toList();
});

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favouritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Favourite services')),
      body: favs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => Center(
            child: Text('Could not load favourites',
                style: Theme.of(context).textTheme.bodyMedium)),
        data: (list) => list.isEmpty
            ? Center(
                child: Text('No favourites yet — tap the heart on a '
                    'service to save it.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => Card(
                  child: ListTile(
                    leading: Icon(Icons.favorite_rounded,
                        color: Colors.red.shade400),
                    title: Text(list[i].title,
                        style:
                            const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: list[i].basePrice != null
                        ? Text(
                            '₹${list[i].basePrice!.toStringAsFixed(0)}')
                        : null,
                    trailing:
                        const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        context.push('/service/${list[i].id}'),
                  ),
                ),
              ),
      ),
    );
  }
}
