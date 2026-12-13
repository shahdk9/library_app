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
}