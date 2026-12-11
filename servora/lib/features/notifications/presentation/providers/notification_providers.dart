import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/app_notification.dart';

final notificationsProvider =
    FutureProvider<List<AppNotification>>((ref) async {
  final res = await ApiClient.dio.get('/notifications');
  final list = res.data is Map
      ? (res.data['data'] ?? res.data['items'] ?? []) as List
      : res.data as List;
  return list
      .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
      .toList();
});
