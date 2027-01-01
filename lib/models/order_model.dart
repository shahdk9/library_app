import 'order_item_model.dart';

enum OrderStatus { preparing, sent, received, cancelled }

enum PaymentStatus { unpaid, paid }

enum PaymentMethod { card, points }

class OrderModel {
  final int? id;
  final int? userId;
  final String? userName;
  final String? userMobile;
  final List<OrderItemModel> items;
  final DateTime orderDate;
  final String location;
  final PaymentMethod? paymentMethod;
  final OrderStatus status;
  final PaymentStatus paymentStatus;

  const OrderModel({
    this.id,
    this.userId,
    this.userName,
    this.userMobile,
    required this.items,
    required this.orderDate,
    required this.location,
    this.paymentMethod ,
    this.status = OrderStatus.preparing,
    this.paymentStatus = PaymentStatus.unpaid,
  });

  double get totalPrice {
    return items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);
  }

  int get totalQuantity {
    return items.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  bool get canConfirmReceipt => status == OrderStatus.sent;

  bool get canBeSent =>
      status == OrderStatus.preparing && paymentStatus == PaymentStatus.paid;

  bool get canBeCancelled =>
      status == OrderStatus.preparing && paymentStatus == PaymentStatus.unpaid;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    return OrderModel(
      id: json['id'] as int,
      userId: (user?['id'] ?? json['user_id']) as int?,
      userName: user?['name'] as String?,
      userMobile: user?['mobile'] as String?,
      items: (json['items'] as List)
          .map((item) => OrderItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      orderDate: DateTime.parse(json['created_at'] as String),
      location: json['location'] as String,
      paymentMethod: json['payment_method'] == null
    ? null
    : PaymentMethod.values.byName(
        json['payment_method'] as String,
      ),
      status: OrderStatus.values.byName(json['status'] as String),
      paymentStatus: PaymentStatus.values.byName(
        json['payment_status'] as String,
      ),
    );
  }
}
