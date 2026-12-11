import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';

/// Reviews the customer has written across bookings/services.
final myReviewsProvider = FutureProvider<List<dynamic>>((ref) async {
  final res = await ApiClient.dio.get('/reviews/mine');
  final list = res.data is Map
      ? (res.data['data'] ?? res.data['items'] ?? []) as List
      : res.data as List;
  return list;
});

class ReviewsScreen extends ConsumerWidget {
  const ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(myReviewsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My reviews')),
      body: reviews.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => Center(
            child: Text('Could not load reviews',
                style: Theme.of(context).textTheme.bodyMedium)),
        data: (list) => list.isEmpty
            ? Center(
                child: Text('No reviews yet — rate services after '
                    'a completed booking.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final r = list[i] as Map<String, dynamic>;
                  return Card(
                    child: ListTile(
                      title: Text(
                          r['serviceTitle'] ?? r['service']?['title'] ?? 'Service',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: List.generate(
                              5,
                              (s) => Icon(Icons.star_rounded,
                                  size: 16,
                                  color: s < (r['rating'] ?? 0)
                                      ? Colors.amber
                                      : Colors.grey.shade300),
                            ),
                          ),
                          if (r['comment'] != null)
                            Text(r['comment'].toString()),
                        ],
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
      ),
    );
  }
}
