import '../core/network/api_service.dart';
import '../models/admin_user_model.dart';

class AdminUserService {
  final ApiService _apiService;

  AdminUserService(this._apiService);

  Future<List<AdminUserModel>> getUsers() async {
    final users = <AdminUserModel>[];

    int page = 1;
    int lastPage = 1;

    do {
      final response = await _apiService.dio.get(
        'users',
        queryParameters: {
          'page': page,
          'per_page': 100,
        },
      );

      final data = response.data;

      final items = data['data'] as List;

      users.addAll(
        items.map(
          (item) => AdminUserModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        ),
      );

      lastPage = (data['meta']['last_page'] as num).toInt();

      page++;
    } while (page <= lastPage);

    return users;
  }
}