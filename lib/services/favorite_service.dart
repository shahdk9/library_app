import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/book_model.dart';

class FavoriteService {
  final ApiService _apiService;

  FavoriteService(this._apiService);

  // Get favorites

  Future<List<BookModel>> getFavorites() async {
    final response =
        await _apiService.dio.get<Map<String, dynamic>>(
      ApiConstants.favorites,
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException(
        'Empty favorites response',
      );
    }

    final items = data['data'] as List;

    return items.map((item) {
      return BookModel.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // Add favorite

  Future<void> addFavorite(int bookId) async {
    await _apiService.dio.post(
      '${ApiConstants.favorites}/$bookId',
    );
  }

  // Remove favorite

  Future<void> removeFavorite(int bookId) async {
    await _apiService.dio.delete(
      '${ApiConstants.favorites}/$bookId',
    );
  }
}