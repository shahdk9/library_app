import 'book_model.dart';

class CartItemModel {
  final int? id;
  final BookModel book;

  int quantity;
  DateTime? dueDate;

  CartItemModel({
    this.id,
    required this.book,
    this.quantity = 1,
    this.dueDate,
  });

  int get bookId => book.id;

  double get totalPrice => book.price * quantity;

  factory CartItemModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return CartItemModel(
      id: json['id'] as int,
      book: BookModel.fromJson(
        json['book'] as Map<String, dynamic>,
      ),
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'book_id': bookId,
      'quantity': quantity,
    };
  }

  Map<String, dynamic> toOrderJson() {
    if (dueDate == null) {
      throw StateError('Due date is required');
    }

    return {
      'id': bookId,
      'quantity': quantity,
      'due_date': dueDate!
          .toIso8601String()
          .split('T')
          .first,
    };
  }
}