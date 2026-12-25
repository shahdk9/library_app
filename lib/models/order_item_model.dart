import 'book_model.dart';

class OrderItemModel {
  final int? id;
  final BookModel book;
  final int quantity;
  final double unitPrice;
  final DateTime dueDate;
  final DateTime? returnedAt;

  const OrderItemModel({
    this.id,
    required this.book,
    required this.quantity,
    required this.unitPrice,
    required this.dueDate,
    this.returnedAt,
  });

  int get bookId => book.id;

  double get totalPrice => unitPrice * quantity;

  bool get isReturned => returnedAt != null;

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
      returnedAt: json['returned_at'] == null
          ? null
          : DateTime.parse(
              json['returned_at'] as String,
            ),
    );
  }
}