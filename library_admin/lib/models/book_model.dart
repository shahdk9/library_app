import './category_model.dart';
import '../core/theme/app_strings.dart';

class BookModel {
  int id;
  String nameAr;
  String nameEn;
  String authorAr;
  String authorEn;
  CategoryModel category;
  int quantity;
  double price;
  String descriptionAr;
  String descriptionEn;
  String? image;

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