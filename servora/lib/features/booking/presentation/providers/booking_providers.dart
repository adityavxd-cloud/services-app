import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/domain/service.dart';
import '../../data/booking_repository.dart';
import '../../domain/booking.dart';

final bookingRepositoryProvider =
    Provider<BookingRepository>((ref) => BookingRepository());

final bookingsProvider = FutureProvider<List<Booking>>((ref) {
  return ref.read(bookingRepositoryProvider).fetchBookings();
});

final bookingDetailProvider =
    FutureProvider.family<Booking, String>((ref, id) {
  return ref.read(bookingRepositoryProvider).fetchBooking(id);
});

/// State for the multi-step booking wizard.
class BookingDraft {
  const BookingDraft({
    required this.service,
    this.addressId,
    this.scheduledAt,
    this.instructions,
    this.imageUrls = const [],
    this.paymentMethod = 'cash',
  });

  final ServiceDetail service;
  final String? addressId;
  final String? scheduledAt; // ISO-8601
  final String? instructions;
  final List<String> imageUrls;
  final String paymentMethod;

  BookingDraft copyWith({
    String? addressId,
    String? scheduledAt,
    String? instructions,
    List<String>? imageUrls,
    String? paymentMethod,
  }) =>
      BookingDraft(
        service: service,
        addressId: addressId ?? this.addressId,
        scheduledAt: scheduledAt ?? this.scheduledAt,
        instructions: instructions ?? this.instructions,
        imageUrls: imageUrls ?? this.imageUrls,
        paymentMethod: paymentMethod ?? this.paymentMethod,
      );

  bool get isComplete =>
      addressId != null && scheduledAt != null;
}

final bookingDraftProvider =
    StateProvider<BookingDraft?>((ref) => null);

final bookingActionsProvider = Provider<BookingActions>((ref) {
  return BookingActions(ref);
});

class BookingActions {
  BookingActions(this._ref);
  final Ref _ref;

  /// Submits the wizard draft → booking lands in admin ops queue.
  Future<Booking> submit(BookingDraft draft) async {
    final booking = await _ref.read(bookingRepositoryProvider).createBooking(
          serviceId: draft.service.id,
          addressId: draft.addressId!,
          scheduledAt: draft.scheduledAt!,
          instructions: draft.instructions,
          imageUrls: draft.imageUrls,
          paymentMethod: draft.paymentMethod,
        );
    _ref.invalidate(bookingsProvider);
    return booking;
  }

  Future<void> cancel(String bookingId, {String? reason}) async {
    await _ref
        .read(bookingRepositoryProvider)
        .cancelBooking(bookingId, reason: reason);
    _ref.invalidate(bookingsProvider);
    _ref.invalidate(bookingDetailProvider(bookingId));
  }
}
