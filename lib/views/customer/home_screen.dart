import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../models/book_model.dart';
import '../../models/category_model.dart';
import 'animated_library_banner.dart';
import '../widgets/book_cover.dart';
import '../widgets/book_skeleton.dart';

const _cream = Color(0xFFF8EBD9);
const _goldTrim = Color(0xFFD8B365);

class HomeScreen extends StatefulWidget {
  final List<BookModel> books;
  final List<BookModel>? recentBooks;
  final List<CategoryModel> categories;

  final bool catalogLoading;
  final bool catalogFailed;

  final Future<void> Function() onRefreshCatalog;

  final Set<int> favoriteBookIds;
  final int cartCount;
  final int unreadNotificationsCount;

  final VoidCallback onCartPressed;
  final ValueChanged<BookModel> onFavoritePressed;
  final ValueChanged<BookModel> onBookPressed;
  final VoidCallback onNotificationsPressed;

  const HomeScreen({
    super.key,
    required this.books,
    this.recentBooks,
    required this.categories,
    required this.catalogLoading,
    required this.catalogFailed,
    required this.onRefreshCatalog,
    required this.onCartPressed,
    required this.favoriteBookIds,
    required this.cartCount,
    this.unreadNotificationsCount = 0,
    required this.onFavoritePressed,
    required this.onBookPressed,
    required this.onNotificationsPressed,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? selectedCategoryId;
  String searchQuery = '';

  final TextEditingController _searchController =
      TextEditingController();

  int _sortBy = 0;
  bool _availableOnly = true;

  final GlobalKey _booksKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ================= SEARCH =================

  String _normalizeSearch(String value) {
    return value
        .toLowerCase()
        .replaceAll(
          RegExp(r'[\u064B-\u065F\u0670\u0640]'),
          '',
        )
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ى', 'ي')
        .trim();
  }

  void _resetFilters() {
    _searchController.clear();

    setState(() {
      searchQuery = '';
      selectedCategoryId = null;
      _sortBy = 0;
      _availableOnly = true;
    });
  }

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

  // ================= FILTER BOOKS =================

  List<BookModel> get filteredBooks {
    final words = _normalizeSearch(searchQuery)
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    final books = widget.books.where((book) {
      final searchableText = _normalizeSearch(
        '${book.name} ${book.author} '
        '${book.category.nameAr} ${book.category.nameEn}',
      );

      final matchesSearch = words.every(
        (word) => searchableText.contains(word),
      );

      final matchesCategory =
          selectedCategoryId == null ||
          book.categoryId == selectedCategoryId;

      final matchesAvailability =
          !_availableOnly || book.isAvailable;

      return matchesSearch &&
          matchesCategory &&
          matchesAvailability;
    }).toList();

    switch (_sortBy) {
      case 1:
        books.sort((a, b) {
          final aTime =
              a.createdAt?.millisecondsSinceEpoch ?? 0;

          final bTime =
              b.createdAt?.millisecondsSinceEpoch ?? 0;

          final result = bTime.compareTo(aTime);

          return result != 0
              ? result
              : b.id.compareTo(a.id);
        });
        break;

      case 2:
        books.sort(
          (a, b) => a.price.compareTo(b.price),
        );
        break;

      case 3:
        books.sort(
          (a, b) => b.price.compareTo(a.price),
        );
        break;

      case 4:
        books.sort(
          (a, b) => _normalizeSearch(a.name).compareTo(
            _normalizeSearch(b.name),
          ),
        );
        break;
    }

    return books;
  }

  // ================= LATEST BOOKS =================

  List<BookModel> get latestBooks {
    if (widget.recentBooks != null) {
      return widget.recentBooks!
          .where((book) => book.isAvailable)
          .take(3)
          .toList();
    }

    final books = widget.books
        .where((book) => book.isAvailable)
        .toList();

    books.sort((a, b) {
      final aTime =
          a.createdAt?.millisecondsSinceEpoch ?? 0;

      final bTime =
          b.createdAt?.millisecondsSinceEpoch ?? 0;

      final byDate = bTime.compareTo(aTime);

      return byDate != 0
          ? byDate
          : b.id.compareTo(a.id);
    });

    return books.take(3).toList();
  }

  TextStyle sectionHeading_(BuildContext context) {
    final arabic = AppStrings.isArabic;

    return (Theme.of(context).textTheme.titleLarge ??
            const TextStyle())
        .copyWith(
      color: AppColors.darkBurgundy,
      fontSize: 20,
      fontWeight:
          arabic ? FontWeight.w600 : FontWeight.w500,
      fontFamily: KitabiTypography.headingFamily,
      fontFamilyFallback:
          KitabiTypography.headingFallback,
      fontStyle:
          arabic ? FontStyle.normal : FontStyle.italic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  // ================= MAIN SCREEN =================

  Widget _buildWithKitabiTypography(
    BuildContext context,
  ) {
    final books = filteredBooks;
    final arrivals = latestBooks;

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
                    colors: [
                      _cream,
                      AppColors.background,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: widget.onRefreshCatalog,
                  child: CustomScrollView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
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

                      // ================= NEW ARRIVALS =================

                      if (!widget.catalogLoading &&
                          !widget.catalogFailed &&
                          selectedCategoryId == null &&
                          searchQuery.trim().isEmpty &&
                          arrivals.isNotEmpty)
                        SliverToBoxAdapter(
                          child: _buildLatestShelf(
                            context,
                            arrivals,
                          ),
                        ),

                      // ================= AVAILABLE BOOKS =================

                      SliverToBoxAdapter(
                        child: Padding(
                          key: _booksKey,
                          padding:
                              const EdgeInsets.fromLTRB(
                            18,
                            12,
                            18,
                            8,
                          ),
                          child: Column(
                            children: [
                              const Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: _goldTrim,
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Icon(
                                      Icons.auto_awesome,
                                      size: 12,
                                      color: _goldTrim,
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: _goldTrim,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _availableOnly
                                          ? AppStrings
                                              .availableBooks
                                          : AppStrings.isArabic
                                              ? 'كل الكتب'
                                              : 'All Books',
                                      style:
                                          sectionHeading_(
                                        context,
                                      ).copyWith(
                                        fontStyle:
                                            FontStyle.normal,
                                        fontSize: 24,
                                      ),
                                    ),
                                  ),

                                  Text(
                                    '${books.length}',
                                    style:
                                        const TextStyle(
                                      color: AppColors
                                          .textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),

                                  IconButton(
                                    tooltip:
                                        AppStrings.isArabic
                                            ? 'تحديث'
                                            : 'Refresh',
                                    onPressed:
                                        widget.catalogLoading
                                            ? null
                                            : widget
                                                .onRefreshCatalog,
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      color:
                                          AppColors.primary,
                                      size: 21,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // ================= FILTERS =================

                      if (!widget.catalogLoading &&
                          !widget.catalogFailed)
                        SliverToBoxAdapter(
                          child: _buildFilters(),
                        ),

                      // ================= LOADING =================

                      if (widget.catalogLoading)
                        const SliverToBoxAdapter(
                          child: BookSkeleton(),
                        )

                      // ================= ERROR =================

                      else if (widget.catalogFailed)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Column(
                              mainAxisSize:
                                  MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.cloud_off_outlined,
                                  color: AppColors.primary,
                                  size: 48,
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  AppStrings.isArabic
                                      ? 'تعذر تحميل الكتب'
                                      : 'Unable to load books',
                                ),

                                TextButton(
                                  onPressed:
                                      widget.onRefreshCatalog,
                                  child: Text(
                                    AppStrings.isArabic
                                        ? 'إعادة المحاولة'
                                        : 'Try again',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )

                      // ================= EMPTY =================

                      else if (books.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text(
                              AppStrings.noBooksFound,
                            ),
                          ),
                        )

                      // ================= BOOK LIST =================

                      else
                        SliverPadding(
                          padding:
                              const EdgeInsets.fromLTRB(
                            18,
                            0,
                            18,
                            24,
                          ),
                          sliver: SliverList(
                            delegate:
                                SliverChildBuilderDelegate(
                              (context, index) {
                                final book = books[index];

                                return Padding(
                                  padding:
                                      const EdgeInsets.only(
                                    bottom: 12,
                                  ),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(
                                        maxWidth: 700,
                                      ),
                                      child: _buildBookRow(
                                        context,
                                        book,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              childCount: books.length,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= NEW ARRIVALS SHELF =================

  Widget _buildLatestShelf(
    BuildContext context,
    List<BookModel> books,
  ) {
    final arabic = AppStrings.isArabic;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        18,
        12,
        18,
        20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: 620),
          child: Column(
            children: [
              const Row(
                children: [
                  Expanded(
                    child: Divider(color: _goldTrim),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      size: 12,
                      color: _goldTrim,
                    ),
                  ),

                  Expanded(
                    child: Divider(color: _goldTrim),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                arabic ? 'وصل حديثاً' : 'New Arrivals',
                style: sectionHeading_(context).copyWith(
                  fontSize: 26,
                  fontStyle: FontStyle.normal,
                ),
              ),

              const SizedBox(height: 18),

              LayoutBuilder(
                builder: (context, constraints) {
                  final height =
                      (constraints.maxWidth / 3 * 1.25)
                          .clamp(80.0, 164.0)
                          .toDouble();

                  return Column(
                    children: [
                      // ================= BOOK COVERS =================

                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.end,
                        children: [
                          for (var i = 0;
                              i < books.length;
                              i++)
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 5,
                                ),
                                child: Center(
                                  child:
                                      TweenAnimationBuilder<
                                          double>(
                                    key: ValueKey(
                                      books[i].id,
                                    ),
                                    tween: Tween(
                                      begin: 0.0,
                                      end: 1.0,
                                    ),
                                    duration: Duration(
                                      milliseconds:
                                          450 + i * 120,
                                    ),
                                    curve:
                                        Curves.easeOutCubic,
                                    builder:
                                        (context, value, child) {
                                      return Opacity(
                                        opacity: value,
                                        child:
                                            Transform.translate(
                                          offset: Offset(
                                            0,
                                            -8 * (1 - value),
                                          ),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: Material(
                                      color:
                                          Colors.transparent,
                                      child: InkWell(
                                        borderRadius:
                                            BorderRadius
                                                .circular(4),
                                        onTap: () {
                                          widget.onBookPressed(
                                            books[i],
                                          );
                                        },
                                        child: Semantics(
                                          label:
                                              books[i].name,
                                          image: true,
                                          child: Container(
                                            width:
                                                height * .67,
                                            height: height,
                                            decoration:
                                                BoxDecoration(
                                              color: AppColors
                                                  .surface,
                                              borderRadius:
                                                  BorderRadius
                                                      .circular(
                                                4,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: AppColors
                                                      .darkBurgundy
                                                      .withOpacity(
                                                    .22,
                                                  ),
                                                  blurRadius: 9,
                                                  offset:
                                                      const Offset(
                                                    3,
                                                    5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius
                                                      .circular(
                                                4,
                                              ),
                                              child: BookCover(
                                                book: books[i],
                                                fit: BoxFit
                                                    .contain,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),

                      // ================= WOODEN SHELF =================

                      Container(
                        height: 12,
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(3),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFD6A477),
                              Color(0xFF986441),
                              Color(0xFF70452E),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkBurgundy
                                  .withOpacity(.22),
                              blurRadius: 7,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ================= SHELF BOOK DETAILS =================

                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          for (final book in books)
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  widget.onBookPressed(
                                    book,
                                  );
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        book.name,
                                        textAlign:
                                            TextAlign.center,
                                        maxLines: 1,
                                        overflow:
                                            TextOverflow
                                                .ellipsis,
                                        style: TextStyle(
                                          color: AppColors
                                              .darkBurgundy,
                                          fontFamily:
                                              KitabiTypography
                                                  .headingFamily,
                                          fontFamilyFallback:
                                              KitabiTypography
                                                  .headingFallback,
                                          fontWeight:
                                              FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),

                                      const SizedBox(
                                        height: 2,
                                      ),

                                      Text(
                                        book.author,
                                        textAlign:
                                            TextAlign.center,
                                        maxLines: 1,
                                        overflow:
                                            TextOverflow
                                                .ellipsis,
                                        style:
                                            const TextStyle(
                                          fontSize: 11,
                                          color: AppColors
                                              .textSecondary,
                                        ),
                                      ),

                                      Text(
                                        '${book.availableQuantity} ${AppStrings.copies}',
                                        textAlign:
                                            TextAlign.center,
                                        style:
                                            const TextStyle(
                                          fontSize: 11,
                                          color: AppColors
                                              .textSecondary,
                                        ),
                                      ),

                                      const SizedBox(
                                        height: 3,
                                      ),

                                      Text(
                                        book.price
                                            .toStringAsFixed(2),
                                        style:
                                            const TextStyle(
                                          fontWeight:
                                              FontWeight.w700,
                                          color:
                                              AppColors.primary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HORIZONTAL BOOK CARD =================

  Widget _buildBookRow(
    BuildContext context,
    BookModel book,
  ) {
    final arabic = AppStrings.isArabic;

    final isFavorite =
        widget.favoriteBookIds.contains(book.id);

    void openBook() {
      widget.onBookPressed(book);
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBurgundy.withOpacity(.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            color: Color(0xFFDDC9AE),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: openBook,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 68,
                  height: 100,
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(5),
                    child: BookCover(
                      book: book,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        book.name,
                        maxLines: 2,
                        overflow:
                            TextOverflow.ellipsis,
                        style: TextStyle(
                          color:
                              AppColors.darkBurgundy,
                          fontFamily:
                              KitabiTypography
                                  .headingFamily,
                          fontFamilyFallback:
                              KitabiTypography
                                  .headingFallback,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        book.author,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style: TextStyle(
                          color:
                              AppColors.textSecondary,
                          fontSize: 13,
                          fontStyle: arabic
                              ? FontStyle.normal
                              : FontStyle.italic,
                        ),
                      ),

                      const SizedBox(height: 9),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _cream,
                          borderRadius:
                              BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.border,
                          ),
                        ),
                        child: Text(
                          book.isAvailable
                              ? '${book.availableQuantity} ${AppStrings.copies}'
                              : arabic
                                  ? 'غير متوفر'
                                  : 'Out of stock',
                          style: const TextStyle(
                            fontSize: 11,
                            color:
                                AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 4),

                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: arabic
                          ? 'المفضلة'
                          : 'Favorite',
                      onPressed: () {
                        widget.onFavoritePressed(book);
                      },
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 21,
                        color: AppColors.primary,
                      ),
                      visualDensity:
                          VisualDensity.compact,
                    ),

                    Text(
                      book.price.toStringAsFixed(2),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Material(
                      color: AppColors.primary,
                      borderRadius:
                          BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(20),
                        onTap: openBook,
                        child: Padding(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          child: Text(
                            arabic ? 'عرض' : 'View',
                            style: const TextStyle(
                              color:
                                  AppColors.textOnDark,
                              fontWeight:
                                  FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= FILTER CONTROLS =================

  Widget _buildFilters() {
    final ar = AppStrings.isArabic;

    final options = [
      ar ? 'الترتيب الافتراضي' : 'Default order',
      ar ? 'الأحدث أولاً' : 'Newest first',
      ar ? 'السعر: الأقل أولاً' : 'Price: low to high',
      ar ? 'السعر: الأعلى أولاً' : 'Price: high to low',
      ar ? 'اسم الكتاب' : 'Book title',
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        18,
        0,
        18,
        14,
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment:
            WrapCrossAlignment.center,
        children: [
          Container(
            width: 184,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius:
                  BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _sortBy,
                isExpanded: true,
                dropdownColor: AppColors.surface,
                iconEnabledColor: AppColors.primary,
                icon: const Icon(
                  Icons.sort_rounded,
                ),
                style: TextStyle(
                  color: AppColors.darkBurgundy,
                  fontSize: 13,
                  fontFamily:
                      KitabiTypography.bodyFamily,
                  fontFamilyFallback:
                      KitabiTypography.bodyFallback,
                ),
                items: List.generate(
                  options.length,
                  (index) => DropdownMenuItem<int>(
                    value: index,
                    child: Text(
                      options[index],
                      overflow:
                          TextOverflow.ellipsis,
                    ),
                  ),
                ),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _sortBy = value;
                  });
                },
              ),
            ),
          ),

          FilterChip(
            label: Text(
              ar ? 'المتوفر فقط' : 'Available only',
            ),
            selected: _availableOnly,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surface,
            checkmarkColor: AppColors.textOnDark,
            labelStyle: TextStyle(
              color: _availableOnly
                  ? AppColors.textOnDark
                  : AppColors.textPrimary,
              fontSize: 12,
            ),
            onSelected: (value) {
              setState(() {
                _availableOnly = value;
              });
            },
          ),

          IconButton(
            tooltip:
                ar ? 'إعادة ضبط' : 'Reset filters',
            onPressed: _resetFilters,
            icon: const Icon(
              Icons.restart_alt_rounded,
              color: AppColors.primary,
            ),
          ),
        ],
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
            padding:
                const EdgeInsets.only(bottom: 25),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                18,
                8,
                12,
                38,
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
                                  color:
                                      AppColors.textOnDark,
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
                              color:
                                  AppColors.textOnDark,
                            ),
                          ],
                        ),
                      ),

                      buildHeaderIcon(
                        icon:
                            Icons.notifications_outlined,
                        count:
                            widget.unreadNotificationsCount,
                        tooltip: AppStrings.notifications,
                        onPressed:
                            widget.onNotificationsPressed,
                      ),

                      buildHeaderIcon(
                        icon:
                            Icons.shopping_bag_outlined,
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
                          color:
                              AppColors.textOnDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(width: 7),

                      Container(
                        height: 3,
                        width: 3,
                        decoration:
                            const BoxDecoration(
                          color:
                              AppColors.textOnDark,
                          shape: BoxShape.circle,
                        ),
                      ),

                      const SizedBox(width: 7),

                      Expanded(
                        child: Text(
                          AppStrings.welcomeSubtitle,
                          style: const TextStyle(
                            color:
                                AppColors.textOnDark,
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

          // ================= SEARCH FIELD =================

          PositionedDirectional(
            start: 13,
            end: 13,
            bottom: 0,
            child: Material(
              color: _cream,
              elevation: 3,
              shadowColor: const Color(0x35421518),
              borderRadius:
                  BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: TextField(
                controller: _searchController,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.search,
                textAlign: TextAlign.start,

                onSubmitted: (_) => _scrollToBooks(),

                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },

                decoration: InputDecoration(
                  isDense: true,
                  hintText: AppStrings.searchHint,

                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip:
                              AppStrings.isArabic
                                  ? 'مسح البحث'
                                  : 'Clear search',
                          onPressed: () {
                            _searchController.clear();

                            setState(() {
                              searchQuery = '';
                            });
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.primary,
                          ),
                        )
                      : null,

                  hintStyle: const TextStyle(
                    color:
                        AppColors.textSecondary,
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
                    borderRadius:
                        BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                    ),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                    ),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(20),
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
    final categories = widget.categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            AppStrings.category,
            style: sectionHeading_(context).copyWith(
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
            separatorBuilder: (_, _) =>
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

  // ================= CATEGORY ICONS =================

  IconData categoryIcon(int? categoryId) {
    if (categoryId == null) {
      return Icons.grid_view_rounded;
    }

    for (final category in widget.categories) {
      if (category.id != categoryId) continue;

      final name = category.nameEn.toLowerCase();

      if (name.contains('novel') ||
          name.contains('fiction') ||
          name.contains('literature')) {
        return Icons.menu_book_rounded;
      }

      if (name.contains('science')) {
        return Icons.science_outlined;
      }

      if (name.contains('programming') ||
          name.contains('technology')) {
        return Icons.laptop_mac_rounded;
      }

      if (name.contains('self') ||
          name.contains('development')) {
        return Icons.psychology_outlined;
      }
    }

    return Icons.auto_stories_outlined;
  }

  // ================= CATEGORY TILE =================

  Widget buildCategoryTile({
    required String label,
    required int? categoryId,
  }) {
    final selected =
        selectedCategoryId == categoryId;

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
                  overflow:
                      TextOverflow.ellipsis,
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
                    color:
                        AppColors.darkBurgundy,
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