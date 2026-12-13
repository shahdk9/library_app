
import '../core/theme/app_strings.dart';

class CategoryModel {
  int id;
  String nameAr;
  String nameEn;

  CategoryModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  String get name => AppStrings.isArabic ? nameAr : nameEn;
}
