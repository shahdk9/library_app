import 'package:dio/dio.dart';

import 'package:library_app/core/network/api_service.dart';
import 'package:library_app/services/auth_service.dart';

Future<void> main() async {
  final apiService = ApiService();

  apiService.dio.options.baseUrl =
      'http://127.0.0.1:8000/api/';

  final authService = AuthService(apiService);

  try {
    final result = await authService.login(
      mobile: '0911111111',
      password: 'password',
    );

    print('Login successful');
    print('ID: ${result.user.id}');
    print('Name: ${result.user.fullName}');
    print('Mobile: ${result.user.mobile}');
    print('Role: ${result.user.role}');
    print('Is Admin: ${result.user.isAdmin}');
    print('Token received: ${result.token.isNotEmpty}');
  } on DioException catch (e) {
    print('Status Code: ${e.response?.statusCode}');
    print('Error: ${e.response?.data ?? e.message}');
  } catch (e) {
    print('Error: $e');
  }
}