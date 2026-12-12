
import '../core/theme/app_strings.dart';

class CategoryModel {
  final int id;
  final String nameAr;
  final String nameEn;

  const CategoryModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  String get name => AppStrings.isArabic ? nameAr : nameEn;
}
