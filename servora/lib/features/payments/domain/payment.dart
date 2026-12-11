/// A payment record against a booking.
class Payment {
  const Payment({
    required this.id,
    required this.bookingId,
    this.amount,
    this.currency = 'INR',
    this.method, // 'upi' | 'card' | 'netbanking' | 'cash'
    this.status, // 'pending' | 'success' | 'failed' | 'refunded'
    this.transactionId,
    this.createdAt,
  });

  final String id;
  final String bookingId;
  final double? amount;
  final String currency;
  final String? method;
  final String? status;
  final String? transactionId;
  final String? createdAt;

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        id: json['id'].toString(),
        bookingId: json['bookingId']?.toString() ?? '',
        amount: json['amount'] != null
            ? double.tryParse(json['amount'].toString())
            : null,
        currency: json['currency'] ?? 'INR',
        method: json['method'],
        status: json['status'],
        transactionId: json['transactionId'],
        createdAt: json['createdAt'],
      );
}
