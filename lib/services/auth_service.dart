import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/user_model.dart';
import 'package:library_app/models/auth_response_model.dart.dart';

class AuthService {
  final ApiService _apiService;

  AuthService(this._apiService);

  Future<AuthResponseModel> login({
    required String mobile,
    required String password,
  }) async {
    final response =
        await _apiService.dio.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: {
        'mobile': mobile,
        'password': password,
      },
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('Empty login response');
    }

    final result = AuthResponseModel.fromJson(data);

    _apiService.setToken(result.token);

    return result;
  }

  Future<UserModel> me(String token) async {
    _apiService.setToken(token);

    final response =
        await _apiService.dio.get<Map<String, dynamic>>(
      ApiConstants.me,
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('Empty user response');
    }

    return UserModel.fromJson(
      data['data'] as Map<String, dynamic>,
    );
  }

  void clearToken() {
    _apiService.removeToken();
  }

  Future<void> logout() async {
    await _apiService.dio.post(ApiConstants.logout);

    _apiService.removeToken();
  }
}