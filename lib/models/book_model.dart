import 'package:library_app/models/category_model.dart';

class BookModel {
  final int id;
  final String name;
  final String author;
  final CategoryModel category;
  final int quantity;
  final double price;
  final String description;
  final String? image;

  const BookModel({
    required this.id,
    required this.name,
    required this.author,
    required this.category,
    required this.quantity,
    required this.price,
    required this.description,
    this.image,
  });


  int get categoryId => category.id;

  bool get isAvailable => quantity > 0;
}