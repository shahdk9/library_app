import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/book_model.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksState();
}

class _BooksState extends State<BooksScreen> {
  String query = '';
  int category = 0;

  Future<void> edit([BookModel? b]) async {
    if (store.categories.isEmpty) {
      toast(context, AppStrings.noCategories);
      return;
    }

    final images = {
      '': tr('بدون صورة', 'No image'),
      for (final n in [
        'atomic_habits',
        'midnight_library',
        'grokking_algorithms',
        'brief_history_of_time',
        'clean_code',
        'zikola',
      ])
        'assets/images/books/$n.jpg': n,
      if (b?.image != null)
        b!.image!: b.image!.split('/').last,
    };

    final f = [
      Field(
        AppStrings.bookTitle,
        b?.name ?? '',
      ),
      Field(
        AppStrings.author,
        b?.author ?? '',
      ),
      Field(
        AppStrings.category,
        '${b?.categoryId ?? store.categories.first.id}',
        options: {
          for (final c in store.categories)
            '${c.id}': c.name,
        },
      ),
      Field(
        AppStrings.availableQuantity,
        '${b?.quantity ?? 1}',
        type: int,
      ),
     Field(
  AppStrings.pages,
  b?.pages?.toString() ?? '',
  type: int,
  required: false,
  min: 1,
),
      Field(
        AppStrings.price,
        '${b?.price ?? 5.0}',
        type: double,
      ),
      Field(
        '${AppStrings.description} (ع)',
        b?.descriptionAr ?? '',
        lines: 3,
      ),
      Field(
        '${AppStrings.description} (EN)',
        b?.descriptionEn ?? '',
        lines: 3,
      ),
      Field(
        AppStrings.bookImage,
        b?.image ?? '',
        options: images,
      ),
    ];

    final confirmed = await editDialog(
      context,
      b == null
          ? AppStrings.addBook
          : AppStrings.editBook,
      f,
    );

    if (!mounted || !confirmed) return;

    final v = [
      for (final x in f) x.value.trim(),
    ];

    final quantity = int.tryParse(v[3]);
    final pages = int.tryParse(v[4]);
    final price = double.tryParse(v[5]);

    if (v[0].isEmpty || v[1].isEmpty) {
      toast(context, AppStrings.requiredField);
      return;
    }

    if (quantity == null ||
        quantity < 0 ||
       (v[4].isNotEmpty && (pages == null || pages <= 0)) ||
        price == null ||
        !price.isFinite ||
        price < 0) {
      toast(
        context,
        tr(
          'يرجى إدخال قيم رقمية صحيحة',
          'Please enter valid numeric values',
        ),
      );
      return;
    }

    final cat = store.categories.firstWhere(
      (c) => '${c.id}' == v[2],
    );

    final book = BookModel(
      id: b?.id ??
          store.nextId(
            store.books.map((x) => x.id),
          ),
      name: v[0],
      author: v[1],
      category: cat,
      quantity: quantity,
      pages: pages,
      price: price,
      descriptionAr: v[6].isEmpty ? null : v[6],
      descriptionEn: v[7].isEmpty ? null : v[7],
      image: v[8].isEmpty ? null : v[8],
    );

    store.update(() {
      if (b == null) {
        store.books.add(book);
      } else {
        final index = store.books.indexWhere(
          (x) => x.id == b.id,
        );

        if (index != -1) {
          store.books[index] = book;
        }
      }
    });

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();

    final selected = store.categories.any(
      (c) => c.id == category,
    )
        ? category
        : 0;

    final shown = store.books.where((b) {
      final matchesCategory =
          selected == 0 || b.categoryId == selected;

      final matchesSearch =
          b.name.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q) ||
          b.category.name.toLowerCase().contains(q);

      return matchesCategory && matchesSearch;
    });

    return page([
      Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 320,
            child: TextFormField(
              initialValue: query,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: tr(
                  'ابحث بالاسم أو المؤلف أو التصنيف',
                  'Search title, author or category',
                ),
              ),
              onChanged: (v) {
                setState(() => query = v);
              },
            ),
          ),

          for (final (id, name) in [
            (0, AppStrings.all),
            for (final c in store.categories)
              (c.id, c.name),
          ])
            ChoiceChip(
              label: Text(
                name,
                style: TextStyle(
                  color: selected == id
                      ? AppColors.textOnDark
                      : AppColors.textPrimary,
                ),
              ),
              selected: selected == id,
              onSelected: (_) {
                setState(() => category = id);
              },
            ),

          ElevatedButton.icon(
            onPressed: () => edit(),
            icon: const Icon(Icons.add),
            label: Text(AppStrings.addBook),
          ),
        ],
      ),

      panel(
        AppStrings.manageBooks,
        table(
          [
            AppStrings.bookImage,
            AppStrings.bookTitle,
            AppStrings.author,
            AppStrings.category,
            AppStrings.quantity,
            AppStrings.pages,
            AppStrings.price,
            AppStrings.description,
            tr('الحالة', 'Status'),
            '',
          ],
          [
            for (final b in shown)
              [
                cover(b.image),

                Text(b.name),

                Text(b.author),

                Text(b.category.name),

                Text('${b.quantity}'),

                Text(b.pagesLabel),

                Text(
                  '\$${b.price.toStringAsFixed(2)}',
                ),

                SizedBox(
                  width: 220,
                  child: Tooltip(
                    message: b.description ??
                        AppStrings.noDescription,
                    child: Text(
                      b.description ??
                          AppStrings.noDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),

                stockTag(b),

                Row(
                  children: [
                    IconButton(
                      tooltip: AppStrings.edit,
                      onPressed: () => edit(b),
                      icon: const Icon(Icons.edit),
                    ),

                    IconButton(
                      tooltip: AppStrings.delete,
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        final confirmed =
                            await confirmDelete(
                          context,
                          b.name,
                        );

                        if (!mounted || !confirmed) {
                          return;
                        }

                        if (!store.deleteBook(b)) {
                          toast(
                            context,
                            tr(
                              'لا يمكن حذف كتاب مرتبط بطلبات',
                              'This book is used in orders',
                            ),
                          );
                        }

                        setState(() {});
                      },
                    ),
                  ],
                ),
              ],
          ],
        ),
      ),
    ]);
  }
}