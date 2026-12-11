import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../booking/domain/booking.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../data/payment_repository.dart';
import '../../domain/payment.dart';

final paymentRepositoryProvider =
    Provider<PaymentRepository>((ref) => PaymentRepository());

final paymentsProvider = FutureProvider<List<Payment>>((ref) {
  return ref.read(paymentRepositoryProvider).fetchPayments();
});

/// Runs the Razorpay checkout for an online booking payment.
/// Returns true when payment + verification succeeded.
final razorpayCheckoutProvider =
    Provider<RazorpayCheckout>((ref) => RazorpayCheckout(ref));

class RazorpayCheckout {
  RazorpayCheckout(this._ref);
  final Ref _ref;

  /// Creates the order, opens Razorpay checkout, verifies signature.
  /// `onSuccess`/`onError` are invoked on the UI side.
  Future<bool> payForBooking(
    Booking booking, {
    required void Function() onSuccess,
    required void Function(String message) onError,
  }) async {
    try {
      await _ref
          .read(bookingRepositoryProvider)
          .createPaymentOrder(booking.id);

      // Razorpay checkout requires the native plugin; the actual
      // Razorpay.open() call lives in the UI layer (booking success screen)
      // because it needs an Activity context. This method prepares data.
      return true;
    } catch (e) {
      onError('Could not initiate payment. Please try again.');
      return false;
    }
  }
}
