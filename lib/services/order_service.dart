import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/order_model.dart';
import '../models/order_item_model.dart';

class OrdersPage {
  final List<OrderModel> orders;
  final int currentPage;
  final int lastPage;

  OrdersPage({
    required this.orders,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;
}

class OrderService {
  final ApiService _apiService;

  OrderService(this._apiService);
  Future<OrderItemModel> returnBook({
  required int orderId,
  required int itemId,
  required int quantity,
}) async {
  final response =
      await _apiService.dio.patch<Map<String, dynamic>>(
    '${ApiConstants.borrowRequests}/$orderId/items/$itemId/return',
    data: {
      'quantity': quantity,
    },
  );

  final data = response.data;

  if (data == null) {
    throw const FormatException('Empty return response');
  }

  return OrderItemModel.fromJson(
    Map<String, dynamic>.from(data['data'] as Map),
  );
}

 Future<OrderModel> confirmReceipt(int orderId) async {
  final response = await _apiService.dio.patch<Map<String, dynamic>>(
    '${ApiConstants.borrowRequests}/$orderId/receive',
  );

  return OrderModel.fromJson(
    Map<String, dynamic>.from(response.data!['data'] as Map),
  );
}

 Future<OrderModel> getOrder(int orderId) async {
  final response =
      await _apiService.dio.get<Map<String, dynamic>>(
    '${ApiConstants.borrowRequests}/$orderId',
  );

  return OrderModel.fromJson(
    Map<String, dynamic>.from(response.data!['data'] as Map),
  );
}

  Future<OrderModel> createOrder(OrderModel order) async {
    final response = await _apiService.dio.post<Map<String, dynamic>>(
      ApiConstants.borrowRequests,

      data: {
        'location': order.location,

        'books': order.items.map((item) {
          return {
            'id': item.bookId,
            'quantity': item.quantity,
            'due_date': item.dueDate.toIso8601String().split('T').first,
          };
        }).toList(),
      },
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('Empty order response');
    }

    return OrderModel.fromJson(Map<String, dynamic>.from(data['data'] as Map));
  }

  Future<List<OrderModel>> getOrders() async {
    final List<OrderModel> orders = [];

    int page = 1;
    int lastPage = 1;

    do {
      final response = await _apiService.dio.get<Map<String, dynamic>>(
        ApiConstants.borrowRequests,

        queryParameters: {'page': page, 'per_page': 100},
      );

      final data = response.data;

      if (data == null) {
        throw const FormatException('Empty orders response');
      }

      final items = data['data'] as List;

      orders.addAll(
        items.map((item) {
          return OrderModel.fromJson(Map<String, dynamic>.from(item as Map));
        }),
      );

      final meta = data['meta'] as Map;
      lastPage = (meta['last_page'] as num).toInt();

      page++;
    } while (page <= lastPage);

    return orders;
  }

  Future<OrdersPage> getOrdersPage({int page = 1}) async {
    final response = await _apiService.dio.get<Map<String, dynamic>>(
      ApiConstants.borrowRequests,
      queryParameters: {'page': page, 'per_page': 10},
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('Empty orders response');
    }

    final items = data['data'] as List;
    final meta = data['meta'] as Map;

    return OrdersPage(
      orders: items.map((item) {
        return OrderModel.fromJson(Map<String, dynamic>.from(item as Map));
      }).toList(),
      currentPage: (meta['current_page'] as num).toInt(),
      lastPage: (meta['last_page'] as num).toInt(),
    );
  }

  Future<OrderModel> updateOrderStatus({
    required int orderId,
    required OrderStatus status,
  }) async {
    final response = await _apiService.dio.patch<Map<String, dynamic>>(
      ApiConstants.borrowRequestStatus(orderId),
      data: {'status': status.name},
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('Empty order status response');
    }

    return OrderModel.fromJson(Map<String, dynamic>.from(data['data'] as Map));
  }
}
