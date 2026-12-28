import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/order_model.dart';

class OrderService {
  final ApiService _apiService;

  OrderService(this._apiService);

  // Create order

  Future<OrderModel> createOrder(
    OrderModel order,
  ) async {
    final response =
        await _apiService.dio.post<Map<String, dynamic>>(
      ApiConstants.borrowRequests,

      data: {
        'location': order.location,

        'books': order.items.map((item) {
          return {
            'id': item.bookId,
            'quantity': item.quantity,
            'due_date': item.dueDate
                .toIso8601String()
                .split('T')
                .first,
          };
        }).toList(),
      },
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException(
        'Empty order response',
      );
    }

    return OrderModel.fromJson(
      Map<String, dynamic>.from(data['data'] as Map),
    );
  }

  // Get user orders

  Future<List<OrderModel>> getOrders() async {
    final List<OrderModel> orders = [];

    int page = 1;
    int lastPage = 1;

    do {
      final response =
          await _apiService.dio.get<Map<String, dynamic>>(
        ApiConstants.borrowRequests,

        queryParameters: {
          'page': page,
          'per_page': 100,
        },
      );

      final data = response.data;

      if (data == null) {
        throw const FormatException(
          'Empty orders response',
        );
      }

      final items = data['data'] as List;

      orders.addAll(
        items.map((item) {
          return OrderModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          );
        }),
      );

      final meta = data['meta'] as Map;
      lastPage = (meta['last_page'] as num).toInt();

      page++;
    } while (page <= lastPage);

    return orders;
  }
}