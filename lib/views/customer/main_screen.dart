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
import '../../services/order_service.dart';
import '../../services/cart_service.dart';
import '../../controllers/auth_controller.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';
import '../../services/payment_service.dart';
import 'card_payment_screen.dart';
import '../widgets/payment_method_selector.dart';
import '../../controllers/notification_controller.dart';
import 'shelf_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  bool get _isGuest => !Get.find<AuthController>().isLoggedIn;
  late final CatalogService _catalogService;
  late final OrderService _orderService;
  late final CartService _cartService;
  late final PaymentService _paymentService;
  late final NotificationController _notificationController;
  bool _openingPayment = false;
  bool _cartBusy = false;

  List<BookModel> _catalogBooks = [];
  List<BookModel>? _recentBooks;

  List<CategoryModel> _catalogCategories = [];

  bool _catalogLoading = true;

  bool _catalogFailed = false;

  @override
  void initState() {
    super.initState();

    _catalogService = CatalogService(Get.find<ApiService>());
    _favoriteService = FavoriteService(Get.find<ApiService>());
    _orderService = OrderService(Get.find<ApiService>());
    _cartService = CartService(Get.find<ApiService>());
    _paymentService = PaymentService(Get.find<ApiService>());

    _notificationController = Get.find<NotificationController>();

    _loadCatalog();

    if (!_isGuest) {
      _loadFavorites();
      _loadCart();

      _notificationController.refreshNotifications();
      _notificationController.startPolling();
    }
  }

  void _openLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  bool _requireAccount() {
    if (!_isGuest) return true;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          persist: false,
          behavior: SnackBarBehavior.floating,
          content: Text(
            AppStrings.isArabic
                ? 'يرجى تسجيل الدخول لاستخدام هذه الميزة'
                : 'Please sign in to use this feature',
          ),
          action: SnackBarAction(
            label: AppStrings.isArabic ? 'تسجيل الدخول' : 'Sign in',
            onPressed: _openLogin,
          ),
        ),
      );

    return false;
  }

  Future<bool> _loadFavorites() async {
    if (_favoritesLoading) return false;

    _favoritesLoading = true;

    try {
      final books = await _favoriteService.getFavorites();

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

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(AppStrings.isArabic ? ar : en)));
  }

  Future<void> _loadCatalog() async {
    setState(() {
      _catalogLoading = true;
      _catalogFailed = false;
    });

    try {
      final categories = await _catalogService.getCategories();
      final books = await _catalogService.getBooks();

      List<BookModel>? recentBooks;

      try {
        recentBooks = await _catalogService.getRecentBooks();
        debugPrint('Recent books: ${recentBooks.length}');
      } catch (error) {
        debugPrint('Recent books error: $error');
      }

      if (!mounted) return;

      setState(() {
        _catalogCategories = categories;
        _catalogBooks = books;
        _recentBooks = recentBooks;
        _catalogLoading = false;
      });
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
    return _favoriteBooks.value.map((book) => book.id).toSet();
  }

  final List<CartItemModel> cartItems = [];
  final List<OrderModel> orders = [];
  Future<void> toggleFavorite(BookModel book) async {
    if (!_requireAccount()) return;
    if (_favoriteBusy) return;

    if (_favoritesLoading) {
      _showFavoriteMessage('جاري تحميل المفضلة', 'Loading favorites');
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

      final isFavorite = favoriteBookIds.contains(book.id);

      if (isFavorite) {
        await _favoriteService.removeFavorite(book.id);
      } else {
        await _favoriteService.addFavorite(book.id);
      }

      if (!mounted) return;

      setState(() {
        if (isFavorite) {
          _favoriteBooks.value = _favoriteBooks.value.where((item) {
            return item.id != book.id;
          }).toList();
        } else {
          _favoriteBooks.value = [book, ..._favoriteBooks.value];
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

  Future<bool> _loadCart() async {
    if (_isGuest || _cartBusy) return false;

    _cartBusy = true;

    try {
      final items = await _cartService.getCart();

      if (!mounted) return false;

      setState(() {
        cartItems
          ..clear()
          ..addAll(items);
      });

      return true;
    } catch (error) {
      debugPrint('Cart load error: $error');
      return false;
    } finally {
      _cartBusy = false;
    }
  }

  bool _openingBook = false;

  Future<void> openBookDetails(BookModel book) async {
    if (_openingBook) return;

    _openingBook = true;

    try {
      final freshBook = await _catalogService.getBook(book.id);

      if (!mounted) return;

      final selectedQuantity = await Navigator.push<int>(
        context,
        MaterialPageRoute(
          builder: (context) => BookDetailsScreen(book: freshBook),
        ),
      );

      if (!mounted) return;

      if (selectedQuantity == null) return;

      if (!_requireAccount()) return;

      if (_cartBusy) return;

      _cartBusy = true;

      try {
        final savedItem = await _cartService.addBook(
          bookId: freshBook.id,
          quantity: selectedQuantity,
        );

        if (!mounted) return;

        setState(() {
          final index = cartItems.indexWhere(
            (item) => item.bookId == savedItem.bookId,
          );

          if (index != -1) {
            cartItems[index] = savedItem;
          } else {
            cartItems.add(savedItem);
          }
        });
      } catch (error) {
        debugPrint('Add to cart error: $error');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 3),
            content: Text(
              AppStrings.isArabic
                  ? 'تعذر إضافة الكتاب، تأكدي من الكمية المتاحة'
                  : 'Unable to add book. Check available stock.',
            ),
          ),
        );
      } finally {
        _cartBusy = false;
      }
    } catch (error) {
      debugPrint('Book details error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.isArabic
                ? 'تعذر تحميل بيانات الكتاب'
                : 'Unable to load book details',
          ),
        ),
      );
    } finally {
      _openingBook = false;
    }
  }

  bool _openingCart = false;

  Future<void> openCart() async {
    if (!_requireAccount()) return;
    if (_openingCart) return;

    _openingCart = true;

    try {
      final loaded = await _loadCart();

      if (!mounted) return;

      if (!loaded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppStrings.isArabic
                  ? 'تعذر تحميل السلة، حاولي مجدداً'
                  : 'Unable to load cart. Try again.',
            ),
          ),
        );
        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CartScreen(
            cartItems: cartItems,
            onRemove: (item) async {
              if (item.id == null || _cartBusy) return;

              _cartBusy = true;

              try {
                await _cartService.removeItem(item.id!);

                if (!mounted) return;

                setState(() {
                  cartItems.removeWhere((cartItem) => cartItem.id == item.id);
                });
              } catch (error) {
                debugPrint('Remove cart item error: $error');

                if (!mounted) return;

                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppStrings.isArabic
                          ? 'تعذر حذف الكتاب من السلة'
                          : 'Unable to remove book.',
                    ),
                  ),
                );
              } finally {
                _cartBusy = false;
              }
            },
            onContinueOrder: openCheckout,
          ),
        ),
      );
    } finally {
      _openingCart = false;
    }
  }

  bool _openingOrders = false;

  Future<void> openShelf() async {
  if (!_requireAccount()) return;

  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ShelfScreen(
        loadOrders: _orderService.getOrders,
        onOpenOrder: (orderId) =>
            openOrders(orderId: orderId),
      ),
    ),
  );
}

Future<void> openOrders({int? orderId}) async { 
     if (!_requireAccount()) return;
    if (_openingOrders) return;

    _openingOrders = true;

    try {
final firstPage = orderId == null
    ? await _orderService.getOrdersPage(page: 1)
    : OrdersPage(
        orders: [await _orderService.getOrder(orderId)],
        currentPage: 1,
        lastPage: 1,
      );
      if (!mounted) return;

      setState(() {
        orders.clear();
        orders.addAll(firstPage.orders);
      });

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OrdersScreen(
            orders: orders,
            initialExpandedOrderId: orderId,
            onPayOrder: _openOrderPayment,
            onConfirmReceipt: _orderService.confirmReceipt,
            currentPage: firstPage.currentPage,
            lastPage: firstPage.lastPage,

            onLoadMore: (page) => _orderService.getOrdersPage(page: page),

            onCancelOrder: (orderId) => _orderService.updateOrderStatus(
              orderId: orderId,
              status: OrderStatus.cancelled,
            ),
          ),
        ),
      );
    } catch (error) {
      debugPrint('Orders load error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.isArabic
                ? 'تعذر تحميل الطلبات'
                : 'Unable to load orders',
          ),
        ),
      );
    } finally {
      _openingOrders = false;
    }
  }

 Future<void> openNotifications() async {
  if (!_requireAccount()) return;

  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => NotificationsScreen(
        onOpenOrder: (orderId) =>
            openOrders(orderId: orderId),
      ),
    ),
  );

  if (!mounted || _isGuest) return;

  await _notificationController.refreshNotifications();
}
  Future<void> openFavorites() async {
    if (!_requireAccount()) return;

    if (_favoritesLoading) {
      _showFavoriteMessage('جاري تحميل المفضلة', 'Loading favorites');
      return;
    }

    if (!_favoritesReady) {
      final loaded = await _loadFavorites();

      if (!mounted) return;

      if (!loaded) {
        _showFavoriteMessage('تعذر تحميل المفضلة', 'Unable to load favorites');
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

                favoriteBookIds: books.map((book) => book.id).toSet(),

                onFavoritePressed: toggleFavorite,

                onBookPressed: openBookDetails,
              );
            },
          );
        },
      ),
    );
  }

  Future<PaymentMethod?> _selectPaymentMethod(
    OrderModel order,
    double pointsBalance,
  ) {
    PaymentMethod selected = PaymentMethod.card;

    return showModalBottomSheet<PaymentMethod>(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Directionality(
              textDirection: AppStrings.textDirection,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.paymentMethod,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),

                      const SizedBox(height: 16),

                      PaymentMethodSelector(
                        selectedMethod: selected,
                        pointsBalance: pointsBalance,
                        totalPrice: order.totalPrice,
                        onChanged: (method) {
                          setSheetState(() {
                            selected = method;
                          });
                        },
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext, selected);
                          },
                          child: Text(AppStrings.confirm),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openOrderPayment(
    OrderModel order, {
    PaymentMethod? selectedMethod,
  }) async {
    if (!_requireAccount()) return;
    if (_openingPayment || order.id == null) return;
    if (!order.canBeCancelled) return;

    _openingPayment = true;

    final auth = Get.find<AuthController>();

    try {
      double pointsBalance = 0;

      if (selectedMethod != PaymentMethod.card) {
        try {
          await auth.refreshUser();
          pointsBalance = auth.currentUser.value?.pointsBalance ?? 0.0;
        } catch (error) {
          debugPrint('Points refresh error: $error');

          if (!mounted) return;

          if (selectedMethod == PaymentMethod.points) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(AppStrings.pointsLoadError)));
            return;
          }
        }
      }

      if (!mounted) return;

      final method =
          selectedMethod ?? await _selectPaymentMethod(order, pointsBalance);

      if (!mounted || method == null) return;

      OrderModel updatedOrder;

      // ================= CARD PAYMENT =================

      if (method == PaymentMethod.card) {
        final paid = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => CardPaymentScreen(
              amount: order.totalPrice,
              onPay: (card) =>
                  _paymentService.payOrder(orderId: order.id!, card: card),
            ),
          ),
        );

        if (!mounted || paid != true) return;

        updatedOrder = await _orderService.getOrder(order.id!);
      } else {
        // ================= POINTS PAYMENT =================

        final requiredPoints = (order.totalPrice * 100).round() / 100;

        if (pointsBalance < requiredPoints) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.insufficientPoints)),
          );
          return;
        }

        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: AppColors.background,
            title: Text(AppStrings.confirmPointsPayment),
            content: Text(AppStrings.pointsPaymentMessage(requiredPoints)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(AppStrings.cancel),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(AppStrings.confirm),
              ),
            ],
          ),
        );

        if (!mounted || confirmed != true) return;

        updatedOrder = await _paymentService.payWithPoints(order.id!);
      }

      if (!mounted) return;

      setState(() {
        final index = orders.indexWhere((item) => item.id == updatedOrder.id);

        if (index != -1) {
          orders[index] = updatedOrder;
        }
      });

      if (method == PaymentMethod.points) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.pointsPaymentSuccess)),
        );
      }

      try {
        await auth.refreshUser();
      } catch (error) {
        debugPrint('User refresh error: $error');
      }

      if (mounted) {
        await _loadCatalog();
      }
    } catch (error) {
      debugPrint('Payment error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppStrings.paymentFailed)));
    } finally {
      _openingPayment = false;
    }
  }

  Future<void> openCheckout() async {
    if (!_requireAccount()) return;

    final auth = Get.find<AuthController>();

    try {
      await auth.refreshUser();
    } catch (error) {
      debugPrint('User refresh error: $error');
    }

    if (!mounted) return;

    final result = await Navigator.push<CheckoutResult>(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          cartItems: cartItems,
          onSubmitOrder: _cartService.checkout,
          pointsBalance: auth.currentUser.value?.pointsBalance ?? 0.0,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      orders.insert(0, result.order);
      cartItems.clear();
    });

    Navigator.pop(context);

    await _openOrderPayment(
      result.order,
      selectedMethod: result.selectedMethod,
    );
  }

  @override
  void dispose() {
    _notificationController.stopPolling();

    _favoriteBooks.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      KitabiTypography(builder: _buildWithKitabiTypography);

  Widget _guestAccount() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.isArabic ? 'حسابي' : 'My Account'),
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: AppColors.background,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.surface,
                  child: Icon(
                    Icons.person_outline_rounded,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  AppStrings.isArabic
                      ? 'أهلاً بك في كتابي'
                      : 'Welcome to Kitabi',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  AppStrings.isArabic
                      ? 'سجل دخولك لتستعير الكتب وتحفظ مفضلاتك'
                      : 'Sign in to borrow books and save your favorites.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _openLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textOnDark,
                    ),
                    child: Text(
                      AppStrings.isArabic ? 'تسجيل الدخول' : 'Sign In',
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: Text(
                      AppStrings.isArabic ? 'إنشاء حساب' : 'Create Account',
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      AppStrings.toggleLanguage();
                    });
                  },
                  icon: const Icon(Icons.language),
                  label: Text(AppStrings.isArabic ? 'English' : 'العربية'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    final cartCount = cartItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    final pages = [
      Obx(() {
        final unreadCount = _notificationController.unreadCount.value;

        return HomeScreen(
          books: _catalogBooks,
          recentBooks: _recentBooks,
          categories: _catalogCategories,

          catalogLoading: _catalogLoading,
          catalogFailed: _catalogFailed,
          onRefreshCatalog: _loadCatalog,

          favoriteBookIds: favoriteBookIds,
          cartCount: cartCount,

          unreadNotificationsCount: _isGuest ? 0 : unreadCount,

          onFavoritePressed: toggleFavorite,
          onBookPressed: openBookDetails,
          onCartPressed: openCart,
          onNotificationsPressed: openNotifications,
        );
      }),

      _isGuest
          ? _guestAccount()
          : ProfileScreen(
              onOrdersPressed: openOrders,
              onShelfPressed: openShelf,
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
        body: IndexedStack(index: selectedIndex, children: pages),

        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primary,
          height: 70,

          onDestinationSelected: (index) async {
            setState(() {
              selectedIndex = index;
            });

            if (_isGuest) return;

            if (index == 0) {
              await _notificationController.refreshNotifications();
            }

            if (index == 1) {
              try {
                await Get.find<AuthController>().refreshUser();
              } catch (error) {
                debugPrint('Profile refresh error: $error');
              }
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: AppColors.primary),
              selectedIcon: Icon(Icons.home, color: AppColors.textOnDark),
              label: '',
            ),

            NavigationDestination(
              icon: Icon(Icons.person_outline, color: AppColors.primary),
              selectedIcon: Icon(Icons.person, color: AppColors.textOnDark),
              label: '',
            ),
          ],
        ),
      ),
    );
  }
}
