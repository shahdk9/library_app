import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';

import '../../models/book_model.dart';
import '../../models/cart_item_model.dart';
import '../../models/order_model.dart';
import '../../models/user_model.dart';

import '../auth/login_screen.dart';

import 'home_screen.dart';
import 'favourite_screen.dart';
import 'book_details_screen.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';

class MainScreen extends StatefulWidget {
  final UserModel? user;

  const MainScreen({
    super.key,
    this.user,
  });

  @override
  State<MainScreen> createState() =>
      _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  bool get isGuest => widget.user == null;

  final Set<int> favoriteBookIds = {};
  final List<CartItemModel> cartItems = [];
  final List<OrderModel> orders = [];

  Future<void> openLogin() async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Directionality(
        textDirection: AppStrings.textDirection,
        child: AlertDialog(
          backgroundColor: AppColors.background,

          icon: const Icon(
            Icons.lock_outline,
            color: AppColors.primary,
            size: 40,
          ),

          title: Text(
            AppStrings.loginRequired,
            textAlign: TextAlign.center,
          ),

          content: Text(
            AppStrings.loginRequiredMessage,
            textAlign: TextAlign.center,
          ),

          actionsAlignment: MainAxisAlignment.center,

          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(AppStrings.cancel),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(AppStrings.login),
            ),
          ],
        ),
      );
    },
  );

  if (!mounted || confirmed != true) return;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const LoginScreen(),
    ),
  );
}

  bool requireLogin() {
    if (isGuest) {
      openLogin();
      return false;
    }

    return true;
  }

  void toggleFavorite(BookModel book) {
    if (!requireLogin()) return;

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
          onLoginRequired: isGuest ? openLogin : null,
        ),
      ),
    );

    if (!mounted) return;

    if (selectedQuantity == null || isGuest) return;

    final existingIndex = cartItems.indexWhere(
      (item) => item.bookId == book.id,
    );

    final existingQuantity = existingIndex != -1
        ? cartItems[existingIndex].quantity
        : 0;

    final newQuantity =
        existingQuantity + selectedQuantity;

    if (newQuantity > book.quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.insufficientQuantity,
          ),
        ),
      );

      return;
    }

    setState(() {
      if (existingIndex != -1) {
        cartItems[existingIndex].quantity = newQuantity;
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

  void openCart() {
    if (!requireLogin()) return;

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

  void openOrders() {
    if (!requireLogin()) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrdersScreen(
          orders: orders,
        ),
      ),
    );
  }

  void openNotifications() {
    if (!requireLogin()) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const NotificationsScreen(),
      ),
    );
  }

  void openFavorites() {
    if (!requireLogin()) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FavoritesScreen(
          favoriteBookIds: favoriteBookIds,
          onFavoritePressed: toggleFavorite,
          onBookPressed: openBookDetails,
        ),
      ),
    );
  }

  Future<void> openCheckout() async {
    if (!requireLogin()) return;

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
      final numberedOrder = OrderModel(
        id: orders.length + 1,
        userId: order.userId,
        items: order.items,
        orderDate: order.orderDate,
        location: order.location,
        paymentMethod: order.paymentMethod,
        status: order.status,
        paymentStatus: order.paymentStatus,
      );

      final Map<int, int> requestedQuantities = {};
      final Map<int, BookModel> books = {};

      for (var item in order.items) {
        requestedQuantities.update(
          item.bookId,
          (quantity) => quantity + item.quantity,
          ifAbsent: () => item.quantity,
        );

        books[item.bookId] = item.book;
      }

      final bool hasEnoughStock =
          requestedQuantities.entries.every((entry) {
        final book = books[entry.key]!;
        return entry.value <= book.quantity;
      });

      if (!hasEnoughStock) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppStrings.insufficientQuantity,
            ),
          ),
        );

        return;
      }

      setState(() {
        orders.add(numberedOrder);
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
        onNotificationsPressed: openNotifications,
      ),

      ProfileScreen(
        onOrdersPressed: openOrders,
        onFavoritesPressed: openFavorites,
        onLanguagePressed: () {
          setState(() {
            AppStrings.toggleLanguage();
          });
        },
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
            if (index == 1 && !requireLogin()) {
              return;
            }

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