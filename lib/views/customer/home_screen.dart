import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../data/mock_data.dart';
import '../../models/book_model.dart';

const _cream = Color(0xFFF8EBD9);
const _goldTrim = Color(0xFFD8B365);

class HomeScreen extends StatefulWidget {
  final Set<int> favoriteBookIds;
  final int cartCount;
  final VoidCallback onCartPressed;
  final ValueChanged<BookModel> onFavoritePressed;
  final ValueChanged<BookModel> onBookPressed;
  final VoidCallback onNotificationsPressed;

  const HomeScreen({
    super.key,
    required this.onCartPressed,
    required this.favoriteBookIds,
    required this.cartCount,
    required this.onFavoritePressed,
    required this.onBookPressed,
    required this.onNotificationsPressed,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? selectedCategoryId;
  int? _focusedBookId;
  String searchQuery = '';

  List<BookModel> get filteredBooks {
    final query = searchQuery.trim().toLowerCase();
    return MockData.books.where((book) {
      final matchesSearch = book.name.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.category.name.toLowerCase().contains(query);
      final matchesCategory =
          selectedCategoryId == null || book.categoryId == selectedCategoryId;
      return matchesSearch && matchesCategory && book.isAvailable;
    }).toList();
  }

  void _openBook(BookModel book) {
    setState(() => _focusedBookId = book.id);
    widget.onBookPressed(book);
  }

  BookModel? _focusedBook(List<BookModel> books) {
    for (final book in books) {
      if (book.id == _focusedBookId) return book;
    }
    return books.isEmpty ? null : books.first;
  }

  TextStyle _shelfHeading(BuildContext context) {
    final arabic = AppStrings.isArabic;
    return (Theme.of(context).textTheme.titleLarge ?? const TextStyle()).copyWith(
      color: AppColors.darkBurgundy,
      fontSize: 20,
      fontWeight: arabic ? FontWeight.w600 : FontWeight.w500,
      fontFamily: arabic ? 'Cairo' : 'serif',
      fontStyle: arabic ? FontStyle.normal : FontStyle.italic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final books = filteredBooks;
    final selectedBook = _focusedBook(books);
    return Directionality(
      textDirection: AppStrings.textDirection,
      child: Scaffold(
        backgroundColor: _cream,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_cream, AppColors.background],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final available = constraints.maxWidth - 36;
                final capacity = (available / 52).floor().clamp(2, 6).toInt();
                // With the existing six-book catalogue, show two full rows.
                // Larger catalogues use more books per row as space permits.
                final perShelf = books.length > 3 && books.length <= 6
                    ? math.min(capacity, 3)
                    : capacity;
                final shelfCount = (books.length + perShelf - 1) ~/ perShelf;

                return CustomScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverToBoxAdapter(child: buildHeader()),
                    SliverToBoxAdapter(child: buildCategories()),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(AppStrings.availableBooks, style: _shelfHeading(context)),
                            ),
                            Text(
                              '${books.length}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (books.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text(AppStrings.noBooksFound)),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final start = index * perShelf;
                              final end = math.min(start + perShelf, books.length);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (index == 1) ...[
                                      Text(
                                        AppStrings.isArabic ? 'المزيد من الكتب' : 'More books',
                                        style: _shelfHeading(context),
                                      ),
                                      const SizedBox(height: 5),
                                    ],
                                    _Shelf(
                                      books: books.sublist(start, end),
                                      perShelf: perShelf,
                                      selectedId: selectedBook?.id,
                                      favoriteIds: widget.favoriteBookIds,
                                      onBookPressed: _openBook,
                                      onFavoritePressed: (book) {
                                        setState(() => _focusedBookId = book.id);
                                        widget.onFavoritePressed(book);
                                      },
                                      onSelect: (book) => setState(() => _focusedBookId = book.id),
                                    ),
                                  ],
                                ),
                              );
                            },
                            childCount: shelfCount,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        // A compact selected-book strip, like the reference instead of
        // repeated information cards beneath every individual spine.
        bottomNavigationBar: selectedBook == null || MediaQuery.of(context).viewInsets.bottom > 0
            ? null
            : SafeArea(
                top: false,
                bottom: false,
                child: _SelectedBookBar(
                  book: selectedBook,
                  favorite: widget.favoriteBookIds.contains(selectedBook.id),
                  onOpen: () => _openBook(selectedBook),
                  onFavorite: () => widget.onFavoritePressed(selectedBook),
                ),
              ),
      ),
    );
  }

  Widget buildHeader() {
    final arabic = AppStrings.isArabic;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        AppStrings.welcomeBack,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 26,
                          height: 1.25,
                          fontFamily: arabic ? 'Cairo' : 'serif',
                          fontStyle: arabic ? FontStyle.normal : FontStyle.italic,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.coffee_outlined, size: 23, color: AppColors.textSecondary),
                  ],
                ),
              ),
              buildHeaderIcon(
                icon: Icons.notifications_outlined,
                count: 0,
                tooltip: AppStrings.notifications,
                onPressed: widget.onNotificationsPressed,
              ),
              buildHeaderIcon(
                icon: Icons.shopping_bag_outlined,
                count: widget.cartCount,
                tooltip: AppStrings.cart,
                onPressed: widget.onCartPressed,
              ),
            ],
          ),
          Row(
            children: [
              Image.asset(
                'assets/images/logo.png',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.auto_stories_outlined, color: AppColors.primary, size: 23,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  AppStrings.appName,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: TextField(
              keyboardType: TextInputType.text,
              textAlign: TextAlign.start,
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                isDense: true,
                hintText: AppStrings.searchHint,
                hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.primary),
                filled: true,
                fillColor: _cream,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCategories() {
    final categories = MockData.categories;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            AppStrings.category,
            style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          height: 43,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            itemCount: categories.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              if (index == 0) {
                return buildCategoryChip(label: AppStrings.all, categoryId: null);
              }
              final category = categories[index - 1];
              return buildCategoryChip(label: category.name, categoryId: category.id);
            },
          ),
        ),
      ],
    );
  }

  Widget buildCategoryChip({required String label, required int? categoryId}) {
    final selected = selectedCategoryId == categoryId;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      backgroundColor: Colors.transparent,
      selectedColor: AppColors.darkBurgundy,
      visualDensity: VisualDensity.compact,
      shape: const StadiumBorder(),
      side: BorderSide(color: selected ? AppColors.darkBurgundy : AppColors.border),
      labelStyle: TextStyle(
        color: selected ? _cream : AppColors.darkBurgundy,
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      onSelected: (_) => setState(() {
        selectedCategoryId = categoryId;
        _focusedBookId = null;
      }),
    );
  }

  Widget buildHeaderIcon({
    required IconData icon,
    required int count,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon, color: AppColors.darkBurgundy, size: 24),
        ),
        if (count > 0)
          PositionedDirectional(
            top: 1,
            end: 1,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _cream, fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf({
    required this.books,
    required this.perShelf,
    required this.selectedId,
    required this.favoriteIds,
    required this.onBookPressed,
    required this.onFavoritePressed,
    required this.onSelect,
  });
  final List<BookModel> books;
  final int perShelf;
  final int? selectedId;
  final Set<int> favoriteIds;
  final ValueChanged<BookModel> onBookPressed;
  final ValueChanged<BookModel> onFavoritePressed;
  final ValueChanged<BookModel> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final slotWidth = math.min(74.0, (width - 8) / perShelf);
        return Column(
          children: [
            SizedBox(
              height: 166,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(width: 5),
                  for (var i = 0; i < books.length; i++)
                    SizedBox(
                      width: slotWidth,
                      child: _BookSpine(
                        book: books[i],
                        position: i,
                        selected: selectedId == books[i].id,
                        favorite: favoriteIds.contains(books[i].id),
                        onOpen: () => onBookPressed(books[i]),
                        onFavorite: () => onFavoritePressed(books[i]),
                        onSelect: () => onSelect(books[i]),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              height: 11,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFC09370), Color(0xFF9B6A48)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6F4934).withAlpha(45),
                    offset: const Offset(0, 3),
                    blurRadius: 5,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BookSpine extends StatelessWidget {
  const _BookSpine({
    required this.book,
    required this.position,
    required this.selected,
    required this.favorite,
    required this.onOpen,
    required this.onFavorite,
    required this.onSelect,
  });

  final BookModel book;
  final int position;
  final bool selected;
  final bool favorite;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;
  final VoidCallback onSelect;

  static const _bindings = <Color>[
    Color(0xFF7B2836),
    Color(0xFF24334D),
    Color(0xFFC3A12E),
    Color(0xFF355C51),
    Color(0xFFE9D8BB),
    Color(0xFF963C3D),
  ];
  static const _heights = <double>[146, 164, 137, 155, 130, 143];

  @override
  Widget build(BuildContext context) {
    final color = _bindings[(book.id - 1).abs() % _bindings.length];
    final height = _heights[position % _heights.length];
    final ink = color.computeLuminance() > .35 ? AppColors.darkBurgundy : _cream;
    final lean = position == 4 || position == 2 ? -.06 : 0.0;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Transform.rotate(
        angle: lean,
        alignment: Alignment.bottomCenter,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fraction = [0.88, 0.95, 0.75, 0.87, 0.74, 0.86][position % 6];
            final width = math.min(66.0, constraints.maxWidth * fraction);
            return Semantics(
              button: true,
              selected: selected,
              label: '${book.name}, ${book.author}',
              child: Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(2.5)),
                  color: color,
                  gradient: LinearGradient(
                    colors: [Color.lerp(color, Colors.black, .16)!, color,
                      Color.lerp(color, Colors.white, .1)!],
                    stops: const [0, .19, 1],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkBurgundy.withAlpha(40),
                      blurRadius: 2,
                      offset: const Offset(2, 1),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 5),
                    Container(height: 2, color: _goldTrim),
                    const SizedBox(height: 2),
                    Container(height: 1, color: _goldTrim.withAlpha(170)),
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onOpen,
                          onLongPress: onSelect,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: RotatedBox(
                                quarterTurns: 1,
                                child: Text(
                                  book.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: ink,
                                    fontFamily: AppStrings.isArabic ? 'Cairo' : 'serif',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Separate favorite action, retained for every single book.
                    SizedBox(
                      height: 36,
                      width: double.infinity,
                      child: IconButton(
                        tooltip: AppStrings.favorites,
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        onPressed: onFavorite,
                        icon: Icon(
                          favorite ? Icons.favorite : Icons.favorite_border,
                          color: ink, size: 15,
                        ),
                      ),
                    ),
                    Container(height: 1, color: _goldTrim.withAlpha(160)),
                    const SizedBox(height: 3),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SelectedBookBar extends StatelessWidget {
  const _SelectedBookBar({
    required this.book,
    required this.favorite,
    required this.onOpen,
    required this.onFavorite,
  });

  final BookModel book;
  final bool favorite;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 10),
      child: Material(
        color: AppColors.darkBurgundy,
        borderRadius: BorderRadius.circular(19),
        elevation: 5,
        shadowColor: AppColors.darkBurgundy.withAlpha(60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 9, 9),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onOpen,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _cream, fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _cream, fontSize: 11),
                      ),
                      Text(
                        '${book.price.toStringAsFixed(2)}  ·  ${book.quantity} ${AppStrings.copies}',
                        style: const TextStyle(color: _cream, fontSize: 11),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: AppStrings.favorites,
                onPressed: onFavorite,
                padding: EdgeInsets.zero,
                icon: Icon(favorite ? Icons.favorite : Icons.favorite_border, color: _cream, size: 21),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _cream,
                  foregroundColor: AppColors.darkBurgundy,
                  minimumSize: const Size(64, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                onPressed: onOpen,
                child: Text(AppStrings.isArabic ? 'عرض' : 'View'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
