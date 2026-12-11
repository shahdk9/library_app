
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../models/book_model.dart';
import '../../models/cart_item_model.dart';
import '../../models/order_model.dart';

import 'home_screen.dart';
import 'favourite_screen.dart';
import 'book_details_screen.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final Set<int> favoriteBookIds = {};

  final List<CartItemModel> cartItems = [];

  final List<OrderModel> orders = [];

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
        final existingIndex = cartItems.indexWhere(
          (item) => item.bookId == book.id,
        );

        if (existingIndex != -1) {
          cartItems[existingIndex].quantity += selectedQuantity;
        } else {
          cartItems.add(
            CartItemModel(
              book: book,
              quantity: selectedQuantity,
            ),
          );
        }
      });
    }
  }

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(
          cartItems: cartItems,
          onRemove: (item) {
            setState(() {
              cartItems.remove(item);
            });
          },
          onContinueOrder: openCheckout,
        ),
      ),
    );
  }

  Future<void> openCheckout() async {
    final order = await Navigator.push<OrderModel>(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          cartItems: cartItems,
        ),
      ),
    );

    if (!mounted) return;

    if (order != null) {
      setState(() {
        orders.add(order);
        cartItems.clear();
      });

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.orderSuccess),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = cartItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    final pages = [
      HomeScreen(
        favoriteBookIds: favoriteBookIds,
        cartCount: cartCount,
        onFavoritePressed: toggleFavorite,
        onBookPressed: openBookDetails,
        onCartPressed: openCart,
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
