import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/location/location_service.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/address.dart';

/// Add/edit address form with label, full address, city/state/PIN,
/// "use current GPS" fill, and default toggle.
class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key, this.address});

  final Address? address;

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _line1;
  late final TextEditingController _line2;
  late final TextEditingController _city;
  late final TextEditingController _state;
  late final TextEditingController _pincode;
  late String _label;
  late bool _isDefault;
  double? _lat;
  double? _lng;
  bool _saving = false;
  bool _gpsLoading = false;

  bool get _isEdit => widget.address != null;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _line1 = TextEditingController(text: a?.line1 ?? '');
    _line2 = TextEditingController(text: a?.line2 ?? '');
    _city = TextEditingController(text: a?.city ?? '');
    _state = TextEditingController(text: a?.state ?? '');
    _pincode = TextEditingController(text: a?.pincode ?? '');
    _label = a?.label ?? 'Home';
    _isDefault = a?.isDefault ?? false;
    _lat = a?.lat;
    _lng = a?.lng;
  }

  Future<void> _useGps() async {
    setState(() => _gpsLoading = true);
    final pos = await LocationService.currentPosition();
    if (!mounted) return;
    setState(() => _gpsLoading = false);
    if (pos == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not get location — enter manually')));
      return;
    }
    _lat = pos.lat;
    _lng = pos.lng;
    final place =
        await ref.read(addressRepositoryProvider).reverseGeocode(pos.lat, pos.lng);
    if (place != null && mounted) {
      setState(() {
        _line1.text = place['line1'] ?? place['address'] ?? _line1.text;
        _city.text = place['city'] ?? _city.text;
        _state.text = place['state'] ?? _state.text;
        _pincode.text = place['pincode']?.toString() ?? _pincode.text;
      });
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Location captured — verify address fields')));
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final address = Address(
      id: widget.address?.id ?? '',
      label: _label,
      line1: _line1.text.trim(),
      line2: _line2.text.trim().isEmpty ? null : _line2.text.trim(),
      city: _city.text.trim().isEmpty ? null : _city.text.trim(),
      state: _state.text.trim().isEmpty ? null : _state.text.trim(),
      pincode: _pincode.text.trim().isEmpty ? null : _pincode.text.trim(),
      lat: _lat,
      lng: _lng,
      isDefault: _isDefault,
    );

    try {
      final actions = ref.read(addressActionsProvider);
      if (_isEdit) {
        await actions.update(widget.address!.id, address);
      } else {
        await actions.add(address);
      }
      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Save failed: $e')));
    }
  }

  @override
  void dispose() {
    _line1.dispose();
    _line2.dispose();
    _city.dispose();
    _state.dispose();
    _pincode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit address' : 'Add address')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Home', label: Text('Home')),
                ButtonSegment(value: 'Work', label: Text('Work')),
                ButtonSegment(value: 'Other', label: Text('Other')),
              ],
              selected: {_label},
              onSelectionChanged: (s) => setState(() => _label = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _line1,
              decoration: const InputDecoration(
                labelText: 'Address line 1',
                hintText: 'Flat / house no., street, area',
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 5)
                      ? 'Enter a valid address'
                      : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _line2,
              decoration: const InputDecoration(
                  labelText: 'Address line 2 (optional)'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _city,
                    decoration:
                        const InputDecoration(labelText: 'City'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _state,
                    decoration:
                        const InputDecoration(labelText: 'State'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pincode,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'PIN code',
                counterText: '',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return null;
                return v.length == 6 ? null : 'PIN must be 6 digits';
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: _gpsLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location_rounded),
              label: Text(_lat != null
                  ? 'Location captured ✓ — retake'
                  : 'Use current GPS location'),
              onPressed: _gpsLoading ? null : _useGps,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Set as default address'),
              value: _isDefault,
              onChanged: (v) => setState(() => _isDefault = v),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(_isEdit ? 'Save changes' : 'Save address'),
            ),
          ],
        ),
      ),
    );
  }
}
