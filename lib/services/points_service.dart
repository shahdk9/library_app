import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/point_transaction_model.dart';

class PointsPage {
  final List<PointTransactionModel> transactions;
  final double pointsBalance;
  final int currentPage;
  final int lastPage;

  const PointsPage({
    required this.transactions,
    required this.pointsBalance,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;
}

class PointsService {
  final ApiService _apiService;

  PointsService(this._apiService);

  Future<PointsPage> getPointsPage({
    int page = 1,
  }) async {
    final response =
        await _apiService.dio.get<Map<String, dynamic>>(
      ApiConstants.points,
      queryParameters: {
        'page': page,
        'per_page': 10,
      },
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException(
        'Empty points response',
      );
    }

    final items = data['data'] as List;
    final meta = data['meta'] as Map;

    return PointsPage(
      transactions: items.map((item) {
        return PointTransactionModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList(),

      pointsBalance: double.parse(
        data['points_balance'].toString(),
      ),

      currentPage:
          (meta['current_page'] as num).toInt(),

      lastPage:
          (meta['last_page'] as num).toInt(),
    );
  }
}