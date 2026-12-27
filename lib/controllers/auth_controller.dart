import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../core/theme/app_strings.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';

class AuthController extends GetxController {
  final AuthService _authService;

  final TokenStorage _tokenStorage = TokenStorage();

  AuthController(this._authService);

  final RxBool isLoading = false.obs;

  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  final RxString errorMessage = ''.obs;

  String? _token;

  String? get token => _token;

  bool get isLoggedIn => currentUser.value != null && _token != null;

  bool get isAdmin => currentUser.value?.isAdmin ?? false;

  Future<void> restoreSession() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final savedToken = await _tokenStorage.getToken();

      if (savedToken == null || savedToken.isEmpty) {
        return;
      }

      final user = await _authService.me(savedToken);

      currentUser.value = user;
      _token = savedToken;
    } on DioException catch (e) {
      currentUser.value = null;
      _token = null;

      _authService.clearToken();

      if (e.response?.statusCode == 401) {
        await _tokenStorage.deleteToken();
      } else {
        errorMessage.value = AppStrings.sessionRestoreError;
      }
    } catch (e) {
      currentUser.value = null;
      _token = null;

      _authService.clearToken();
      errorMessage.value = AppStrings.sessionRestoreError;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login({required String mobile, required String password}) async {
    if (isLoading.value) return false;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _authService.login(
        mobile: mobile,
        password: password,
      );

      await _tokenStorage.saveToken(result.token);

      currentUser.value = result.user;
      _token = result.token;

      return true;
    } on DioException catch (e) {
      errorMessage.value = _handleError(e, isLogin: true);

      return false;
    } catch (e) {
      errorMessage.value = AppStrings.unexpectedError;

      return false;
    } finally {
      isLoading.value = false;
    }
  }

 Future<bool> logout() async {
  if (isLoading.value) return false;

  isLoading.value = true;
  errorMessage.value = '';

  try {
    try {
      await _authService.logout();
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) {
        rethrow;
      }
    }

    await _tokenStorage.deleteToken();

    _authService.clearToken();

    currentUser.value = null;
    _token = null;

    return true;

  } on DioException catch (e) {
    errorMessage.value = _handleError(e);

    return false;

  } catch (e) {
    errorMessage.value = AppStrings.logoutError;

    return false;

  } finally {
    isLoading.value = false;
  }
}

  String _handleError(DioException e, {bool isLogin = false}) {
    switch (e.response?.statusCode) {
      case 401:
        return isLogin
            ? AppStrings.invalidCredentials
            : AppStrings.sessionExpired;

      case 422:
        return AppStrings.invalidInput;

      case 429:
        return AppStrings.tooManyAttempts;

      case 500:
      case 502:
      case 503:
        return AppStrings.serverError;

      default:
        return e.response == null
            ? AppStrings.connectionError
            : AppStrings.unexpectedError;
    }
  }
}
