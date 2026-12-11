/// In-app notification delivered via FCM / backend.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    this.body,
    this.type, // 'booking' | 'payment' | 'offer' | 'general'
    this.data = const {},
    this.read = false,
    this.createdAt,
  });

  final String id;
  final String title;
  final String? body;
  final String? type;
  final Map<String, dynamic> data;
  final bool read;
  final String? createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'].toString(),
        title: json['title'] ?? '',
        body: json['body'],
        type: json['type'],
        data: json['data'] is Map
            ? Map<String, dynamic>.from(json['data'] as Map)
            : const {},
        read: json['read'] ?? false,
        createdAt: json['createdAt'],
      );
}
