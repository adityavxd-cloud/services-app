/// A bookable service offered by the marketplace.
class Service {
  const Service({
    required this.id,
    required this.title,
    required this.categoryId,
    this.description,
    this.imageUrl,
    this.videoUrl,
    this.basePrice,
    this.currency = 'INR',
    this.estimatedDurationMins,
    this.rating,
    this.reviewCount = 0,
    this.isPopular = false,
    this.isRecommended = false,
    this.distanceKm,
    this.offers = const [],
  });

  final String id;
  final String title;
  final String categoryId;
  final String? description;
  final String? imageUrl;
  final String? videoUrl;
  final double? basePrice;
  final String currency;
  final int? estimatedDurationMins;
  final double? rating;
  final int reviewCount;
  final bool isPopular;
  final bool isRecommended;

  /// Filled when fetched with location context (nearby services).
  final double? distanceKm;
  final List<String> offers;

  bool get hasDiscount => offers.isNotEmpty;

  factory Service.fromJson(Map<String, dynamic> json) => Service(
        id: json['id'].toString(),
        title: json['title'] ?? json['name'] ?? '',
        categoryId: json['categoryId']?.toString() ?? '',
        description: json['description'],
        imageUrl: json['imageUrl'],
        videoUrl: json['videoUrl'],
        basePrice: (json['basePrice'] ?? json['price']) != null
            ? double.tryParse(json['basePrice'] ?? json['price'].toString())
            : null,
        currency: json['currency'] ?? 'INR',
        estimatedDurationMins:
            int.tryParse('${json['estimatedDurationMins'] ?? json['durationMins'] ?? ''}'),
        rating: json['rating'] != null
            ? double.tryParse(json['rating'].toString())
            : null,
        reviewCount: json['reviewCount'] ?? 0,
        isPopular: json['isPopular'] ?? false,
        isRecommended: json['isRecommended'] ?? false,
        distanceKm: json['distanceKm'] != null
            ? double.tryParse(json['distanceKm'].toString())
            : null,
        offers: (json['offers'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
      );
}

/// Full service detail with inclusions/exclusions and available slots.
class ServiceDetail extends Service {
  const ServiceDetail({
    required super.id,
    required super.title,
    required super.categoryId,
    super.description,
    super.imageUrl,
    super.videoUrl,
    super.basePrice,
    super.currency,
    super.estimatedDurationMins,
    super.rating,
    super.reviewCount,
    super.isPopular,
    super.isRecommended,
    super.distanceKm,
    super.offers,
    this.gallery = const [],
    this.inclusions = const [],
    this.exclusions = const [],
    this.availableDates = const [],
    this.availableSlots = const [],
    this.reviews = const [],
  });

  final List<String> gallery;
  final List<String> inclusions;
  final List<String> exclusions;
  final List<String> availableDates;
  final List<String> availableSlots;
  final List<ServiceReview> reviews;

  factory ServiceDetail.fromJson(Map<String, dynamic> json) =>
      ServiceDetail(
        id: json['id'].toString(),
        title: json['title'] ?? json['name'] ?? '',
        categoryId: json['categoryId']?.toString() ?? '',
        description: json['description'],
        imageUrl: json['imageUrl'],
        videoUrl: json['videoUrl'],
        basePrice: (json['basePrice'] ?? json['price']) != null
            ? double.tryParse(
                (json['basePrice'] ?? json['price']).toString())
            : null,
        currency: json['currency'] ?? 'INR',
        estimatedDurationMins: int.tryParse(
            '${json['estimatedDurationMins'] ?? json['durationMins'] ?? ''}'),
        rating: json['rating'] != null
            ? double.tryParse(json['rating'].toString())
            : null,
        reviewCount: json['reviewCount'] ?? 0,
        isPopular: json['isPopular'] ?? false,
        isRecommended: json['isRecommended'] ?? false,
        gallery: (json['gallery'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        inclusions: (json['inclusions'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        exclusions: (json['exclusions'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        availableDates: (json['availableDates'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        availableSlots: (json['availableSlots'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        reviews: (json['reviews'] as List?)
                ?.map((e) => ServiceReview.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}

class ServiceReview {
  const ServiceReview({
    required this.id,
    required this.rating,
    this.comment,
    this.customerName,
    this.createdAt,
  });

  final String id;
  final int rating;
  final String? comment;
  final String? customerName;
  final String? createdAt;

  factory ServiceReview.fromJson(Map<String, dynamic> json) =>
      ServiceReview(
        id: json['id'].toString(),
        rating: json['rating'] ?? 0,
        comment: json['comment'],
        customerName: json['customerName'],
        createdAt: json['createdAt'],
      );
}
