import '../../../core/network/api_client.dart';
import '../domain/payment.dart';

class PaymentRepository {
  Future<List<Payment>> fetchPayments() async {
    final res = await ApiClient.dio.get('/payments');
    final list = res.data is Map
        ? (res.data['data'] ?? res.data['items'] ?? []) as List
        : res.data as List;
    return list
        .map((e) => Payment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Returns invoice URL / data for a booking.
  Future<String?> fetchInvoiceUrl(String bookingId) async {
    try {
      final res = await ApiClient.dio.get('/payments/$bookingId/invoice');
      final body = res.data;
      if (body is Map) {
        return (body['url'] ?? body['data']?['url'])?.toString();
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
