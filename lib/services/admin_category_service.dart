import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';

class AdminCategoryService {
  final ApiService _apiService;

  AdminCategoryService(this._apiService);

  

  Future<void> createCategory({
    required String nameAr,
    required String nameEn,
  }) async {
    await _apiService.dio.post(
      ApiConstants.categories,
      data: {
        'name_ar': nameAr,
        'name_en': nameEn,
      },
    );
  }


  Future<void> updateCategory({
    required int id,
    required String nameAr,
    required String nameEn,
  }) async {
    await _apiService.dio.patch(
      '${ApiConstants.categories}/$id',
      data: {
        'name_ar': nameAr,
        'name_en': nameEn,
      },
    );
  }

  Future<void> deleteCategory(int id) async {
    await _apiService.dio.delete(
      '${ApiConstants.categories}/$id',
    );
  }
}