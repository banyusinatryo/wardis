enum UserRole { pembeli, penjual, admin }

class UserModel {
  final String id;
  final String nama;
  final String email;
  final String password;
  final UserRole role;
  final String noHp;
  final String? token;

  const UserModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.password,
    required this.role,
    required this.noHp,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final roleStr = (json['role'] ?? 'pembeli').toString().toLowerCase();
    final parsedRole = UserRole.values.firstWhere(
      (r) => r.name == roleStr,
      orElse: () => UserRole.pembeli,
    );

    return UserModel(
      id: (json['id'] ?? '').toString(),
      nama: (json['nama'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      password: (json['password'] ?? '').toString(),
      role: parsedRole,
      noHp: (json['no_hp'] ?? json['noHp'] ?? '').toString(),
      token: json['token']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'email': email,
      'role': role.name,
      'no_hp': noHp,
    };
  }

  UserModel copyWith({
    String? id,
    String? nama,
    String? email,
    String? password,
    UserRole? role,
    String? noHp,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      noHp: noHp ?? this.noHp,
      token: token ?? this.token,
    );
  }
}

/// Akun dummy lokal untuk mempermudah login dan pengujian role
final List<UserModel> dummyUsers = [
  const UserModel(
    id: 'u1',
    nama: 'Budi Santoso (Pembeli)',
    email: 'pembeli@wardis.com',
    password: 'password123',
    role: UserRole.pembeli,
    noHp: '081234567890',
  ),
  const UserModel(
    id: 'u2',
    nama: 'Siti Rahma (Penjual Disabilitas)',
    email: 'penjual@wardis.com',
    password: 'password123',
    role: UserRole.penjual,
    noHp: '089876543210',
  ),
];
