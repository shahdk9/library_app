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
      role: UserRole.values.byName(
        json['role'] as String,
      ),
    );
  }
}