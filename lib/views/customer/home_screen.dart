
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../models/book_model.dart';
import '../../data/mock_data.dart';

import '../auth/widgets/book_card.dart';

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

  String searchQuery = '';

  List<BookModel> get filteredBooks {
    final query = searchQuery.trim().toLowerCase();

    return MockData.books.where((book) {
      final matchesSearch =
          book.name.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.category.name.toLowerCase().contains(query);

      final matchesCategory =
          selectedCategoryId == null ||
          book.category.id == selectedCategoryId;

      final isAvailable = book.quantity > 0;

      return matchesSearch && matchesCategory && isAvailable;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final books = filteredBooks;

    return Directionality(
      textDirection: AppStrings.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              buildHeader(),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    AppStrings.category,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              buildCategories(),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.availableBooks,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '${books.length}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: books.isEmpty
                    ? Center(child: Text(AppStrings.noBooksFound))
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 310,
                        ),
                        itemCount: books.length,
                        itemBuilder: (context, index) {
                          final book = books[index];

                          return BookCard(
                            book: book,
                            isFavorite: widget.favoriteBookIds.contains(
                              book.id,
                            ),
                            onTap: () {
                              widget.onBookPressed(book);
                            },
                            onFavoritePressed: () {
                              widget.onFavoritePressed(book);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/logo.png',
                width: 65,
                height: 65,
                fit: BoxFit.contain,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  AppStrings.welcomeBack,
                  style: const TextStyle(
                    color: AppColors.textOnDark,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              buildHeaderIcon(
                icon: Icons.notifications_outlined,
                count: 0,
                tooltip: AppStrings.notifications,
                onPressed: widget.onNotificationsPressed,
              ),

              const SizedBox(width: 8),

              buildHeaderIcon(
                icon: Icons.shopping_bag_outlined,
                count: widget.cartCount,
                tooltip: AppStrings.cart,
                onPressed: widget.onCartPressed,
              ),
            ],
          ),

          const SizedBox(height: 20),

          TextField(
            keyboardType: TextInputType.text,
            textAlign: TextAlign.start,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: AppStrings.searchHint,
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppColors.background,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCategories() {
    final categories = MockData.categories;

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 8);
        },
        itemBuilder: (context, index) {
          if (index == 0) {
            return buildCategoryChip(
              label: AppStrings.all,
              categoryId: null,
            );
          }

          final category = categories[index - 1];

          return buildCategoryChip(
            label: category.name,
            categoryId: category.id,
          );
        },
      ),
    );
  }

  Widget buildCategoryChip({
    required String label,
    required int? categoryId,
  }) {
    final isSelected = selectedCategoryId == categoryId;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      labelStyle: TextStyle(
        color: isSelected
            ? AppColors.textOnDark
            : AppColors.primary,
      ),
      onSelected: (selected) {
        setState(() {
          selectedCategoryId = categoryId;
        });
      },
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
          icon: Icon(
            icon,
            color: AppColors.textOnDark,
            size: 28,
          ),
        ),

        if (count > 0)
          PositionedDirectional(
            top: 0,
            end: 0,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(
                  minWidth: 19,
                  minHeight: 19,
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
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
