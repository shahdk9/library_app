import 'dart:math';
import '../app.dart';
import '../data/mock_data.dart';

/// Single data layer: replace these in-memory methods with Laravel API calls.
class Store extends ChangeNotifier {
  static const lowStock = 5;
  final books = [...MockData.books];
  final categories = [...MockData.categories];
  final users = const [
    UserModel(id: 1, fullName: 'صاحب المكتبة', mobile: '0900000000', role: UserRole.owner),
    UserModel(id: 2, fullName: 'سارة أحمد', mobile: '0911111111', role: UserRole.borrower),
    UserModel(id: 3, fullName: 'محمد علي', mobile: '0922222222', role: UserRole.borrower),
    UserModel(id: 4, fullName: 'ليلى حسن', mobile: '0933333333', role: UserRole.borrower),
  ];
  late final List<OrderModel> orders = [
    _seed(1006, 2, 0, {0: 1, 5: 1}),
    _seed(1005, 3, 1, {4: 2}),
    _seed(1004, 4, 4, {1: 1}, OrderStatus.pending, Approval.accepted),
    _seed(1003, 2, 9, {0: 2, 2: 1}, OrderStatus.shipped),
    _seed(1002, 3, 18, {3: 1}, OrderStatus.received),
    _seed(1001, 4, 35, {0: 1, 4: 1}, OrderStatus.received),
  ];

  OrderModel _seed(int id, int user, int ago, Map<int, int> items, [OrderStatus? status, Approval? approval]) {
    final date = DateTime.now().subtract(Duration(days: ago));
    final o = OrderModel(
      id: id,
      userId: user,
      orderDate: date,
      location: 'دمشق',
      paymentMethod: id.isEven ? PaymentMethod.cashOnDelivery : PaymentMethod.card,
      status: status ?? OrderStatus.pending,
      paymentStatus: status == OrderStatus.received ? PaymentStatus.paid : PaymentStatus.unpaid,
      items: [
        for (final (i, e) in items.entries.indexed)
          OrderItemModel(book: MockData.books[e.key], quantity: e.value, dueDate: date.add(Duration(days: 14 + i * 7))),
      ],
    );
    o.stockDeducted = status == OrderStatus.shipped || status == OrderStatus.received;
    o.approval = o.stockDeducted ? Approval.accepted : approval ?? Approval.waiting;
    return o;
  }

  void update([VoidCallback? change]) {
    change?.call();
    notifyListeners();
  }

  int nextId(Iterable<int> ids) => ids.fold(0, max) + 1;
  UserModel user(int id) => users.firstWhere((u) => u.id == id);

  /// Copies currently out on loan, per book.
  Map<BookModel, int> borrowed([Iterable<OrderModel>? from]) {
    final result = <BookModel, int>{};
    for (final o in (from ?? orders).where((o) => o.stockDeducted)) {
      for (final i in o.items.where((i) => !i.isReturned)) {
        result[i.book] = (result[i.book] ?? 0) + i.quantity;
      }
    }
    return result;
  }

  bool deleteBook(BookModel b) {
    if (orders.any((o) => o.approval != Approval.rejected && o.items.any((i) => i.book == b))) return false;
    update(() => books.remove(b));
    return true;
  }

  bool deleteCategory(CategoryModel c) {
    if (books.any((b) => b.categoryId == c.id)) return false;
    update(() => categories.remove(c));
    return true;
  }

  /// Returns an error message, or null on success. Stock is deducted only once.
  String? setStatus(OrderModel o, OrderStatus status) {
    if (o.approval != Approval.accepted) return tr('يجب قبول الطلب أولاً', 'Accept the order first');
    if (status != OrderStatus.pending && !o.stockDeducted) {
      final need = <BookModel, int>{};
      for (final i in o.items) {
        need[i.book] = (need[i.book] ?? 0) + i.quantity;
      }
      if (need.entries.any((e) => e.key.quantity < e.value)) return AppStrings.insufficientQuantity;
      need.forEach((book, q) => book.quantity -= q);
      o.stockDeducted = true;
    }
    update(() => o.status = status);
    return null;
  }
}

final store = Store();
