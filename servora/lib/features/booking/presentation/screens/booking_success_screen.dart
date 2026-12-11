import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../domain/booking.dart';
import '../providers/booking_providers.dart';
import '../../../catalog/domain/service.dart';

/// Booking confirmation screen — shows the unique booking ID, status,
/// and kicks off Razorpay checkout when online payment was chosen.
class BookingSuccessScreen extends ConsumerStatefulWidget {
  const BookingSuccessScreen({super.key, required this.booking, this.service});

  final Booking booking;
  final ServiceDetail? service;

  @override
  ConsumerState<BookingSuccessScreen> createState() =>
      _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends ConsumerState<BookingSuccessScreen> {
  late final Razorpay _razorpay;
  bool _paying = false;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});

    // Auto-start online payment if chosen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.booking.paymentMethod == 'online') {
        _startPayment();
      }
    });
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _startPayment() async {
    setState(() => _paying = true);
    try {
      final order = await ref
          .read(bookingRepositoryProvider)
          .createPaymentOrder(widget.booking.id);
      if (!mounted) return;

      final options = {
        'key': order['keyId'],
        'order_id': order['orderId'],
        'amount': order['amount'],
        'currency': order['currency'] ?? 'INR',
        'name': 'Servora',
        'description': 'Booking ${widget.booking.id}',
        'prefill': {},
        'theme': {'color': '#4F46E5'},
      };
      _razorpay.open(options);
    } catch (e) {
      if (!mounted) return;
      setState(() => _paying = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Could not start payment: $e')));
    }
  }

  void _onPaymentSuccess(PaymentSuccessResponse res) async {
    setState(() => _paying = false);
    try {
      await ref.read(bookingRepositoryProvider).verifyPayment(
            bookingId: widget.booking.id,
            razorpayOrderId: res.orderId ?? '',
            razorpayPaymentId: res.paymentId ?? '',
            razorpaySignature: res.signature ?? '',
          );
      ref.invalidate(bookingsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment successful!')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Payment done but verification failed — '
              'support will reconcile. ($e)')));
    }
  }

  void _onPaymentError(PaymentFailureResponse res) {
    setState(() => _paying = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Payment failed: ${res.message ?? 'cancelled'}')));
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                const Icon(Icons.check_circle_rounded,
                    size: 88, color: Colors.green),
                const SizedBox(height: 20),
                Text('Booking requested!',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  'Your booking is now with our admin team for review '
                  'and provider assignment. You\'ll be notified at every step.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 28),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _row('Booking ID', '#${b.id}'),
                        _row('Service', b.serviceTitle),
                        _row('Status', b.status.label),
                        if (b.amount != null)
                          _row('Amount',
                              '₹${b.amount!.toStringAsFixed(0)}'),
                        _row('Payment',
                            b.paymentMethod == 'online'
                                ? 'Online (UPI / Card / NetBanking)'
                                : 'Cash after service'),
                      ],
                    ),
                  ),
                ),
                if (_paying) ...[
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(),
                  const SizedBox(height: 8),
                  Text('Complete payment in the Razorpay window…',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
                const Spacer(),
                ElevatedButton(
                  onPressed: _paying
                      ? null
                      : () => context.go('/home'),
                  child: const Text('Done'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _paying
                      ? null
                      : () => context.push('/bookings/${b.id}'),
                  child: const Text('Track this booking'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(color: Colors.grey.shade600)),
            Flexible(
              child: Text(value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );
}
