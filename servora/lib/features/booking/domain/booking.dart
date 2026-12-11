/// Booking lifecycle statuses — must match backend enum exactly.
enum BookingStatus {
  requested,
  underReview,
  providerAssigned,
  confirmed,
  providerOnTheWay,
  inProgress,
  completed,
  cancelled,
  disputed,
}

extension BookingStatusX on BookingStatus {
  static BookingStatus parse(String? raw) {
    switch ((raw ?? '').toLowerCase().replaceAll('_', '')) {
      case 'requested': return BookingStatus.requested;
      case 'underadminreview':
      case 'adminreview': return BookingStatus.underReview;
      case 'providerassigned':
      case 'assigned': return BookingStatus.providerAssigned;
      case 'confirmed': return BookingStatus.confirmed;
      case 'providerontheway':
      case 'ontheway': return BookingStatus.providerOnTheWay;
      case 'inprogress': return BookingStatus.inProgress;
      case 'completed': return BookingStatus.completed;
      case 'cancelled':
      case 'canceled': return BookingStatus.cancelled;
      case 'disputed': return BookingStatus.disputed;
      default: return BookingStatus.requested;
    }
  }

  String get label => switch (this) {
        BookingStatus.requested => 'Booking Requested',
        BookingStatus.underReview => 'Under Admin Review',
        BookingStatus.providerAssigned => 'Service Provider Assigned',
        BookingStatus.confirmed => 'Booking Confirmed',
        BookingStatus.providerOnTheWay => 'Provider On The Way',
        BookingStatus.inProgress => 'Service In Progress',
        BookingStatus.completed => 'Completed',
        BookingStatus.cancelled => 'Cancelled',
        BookingStatus.disputed => 'Disputed',
      };

  /// Ordered steps for the progress timeline.
  static const activeFlow = [
    BookingStatus.requested,
    BookingStatus.underReview,
    BookingStatus.providerAssigned,
    BookingStatus.confirmed,
    BookingStatus.providerOnTheWay,
    BookingStatus.inProgress,
    BookingStatus.completed,
  ];
}

class Booking {
  const Booking({
    required this.id,
    required this.serviceId,
    required this.serviceTitle,
    required this.status,
    this.scheduledAt,
    this.address,
    this.amount,
    this.currency = 'INR',
    this.paymentMethod,
    this.paymentStatus,
    this.instructions,
    this.createdAt,
    this.providerName,
  });

  final String id;
  final String serviceId;
  final String serviceTitle;
  final BookingStatus status;
  final String? scheduledAt;
  final String? address;
  final double? amount;
  final String currency;
  final String? paymentMethod; // 'online' | 'cash'
  final String? paymentStatus; // 'pending' | 'paid' | 'refunded' ...
  final String? instructions;
  final String? createdAt;
  final String? providerName;

  bool get isCancellable => const {
        BookingStatus.requested,
        BookingStatus.underReview,
        BookingStatus.providerAssigned,
        BookingStatus.confirmed,
      }.contains(status);

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'].toString(),
        serviceId: json['serviceId']?.toString() ?? '',
        serviceTitle:
            json['serviceTitle'] ?? json['service']?['title'] ?? 'Service',
        status: BookingStatusX.parse(json['status']?.toString()),
        scheduledAt: json['scheduledAt'] ?? json['scheduledDate'],
        address: json['address'] is Map
            ? (json['address']['fullAddress'] ??
                json['address']['line1'] ??
                '')
                .toString()
            : json['address']?.toString(),
        amount: json['amount'] != null
            ? double.tryParse(json['amount'].toString())
            : null,
        currency: json['currency'] ?? 'INR',
        paymentMethod: json['paymentMethod'],
        paymentStatus: json['paymentStatus'],
        instructions: json['instructions'],
        createdAt: json['createdAt'],
        providerName: json['providerName'] ?? json['provider']?['name'],
      );
}
