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
import '../../services/favorite_service.dart';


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
@override
void initState() {
  super.initState();

  _catalogService = CatalogService(
    Get.find<ApiService>(),
  );

  _favoriteService = FavoriteService(
    Get.find<ApiService>(),
  );

  _loadCatalog();

  _loadFavorites();
}

Future<bool> _loadFavorites() async {
  if (_favoritesLoading) return false;

  _favoritesLoading = true;

  try {
    final books =
        await _favoriteService.getFavorites();

    if (!mounted) return false;

    setState(() {
      _favoriteBooks.value = books;
      _favoritesReady = true;
    });

    debugPrint('Favorites: ${books.length}');

    return true;
  } catch (error) {
    debugPrint('Favorites load error: $error');

    _favoritesReady = false;

    return false;
  } finally {
    _favoritesLoading = false;
  }
}

void _showFavoriteMessage(String ar, String en) {
  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        AppStrings.isArabic ? ar : en,
      ),
    ),
  );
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

 late final FavoriteService _favoriteService;

final ValueNotifier<List<BookModel>> _favoriteBooks =
    ValueNotifier<List<BookModel>>([]);

bool _favoritesLoading = false;
bool _favoritesReady = false;
bool _favoriteBusy = false;

Set<int> get favoriteBookIds {
  return _favoriteBooks.value
      .map((book) => book.id)
      .toSet();
}
  final List<CartItemModel> cartItems = [];
  final List<OrderModel> orders = [];
Future<void> toggleFavorite(BookModel book) async {
  if (_favoriteBusy) return;

  if (_favoritesLoading) {
    _showFavoriteMessage(
      'جاري تحميل المفضلة',
      'Loading favorites',
    );
    return;
  }

  _favoriteBusy = true;

  try {
    if (!_favoritesReady) {
      final loaded = await _loadFavorites();

      if (!mounted) return;

      if (!loaded) {
        _showFavoriteMessage(
          'تعذر تحميل المفضلة',
          'Unable to load favorites',
        );
        return;
      }
    }

    final isFavorite =
        favoriteBookIds.contains(book.id);

    if (isFavorite) {
      await _favoriteService.removeFavorite(
        book.id,
      );
    } else {
      await _favoriteService.addFavorite(
        book.id,
      );
    }

    if (!mounted) return;

    setState(() {
      if (isFavorite) {
        _favoriteBooks.value =
            _favoriteBooks.value.where((item) {
          return item.id != book.id;
        }).toList();
      } else {
        _favoriteBooks.value = [
          book,
          ..._favoriteBooks.value,
        ];
      }
    });
  } catch (error) {
    debugPrint('Favorite update error: $error');

    _favoritesReady = false;

    _showFavoriteMessage(
      'تعذر تحديث المفضلة، حاولي مجدداً',
      'Unable to update favorites. Try again.',
    );
  } finally {
    _favoriteBusy = false;
  }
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

 Future<void> openFavorites() async {
  if (_favoritesLoading) {
    _showFavoriteMessage(
      'جاري تحميل المفضلة',
      'Loading favorites',
    );
    return;
  }

  if (!_favoritesReady) {
    final loaded = await _loadFavorites();

    if (!mounted) return;

    if (!loaded) {
      _showFavoriteMessage(
        'تعذر تحميل المفضلة',
        'Unable to load favorites',
      );
      return;
    }
  }

  if (!mounted) return;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) {
        return ValueListenableBuilder<List<BookModel>>(
          valueListenable: _favoriteBooks,

          builder: (context, books, child) {
            return FavoritesScreen(
              catalogBooks: books,

              favoriteBookIds: books
                  .map((book) => book.id)
                  .toSet(),

              onFavoritePressed: toggleFavorite,

              onBookPressed: openBookDetails,
            );
          },
        );
      },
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
void dispose() {
  _favoriteBooks.dispose();
  super.dispose();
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