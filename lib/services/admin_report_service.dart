import '../core/network/api_service.dart';

class AdminReportService {
  final ApiService _apiService;

  AdminReportService(this._apiService);

  String _formatDate(DateTime date) {
    return date.toIso8601String().split('T').first;
  }

  Future<Map<String, dynamic>> getBorrowedBooks({
    required DateTime from,
    required DateTime to,
  }) async {
    final response =
        await _apiService.dio.get<Map<String, dynamic>>(
      'reports/borrowed-books',
      queryParameters: {
        'from': _formatDate(from),
        'to': _formatDate(to),
      },
    );

    return Map<String, dynamic>.from(
      response.data!['data'] as Map,
    );
  }

  Future<Map<String, dynamic>> getBorrowRequests({
    required DateTime from,
    required DateTime to,
  }) async {
    final response =
        await _apiService.dio.get<Map<String, dynamic>>(
      'reports/borrow-requests',
      queryParameters: {
        'from': _formatDate(from),
        'to': _formatDate(to),
      },
    );

    return Map<String, dynamic>.from(
      response.data!['data'] as Map,
    );
  }
}