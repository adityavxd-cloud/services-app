import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_service.dart';
import '../../../addresses/data/address_repository.dart';
import '../../../addresses/domain/address.dart';
import '../../data/catalog_repository.dart';
import '../../domain/service.dart';
import '../../domain/service_category.dart';

// ---------- Catalog ----------

final catalogRepositoryProvider =
    Provider<CatalogRepository>((ref) => CatalogRepository());

/// Dynamic categories from the backend (admin-managed).
final categoriesProvider =
    FutureProvider<List<ServiceCategory>>((ref) async {
  return ref.read(catalogRepositoryProvider).fetchCategories();
});

/// Generic service list with filters; family providers below add params.
final servicesProvider = FutureProvider.family<List<Service>,
    ({String? categoryId, String? query, bool popular, bool recommended})>(
  (ref, params) {
    final loc = ref.watch(selectedLocationProvider);
    return ref.read(catalogRepositoryProvider).fetchServices(
          categoryId: params.categoryId,
          query: params.query,
          lat: loc?.lat,
          lng: loc?.lng,
          popular: params.popular,
          recommended: params.recommended,
        );
  },
);

final popularServicesProvider = Provider<AsyncValue<List<Service>>>((ref) {
  return ref.watch(servicesProvider(
      (categoryId: null, query: null, popular: true, recommended: false)));
});

final recommendedServicesProvider =
    Provider<AsyncValue<List<Service>>>((ref) {
  return ref.watch(servicesProvider(
      (categoryId: null, query: null, popular: false, recommended: true)));
});

final nearbyServicesProvider = Provider<AsyncValue<List<Service>>>((ref) {
  final loc = ref.watch(selectedLocationProvider);
  if (loc == null) return const AsyncData([]);
  return ref.watch(servicesProvider(
      (categoryId: null, query: null, popular: false, recommended: false)));
});

final serviceDetailProvider =
    FutureProvider.family<ServiceDetail, String>((ref, id) {
  return ref.read(catalogRepositoryProvider).fetchServiceDetail(id);
});

// ---------- Location ----------

/// The location the customer is browsing services for.
/// Either GPS-detected or manually picked / saved address.
class SelectedLocation {
  const SelectedLocation({
    this.label,
    this.lat,
    this.lng,
    this.pincode,
    this.isCurrentLocation = false,
  });

  final String? label;
  final double? lat;
  final double? lng;
  final String? pincode;
  final bool isCurrentLocation;
}

final selectedLocationProvider =
    StateNotifierProvider<SelectedLocationNotifier, SelectedLocation?>(
        (ref) => SelectedLocationNotifier());

class SelectedLocationNotifier extends StateNotifier<SelectedLocation?> {
  SelectedLocationNotifier() : super(null);

  void selectCurrent(double lat, double lng, {String? label}) {
    state = SelectedLocation(
        lat: lat, lng: lng, label: label ?? 'Current location', isCurrentLocation: true);
  }

  void select(SelectedLocation loc) => state = loc;

  void clear() => state = null;
}

/// Attempts GPS detection once on app start; user can override manually.
final gpsBootstrapProvider = FutureProvider<void>((ref) async {
  final pos = await LocationService.currentPosition();
  if (pos != null) {
    ref.read(selectedLocationProvider.notifier).selectCurrent(pos.lat, pos.lng);
  }
});

// ---------- Addresses ----------

final addressRepositoryProvider =
    Provider<AddressRepository>((ref) => AddressRepository());

final addressesProvider = FutureProvider<List<Address>>((ref) {
  return ref.read(addressRepositoryProvider).fetchAddresses();
});

final addressActionsProvider = Provider<AddressActions>((ref) {
  return AddressActions(ref);
});

class AddressActions {
  AddressActions(this._ref);
  final Ref _ref;

  Future<Address> add(Address a) async {
    final created =
        await _ref.read(addressRepositoryProvider).createAddress(a);
    _ref.invalidate(addressesProvider);
    return created;
  }

  Future<void> update(String id, Address a) async {
    await _ref.read(addressRepositoryProvider).updateAddress(id, a);
    _ref.invalidate(addressesProvider);
  }

  Future<void> remove(String id) async {
    await _ref.read(addressRepositoryProvider).deleteAddress(id);
    _ref.invalidate(addressesProvider);
  }
}
