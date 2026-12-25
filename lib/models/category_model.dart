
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

  factory CategoryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return CategoryModel(
      id: json['id'] as int,
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
    );
  }

   Map<String, dynamic> toJson() {
    return {
      'name_ar': nameAr,
      'name_en': nameEn,
    };
  }

}
