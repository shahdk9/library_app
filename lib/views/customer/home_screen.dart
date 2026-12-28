import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../models/book_model.dart';
import 'animated_library_banner.dart';
import '../widgets/book_card.dart';
import '../../models/category_model.dart';

const _cream = Color(0xFFF8EBD9);
const _goldTrim = Color(0xFFD8B365);
class HomeScreen extends StatefulWidget {
  final List<BookModel> books;
  final List<CategoryModel> categories;

  final bool catalogLoading;
  final bool catalogFailed;

  final Future<void> Function() onRefreshCatalog;

  final Set<int> favoriteBookIds;
  final int cartCount;

  final VoidCallback onCartPressed;
  final ValueChanged<BookModel> onFavoritePressed;
  final ValueChanged<BookModel> onBookPressed;
  final VoidCallback onNotificationsPressed;

  const HomeScreen({
    super.key,
    required this.books,
    required this.categories,
    required this.catalogLoading,
    required this.catalogFailed,
    required this.onRefreshCatalog,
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

  return widget.books.where((book) {
    final matchesSearch =
        book.name.toLowerCase().contains(query) ||
        book.author.toLowerCase().contains(query) ||
        book.category.nameAr.toLowerCase().contains(query) ||
        book.category.nameEn.toLowerCase().contains(query);

    final matchesCategory =
        selectedCategoryId == null ||
        book.categoryId == selectedCategoryId;

    return matchesSearch &&
        matchesCategory &&
        book.isAvailable;
  }).toList();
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
                      ScrollViewKeyboardDismissBehavior.onDrag,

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

                        padding: const EdgeInsets.fromLTRB(
                          18, 12, 18, 8,
                        ),

                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                AppStrings.availableBooks,
                                style: sectionHeading_(context),
                              ),
                            ),

                            Text(
                              '${books.length}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),

                            IconButton(
                              tooltip: AppStrings.isArabic
                                  ? 'تحديث'
                                  : 'Refresh',

                              onPressed: widget.catalogLoading
                                  ? null
                                  : widget.onRefreshCatalog,

                              icon: const Icon(
                                Icons.refresh_rounded,
                                color: AppColors.primary,
                                size: 21,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ================= LOADING =================

                    if (widget.catalogLoading)
                      const SliverFillRemaining(
                        hasScrollBody: false,

                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      )

                    // ================= CONNECTION ERROR =================

                    else if (widget.catalogFailed)
                      SliverFillRemaining(
                        hasScrollBody: false,

                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,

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

                    // ================= REAL BOOKS =================

                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          18, 0, 18, 24,
                        ),

                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 230,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 310,
                          ),

                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final book = books[index];

                              return BookCard(
                                book: book,

                                isFavorite: widget
                                    .favoriteBookIds
                                    .contains(book.id),

                                onTap: () {
                                  widget.onBookPressed(book);
                                },

                                onFavoritePressed: () {
                                  widget.onFavoritePressed(book);
                                },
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

