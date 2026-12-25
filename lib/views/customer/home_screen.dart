import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../data/mock_data.dart';
import '../../models/book_model.dart';
import 'animated_library_banner.dart';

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

  final GlobalKey _booksKey = GlobalKey();

void _scrollToBooks() {
  final booksContext = _booksKey.currentContext;

  if (booksContext != null) {
    Scrollable.ensureVisible(
      booksContext,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOut,
      alignment: 0.05,
    );
  }
}

  List<BookModel> get filteredBooks {
    final query = searchQuery.trim().toLowerCase();

    return MockData.books.where((book) {
      final matchesSearch =
          book.name.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.category.name.toLowerCase().contains(query);

      final matchesCategory =
          selectedCategoryId == null ||
          book.categoryId == selectedCategoryId;

      return matchesSearch &&
          matchesCategory &&
          book.isAvailable;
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

    return (Theme.of(context).textTheme.titleLarge ??
            const TextStyle())
        .copyWith(
      color: AppColors.darkBurgundy,
      fontSize: 20,
      fontWeight:
          arabic ? FontWeight.w600 : FontWeight.w500,
      fontFamily: KitabiTypography.headingFamily,
      fontFamilyFallback: KitabiTypography.headingFallback,
      fontStyle:
          arabic ? FontStyle.normal : FontStyle.italic,
    );
  }

  @override
  Widget build(BuildContext context) =>
      KitabiTypography(builder: _buildWithKitabiTypography);

  Widget _buildWithKitabiTypography(BuildContext context) {
    final books = filteredBooks;
    final selectedBook = _focusedBook(books);

    return Directionality(
      textDirection: AppStrings.textDirection,
      child: Scaffold(
        backgroundColor: _cream,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
          ),
          child: ColoredBox(
            color: AppColors.darkBurgundy,
            child: SafeArea(
              bottom: false,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_cream, AppColors.background],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final available =
                        constraints.maxWidth - 36;

                    final capacity = (available / 52)
                        .floor()
                        .clamp(2, 6)
                        .toInt();

                    final perShelf =
                        books.length > 3 && books.length <= 6
                            ? math.min(capacity, 3)
                            : capacity;

                    final shelfCount =
                        (books.length + perShelf - 1) ~/
                            perShelf;

                    return CustomScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior
                              .onDrag,
                      slivers: [
                       SliverToBoxAdapter(
                   child: buildHeader(),
),

SliverToBoxAdapter(
  child: AnimatedLibraryBanner(
    onBrowse: _scrollToBooks,
  ),
),

SliverToBoxAdapter(
  child: buildCategories(),
),

                        SliverToBoxAdapter(
                          child: Padding(
                            key: _booksKey,
                            padding:
                                const EdgeInsets.fromLTRB(
                              18, 18, 18, 4,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    AppStrings.availableBooks,
                                    style:
                                        _shelfHeading(context),
                                  ),
                                ),
                                Text(
                                  '${books.length}',
                                  style: const TextStyle(
                                    color:
                                        AppColors.textSecondary,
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
                            child: Center(
                              child: Text(
                                AppStrings.noBooksFound,
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding:
                                const EdgeInsets.fromLTRB(
                              18, 0, 18, 18,
                            ),
                            sliver: SliverList(
                              delegate:
                                  SliverChildBuilderDelegate(
                                (context, index) {
                                  final start =
                                      index * perShelf;

                                  final end = math.min(
                                    start + perShelf,
                                    books.length,
                                  );

                                  return Padding(
                                    padding:
                                        const EdgeInsets.only(
                                      bottom: 16,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [
                                        if (index == 1) ...[
                                          Text(
                                            AppStrings.isArabic
                                                ? 'المزيد من الكتب'
                                                : 'More books',
                                            style:
                                                _shelfHeading(
                                              context,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 5,
                                          ),
                                        ],
                                        _Shelf(
                                          books: books.sublist(
                                            start,
                                            end,
                                          ),
                                          perShelf: perShelf,
                                          selectedId:
                                              selectedBook?.id,
                                          favoriteIds:
                                              widget.favoriteBookIds,
                                          onBookPressed:
                                              _openBook,
                                          onFavoritePressed:
                                              (book) {
                                            setState(() =>
                                                _focusedBookId =
                                                    book.id);

                                            widget
                                                .onFavoritePressed(
                                              book,
                                            );
                                          },
                                          onSelect: (book) {
                                            setState(() =>
                                                _focusedBookId =
                                                    book.id);
                                          },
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
          ),
        ),
      ),
    );
  }

  // ================= HEADER =================

  Widget buildHeader() {
    final arabic = AppStrings.isArabic;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 25),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                18, 8, 12, 38,
              ),
              decoration: const BoxDecoration(
                color: AppColors.darkBurgundy,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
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
                                  color: AppColors.textOnDark,
                                  fontSize: 26,
                                  height: 1.2,
                                  fontFamily:
                                      KitabiTypography
                                          .headingFamily,
                                  fontFamilyFallback:
                                      KitabiTypography
                                          .headingFallback,
                                  fontStyle: arabic
                                      ? FontStyle.normal
                                      : FontStyle.italic,
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.coffee_outlined,
                              size: 20,
                              color: AppColors.textOnDark,
                            ),
                          ],
                        ),
                      ),

                      buildHeaderIcon(
                        icon: Icons.notifications_outlined,
                        count: 0,
                        tooltip: AppStrings.notifications,
                        onPressed:
                            widget.onNotificationsPressed,
                      ),

                      buildHeaderIcon(
                        icon: Icons.shopping_bag_outlined,
                        count: widget.cartCount,
                        tooltip: AppStrings.cart,
                        onPressed: widget.onCartPressed,
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.center,
                    children: [
                      

                      Text(
                        AppStrings.appName,
                        style: const TextStyle(
                          color: AppColors.textOnDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(width: 7),

                      Container(
                        height: 3,
                        width: 3,
                        decoration: const BoxDecoration(
                          color: AppColors.textOnDark,
                          shape: BoxShape.circle,
                        ),
                      ),

                      const SizedBox(width: 7),

                      Expanded(
                        child: Text(
                          AppStrings.welcomeSubtitle,
                          style: const TextStyle(
                            color: AppColors.textOnDark,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Search bar

          PositionedDirectional(
            start: 13,
            end: 13,
            bottom: 0,
            child: Material(
              color: _cream,
              elevation: 3,
              shadowColor: const Color(0x35421518),
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: TextField(
                keyboardType: TextInputType.text,
                textAlign: TextAlign.start,
                onChanged: (value) {
                  setState(() => searchQuery = value);
                },
                decoration: InputDecoration(
                  isDense: true,
                  hintText: AppStrings.searchHint,
                  hintStyle: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 21,
                    color: AppColors.textSecondary,
                  ),
                  prefixIconConstraints:
                      const BoxConstraints(
                    minHeight: 48,
                    minWidth: 45,
                  ),
                  filled: true,
                  fillColor: _cream,
                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= CATEGORIES =================

  Widget buildCategories() {
    final categories = MockData.categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            AppStrings.category,
            style: _shelfHeading(context).copyWith(
              fontStyle: FontStyle.normal,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        const SizedBox(height: 10),

        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
            ),
            itemCount: categories.length + 1,
            separatorBuilder: (_, __) =>
                const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return buildCategoryTile(
                  label: AppStrings.all,
                  categoryId: null,
                );
              }

              final category = categories[index - 1];

              return buildCategoryTile(
                label: category.name,
                categoryId: category.id,
              );
            },
          ),
        ),
      ],
    );
  }

  // Category icons

  IconData categoryIcon(int? categoryId) {
    switch (categoryId) {
      case null:
        return Icons.grid_view_rounded;

      case 1:
        return Icons.menu_book_rounded;

      case 2:
        return Icons.science_outlined;

      case 3:
        return Icons.laptop_mac_rounded;

      case 4:
        return Icons.psychology_outlined;

      default:
        return Icons.auto_stories_outlined;
    }
  }

  // Category square design

  Widget buildCategoryTile({
    required String label,
    required int? categoryId,
  }) {
    final selected = selectedCategoryId == categoryId;

    return Semantics(
      button: true,
      selected: selected,
      child: SizedBox(
        width: 76,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                selectedCategoryId = categoryId;
                _focusedBookId = null;
              });
            },
            child: Column(
              children: [
                AnimatedContainer(
                  duration:
                      const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.darkBurgundy
                        : const Color(0xFFF3E4CD),
                    borderRadius:
                        BorderRadius.circular(13),
                    border: Border.all(
                      color: selected
                          ? AppColors.darkBurgundy
                          : _goldTrim,
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkBurgundy
                            .withAlpha(15),
                        offset: const Offset(0, 3),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                 child: Icon(
                 categoryIcon(categoryId),
                 size: 31,
                 color: selected
               ? _cream
               : const Color(0xFFA35C60),
),
                ),

                const SizedBox(height: 7),

                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.darkBurgundy,
                    fontSize: 11,
                    height: 1.15,
                    fontWeight: selected
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= HEADER ICONS =================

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
          icon: Icon(
            icon,
            color: AppColors.textOnDark,
            size: 24,
          ),
        ),

        if (count > 0)
          PositionedDirectional(
            top: 1,
            end: 1,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(
                  minWidth: 17,
                  minHeight: 17,
                ),
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 2,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.darkBurgundy,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ================= BOOK SHELF =================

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

        final slotWidth =
            math.min(74.0, (width - 8) / perShelf);

        return Column(
          children: [
            SizedBox(
              height: 166,
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                mainAxisAlignment:
                    MainAxisAlignment.start,
                children: [
                  const SizedBox(width: 5),

                  for (var i = 0; i < books.length; i++)
                    SizedBox(
                      width: slotWidth,
                      child: _BookSpine(
                        book: books[i],
                        position: i,
                        selected:
                            selectedId == books[i].id,
                        favorite: favoriteIds.contains(
                          books[i].id,
                        ),
                        onOpen: () =>
                            onBookPressed(books[i]),
                        onFavorite: () =>
                            onFavoritePressed(books[i]),
                        onSelect: () =>
                            onSelect(books[i]),
                      ),
                    ),
                ],
              ),
            ),

            // Wooden shelf

            Container(
              width: double.infinity,
              height: 11,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFC09370),
                    Color(0xFF9B6A48),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6F4934)
                        .withAlpha(45),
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

// ================= BOOK SPINES =================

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

  static const _heights = <double>[
    146,
    164,
    137,
    155,
    130,
    143,
  ];

  @override
  Widget build(BuildContext context) {
    final color =
        _bindings[(book.id - 1).abs() % _bindings.length];

    final height =
        _heights[position % _heights.length];

    final ink = color.computeLuminance() > .35
        ? AppColors.darkBurgundy
        : _cream;

    final lean =
        position == 4 || position == 2 ? -.06 : 0.0;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Transform.rotate(
        angle: lean,
        alignment: Alignment.bottomCenter,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fraction = [
              0.88,
              0.95,
              0.75,
              0.87,
              0.74,
              0.86,
            ][position % 6];

            final width = math.min(
              66.0,
              constraints.maxWidth * fraction,
            );

            return Semantics(
              button: true,
              selected: selected,
              label: '${book.name}, ${book.author}',
              child: Container(
                width: width,
                height: height,
                decoration: BoxDecoration(
                  borderRadius:
                      const BorderRadius.vertical(
                    top: Radius.circular(2.5),
                  ),
                  color: color,
                  gradient: LinearGradient(
                    colors: [
                      Color.lerp(
                        color,
                        Colors.black,
                        .16,
                      )!,
                      color,
                      Color.lerp(
                        color,
                        Colors.white,
                        .1,
                      )!,
                    ],
                    stops: const [0, .19, 1],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkBurgundy
                          .withAlpha(40),
                      blurRadius: 2,
                      offset: const Offset(2, 1),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 5),

                    Container(
                      height: 2,
                      color: _goldTrim,
                    ),

                    const SizedBox(height: 2),

                    Container(
                      height: 1,
                      color: _goldTrim.withAlpha(170),
                    ),

                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onOpen,
                          onLongPress: onSelect,
                          child: Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                              child: RotatedBox(
                                quarterTurns: 1,
                                child: Text(
                                  book.name,
                                  maxLines: 1,
                                  overflow:
                                      TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: ink,
                                    fontFamily:
                                        KitabiTypography
                                            .headingFamily,
                                    fontFamilyFallback:
                                        KitabiTypography
                                            .headingFallback,
                                    fontSize: 12,
                                    fontWeight:
                                        FontWeight.w600,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(
                      height: 36,
                      width: double.infinity,
                      child: IconButton(
                        tooltip: AppStrings.favorites,
                        padding: EdgeInsets.zero,
                        visualDensity:
                            VisualDensity.compact,
                        onPressed: onFavorite,
                        icon: Icon(
                          favorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: ink,
                          size: 15,
                        ),
                      ),
                    ),

                    Container(
                      height: 1,
                      color: _goldTrim.withAlpha(160),
                    ),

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