import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/core/network/api_service.dart';
import 'package:library_app/services/catalog_service.dart';

import 'package:library_app/models/book_model.dart';
import 'package:library_app/models/category_model.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/models/user_model.dart';

class Store extends ChangeNotifier {
  static const int lowStock = 5;

  // ================= DATA =================

  final List<BookModel> books = [];

  final List<CategoryModel> categories = [];

  final List<UserModel> users = [];

  final List<OrderModel> orders = [];

  // ================= TRANSLATION =================

  String _tr(String ar, String en) {
    return AppStrings.isArabic ? ar : en;
  }

  // ================= LOAD CATALOG FROM API =================

  Future<void> loadCatalog() async {
    final catalogService = CatalogService(
      Get.find<ApiService>(),
    );

    final loadedCategories =
        await catalogService.getCategories();

    final loadedBooks =
        await catalogService.getBooks();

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

  // ================= UPDATE UI =================

  void update([VoidCallback? change]) {
    change?.call();
    notifyListeners();
  }

  // ================= GENERATE ID =================

  int nextId(Iterable<int> ids) {
    return ids.fold<int>(0, max) + 1;
  }

  // ================= FIND USER =================

  UserModel? user(int? id) {
    for (final u in users) {
      if (u.id == id) {
        return u;
      }
    }

    return null;
  }

  // ================= FIND BOOK =================

  BookModel? findBook(int id) {
    for (final b in books) {
      if (b.id == id) {
        return b;
      }
    }

    return null;
  }

  // ================= UPDATE BOOK QUANTITY =================

  BookModel _withQuantity(
    BookModel book,
    int quantity,
  ) {
    return BookModel(
      id: book.id,
      name: book.name,
      author: book.author,
      category: book.category,
      quantity: quantity,
      pages: book.pages,
      price: book.price,
      descriptionAr: book.descriptionAr,
      descriptionEn: book.descriptionEn,
      image: book.image,
    );
  }

  // ================= BORROWED BOOKS =================

  Map<BookModel, int> borrowed([
    Iterable<OrderModel>? from,
  ]) {
    final quantities = <int, int>{};

    final snapshots = <int, BookModel>{};

    for (final o in from ?? orders) {
      if (o.status != OrderStatus.sent &&
          o.status != OrderStatus.received) {
        continue;
      }

      for (final i in o.items) {
        if (i.isReturned) continue;

        final id = i.book.id;

        quantities[id] =
            (quantities[id] ?? 0) + i.quantity;

        snapshots[id] = i.book;
      }
    }

    return {
      for (final e in quantities.entries)
        (findBook(e.key) ?? snapshots[e.key]!): e.value,
    };
  }

  // ================= DELETE BOOK =================

  bool deleteBook(BookModel b) {
    final usedInOrders = orders.any(
      (o) => o.items.any(
        (i) => i.book.id == b.id,
      ),
    );

    if (usedInOrders) {
      return false;
    }

    update(() {
      books.removeWhere(
        (book) => book.id == b.id,
      );
    });

    return true;
  }

  // ================= DELETE CATEGORY =================

  bool deleteCategory(CategoryModel c) {
    final hasBooks = books.any(
      (b) => b.categoryId == c.id,
    );

    if (hasBooks) {
      return false;
    }

    update(() {
      categories.removeWhere(
        (category) => category.id == c.id,
      );
    });

    return true;
  }

  // ================= CHANGE ORDER STATUS =================

  String? setStatus(
    OrderModel order,
    OrderStatus status,
  ) {
    final index = orders.indexWhere(
      (o) => o.id == order.id,
    );

    if (index == -1) {
      return _tr(
        'الطلب غير موجود',
        'Order not found',
      );
    }

    final current = orders[index];

    if (current.status == status) {
      return null;
    }

    if (current.status != OrderStatus.preparing) {
      return _tr(
        'لا يمكن تغيير حالة هذا الطلب',
        'Cannot change this order status',
      );
    }

    if (status != OrderStatus.sent &&
        status != OrderStatus.cancelled) {
      return _tr(
        'حالة الطلب غير مسموحة',
        'Invalid order status',
      );
    }

    final needed = <int, int>{};

    if (status == OrderStatus.sent) {
      if (!current.canBeSent) {
        return _tr(
          'يجب دفع قيمة الطلب أولاً',
          'The order must be paid first',
        );
      }

      for (final i in current.items) {
        final id = i.book.id;

        needed[id] =
            (needed[id] ?? 0) + i.quantity;
      }

      for (final e in needed.entries) {
        final book = findBook(e.key);

        if (book == null ||
            book.quantity < e.value) {
          return AppStrings.insufficientQuantity;
        }
      }
    }

    update(() {
      if (status == OrderStatus.sent) {
        for (final e in needed.entries) {
          final bookIndex = books.indexWhere(
            (b) => b.id == e.key,
          );

          final book = books[bookIndex];

          books[bookIndex] = _withQuantity(
            book,
            book.quantity - e.value,
          );
        }
      }

      orders[index] = OrderModel(
        id: current.id,
        userId: current.userId,
        items: current.items,
        orderDate: current.orderDate,
        location: current.location,
        paymentMethod: current.paymentMethod,
        status: status,
        paymentStatus: current.paymentStatus,
      );
    });

    return null;
  }
}

// ================= GLOBAL STORE =================

final store = Store();