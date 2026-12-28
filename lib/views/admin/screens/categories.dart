import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import 'package:library_app/core/network/api_service.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/category_model.dart';
import 'package:library_app/services/admin_category_service.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() =>
      _CategoriesScreenState();
}

class _CategoriesScreenState
    extends State<CategoriesScreen> {
  late final AdminCategoryService _service;

  bool _busy = false;

  @override
  void initState() {
    super.initState();

    _service = AdminCategoryService(
      Get.find<ApiService>(),
    );
  }

  // ================= ERROR HANDLING =================

  String _errorMessage(DioException error) {
    switch (error.response?.statusCode) {
      case 401:
        return tr(
          'انتهت جلسة تسجيل الدخول',
          'Your session has expired',
        );

      case 403:
        return tr(
          'ليس لديك صلاحية تنفيذ هذه العملية',
          'You do not have permission',
        );

      case 409:
        return tr(
          'لا يمكن حذف تصنيف يحتوي على كتب',
          'Cannot delete a category containing books',
        );

      case 422:
        return tr(
          'اسم التصنيف مكرر أو البيانات غير صالحة',
          'Duplicate category name or invalid data',
        );

      default:
        return tr(
          'تعذر تنفيذ العملية، حاول مجدداً',
          'Operation failed. Please try again',
        );
    }
  }

  // ================= EXECUTE API OPERATION =================

  Future<void> _perform(
    Future<void> Function() action,
    String successMessage,
  ) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      await action();

      try {
        await store.loadCatalog();

        if (mounted) {
          toast(context, successMessage);
        }
      } catch (_) {
        if (mounted) {
          toast(
            context,
            tr(
              'تم الحفظ ولكن تعذر تحديث العرض',
              'Changes saved, but refresh failed',
            ),
          );
        }
      }
    } on DioException catch (error) {
      if (mounted) {
        toast(context, _errorMessage(error));
      }
    } catch (_) {
      if (mounted) {
        toast(
          context,
          tr(
            'حدث خطأ غير متوقع',
            'An unexpected error occurred',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  // ================= REFRESH =================

  Future<void> _refresh() async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      await store.loadCatalog();
    } catch (_) {
      if (mounted) {
        toast(
          context,
          tr(
            'تعذر تحديث البيانات',
            'Failed to refresh data',
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  // ================= ADD / EDIT DIALOG =================

  Future<void> _edit([CategoryModel? category]) async {
    if (_busy) return;

    final formKey = GlobalKey<FormState>();

    String nameAr = category?.nameAr ?? '';
    String nameEn = category?.nameEn ?? '';

    String? validateName(String? value) {
      if (value == null || value.trim().isEmpty) {
        return tr(
          'هذا الحقل مطلوب',
          'This field is required',
        );
      }

      if (value.trim().length > 255) {
        return tr(
          'الاسم طويل جداً',
          'Name is too long',
        );
      }

      return null;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: AppStrings.textDirection,
          child: AlertDialog(
            backgroundColor: AppColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),

            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    category == null
                        ? Icons.create_new_folder_outlined
                        : Icons.edit_outlined,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Text(
                    category == null
                        ? tr(
                            'إضافة تصنيف جديد',
                            'Add New Category',
                          )
                        : tr(
                            'تعديل التصنيف',
                            'Edit Category',
                          ),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),

            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),

                      Text(
                        tr(
                          'اسم التصنيف بالعربية',
                          'Arabic Category Name',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextFormField(
                        initialValue: nameAr,
                        textDirection: TextDirection.rtl,
                        decoration: const InputDecoration(
                          hintText: 'مثال: تطوير الذات',
                          prefixIcon: Icon(Icons.language),
                        ),
                        onChanged: (value) => nameAr = value,
                        validator: validateName,
                      ),

                      const SizedBox(height: 20),

                      Text(
                        tr(
                          'اسم التصنيف بالإنكليزية',
                          'English Category Name',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextFormField(
                        initialValue: nameEn,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(
                          hintText: 'Example: Self Development',
                          prefixIcon: Icon(Icons.translate),
                        ),
                        onChanged: (value) => nameEn = value,
                        validator: validateName,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            actions: [
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: Text(AppStrings.cancel),
              ),

              ElevatedButton.icon(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                icon: const Icon(Icons.check),
                label: Text(AppStrings.save),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted || confirmed != true) return;

    nameAr = nameAr.trim();
    nameEn = nameEn.trim();

    if (category == null) {
      await _perform(
        () => _service.createCategory(
          nameAr: nameAr,
          nameEn: nameEn,
        ),
        tr(
          'تمت إضافة التصنيف بنجاح',
          'Category added successfully',
        ),
      );
    } else {
      await _perform(
        () => _service.updateCategory(
          id: category.id,
          nameAr: nameAr,
          nameEn: nameEn,
        ),
        tr(
          'تم تعديل التصنيف بنجاح',
          'Category updated successfully',
        ),
      );
    }
  }

  // ================= DELETE CATEGORY =================

  Future<void> _delete(CategoryModel category) async {
    if (_busy) return;

    final hasBooks = store.books.any(
      (book) => book.categoryId == category.id,
    );

    if (hasBooks) {
      toast(
        context,
        tr(
          'يجب نقل كتب التصنيف قبل حذفه',
          'Move the books before deleting this category',
        ),
      );

      return;
    }

    final confirmed = await confirmDelete(
      context,
      category.name,
    );

    if (!mounted || !confirmed) return;

    await _perform(
      () => _service.deleteCategory(category.id),
      tr(
        'تم حذف التصنيف بنجاح',
        'Category deleted successfully',
      ),
    );
  }

  // ================= CATEGORY CARD =================

  Widget _categoryCard(CategoryModel category) {
    final books = store.books
        .where(
          (book) => book.categoryId == category.id,
        )
        .toList();

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: const Color(0xFFFAF4EB),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(
          color: AppColors.border,
        ),
      ),

      clipBehavior: Clip.antiAlias,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),

            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,

                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: const Icon(
                    Icons.folder_outlined,
                    size: 28,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        category.name,

                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        '${books.length} ${tr('كتاب', 'books')}',

                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  tooltip: AppStrings.edit,
                  onPressed:
                      _busy ? null : () => _edit(category),
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                    size: 21,
                  ),
                ),

                IconButton(
                  tooltip: AppStrings.delete,
                  onPressed:
                      _busy ? null : () => _delete(category),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.statusUnpaid,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),

          const Divider(
            height: 1,
            color: AppColors.border,
          ),

          ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),

            iconColor: AppColors.primary,
            collapsedIconColor: AppColors.primary,

            tilePadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 2,
            ),

            title: Text(
              tr('عرض الكتب', 'View Books'),

              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),

            children: [
              if (books.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),

                  child: Text(
                    tr(
                      'لا يوجد كتب ضمن هذا التصنيف',
                      'No books in this category',
                    ),

                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),

              for (final book in books)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),

                  child: ListTile(
                    leading: cover(book, 34),

                    title: Text(
                      book.name,

                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    subtitle: Text(
                      book.author,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),

                    trailing: stockTag(book),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= MAIN SCREEN =================

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,

      builder: (context, child) {
        return page([
          Row(
            children: [
              Expanded(
                child: Text(
                  '${store.categories.length} '
                  '${tr('تصنيفات', 'categories')}'
                  '  •  '
                  '${store.books.length} '
                  '${tr('كتب', 'books')}',

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
              ),

              IconButton(
                tooltip: tr('تحديث', 'Refresh'),
                onPressed: _busy ? null : _refresh,
                icon: const Icon(
                  Icons.refresh,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(width: 8),

              ElevatedButton.icon(
                onPressed: _busy ? null : () => _edit(),

                icon: const Icon(Icons.add),

                label: Text(
                  tr('إضافة تصنيف', 'Add Category'),
                ),
              ),
            ],
          ),

          if (_busy)
            const LinearProgressIndicator(
              color: AppColors.primary,
            ),

          if (store.categories.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),

              child: Center(
                child: Text(
                  tr(
                    'لا توجد تصنيفات',
                    'No categories available',
                  ),
                ),
              ),
            ),

          LayoutBuilder(
            builder: (context, constraints) {
              final columns =
                  constraints.maxWidth >= 900 ? 2 : 1;

              const spacing = 18.0;

              final cardWidth =
                  (constraints.maxWidth -
                          (columns - 1) * spacing) /
                      columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,

                children: [
                  for (final category in store.categories)
                    SizedBox(
                      key: ValueKey(category.id),
                      width: cardWidth,
                      child: _categoryCard(category),
                    ),
                ],
              );
            },
          ),
        ]);
      },
    );
  }
}