import 'book_model.dart';

class OrderItemModel {
  final int? id;
  final int? orderId;
  final BookModel book;
  final int quantity;
  final DateTime dueDate;
  

  DateTime? returnedAt;

  OrderItemModel({
    this.id,
    this.orderId,
    required this.book,
    required this.quantity,
    required this.dueDate,
    this.returnedAt,
  });

  int get bookId => book.id;

  double get totalPrice => book.price * quantity;

  bool get isReturned => returnedAt != null;
}