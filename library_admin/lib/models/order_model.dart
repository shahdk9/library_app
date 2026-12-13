import 'order_item_model.dart';

enum Approval { waiting, accepted, rejected }

enum OrderStatus {
  pending,
  shipped,
  received,
}

enum PaymentStatus {
  unpaid,
  paid,
}

enum PaymentMethod {
  cashOnDelivery,
  card,
}

class OrderModel {
  final int? id;
  final int userId;
  final List<OrderItemModel> items;
  final DateTime orderDate;
  final String location;
  final PaymentMethod paymentMethod;

  OrderStatus status;
  PaymentStatus paymentStatus;
  Approval approval = Approval.waiting;
  bool stockDeducted = false;

  OrderModel({
    this.id,
    required this.userId,
    required this.items,
    required this.orderDate,
    required this.location,
    required this.paymentMethod,
    this.status = OrderStatus.pending,
    this.paymentStatus = PaymentStatus.unpaid,
  });

  double get totalPrice {
    return items.fold(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );
  }

  int get totalQuantity {
    return items.fold(
      0,
      (sum, item) => sum + item.quantity,
    );
  }
}