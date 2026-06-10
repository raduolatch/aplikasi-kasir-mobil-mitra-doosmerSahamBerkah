class UserModel {
  final int id;
  final String username;
  final String password;
  final String nama;
  final String role; // 'admin' | 'kasir'
  String lastLogin;

  UserModel({
    required this.id,
    required this.username,
    required this.password,
    required this.nama,
    required this.role,
    this.lastLogin = '—',
  });

  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id:        j['id'] as int,
    username:  j['username'] as String,
    password:  j['password'] as String,
    nama:      j['nama'] as String,
    role:      j['role'] as String,
    lastLogin: j['ll'] as String? ?? '—',
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'username': username, 'password': password,
    'nama': nama, 'role': role, 'll': lastLogin,
  };
}
