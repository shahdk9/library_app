import 'category_model.dart';
import '../core/theme/app_strings.dart';

class BookModel {
  final int id;
  final String name;
  final String author;
  final CategoryModel category;
  final int quantity;
  final int availableQuantity;
  final int? pages;
  final double price;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? image;

  const BookModel({
    required this.id,
    required this.name,
    required this.author,
    required this.category,
    required this.quantity,
    int? availableQuantity,
    required this.pages,
    required this.price,
    this.descriptionAr,
    this.descriptionEn,
    this.image,
  }) : availableQuantity = availableQuantity ?? quantity;

  String? get description => AppStrings.isArabic
      ? descriptionAr ?? descriptionEn
      : descriptionEn ?? descriptionAr;

  int get categoryId => category.id;

  int get reservedQuantity => quantity - availableQuantity;

  bool get isAvailable => availableQuantity > 0;

  String get pagesLabel => pages?.toString() ?? '—';

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] as int,
      name: json['name'] as String,
      author: json['author'] as String,
      category: CategoryModel.fromJson(
        json['category'] as Map<String, dynamic>,
      ),
      quantity: json['quantity'] as int,
      availableQuantity: json['available_quantity'] as int,
      pages: json['pages'] as int?,
      price: double.parse(json['price'].toString()),
      descriptionAr: json['description_ar'] as String?,
      descriptionEn: json['description_en'] as String?,
      image: json['image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'author': author,
      'category_id': categoryId,
      'quantity': quantity,
      'pages': pages,
      'price': price,
      'description_ar': descriptionAr,
      'description_en': descriptionEn,
    };
  }
}