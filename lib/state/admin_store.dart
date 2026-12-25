import 'dart:math';
import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/data/mock_data.dart';
import 'package:library_app/models/book_model.dart';
import 'package:library_app/models/category_model.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/models/order_item_model.dart';
import 'package:library_app/models/user_model.dart';

class Store extends ChangeNotifier {
  static const int lowStock = 5;

  final List<BookModel> books = [
    ...MockData.books,
  ];

  final List<CategoryModel> categories = [
    ...MockData.categories,
  ];

  final List<UserModel> users = const [
    UserModel(
      id: 1,
      fullName: 'صاحب المكتبة',
      mobile: '0900000000',
      role: UserRole.admin,
    ),
    UserModel(
      id: 2,
      fullName: 'سارة أحمد',
      mobile: '0911111111',
      role: UserRole.borrower,
    ),
    UserModel(
      id: 3,
      fullName: 'محمد علي',
      mobile: '0922222222',
      role: UserRole.borrower,
    ),
    UserModel(
      id: 4,
      fullName: 'ليلى حسن',
      mobile: '0933333333',
      role: UserRole.borrower,
    ),
  ];

  late final List<OrderModel> orders = [
    _seed(
      1006,
      2,
      0,
      {0: 1, 5: 1},
    ),
    _seed(
      1005,
      3,
      1,
      {4: 2},
    ),
    _seed(
      1004,
      4,
      4,
      {1: 1},
      status: OrderStatus.preparing,
      paymentStatus: PaymentStatus.paid,
    ),
    _seed(
      1003,
      2,
      9,
      {0: 2, 2: 1},
      status: OrderStatus.sent,
      paymentStatus: PaymentStatus.paid,
    ),
    _seed(
      1002,
      3,
      18,
      {3: 1},
      status: OrderStatus.received,
      paymentStatus: PaymentStatus.paid,
    ),
    _seed(
      1001,
      4,
      35,
      {0: 1, 4: 1},
      status: OrderStatus.received,
      paymentStatus: PaymentStatus.paid,
    ),
  ];

  String _tr(String ar, String en) {
    return AppStrings.isArabic ? ar : en;
  }

  OrderModel _seed(
    int id,
    int userId,
    int ago,
    Map<int, int> items, {
    OrderStatus status = OrderStatus.preparing,
    PaymentStatus paymentStatus = PaymentStatus.unpaid,
  }) {
    final date = DateTime.now().subtract(
      Duration(days: ago),
    );

    return OrderModel(
      id: id,
      userId: userId,
      orderDate: date,
      location: 'دمشق',
      paymentMethod: PaymentMethod.card,
      status: status,
      paymentStatus: paymentStatus,
      items: [
        for (final (i, e) in items.entries.indexed)
          OrderItemModel(
            book: MockData.books[e.key],
            quantity: e.value,
            unitPrice: MockData.books[e.key].price,
            dueDate: date.add(
              Duration(days: 14 + i * 7),
            ),
          ),
      ],
    );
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

final store = Store();