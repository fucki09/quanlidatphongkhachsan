enum UserRole {
  customer, // Khách hàng
  employee, // Nhân viên
  admin, // Quản trị viên
}

class User {
  final String id;
  final String displayName;
  final String email;
  final String? photoUrl;
  final UserRole role;
  final String? password; // For employees

  User({
    required this.id,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.role = UserRole.customer,
    this.password,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isEmployee => role == UserRole.employee || isAdmin;
  bool get isCustomer => role == UserRole.customer;

  Map<String, dynamic> toMap() => {
    'id': id,
    'displayName': displayName,
    'email': email,
    'photoUrl': photoUrl,
    'role': role.name,
    if (password != null) 'password': password,
  };

  factory User.fromMap(Map<String, dynamic> m) => User(
    id: m['id'] as String,
    displayName: m['displayName'] as String,
    email: m['email'] as String,
    photoUrl: m['photoUrl'] as String?,
    role: UserRole.values.firstWhere(
      (e) => e.name == m['role'],
      orElse: () => UserRole.customer,
    ),
    password: m['password'] as String?,
  );
}
