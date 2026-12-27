import 'user_model.dart';

class AuthResponseModel {
  final UserModel user;
  final String token;
  final String message;

  const AuthResponseModel({
    required this.user,
    required this.token,
    required this.message,
  });

  factory AuthResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return AuthResponseModel(
      user: UserModel.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      token: json['token'] as String,
      message: json['message'] as String,
    );
  }
}