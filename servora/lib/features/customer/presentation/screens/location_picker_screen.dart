import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_service.dart';
import '../../../addresses/domain/address.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';

/// Location picker: GPS current location, manual search (city/area/PIN),
/// and saved addresses. Selecting sets `selectedLocationProvider`.
class LocationPickerScreen extends ConsumerStatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  ConsumerState<LocationPickerScreen> createState() =>
      _LocationPickerScreenState();
}

class _LocationPickerScreenState
    extends ConsumerState<LocationPickerScreen> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _searching = false;

  Future<void> _detectGps() async {
    setState(() => _searching = true);
    final pos = await LocationService.currentPosition();
    if (!mounted) return;
    setState(() => _searching = false);
    if (pos == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Location unavailable — check permission/GPS')));
      return;
    }
    ref.read(selectedLocationProvider.notifier).selectCurrent(
        pos.lat, pos.lng);
    // Reverse geocode for a readable label.
    final place = await ref
        .read(addressRepositoryProvider)
        .reverseGeocode(pos.lat, pos.lng);
    if (place != null && mounted) {
      ref.read(selectedLocationProvider.notifier).select(SelectedLocation(
          lat: pos.lat,
          lng: pos.lng,
          label: place['displayName'] ?? place['name'] ?? 'Current location',
          pincode: place['pincode']?.toString(),
          isCurrentLocation: true));
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _search(String q) async {
    if (q.trim().length < 3) {
      setState(() => _results = []);
      return;
    }
    setState(() => _searching = true);
    final results =
        await ref.read(addressRepositoryProvider).searchPlaces(q.trim());
    if (!mounted) return;
    setState(() {
      _results = results;
      _searching = false;
    });
  }

  void _pick(Map<String, dynamic> place) {
    ref.read(selectedLocationProvider.notifier).select(SelectedLocation(
          label: place['displayName'] ?? place['name'] ?? '',
          lat: place['lat'] != null
              ? double.tryParse(place['lat'].toString())
              : null,
          lng: place['lng'] != null
              ? double.tryParse(place['lng'].toString())
              : null,
          pincode: place['pincode']?.toString(),
        ));
    Navigator.pop(context);
  }

  void _pickAddress(Address a) {
    ref.read(selectedLocationProvider.notifier).select(SelectedLocation(
          label: '${a.label} — ${a.fullAddress}',
          lat: a.lat,
          lng: a.lng,
          pincode: a.pincode,
        ));
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final addresses = ref.watch(addressesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Choose location')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _searchCtrl,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search city, area or PIN code',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searching
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2)))
                  : null,
            ),
            onChanged: _search,
            onSubmitted: _search,
          ),
          if (_results.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final r in _results.take(8))
              ListTile(
                dense: true,
                leading: const Icon(Icons.place_outlined),
                title: Text(r['displayName'] ?? r['name'] ?? '',
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: r['pincode'] != null
                    ? Text('PIN ${r['pincode']}')
                    : null,
                onTap: () => _pick(r),
              ),
          ],
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.my_location_rounded,
                  color: Colors.blue),
              title: const Text('Use current location'),
              subtitle: const Text('Detect via GPS'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _detectGps,
            ),
          ),
          const SizedBox(height: 16),
          Text('Saved addresses',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          addresses.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, __) => Text('Could not load addresses',
                style: Theme.of(context).textTheme.bodySmall),
            data: (list) => list.isEmpty
                ? Text('No saved addresses yet',
                    style: Theme.of(context).textTheme.bodySmall)
                : Column(
                    children: [
                      for (final a in list)
                        Card(
                          child: ListTile(
                            leading: Icon(
                              a.label.toLowerCase() == 'work'
                                  ? Icons.work_outline_rounded
                                  : a.label.toLowerCase() == 'other'
                                      ? Icons.bookmark_outline_rounded
                                      : Icons.home_outlined,
                            ),
                            title: Text('${a.label} — ${a.line1}'),
                            subtitle: a.pincode != null
                                ? Text('PIN ${a.pincode}')
                                : null,
                            trailing:
                                const Icon(Icons.chevron_right_rounded),
                            onTap: () => _pickAddress(a),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
