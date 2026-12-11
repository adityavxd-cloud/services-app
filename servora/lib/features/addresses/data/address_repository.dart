import '../../../core/network/api_client.dart';
import '../domain/address.dart';

class AddressRepository {
  Future<List<Address>> fetchAddresses() async {
    final res = await ApiClient.dio.get('/addresses');
    final list = res.data is Map
        ? (res.data['data'] ?? res.data['items'] ?? []) as List
        : res.data as List;
    return list
        .map((e) => Address.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Address> createAddress(Address address) async {
    final res = await ApiClient.dio.post('/addresses', data: address.toJson());
    final body = res.data is Map && res.data['data'] is Map
        ? res.data['data']
        : res.data;
    return Address.fromJson(body as Map<String, dynamic>);
  }

  Future<Address> updateAddress(String id, Address address) async {
    final res = await ApiClient.dio
        .put('/addresses/$id', data: address.toJson());
    final body = res.data is Map && res.data['data'] is Map
        ? res.data['data']
        : res.data;
    return Address.fromJson(body as Map<String, dynamic>);
  }

  Future<void> deleteAddress(String id) =>
      ApiClient.dio.delete('/addresses/$id');

  /// Reverse-geocode coordinates to a readable place (backend proxy to a
  /// geocoding provider, keeps API keys server-side).
  Future<Map<String, dynamic>?> reverseGeocode(
      double lat, double lng) async {
    try {
      final res = await ApiClient.dio.get('/geo/reverse',
          queryParameters: {'lat': lat, 'lng': lng});
      return res.data is Map ? res.data['data'] ?? res.data : null;
    } catch (_) {
      return null;
    }
  }

  /// Forward geocode: search city/area/PIN → suggestions.
  Future<List<Map<String, dynamic>>> searchPlaces(String query) async {
    try {
      final res = await ApiClient.dio.get('/geo/search',
          queryParameters: {'q': query});
      final list = res.data is Map
          ? (res.data['data'] ?? res.data['items'] ?? []) as List
          : res.data as List;
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return const [];
    }
  }
}
