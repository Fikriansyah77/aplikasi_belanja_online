class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // 'client' atau 'admin'
  final bool isApproved;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.isApproved = false,
  });

  // Fungsi untuk convert ke Map (untuk disimpan ke Firebase)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'isApproved': isApproved,
    };
  }

  // Fungsi untuk convert dari Map (data dari Firebase)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'client',
      isApproved: map['isApproved'] ?? false,
    );
  }
}
