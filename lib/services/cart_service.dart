
import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';

class CartService {
  final ApiService _apiService;

  CartService(this._apiService);

  // جلب السلة من قاعدة البيانات
  Future<List<CartItemModel>> getCart() async {
    final response =
        await _apiService.dio.get<Map<String, dynamic>>(
      ApiConstants.cart,
    );

    final items = response.data!['data'] as List;

    return items.map((item) {
      return CartItemModel.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // إضافة كتاب إلى السلة
  Future<CartItemModel> addBook({
    required int bookId,
    required int quantity,
  }) async {
    final response =
        await _apiService.dio.post<Map<String, dynamic>>(
      ApiConstants.cart,
      data: {
        'book_id': bookId,
        'quantity': quantity,
      },
    );

    return CartItemModel.fromJson(
      Map<String, dynamic>.from(response.data!['data'] as Map),
    );
  }

  // تعديل كمية الكتاب
  Future<CartItemModel> updateQuantity({
    required int cartId,
    required int quantity,
  }) async {
    final response =
        await _apiService.dio.patch<Map<String, dynamic>>(
      '${ApiConstants.cart}/$cartId',
      data: {'quantity': quantity},
    );

    return CartItemModel.fromJson(
      Map<String, dynamic>.from(response.data!['data'] as Map),
    );
  }

  // حذف كتاب من السلة
  Future<void> removeItem(int cartId) async {
    await _apiService.dio.delete(
      '${ApiConstants.cart}/$cartId',
    );
  }

  // تفريغ السلة
  Future<void> clearCart() async {
    await _apiService.dio.delete(ApiConstants.cart);
  }

  // تحويل السلة إلى طلب استعارة
  Future<OrderModel> checkout(OrderModel order) async {
    final response =
        await _apiService.dio.post<Map<String, dynamic>>(
      ApiConstants.cartCheckout,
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

    return OrderModel.fromJson(
      Map<String, dynamic>.from(response.data!['data'] as Map),
    );
  }
}
