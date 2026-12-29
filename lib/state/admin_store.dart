import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:library_app/core/network/api_service.dart';

import 'package:library_app/services/catalog_service.dart';
import 'package:library_app/services/order_service.dart';

import 'package:library_app/models/book_model.dart';
import 'package:library_app/models/category_model.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/models/user_model.dart';

class Store extends ChangeNotifier {
  static const int lowStock = 5;

  final List<BookModel> books = [];

  final List<CategoryModel> categories = [];

  final List<UserModel> users = [];

  final List<OrderModel> orders = [];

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

  Future<OrdersPage> loadOrdersPage({int page = 1}) async {
    final orderService = OrderService(Get.find<ApiService>());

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

        quantities[id] = (quantities[id] ?? 0) + i.quantity;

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
}

final store = Store();
