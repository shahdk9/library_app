import 'package:flutter/material.dart';

import '../../core/network/api_service.dart';
import '../../models/category_model.dart';
import '../../services/catalog_service.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import '../../models/book_model.dart';
import '../../models/cart_item_model.dart';
import '../../models/order_model.dart';

import 'home_screen.dart';
import 'favourite_screen.dart';
import 'book_details_screen.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';
import 'package:get/get.dart';


class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  late final CatalogService _catalogService;

List<BookModel> _catalogBooks = [];

List<CategoryModel> _catalogCategories = [];

bool _catalogLoading = true;

bool _catalogFailed = false;

@override
void initState() {
  super.initState();

  _catalogService = CatalogService(
    Get.find<ApiService>(),
  );

  _loadCatalog();
}

Future<void> _loadCatalog() async {
  setState(() {
    _catalogLoading = true;
    _catalogFailed = false;
  });

  try {
    final categories =
        await _catalogService.getCategories();

    final books =
        await _catalogService.getBooks();

    if (!mounted) return;

    setState(() {
      _catalogCategories = categories;
      _catalogBooks = books;
      _catalogLoading = false;
    });

    debugPrint('Categories: ${categories.length}');
    debugPrint('Books: ${books.length}');
  } catch (error) {
    debugPrint('Catalog load error: $error');

    if (!mounted) return;

    setState(() {
      _catalogLoading = false;
      _catalogFailed = true;
    });
  }
}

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
        builder: (context) => BookDetailsScreen(book: book),
      ),
    );

    if (!mounted) return;

    if (selectedQuantity != null) {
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
            content: Text(AppStrings.insufficientQuantity),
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

  void openOrders() {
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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const NotificationsScreen(),
      ),
    );
  }

  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FavoritesScreen(
          catalogBooks: _catalogBooks,
          favoriteBookIds: favoriteBookIds,
          onFavoritePressed: toggleFavorite,
          onBookPressed: openBookDetails,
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
            content: Text(AppStrings.insufficientQuantity),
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
  Widget build(BuildContext context) =>
      KitabiTypography(builder: _buildWithKitabiTypography);

  Widget _buildWithKitabiTypography(BuildContext context) {
    final cartCount = cartItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    final pages = [
     HomeScreen(
  books: _catalogBooks,
  categories: _catalogCategories,

  catalogLoading: _catalogLoading,
  catalogFailed: _catalogFailed,
  onRefreshCatalog: _loadCatalog,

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