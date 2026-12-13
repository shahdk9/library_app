import '../app.dart';

class CategoriesScreen extends StatelessWidget {
  CategoriesScreen({super.key});

  Future<void> edit(BuildContext context, [CategoryModel? c]) async {
    final ar = Field('${AppStrings.categoryName} (ع)', c?.nameAr ?? '');
    final en = Field('${AppStrings.categoryName} (EN)', c?.nameEn ?? '');
    if (!await editDialog(context, c == null ? AppStrings.addCategory : AppStrings.edit, [ar, en])) return;
    store.update(() {
      if (c == null) {
        store.categories.add(CategoryModel(id: store.nextId(store.categories.map((x) => x.id)), nameAr: ar.value.trim(), nameEn: en.value.trim()));
      } else {
        c
          ..nameAr = ar.value.trim()
          ..nameEn = en.value.trim();
      }
    });
  }

  @override
  Widget build(BuildContext context) => page([
        Align(alignment: AlignmentDirectional.centerStart, child: ElevatedButton.icon(onPressed: () => edit(context), icon: const Icon(Icons.add), label: Text(AppStrings.addCategory))),
        for (final c in store.categories)
          Card(
            child: ExpansionTile(
              title: Text(c.name),
              subtitle: Text('${store.books.where((b) => b.categoryId == c.id).length} ${tr('كتاب', 'books')}'),
              leading: const Icon(Icons.category),
              children: [
                for (final b in store.books.where((b) => b.categoryId == c.id)) ListTile(leading: cover(b.image, 30), title: Text(b.name), subtitle: Text(b.author), trailing: stockTag(b)),
                OverflowBar(children: [
                  TextButton(onPressed: () => edit(context, c), child: Text(AppStrings.edit)),
                  TextButton(
                    onPressed: () async {
                      if (await confirmDelete(context, c.name) && !store.deleteCategory(c) && context.mounted) {
                        toast(context, tr('انقل كتب التصنيف أو احذفها أولاً', 'Move or delete its books first'));
                      }
                    },
                    child: Text(AppStrings.delete),
                  ),
                ]),
              ],
            ),
          ),
      ]);
}
