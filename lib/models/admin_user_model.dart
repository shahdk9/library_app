import 'user_model.dart';

class AdminUserModel extends UserModel {
  final DateTime? createdAt;
  final int ordersCount;
  final double pointsBalance;

  const AdminUserModel({
    required super.id,
    required super.fullName,
    required super.mobile,
    required super.role,
    this.createdAt,
    this.ordersCount = 0,
    this.pointsBalance = 0,
  });

  factory AdminUserModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final user = UserModel.fromJson(json);

    return AdminUserModel(
      id: user.id,
      fullName: user.fullName,
      mobile: user.mobile,
      role: user.role,

      createdAt: DateTime.tryParse(
        json['created_at']?.toString() ?? '',
      ),

      ordersCount: int.tryParse(
        json['borrow_requests_count']?.toString() ?? '',
      ) ?? 0,

      pointsBalance: double.tryParse(
        json['points_balance']?.toString() ?? '',
      ) ?? 0,
    );
  }
}