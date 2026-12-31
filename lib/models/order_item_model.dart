import 'book_model.dart';

class OrderItemModel {
  final int? id;
  final BookModel book;
  final int quantity;
  final double unitPrice;
  final DateTime dueDate;
  final DateTime? returnedAt;
  final int returnedQuantity;

  const OrderItemModel({
    this.id,
    required this.book,
    required this.quantity,
    required this.unitPrice,
    required this.dueDate,
    this.returnedAt,
    this.returnedQuantity = 0,
  });

  int get bookId => book.id;

  double get totalPrice => unitPrice * quantity;

  int get remainingQuantity => returnedAt != null
      ? 0
      : (quantity - returnedQuantity)
          .clamp(0, quantity)
          .toInt();

  bool get isReturned => remainingQuantity == 0;

  factory OrderItemModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderItemModel(
      id: json['id'] as int,
      book: BookModel.fromJson(
        json['book'] as Map<String, dynamic>,
      ),
      quantity: json['quantity'] as int,
      unitPrice: double.parse(
        json['unit_price'].toString(),
      ),
      dueDate: DateTime.parse(
        json['due_date'] as String,
      ),
      returnedQuantity:
          (json['returned_quantity'] as num?)?.toInt() ?? 0,
      returnedAt: json['returned_at'] == null
          ? null
          : DateTime.parse(
              json['returned_at'] as String,
            ),
    );
  }
}