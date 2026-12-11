enum UserRole {
  owner,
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
}