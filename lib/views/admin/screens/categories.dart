import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/category_model.dart';
import 'package:library_app/models/book_model.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  Future<void> edit(
    BuildContext context, [
    CategoryModel? c,
  ]) async {
    final ar = Field(
      '${AppStrings.categoryName} (ع)',
      c?.nameAr ?? '',
    );

    final en = Field(
      '${AppStrings.categoryName} (EN)',
      c?.nameEn ?? '',
    );

    final confirmed = await editDialog(
      context,
      c == null
          ? AppStrings.addCategory
          : AppStrings.edit,
      [ar, en],
    );

    if (!context.mounted || !confirmed) return;

    final nameAr = ar.value.trim();
    final nameEn = en.value.trim();

    if (nameAr.isEmpty || nameEn.isEmpty) {
      toast(context, AppStrings.requiredField);
      return;
    }

    final category = CategoryModel(
      id: c?.id ??
          store.nextId(
            store.categories.map((x) => x.id),
          ),
      nameAr: nameAr,
      nameEn: nameEn,
    );

    store.update(() {
      if (c == null) {
        store.categories.add(category);
      } else {
        final index = store.categories.indexWhere(
          (x) => x.id == c.id,
        );

        if (index != -1) {
          store.categories[index] = category;

          for (int i = 0; i < store.books.length; i++) {
            final book = store.books[i];

            if (book.categoryId == category.id) {
              store.books[i] = BookModel(
                id: book.id,
                name: book.name,
                author: book.author,
                category: category,
                quantity: book.quantity,
                pages: book.pages,
                price: book.price,
                descriptionAr: book.descriptionAr,
                descriptionEn: book.descriptionEn,
                image: book.image,
              );
            }
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return page([
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: ElevatedButton.icon(
          onPressed: () => edit(context),
          icon: const Icon(Icons.add),
          label: Text(AppStrings.addCategory),
        ),
      ),

      for (final c in store.categories)
        Card(
          child: ExpansionTile(
            title: Text(c.name),

            subtitle: Text(
              '${store.books.where(
                (b) => b.categoryId == c.id,
              ).length} ${tr('كتاب', 'books')}',
            ),

            leading: const Icon(Icons.category),

            children: [
              for (final b in store.books.where(
                (b) => b.categoryId == c.id,
              ))
                ListTile(
                  leading: cover(b.image, 30),
                  title: Text(b.name),
                  subtitle: Text(b.author),
                  trailing: stockTag(b),
                ),

              OverflowBar(
                children: [
                  TextButton(
                    onPressed: () => edit(context, c),
                    child: Text(AppStrings.edit),
                  ),

                  TextButton(
                    onPressed: () async {
                      final confirmed = await confirmDelete(
                        context,
                        c.name,
                      );

                      if (!context.mounted || !confirmed) {
                        return;
                      }

                      if (!store.deleteCategory(c)) {
                        toast(
                          context,
                          tr(
                            'انقل كتب التصنيف أو احذفها أولاً',
                            'Move or delete its books first',
                          ),
                        );
                      }
                    },
                    child: Text(AppStrings.delete),
                  ),
                ],
              ),
            ],
          ),
        ),
    ]);
  }
}