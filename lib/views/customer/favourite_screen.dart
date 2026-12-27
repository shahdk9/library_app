import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../models/book_model.dart';
import '../widgets/book_card.dart';

class FavoritesScreen extends StatelessWidget {
  final List<BookModel> catalogBooks;

  final Set<int> favoriteBookIds;

  final ValueChanged<BookModel> onFavoritePressed;

  final ValueChanged<BookModel> onBookPressed;

  const FavoritesScreen({
    super.key,
    required this.catalogBooks,
    required this.favoriteBookIds,
    required this.onFavoritePressed,
    required this.onBookPressed,
  });

  List<BookModel> get favoriteBooks {
    return catalogBooks.where((book) {
      return favoriteBookIds.contains(book.id);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    final books = favoriteBooks;

    return Directionality(
      textDirection: AppStrings.textDirection,

      child: Scaffold(
        backgroundColor: AppColors.background,

        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
          ),

          child: SafeArea(
            top: false,

            child: Column(
              children: [
                buildHeader(context),

                const SizedBox(height: 24),

                Padding(
                  padding:
                      const EdgeInsets.symmetric(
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
                          padding:
                              const EdgeInsets.fromLTRB(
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
        ),
      ),
    );
  }

  // ================= HEADER =================

  Widget buildHeader(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,

      padding: EdgeInsets.fromLTRB(
        20,
        topInset + 10,
        20,
        24,
      ),

      decoration: const BoxDecoration(
        color: AppColors.darkBurgundy,

        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),

      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,

            child: BackButton(
              color: const Color(0xFFF8EBD9),

              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),

          const Icon(
            Icons.favorite_border,

            size: 36,

            color: Color(0xFFF8EBD9),
          ),

          const SizedBox(height: 8),

          Text(
            AppStrings.favorites,

            style: TextStyle(
              color: const Color(0xFFF8EBD9),

              fontFamily: KitabiTypography.headingFamily,

              fontFamilyFallback:
                  KitabiTypography.headingFallback,

              fontSize: 24,

              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            AppStrings.favoritesSubtitle,

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: Color(0xFFF8EBD9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ================= EMPTY FAVORITES =================

  Widget buildEmptyFavorites(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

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