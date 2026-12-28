import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';

import 'package:library_app/core/network/api_service.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/book_model.dart';
import 'package:library_app/services/admin_book_service.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';
import 'package:library_app/views/widgets/book_cover.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksState();
}

class _BooksState extends State<BooksScreen> {
  late final AdminBookService _service;

  String query = '';
  int category = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();

    _service = AdminBookService(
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
          'ليس لديك صلاحية',
          'Permission denied',
        );

      case 409:
        return tr(
          'لا يمكن حذف كتاب مرتبط بطلبات أو سلة',
          'Cannot delete a book linked to orders or carts',
        );

      case 422:
        return tr(
          'تحقق من البيانات المدخلة وحجم الصورة',
          'Check entered data and image size',
        );

      default:
        return tr(
          'تعذر تنفيذ العملية',
          'Operation failed',
        );
    }
  }

  // ================= API OPERATION =================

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
              'Saved, but refresh failed',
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
            'Unexpected error',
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
    await _perform(
      () async {},
      tr('تم تحديث الكتب', 'Books refreshed'),
    );
  }

  // ================= FORM FIELD =================

  Widget _field({
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    TextDirection? textDirection,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),

      child: TextFormField(
        initialValue: value,
        onChanged: onChanged,
        validator: validator,
        keyboardType: keyboardType,
        textDirection: textDirection,
        maxLines: lines,

        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: lines > 1,
          filled: true,
          fillColor: const Color(0xFFFAF4EB),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),

            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
        ),
      ),
    );
  }

  // ================= ADD / EDIT BOOK =================

  Future<void> _edit([BookModel? book]) async {
    if (_busy) return;

    if (store.categories.isEmpty) {
      toast(context, AppStrings.noCategories);
      return;
    }

    final formKey = GlobalKey<FormState>();

    String name = book?.name ?? '';
    String author = book?.author ?? '';

    int categoryId =
        book?.categoryId ?? store.categories.first.id;

    String quantity = book?.quantity.toString() ?? '1';
    String pages = book?.pages?.toString() ?? '';
    String price = book?.price.toString() ?? '';

    String descriptionAr = book?.descriptionAr ?? '';
    String descriptionEn = book?.descriptionEn ?? '';

    Uint8List? imageBytes;
    String? imageName;
    String? imageError;

    String? requiredText(String? value) {
      if (value == null || value.trim().isEmpty) {
        return AppStrings.requiredField;
      }

      if (value.trim().length > 255) {
        return tr(
          'النص طويل جداً',
          'Text is too long',
        );
      }

      return null;
    }

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickImage() async {
              try {
                final file = await FilePicker.pickFile(
                  type: FileType.custom,
                  allowedExtensions: [
                    'jpg',
                    'jpeg',
                    'png',
                    'webp',
                  ],
                );

                if (file == null) return;

                final bytes = await file.readAsBytes();

                if (!dialogContext.mounted) return;

                if (bytes.length > 2 * 1024 * 1024) {
                  setDialogState(() {
                    imageError = tr(
                      'حجم الصورة يتجاوز 2 MB',
                      'Image exceeds 2 MB',
                    );
                  });

                  return;
                }

                setDialogState(() {
                  imageBytes = bytes;
                  imageName = file.name;
                  imageError = null;
                });
              } catch (_) {
                if (!dialogContext.mounted) return;

                setDialogState(() {
                  imageError = tr(
                    'تعذر اختيار الصورة',
                    'Failed to select image',
                  );
                });
              }
            }

            final coverPanel = Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Container(
                  width: 150,
                  height: 205,

                  padding: const EdgeInsets.all(8),

                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),

                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),

                  child: imageBytes != null
                      ? Image.memory(
                          imageBytes!,
                          fit: BoxFit.contain,
                        )
                      : book != null
                          ? BookCover(book: book)
                          : const Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 55,
                              color: AppColors.primary,
                            ),
                ),

                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: pickImage,

                  icon: const Icon(
                    Icons.upload_outlined,
                  ),

                  label: Text(
                    tr('اختيار الغلاف', 'Choose Cover'),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'JPG / PNG / WEBP\nMax 2 MB',
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),

                if (imageError != null)
                  Text(
                    imageError!,
                    textAlign: TextAlign.center,

                    style: const TextStyle(
                      color: AppColors.statusUnpaid,
                      fontSize: 12,
                    ),
                  ),
              ],
            );

            final detailsPanel = Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                _field(
                  label: AppStrings.bookTitle,
                  value: book?.name ?? '',
                  onChanged: (v) => name = v,
                  validator: requiredText,
                ),

                _field(
                  label: AppStrings.author,
                  value: book?.author ?? '',
                  onChanged: (v) => author = v,
                  validator: requiredText,
                ),

                DropdownButtonFormField<int>(
                  initialValue: categoryId,
                  isExpanded: true,

                  decoration: InputDecoration(
                    labelText: AppStrings.category,
                  ),

                  items: [
                    for (final c in store.categories)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name),
                      ),
                  ],

                  onChanged: (value) {
                    if (value != null) {
                      categoryId = value;
                    }
                  },
                ),

                const SizedBox(height: 14),

                _field(
                  label: AppStrings.quantity,
                  value: book?.quantity.toString() ?? '1',
                  keyboardType: TextInputType.number,
                  onChanged: (v) => quantity = v,

                  validator: (v) {
                    final n = int.tryParse(
                      (v ?? '').trim(),
                    );

                    return n == null || n < 0
                        ? tr(
                            'كمية غير صالحة',
                            'Invalid quantity',
                          )
                        : null;
                  },
                ),

                _field(
                  label: AppStrings.pages,
                  value: book?.pages?.toString() ?? '',
                  keyboardType: TextInputType.number,
                  onChanged: (v) => pages = v,

                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return null;
                    }

                    final n = int.tryParse(v.trim());

                    return n == null || n < 1
                        ? tr(
                            'عدد صفحات غير صالح',
                            'Invalid page count',
                          )
                        : null;
                  },
                ),

                _field(
                  label: AppStrings.price,
                  value: book?.price.toString() ?? '',

                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  onChanged: (v) => price = v,

                  validator: (v) {
                    final n = double.tryParse(
                      (v ?? '').trim(),
                    );

                    return n == null ||
                            !n.isFinite ||
                            n < 0
                        ? tr(
                            'سعر غير صالح',
                            'Invalid price',
                          )
                        : null;
                  },
                ),
              ],
            );

            final arField = _field(
              label: tr(
                'الوصف بالعربية (اختياري)',
                'Arabic Description (Optional)',
              ),

              value: book?.descriptionAr ?? '',
              onChanged: (v) => descriptionAr = v,
              textDirection: TextDirection.rtl,
              lines: 4,
            );

            final enField = _field(
              label: tr(
                'الوصف بالإنكليزية (اختياري)',
                'English Description (Optional)',
              ),

              value: book?.descriptionEn ?? '',
              onChanged: (v) => descriptionEn = v,
              textDirection: TextDirection.ltr,
              lines: 4,
            );

            final wide =
                MediaQuery.sizeOf(dialogContext).width > 850;

            return Directionality(
              textDirection: AppStrings.textDirection,

              child: AlertDialog(
                backgroundColor: AppColors.background,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),

                title: Text(
                  book == null
                      ? AppStrings.addBook
                      : AppStrings.editBook,

                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                content: SizedBox(
                  width: 760,

                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,

                      child: Column(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          if (wide)
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [
                                SizedBox(
                                  width: 180,
                                  child: coverPanel,
                                ),

                                const SizedBox(width: 24),

                                Expanded(
                                  child: detailsPanel,
                                ),
                              ],
                            )
                          else ...[
                            coverPanel,
                            const SizedBox(height: 20),
                            detailsPanel,
                          ],

                          const Divider(
                            color: AppColors.border,
                          ),

                          const SizedBox(height: 14),

                          if (wide)
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [
                                Expanded(child: arField),
                                const SizedBox(width: 14),
                                Expanded(child: enField),
                              ],
                            )
                          else ...[
                            arField,
                            enField,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                actions: [
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(
                        dialogContext,
                        false,
                      );
                    },

                    child: Text(AppStrings.cancel),
                  ),

                  ElevatedButton.icon(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(
                          dialogContext,
                          true,
                        );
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
      },
    );

    if (!mounted || confirmed != true) return;

    final data = <String, dynamic>{
      'name': name.trim(),
      'author': author.trim(),
      'category_id': categoryId,
      'quantity': int.parse(quantity.trim()),

      'pages': pages.trim().isEmpty
          ? null
          : int.parse(pages.trim()),

      'price': double.parse(price.trim()),

      'description_ar': descriptionAr.trim().isEmpty
          ? null
          : descriptionAr.trim(),

      'description_en': descriptionEn.trim().isEmpty
          ? null
          : descriptionEn.trim(),
    };

    if (book == null) {
      await _perform(
        () => _service.createBook(
          data: data,
          imageBytes: imageBytes,
          imageName: imageName,
        ),

        tr(
          'تمت إضافة الكتاب بنجاح',
          'Book added successfully',
        ),
      );
    } else {
      await _perform(
        () => _service.updateBook(
          id: book.id,
          data: data,
          imageBytes: imageBytes,
          imageName: imageName,
        ),

        tr(
          'تم تعديل الكتاب بنجاح',
          'Book updated successfully',
        ),
      );
    }
  }

  // ================= DELETE =================

  Future<void> _delete(BookModel book) async {
    if (_busy) return;

    final confirmed = await confirmDelete(
      context,
      book.name,
    );

    if (!mounted || !confirmed) return;

    await _perform(
      () => _service.deleteBook(book.id),

      tr(
        'تم حذف الكتاب بنجاح',
        'Book deleted successfully',
      ),
    );
  }

  // ================= BOOK CARD =================

  Widget _bookCard(BookModel book) {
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

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                SizedBox(
                  width: 85,
                  height: 120,

                  child: BookCover(book: book),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        book.name,

                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        book.author,

                        style: const TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 9),

                      tag(
                        book.category.name,
                        AppColors.primary,
                      ),

                      const SizedBox(height: 8),

                      stockTag(book),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Text(
              book.description ?? AppStrings.noDescription,

              maxLines: 3,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 14),

            const Divider(
              color: AppColors.border,
            ),

            Wrap(
              spacing: 16,
              runSpacing: 8,

              children: [
                Text(
                  '\$${book.price.toStringAsFixed(2)}',

                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  '${AppStrings.quantity}: ${book.quantity}',
                ),

                Text(
                  '${AppStrings.pages}: ${book.pagesLabel}',
                ),
              ],
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,

              children: [
                IconButton(
                  tooltip: AppStrings.edit,
                  onPressed:
                      _busy ? null : () => _edit(book),

                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                  ),
                ),

                IconButton(
                  tooltip: AppStrings.delete,
                  onPressed:
                      _busy ? null : () => _delete(book),

                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.statusUnpaid,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= SCREEN =================

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,

      builder: (context, child) {
        final selected = store.categories.any(
          (c) => c.id == category,
        )
            ? category
            : 0;

        final q = query.trim().toLowerCase();

        final shown = store.books.where((book) {
          final categoryMatch =
              selected == 0 ||
              book.categoryId == selected;

          final searchMatch =
              book.name.toLowerCase().contains(q) ||
              book.author.toLowerCase().contains(q) ||
              book.category.nameAr.toLowerCase().contains(q) ||
              book.category.nameEn.toLowerCase().contains(q);

          return categoryMatch && searchMatch;
        }).toList();

        return page([
          Row(
            children: [
              Expanded(
                child: Text(
                  '${shown.length} ${tr('كتب', 'books')}',

                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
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
                label: Text(AppStrings.addBook),
              ),
            ],
          ),

          TextFormField(
            initialValue: query,

            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),

              hintText: tr(
                'ابحث عن كتاب أو مؤلف أو تصنيف',
                'Search title, author or category',
              ),
            ),

            onChanged: (value) {
              setState(() => query = value);
            },
          ),

          Wrap(
            spacing: 10,
            runSpacing: 10,

            children: [
              ChoiceChip(
                label: Text(AppStrings.all),
                selected: selected == 0,

                onSelected: (_) {
                  setState(() => category = 0);
                },
              ),

              for (final c in store.categories)
                ChoiceChip(
                  label: Text(c.name),
                  selected: selected == c.id,

                  onSelected: (_) {
                    setState(() => category = c.id);
                  },
                ),
            ],
          ),

          if (_busy)
            const LinearProgressIndicator(
              color: AppColors.primary,
            ),

          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),

              child: Center(
                child: Text(
                  tr(
                    'لا توجد كتب',
                    'No books found',
                  ),
                ),
              ),
            ),

          LayoutBuilder(
            builder: (context, constraints) {
              final columns =
                  constraints.maxWidth >= 900 ? 2 : 1;

              const spacing = 18.0;

              final width =
                  (constraints.maxWidth -
                          (columns - 1) * spacing) /
                      columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,

                children: [
                  for (final book in shown)
                    SizedBox(
                      key: ValueKey(book.id),
                      width: width,
                      child: _bookCard(book),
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