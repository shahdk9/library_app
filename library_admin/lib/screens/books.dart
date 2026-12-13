import '../app.dart';

class BooksScreen extends StatefulWidget {
  BooksScreen({super.key});
  @override
  State<BooksScreen> createState() => _BooksState();
}

class _BooksState extends State<BooksScreen> {
  String query = '';
  int category = 0;

  Future<void> edit([BookModel? b]) async {
    if (store.categories.isEmpty) return toast(context, AppStrings.noCategories);
    final images = {
      '': tr('بدون صورة', 'No image'),
      for (final n in ['atomic_habits', 'midnight_library', 'grokking_algorithms', 'brief_history_of_time', 'clean_code', 'zikola']) 'assets/images/books/$n.jpg': n,
      if (b?.image != null) b!.image!: b.image!.split('/').last,
    };
    final f = [
      Field('${AppStrings.bookTitle} (ع)', b?.nameAr ?? ''),
      Field('${AppStrings.bookTitle} (EN)', b?.nameEn ?? ''),
      Field('${AppStrings.author} (ع)', b?.authorAr ?? ''),
      Field('${AppStrings.author} (EN)', b?.authorEn ?? ''),
      Field(AppStrings.category, '${b?.categoryId ?? store.categories.first.id}', options: {for (final c in store.categories) '${c.id}': c.name}),
      Field(AppStrings.availableQuantity, '${b?.quantity ?? 1}', type: int),
      Field(AppStrings.price, '${b?.price ?? 5.0}', type: double),
      Field('${AppStrings.description} (ع)', b?.descriptionAr ?? '', lines: 3),
      Field('${AppStrings.description} (EN)', b?.descriptionEn ?? '', lines: 3),
      Field(AppStrings.bookImage, b?.image ?? '', options: images),
    ];
    if (!await editDialog(context, b == null ? AppStrings.addBook : AppStrings.editBook, f)) return;
    final v = [for (final x in f) x.value.trim()];
    final cat = store.categories.firstWhere((c) => '${c.id}' == v[4]);
    store.update(() {
      final book = b ??
          BookModel(id: store.nextId(store.books.map((x) => x.id)), nameAr: '', nameEn: '', authorAr: '', authorEn: '', category: cat, quantity: 0, price: 0, descriptionAr: '', descriptionEn: '');
      book
        ..nameAr = v[0]
        ..nameEn = v[1]
        ..authorAr = v[2]
        ..authorEn = v[3]
        ..category = cat
        ..quantity = int.parse(v[5])
        ..price = double.parse(v[6])
        ..descriptionAr = v[7]
        ..descriptionEn = v[8]
        ..image = v[9];
      if (b == null) store.books.add(book);
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final selected = store.categories.any((c) => c.id == category) ? category : 0;
    final shown = store.books.where((b) => (selected == 0 || b.categoryId == selected) && '${b.nameAr} ${b.nameEn} ${b.authorAr} ${b.authorEn}'.toLowerCase().contains(q));
    return page([
      Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
        SizedBox(
          width: 320,
          child: TextFormField(
            initialValue: query,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: tr('ابحث بالاسم أو المؤلف', 'Search title or author')),
            onChanged: (v) => setState(() => query = v),
          ),
        ),
        for (final (id, name) in [(0, AppStrings.all), for (final c in store.categories) (c.id, c.name)])
          ChoiceChip(label: Text(name, style: TextStyle(color: selected == id ? AppColors.textOnDark : AppColors.textPrimary)), selected: selected == id, onSelected: (_) => setState(() => category = id)),
        ElevatedButton.icon(onPressed: edit, icon: const Icon(Icons.add), label: Text(AppStrings.addBook)),
      ]),
      panel(AppStrings.manageBooks, table(
        [AppStrings.bookImage, AppStrings.bookTitle, AppStrings.author, AppStrings.category, AppStrings.quantity, AppStrings.price, AppStrings.description, tr('الحالة', 'Status'), ''],
        [
          for (final b in shown)
            [
              cover(b.image), Text(b.name), Text(b.author), Text(b.category.name), Text('${b.quantity}'), Text('\$${b.price}'),
              SizedBox(width: 220, child: Tooltip(message: b.description, child: Text(b.description, maxLines: 2, overflow: TextOverflow.ellipsis))),
              stockTag(b),
              Row(children: [
                IconButton(tooltip: AppStrings.edit, onPressed: () => edit(b), icon: const Icon(Icons.edit)),
                IconButton(
                  tooltip: AppStrings.delete,
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    if (await confirmDelete(context, b.name) && !store.deleteBook(b) && context.mounted) {
                      toast(context, tr('لا يمكن حذف كتاب مرتبط بطلبات', 'This book is used in orders'));
                    }
                  },
                ),
              ]),
            ],
        ],
      )),
    ]);
  }
}
