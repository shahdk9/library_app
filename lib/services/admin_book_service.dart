import 'dart:typed_data';

import 'package:dio/dio.dart';
import '../models/book_model.dart';
import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';

class AdminBookService {
  final ApiService _apiService;

  AdminBookService(this._apiService);
Future<BookModel> updateQuantity({
  required int id,
  required int quantity,
}) async {
  final response =
      await _apiService.dio.patch<Map<String, dynamic>>(
    '${ApiConstants.books}/$id',
    data: {
      'quantity': quantity,
    },
  );

  final data = response.data;

  if (data == null) {
    throw const FormatException('Empty book response');
  }

  return BookModel.fromJson(
    Map<String, dynamic>.from(data['data'] as Map),
  );
}


  Future<void> createBook({
    required Map<String, dynamic> data,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    if (imageBytes == null) {
      await _apiService.dio.post(
        ApiConstants.books,
        data: data,
      );

      return;
    }

    final formData = FormData.fromMap({
      ...data,
      'image': MultipartFile.fromBytes(
        imageBytes,
        filename: imageName ?? 'cover.jpg',
      ),
    });

    await _apiService.dio.post(
      ApiConstants.books,
      data: formData,
      options: Options(
        contentType: Headers.multipartFormDataContentType,
      ),
    );
  }

  

  Future<void> updateBook({
    required int id,
    required Map<String, dynamic> data,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    if (imageBytes == null) {
      await _apiService.dio.patch(
        '${ApiConstants.books}/$id',
        data: data,
      );

      return;
    }

    final formData = FormData.fromMap({
      ...data,
      '_method': 'PATCH',
      'image': MultipartFile.fromBytes(
        imageBytes,
        filename: imageName ?? 'cover.jpg',
      ),
    });

    await _apiService.dio.post(
      '${ApiConstants.books}/$id',
      data: formData,
      options: Options(
        contentType: Headers.multipartFormDataContentType,
      ),
    );
  }

  

  Future<void> deleteBook(int id) async {
    await _apiService.dio.delete(
      ApiConstants.books,
      data: {
        'id': id,
      },
    );
  }
}