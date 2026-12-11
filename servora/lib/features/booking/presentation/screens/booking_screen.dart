import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../addresses/domain/address.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../providers/booking_providers.dart';

/// Complete customer booking flow in one guided screen:
/// service summary → address → date/time slot → instructions →
/// reference images → price estimate → payment method → confirm.
/// Booking goes to admin ops for provider assignment.
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _instructionsCtrl = TextEditingController();
  final _picker = ImagePicker();

  String? _addressId;
  DateTime? _date;
  String? _slot;
  String _paymentMethod = 'cash'; // 'online' | 'cash'
  final List<String> _imagePaths = [];
  bool _submitting = false;

  static const _slots = [
    '09:00 AM', '11:00 AM', '01:00 PM', '03:00 PM', '05:00 PM', '07:00 PM'
  ];

  bool get _canSubmit =>
      _addressId != null && _date != null && _slot != null && !_submitting;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _addImage() async {
    final img = await _picker.pickImage(source: ImageSource.gallery);
    if (img != null) setState(() => _imagePaths.add(img.path));
  }

  Future<void> _submit() async {
    final detail = ref.read(serviceDetailProvider(widget.serviceId)).value;
    if (detail == null) return;

    setState(() => _submitting = true);
    try {
      final scheduledAt = DateTime(
        _date!.year, _date!.month, _date!.day,
      );
      final booking = await ref.read(bookingActionsProvider).submit(
            BookingDraft(
              service: detail,
              addressId: _addressId,
              scheduledAt: scheduledAt.toIso8601String(),
              instructions: _instructionsCtrl.text.trim().isEmpty
                  ? null
                  : _instructionsCtrl.text.trim(),
              imageUrls: _imagePaths,
              paymentMethod: _paymentMethod,
            ),
          );
      if (!mounted) return;
      context.pushReplacement('/booking-success',
          extra: {'booking': booking, 'service': detail});
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Booking failed: $e')));
    }
  }

  @override
  void dispose() {
    _instructionsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(serviceDetailProvider(widget.serviceId));
    final addresses = ref.watch(addressesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Book service')),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, __) => Center(child: Text('Could not load: $e')),
        data: (service) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ServiceSummary(service: service),
            const SizedBox(height: 24),

            // Step 3 — address
            _stepTitle(context, '3. Service address'),
            addresses.when(
              loading: () => const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator())),
              error: (e, __) => Text('Could not load addresses',
                  style: Theme.of(context).textTheme.bodySmall),
              data: (list) => Column(
                children: [
                  if (list.isEmpty)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.add_location_alt_outlined),
                        title: const Text('Add a service address'),
                        subtitle:
                            const Text('Required to book — tap to add'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () async {
                          await context.push('/addresses/new');
                          ref.invalidate(addressesProvider);
                        },
                      ),
                    ),
                  for (final a in list)
                    _AddressOption(
                      address: a,
                      selected: _addressId == a.id,
                      onTap: () => setState(() => _addressId = a.id),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Step 4 — date & slot
            _stepTitle(context, '4. Date & time slot'),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: Text(_date == null
                        ? 'Pick a date'
                        : DateFormat('EEE, d MMM').format(_date!)),
                    onPressed: _pickDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final slot in _slots)
                  ChoiceChip(
                    label: Text(slot),
                    selected: _slot == slot,
                    onSelected: (_) => setState(() => _slot = slot),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Step 5/6 — instructions & images
            _stepTitle(context, '5. Instructions & photos (optional)'),
            TextField(
              controller: _instructionsCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText:
                    'Gate code, pet info, parking instructions…',
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _imagePaths.length; i++)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          // Paths may be local file paths or URLs
                          _imagePaths[i].startsWith('http')
                              ? _imagePaths[i]
                              : '',
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 72,
                            height: 72,
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.image_rounded),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _imagePaths.removeAt(i)),
                          child: const CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.close,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add_photo_alternate_outlined,
                      size: 18),
                  label: const Text('Add photo'),
                  onPressed: _addImage,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Step 8 — payment method
            _stepTitle(context, '8. Payment method'),
            _PaymentOption(
              icon: Icons.payments_outlined,
              title: 'Pay after service (Cash)',
              subtitle: 'Pay the provider directly',
              selected: _paymentMethod == 'cash',
              onTap: () => setState(() => _paymentMethod = 'cash'),
            ),
            _PaymentOption(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Pay online now',
              subtitle: 'UPI, cards, net banking via Razorpay',
              selected: _paymentMethod == 'online',
              onTap: () => setState(() => _paymentMethod = 'online'),
            ),
            const SizedBox(height: 20),

            // Step 7/9 — estimate & confirm
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Price estimate',
                        style:
                            Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    _priceRow('Service fee',
                        '₹${(service.basePrice ?? 0).toStringAsFixed(0)}'),
                    _priceRow('Visit charge', '₹0'),
                    _priceRow('Platform fee', '₹0'),
                    const Divider(height: 20),
                    _priceRow(
                      'Estimated total',
                      '₹${(service.basePrice ?? 0).toStringAsFixed(0)}',
                      bold: true,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Final price is confirmed by the admin-assigned '
                      'provider and shown before confirmation.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.check_circle_outline_rounded),
              label: Text(_submitting ? 'Requesting…' : 'Confirm booking'),
              onPressed: _canSubmit ? _submit : null,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _stepTitle(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );

  Widget _priceRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ServiceSummary extends StatelessWidget {
  const _ServiceSummary({required this.service});
  final dynamic service;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: service.imageUrl != null
              ? Image.network(service.imageUrl!,
                  width: 56, height: 56, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _fallback(context))
              : _fallback(context),
        ),
        title: Text(service.title,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text([
          if (service.estimatedDurationMins != null)
            '~${service.estimatedDurationMins} min',
          if (service.rating != null) '★ ${service.rating!.toStringAsFixed(1)}',
        ].join('  ·  ')),
        trailing: service.basePrice != null
            ? Text('₹${service.basePrice!.toStringAsFixed(0)}',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.primary))
            : null,
      ),
    );
  }

  Widget _fallback(BuildContext context) => Container(
        width: 56,
        height: 56,
        color: Theme.of(context)
            .colorScheme
            .primary
            .withValues(alpha: 0.08),
        child: Icon(Icons.home_repair_service_rounded,
            color: Theme.of(context).colorScheme.primary),
      );
}

class _AddressOption extends StatelessWidget {
  const _AddressOption({
    required this.address,
    required this.selected,
    required this.onTap,
  });

  final Address address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.06)
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outlineVariant,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: ListTile(
        leading: Icon(
          address.label.toLowerCase() == 'work'
              ? Icons.work_outline_rounded
              : address.label.toLowerCase() == 'other'
                  ? Icons.bookmark_outline_rounded
                  : Icons.home_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text('${address.label} — ${address.line1}',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          [
            address.city,
            address.pincode != null ? 'PIN ${address.pincode}' : null
          ].whereType<String>().join(', '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_off_rounded,
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.06)
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outlineVariant,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        trailing: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_off_rounded,
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onTap: onTap,
      ),
    );
  }
}
