import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';

import '../models/book_model.dart';
import '../models/category_model.dart';

class CatalogService {
  final ApiService _apiService;

Future<List<BookModel>> getRecentBooks() async {
  final response = await _apiService.dio
      .get<Map<String, dynamic>>(
    ApiConstants.recentBooks,
  );

  final items = response.data!['data'] as List;

  return items.map((item) {
    return BookModel.fromJson(
      Map<String, dynamic>.from(item as Map),
    );
  }).toList();
}

  CatalogService(this._apiService);
  Future<BookModel> getBook(int bookId) async {
  final response =
      await _apiService.dio.get<Map<String, dynamic>>(
    '${ApiConstants.books}/$bookId',
  );

  final data = response.data;

  if (data == null) {
    throw const FormatException('Empty book response');
  }

  return BookModel.fromJson(
    Map<String, dynamic>.from(data['data'] as Map),
  );
}

  Future<List<CategoryModel>> getCategories() async {
    final response =
        await _apiService.dio.get<Map<String, dynamic>>(
      ApiConstants.categories,
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('Empty categories response');
    }

    final items = data['data'] as List;

    return items.map((item) {
      return CategoryModel.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  Future<List<BookModel>> getBooks() async {
    final List<BookModel> books = [];

    int page = 1;
    int lastPage = 1;

    do {
      final response =
          await _apiService.dio.get<Map<String, dynamic>>(
        ApiConstants.books,
        queryParameters: {
          'page': page,
          'per_page': 100,
        },
      );

      final data = response.data;

      if (data == null) {
        throw const FormatException('Empty books response');
      }

      final items = data['data'] as List;

      books.addAll(
        items.map((item) {
          return BookModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          );
        }),
      );

      final meta = data['meta'] as Map;

      lastPage = (meta['last_page'] as num).toInt();

      page++;
    } while (page <= lastPage);

    return books;
  }
}