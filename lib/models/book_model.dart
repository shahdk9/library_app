import 'package:library_app/models/category_model.dart';
import '../core/theme/app_strings.dart';

class BookModel {
  final int id;
  final String nameAr;
  final String nameEn;
  final String authorAr;
  final String authorEn;
  final CategoryModel category;
  int quantity;
  final double price;
  final String descriptionAr;
  final String descriptionEn;
  final String? image;

  BookModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.authorAr,
    required this.authorEn,
    required this.category,
    required this.quantity,
    required this.price,
    required this.descriptionAr,
    required this.descriptionEn,
    this.image,
  });

  String get name => AppStrings.isArabic ? nameAr : nameEn;

  String get author => AppStrings.isArabic ? authorAr : authorEn;

  String get description =>
      AppStrings.isArabic ? descriptionAr : descriptionEn;

  int get categoryId => category.id;

  bool get isAvailable => quantity > 0;
}