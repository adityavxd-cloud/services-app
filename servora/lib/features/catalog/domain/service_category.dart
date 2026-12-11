/// Service category managed by the backend / admin panel.
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.name,
    required this.icon,
    this.imageUrl,
    this.subcategories = const [],
  });

  final String id;
  final String name;

  /// Icon name resolved to a Material icon on the client (e.g. 'cleaning').
  final String icon;
  final String? imageUrl;
  final List<String> subcategories;

  factory ServiceCategory.fromJson(Map<String, dynamic> json) =>
      ServiceCategory(
        id: json['id'].toString(),
        name: json['name'] ?? '',
        icon: json['icon'] ?? 'category',
        imageUrl: json['imageUrl'],
        subcategories: (json['subcategories'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
      );
}
