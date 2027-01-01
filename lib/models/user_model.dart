enum UserRole { admin, borrower }

class UserModel {
  final int id;
  final String fullName;
  final String mobile;
  final UserRole role;
  final double pointsBalance;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.mobile,
    required this.role,
    this.pointsBalance = 0.0,
  });

  bool get isAdmin => role == UserRole.admin;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      fullName: json['name'] as String,
      mobile: json['mobile'] as String,
      role: _parseRole(json['role'] as String),
      pointsBalance: double.tryParse(json['points_balance'].toString()) ?? 0.0,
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
        throw FormatException('Unknown user role: $role');
    }
  }
}
