
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../models/book_model.dart';
import '../../data/mock_data.dart';

import '../auth/widgets/book_card.dart';

class FavoritesScreen extends StatelessWidget {
  final Set<int> favoriteBookIds;

  final ValueChanged<BookModel> onFavoritePressed;
  final ValueChanged<BookModel> onBookPressed;

  const FavoritesScreen({
    super.key,
    required this.favoriteBookIds,
    required this.onFavoritePressed,
    required this.onBookPressed,
  });

  List<BookModel> get favoriteBooks {
    return MockData.books.where((book) {
      return favoriteBookIds.contains(book.id);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final books = favoriteBooks;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(context),

            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.favorites,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge,
                  ),
                  Text(
                    '${books.length}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: books.isEmpty
                  ? buildEmptyFavorites(context)
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        20, 0, 20, 20,
                      ),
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
                          isFavorite: true,
                          onTap: () {
                            onBookPressed(book);
                          },
                          onFavoritePressed: () {
                            onFavoritePressed(book);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        20, 16, 20, 32,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: AppStrings.isArabic
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: Icon(
                  AppStrings.isArabic
                      ? Icons.arrow_forward
                      : Icons.arrow_back,
                  color: AppColors.textOnDark,
                  size: 26,
                ),
              ),
            ],
          ),

          const Icon(
            Icons.favorite_border,
            size: 42,
            color: AppColors.textOnDark,
          ),

          const SizedBox(height: 12),

          Text(
            AppStrings.favorites,
            style: const TextStyle(
              color: AppColors.textOnDark,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            AppStrings.favoritesSubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textOnDark,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyFavorites(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_border,
                size: 52,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              AppStrings.emptyFavorites,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge,
            ),

            const SizedBox(height: 10),

            Text(
              AppStrings.emptyFavoritesSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
