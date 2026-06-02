class AppUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role; // 'user' or 'admin'
  final String? photoUrl;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.photoUrl,
  });

  bool get isAdmin => role == 'admin';

  factory AppUser.fromMap(String id, Map<String, dynamic> data) => AppUser(
        id: id,
        name: data['name'] ?? '',
        email: data['email'] ?? '',
        phone: data['phone'] ?? '',
        role: data['role'] ?? 'user',
        photoUrl: data['photoUrl'],
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        if (photoUrl != null) 'photoUrl': photoUrl,
      };

  AppUser copyWith({String? name, String? phone, String? photoUrl}) => AppUser(
        id: id,
        name: name ?? this.name,
        email: email,
        phone: phone ?? this.phone,
        role: role,
        photoUrl: photoUrl ?? this.photoUrl,
      );
}
