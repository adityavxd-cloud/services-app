import '../../../core/network/api_client.dart';
import '../domain/service.dart';
import '../domain/service_category.dart';

/// Catalog endpoints: categories, services, search, nearby, detail.
class CatalogRepository {
  Future<List<ServiceCategory>> fetchCategories() async {
    final res = await ApiClient.dio.get('/catalog/categories');
    final list = res.data is Map
        ? (res.data['data'] ?? res.data['items'] ?? []) as List
        : res.data as List;
    return list
        .map((e) => ServiceCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Service>> fetchServices({
    String? categoryId,
    String? query,
    double? lat,
    double? lng,
    bool popular = false,
    bool recommended = false,
    int page = 1,
    int limit = 20,
  }) async {
    final res = await ApiClient.dio.get('/catalog/services', queryParameters: {
      if (categoryId != null) 'categoryId': categoryId,
      if (query != null && query.isNotEmpty) 'q': query,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (popular) 'popular': true,
      if (recommended) 'recommended': true,
      'page': page,
      'limit': limit,
    });
    final body = res.data;
    final list = body is Map
        ? (body['data'] ?? body['items'] ?? []) as List
        : body as List;
    return list
        .map((e) => Service.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ServiceDetail> fetchServiceDetail(String id) async {
    final res = await ApiClient.dio.get('/catalog/services/$id');
    final body = res.data is Map && res.data['data'] is Map
        ? res.data['data'] as Map<String, dynamic>
        : res.data as Map<String, dynamic>;
    return ServiceDetail.fromJson(body);
  }

  /// Whether the backend can serve a given location (PIN/area coverage).
  Future<bool> checkCoverage({
    double? lat,
    double? lng,
    String? pincode,
  }) async {
    final res = await ApiClient.dio.get('/catalog/coverage',
        queryParameters: {
          if (lat != null) 'lat': lat,
          if (lng != null) 'lng': lng,
          if (pincode != null) 'pincode': pincode,
        });
    final body = res.data;
    return body is Map ? (body['covered'] ?? body['data']?['covered'] ?? false) == true : false;
  }
}
