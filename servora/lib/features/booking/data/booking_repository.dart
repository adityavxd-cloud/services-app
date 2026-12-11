import '../../../core/network/api_client.dart';
import '../domain/booking.dart';

/// Booking endpoints. All bookings land in admin ops first — the backend
/// routes them for manual provider assignment before confirmation.
class BookingRepository {
  Future<List<Booking>> fetchBookings({String? status}) async {
    final res = await ApiClient.dio.get('/bookings',
        queryParameters: {if (status != null) 'status': status});
    final list = res.data is Map
        ? (res.data['data'] ?? res.data['items'] ?? []) as List
        : res.data as List;
    return list
        .map((e) => Booking.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Booking> fetchBooking(String id) async {
    final res = await ApiClient.dio.get('/bookings/$id');
    final body = res.data is Map && res.data['data'] is Map
        ? res.data['data']
        : res.data;
    return Booking.fromJson(body as Map<String, dynamic>);
  }

  /// Creates a booking request → goes to admin ops queue.
  /// Returns the created booking (contains unique booking ID).
  Future<Booking> createBooking({
    required String serviceId,
    required String addressId,
    required String scheduledAt,
    String? instructions,
    List<String> imageUrls = const [],
    String paymentMethod = 'cash', // 'online' | 'cash'
  }) async {
    final res = await ApiClient.dio.post('/bookings', data: {
      'serviceId': serviceId,
      'addressId': addressId,
      'scheduledAt': scheduledAt,
      'instructions': instructions,
      'imageUrls': imageUrls,
      'paymentMethod': paymentMethod,
    });
    final body = res.data is Map && res.data['data'] is Map
        ? res.data['data']
        : res.data;
    return Booking.fromJson(body as Map<String, dynamic>);
  }

  Future<void> cancelBooking(String id, {String? reason}) =>
      ApiClient.dio
          .post('/bookings/$id/cancel', data: {'reason': reason});

  /// Initiates Razorpay payment for an online booking.
  /// Returns { orderId, amount, currency, keyId } for checkout.
  Future<Map<String, dynamic>> createPaymentOrder(String bookingId) async {
    final res =
        await ApiClient.dio.post('/payments/orders', data: {'bookingId': bookingId});
    return (res.data is Map && res.data['data'] is Map
            ? res.data['data']
            : res.data) as Map<String, dynamic>;
  }

  /// Verifies Razorpay signature after checkout.
  Future<void> verifyPayment({
    required String bookingId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) =>
      ApiClient.dio.post('/payments/verify', data: {
        'bookingId': bookingId,
        'razorpayOrderId': razorpayOrderId,
        'razorpayPaymentId': razorpayPaymentId,
        'razorpaySignature': razorpaySignature,
      });
}
