/// A customer account.
class AppUser {
  const AppUser({
    required this.id,
    required this.phone,
    this.name,
    this.email,
    this.avatarUrl,
    this.isVerified = false,
  });

  final String id;
  final String phone;
  final String? name;
  final String? email;
  final String? avatarUrl;
  final bool isVerified;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'].toString(),
        phone: json['phone'] ?? '',
        name: json['name'],
        email: json['email'],
        avatarUrl: json['avatarUrl'],
        isVerified: json['isVerified'] ?? false,
      );
}
