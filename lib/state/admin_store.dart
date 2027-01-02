import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:library_app/core/network/api_service.dart';

import 'package:library_app/services/catalog_service.dart';
import 'package:library_app/services/order_service.dart';
import 'package:library_app/services/admin_book_service.dart';
import 'package:library_app/models/book_model.dart';
import 'package:library_app/models/category_model.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/models/user_model.dart';
import 'package:library_app/models/admin_user_model.dart';
import 'package:library_app/services/admin_user_service.dart';

class Store extends ChangeNotifier {
  static const int lowStock = 5;

  final List<BookModel> books = [];

  final List<CategoryModel> categories = [];

  final List<AdminUserModel> users = [];

bool usersLoading = false;
bool usersLoaded = false;
bool usersLoadFailed = false;
  final List<OrderModel> orders = [];

  Future<void> updateQuantity(
  BookModel book,
  int quantity,
) async {
  if (quantity < book.reservedQuantity) {
    throw StateError('Quantity is below reserved copies');
  }

  final service = AdminBookService(
    Get.find<ApiService>(),
  );

  final updatedBook = await service.updateQuantity(
    id: book.id,
    quantity: quantity,
  );

  final index = books.indexWhere(
    (b) => b.id == book.id,
  );

  if (index != -1) {
    books[index] = updatedBook;
  }

  notifyListeners();
}

  Future<void> loadCatalog() async {
    final catalogService = CatalogService(Get.find<ApiService>());

    final loadedCategories = await catalogService.getCategories();

    final loadedBooks = await catalogService.getBooks();

    categories
      ..clear()
      ..addAll(loadedCategories);

    books
      ..clear()
      ..addAll(loadedBooks);

    debugPrint('Admin categories: ${categories.length}');
    debugPrint('Admin books: ${books.length}');

    notifyListeners();
  }
  Future<void> loadDashboardOrders() async {
  final orderService = OrderService(
    Get.find<ApiService>(),
  );

  final loadedOrders = await orderService.getOrders();

  orders
    ..clear()
    ..addAll(loadedOrders);

  notifyListeners();
}

Future<void> loadAdminData() async {
  await loadCatalog();
  await loadDashboardOrders();
  await loadUsers();
}

 Future<OrdersPage> loadOrdersPage({
  int page = 1,
  int? orderId,
}) async {
  final orderService = OrderService(
    Get.find<ApiService>(),
  );

  if (orderId != null) {
    return OrdersPage(
      orders: [await orderService.getOrder(orderId)],
      currentPage: 1,
      lastPage: 1,
    );
  }

  return await orderService.getOrdersPage(page: page);
}

  void update([VoidCallback? change]) {
    change?.call();
    notifyListeners();
  }

  int nextId(Iterable<int> ids) {
    return ids.fold<int>(0, max) + 1;
  }

  UserModel? user(int? id) {
    for (final u in users) {
      if (u.id == id) {
        return u;
      }
    }

    return null;
  }

  BookModel? findBook(int id) {
    for (final b in books) {
      if (b.id == id) {
        return b;
      }
    }

    return null;
  }

  Map<BookModel, int> borrowed([Iterable<OrderModel>? from]) {
    final quantities = <int, int>{};

    final snapshots = <int, BookModel>{};

    for (final o in from ?? orders) {
      if (o.status != OrderStatus.sent && o.status != OrderStatus.received) {
        continue;
      }

      for (final i in o.items) {
        if (i.isReturned) continue;

        final id = i.book.id;

        quantities[id] =
    (quantities[id] ?? 0) + i.remainingQuantity;

        snapshots[id] = i.book;
      }
    }

    return {
      for (final e in quantities.entries)
        (findBook(e.key) ?? snapshots[e.key]!): e.value,
    };
  }

  bool deleteBook(BookModel b) {
    final usedInOrders = orders.any(
      (o) => o.items.any((i) => i.book.id == b.id),
    );

    if (usedInOrders) {
      return false;
    }

    update(() {
      books.removeWhere((book) => book.id == b.id);
    });

    return true;
  }

  bool deleteCategory(CategoryModel c) {
    final hasBooks = books.any((b) => b.categoryId == c.id);

    if (hasBooks) {
      return false;
    }

    update(() {
      categories.removeWhere((category) => category.id == c.id);
    });

    return true;
  }
  Future<OrderModel> returnBook({
  required OrderModel order,
  required int itemId,
  required int quantity,
}) async {
  final orderId = order.id;

  if (orderId == null ||
      order.status != OrderStatus.received) {
    throw StateError('Order cannot be returned');
  }

  final service = OrderService(
    Get.find<ApiService>(),
  );

  final updatedItem = await service.returnBook(
    orderId: orderId,
    itemId: itemId,
    quantity: quantity,
  );

  final updatedOrder = OrderModel(
    id: order.id,
    userId: order.userId,
    userName: order.userName,
    userMobile: order.userMobile,
    items: order.items.map((item) {
      return item.id == itemId ? updatedItem : item;
    }).toList(),
    orderDate: order.orderDate,
    location: order.location,
    paymentMethod: order.paymentMethod,
    paymentStatus: order.paymentStatus,
    status: order.status,
  );

  final orderIndex = orders.indexWhere(
    (o) => o.id == orderId,
  );

  if (orderIndex != -1) {
    orders[orderIndex] = updatedOrder;
  } else {
    orders.add(updatedOrder);
  }

  final bookIndex = books.indexWhere(
    (b) => b.id == updatedItem.book.id,
  );

  if (bookIndex != -1) {
    books[bookIndex] = updatedItem.book;
  }

  notifyListeners();

  return updatedOrder;
}

  Future<OrderModel> setStatus(OrderModel order, OrderStatus status) async {
    final orderId = order.id;

    if (orderId == null) {
      throw StateError('Order ID is missing');
    }

    final orderService = OrderService(Get.find<ApiService>());

    final updatedOrder = await orderService.updateOrderStatus(
      orderId: orderId,
      status: status,
    );

    final index = orders.indexWhere((o) => o.id == orderId);

    if (index != -1) {
      orders[index] = updatedOrder;
    }

    notifyListeners();

    return updatedOrder;
  }

  Future<void> loadUsers() async {
  if (usersLoading) return;

  usersLoading = true;
  usersLoadFailed = false;
  notifyListeners();

  try {
    final service = AdminUserService(
      Get.find<ApiService>(),
    );

    final loadedUsers = await service.getUsers();

    users
      ..clear()
      ..addAll(loadedUsers);

    usersLoaded = true;

    debugPrint('Admin users: ${users.length}');

  } catch (error) {
    usersLoadFailed = true;
    debugPrint('Admin users error: $error');

  } finally {
    usersLoading = false;
    notifyListeners();
  }
}
}

final store = Store();
