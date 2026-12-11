import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../models/book_model.dart';

import 'home_screen.dart';
import 'favourite_screen.dart';
import 'book_details_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final Set<int> favoriteBookIds = {};

  int cartCount = 0;

  void toggleFavorite(BookModel book) {
    setState(() {
      if (favoriteBookIds.contains(book.id)) {
        favoriteBookIds.remove(book.id);
      } else {
        favoriteBookIds.add(book.id);
      }
    });
  }

  Future<void> openBookDetails(BookModel book) async {
    final selectedQuantity = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailsScreen(
          book: book,
        ),
      ),
    );

    if (!mounted) return;

    if (selectedQuantity != null) {
      setState(() {
        cartCount += selectedQuantity;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        favoriteBookIds: favoriteBookIds,
        cartCount: cartCount,
        onFavoritePressed: toggleFavorite,
        onBookPressed: openBookDetails,
      ),

      Center(
        child: Text(AppStrings.myOrders),
      ),

      FavoritesScreen(
        favoriteBookIds: favoriteBookIds,
        onFavoritePressed: toggleFavorite,
        onBookPressed: openBookDetails,
      ),

      Center(
        child: Text(AppStrings.profile),
      ),
    ];

    return Directionality(
      textDirection: AppStrings.textDirection,
      child: Scaffold(
        body: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),

        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,

          backgroundColor: AppColors.surface,

          indicatorColor: AppColors.primary,

          height: 70,

          onDestinationSelected: (index) {
            setState(() {
              selectedIndex = index;
            });
          },

          destinations: const [
            NavigationDestination(
              icon: Icon(
                Icons.home_outlined,
                color: AppColors.primary,
              ),
              selectedIcon: Icon(
                Icons.home,
                color: AppColors.textOnDark,
              ),
              label: '',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.receipt_long_outlined,
                color: AppColors.primary,
              ),
              selectedIcon: Icon(
                Icons.receipt_long,
                color: AppColors.textOnDark,
              ),
              label: '',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.favorite_border,
                color: AppColors.primary,
              ),
              selectedIcon: Icon(
                Icons.favorite,
                color: AppColors.textOnDark,
              ),
              label: '',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.person_outline,
                color: AppColors.primary,
              ),
              selectedIcon: Icon(
                Icons.person,
                color: AppColors.textOnDark,
              ),
              label: '',
            ),
          ],
        ),
      ),
    );
  }
}