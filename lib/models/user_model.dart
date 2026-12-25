enum UserRole {
  admin,
  borrower,
}

class UserModel {
  final int id;
  final String fullName;
  final String mobile;
  final UserRole role;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.mobile,
    required this.role,
  });

  bool get isAdmin => role == UserRole.admin;

  factory UserModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return UserModel(
      id: json['id'] as int,
      fullName: json['name'] as String,
      mobile: json['mobile'] as String,
      role: _parseRole(json['role'] as String),
    );
  }

  static UserRole _parseRole(String role) {
    switch (role) {
      case 'owner':
      case 'admin':
        return UserRole.admin;

      case 'borrower':
        return UserRole.borrower;

      default:
        throw FormatException(
          'Unknown user role: $role',
        );
    }
  }
}