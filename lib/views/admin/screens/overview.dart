import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/book_model.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/models/user_model.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';
import 'package:library_app/models/admin_user_model.dart';

String getBorrowerName(int? userId) {
  for (final u in store.users) {
    if (u.id == userId) {
      return u.fullName;
    }
  }

  return tr(
    'مستعير غير معروف',
    'Unknown borrower',
  );
}

Widget dashboardScreen() => const _DashboardOverview();

class _DashboardOverview extends StatefulWidget {
  const _DashboardOverview();

  @override
  State<_DashboardOverview> createState() =>
      _DashboardOverviewState();
}

class _DashboardOverviewState
    extends State<_DashboardOverview> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    if (_refreshing) return;

    setState(() => _refreshing = true);

    try {
      await store.loadAdminData();
    } catch (e) {
      if (!mounted) return;

      toast(
        context,
        tr(
          'تعذر تحديث البيانات',
          'Unable to refresh data',
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loans = store.borrowed();

    final borrowed = loans.values.fold<int>(
      0,
      (sum, quantity) => sum + quantity,
    );

    final stock = store.books.fold<int>(
      0,
      (sum, book) => sum + book.quantity,
    );

    final available = store.books.fold<int>(
      0,
      (sum, book) => sum + book.availableQuantity,
    );

    final reserved = store.books.fold<int>(
      0,
      (sum, book) => sum + book.reservedQuantity,
    );

    final latest = [...store.orders]
      ..sort(
        (a, b) => b.orderDate.compareTo(a.orderDate),
      );

    final top = loans.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final cards = [
      if (store.usersLoaded && !store.usersLoadFailed)
  _statCard(
    title: tr('المستخدمون', 'Total users'),
    value: store.users.length,
    icon: Icons.people_outline_rounded,
    color: AppColors.primary,
  ),
      _statCard(
        title: tr('عناوين الكتب', 'Book titles'),
        value: store.books.length,
        icon: Icons.menu_book_rounded,
        color: AppColors.primary,
      ),
      _statCard(
        title: tr('إجمالي النسخ', 'Total copies'),
        value: stock + borrowed,
        icon: Icons.library_books_outlined,
        color: AppColors.primary,
      ),
      _statCard(
        title: tr('النسخ المتاحة', 'Available copies'),
        value: available,
        icon: Icons.check_circle_outline,
        color: AppColors.statusReceived,
      ),
      _statCard(
        title: tr('النسخ المحجوزة', 'Reserved copies'),
        value: reserved,
        icon: Icons.bookmark_border,
        color: AppColors.statusPending,
      ),
      _statCard(
        title: tr('النسخ المستعارة', 'Borrowed copies'),
        value: borrowed,
        icon: Icons.local_shipping_outlined,
        color: AppColors.statusShipped,
      ),
      _statCard(
        title: tr('إجمالي الطلبات', 'Total orders'),
        value: store.orders.length,
        icon: Icons.receipt_long_outlined,
        color: AppColors.primary,
      ),
    ];

    return page([
      // ================= HEADER =================

      Row(
        children: [
          Expanded(
            child: Text(
              tr('نظرة عامة على المكتبة', 'Library overview'),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBurgundy,
              ),
            ),
          ),
          OutlinedButton.icon(
            onPressed: _refreshing ? null : _refresh,
            icon: _refreshing
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh_rounded),
            label: Text(tr('تحديث', 'Refresh')),
          ),
        ],
      ),

      // ================= STATISTICS =================

      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 850
              ? 3
              : constraints.maxWidth >= 440
                  ? 2
                  : 1;

          final width =
              (constraints.maxWidth -
                      (columns - 1) * 16) /
                  columns;

          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final card in cards)
                SizedBox(
                  width: width,
                  child: card,
                ),
            ],
          );
        },
      ),

      // ================= LATEST ORDERS =================

      panel(
        tr('أحدث الطلبات', 'Latest orders'),
        table(
          [
            AppStrings.orderNumber,
            AppStrings.borrowerName,
            AppStrings.orderDate,
            tr('الدفع', 'Payment'),
            AppStrings.orderStatus,
          ],
          [
            for (final order in latest.take(5))
              [
                Text('#${order.id}'),
                Text(
                  order.userName ??
                      getBorrowerName(order.userId),
                ),
                Text(day(order.orderDate)),
                tag(
                  order.paymentStatus == PaymentStatus.paid
                      ? tr('مدفوع', 'Paid')
                      : tr('غير مدفوع', 'Unpaid'),
                  order.paymentStatus == PaymentStatus.paid
                      ? AppColors.statusReceived
                      : AppColors.statusUnpaid,
                ),
                tag(
                  statusName(order.status),
                  statusColor(order.status),
                ),
              ],
          ],
        ),
      ),

      // ================= CHARTS =================

      LayoutBuilder(
        builder: (context, constraints) {
          final statusPanel = panel(
            tr('الطلبات حسب الحالة', 'Orders by status'),
            Column(
              children: [
                for (final status in OrderStatus.values)
                  _statusBar(status),
              ],
            ),
          );

          final booksPanel = panel(
            tr(
              'الأكثر استعارة حالياً',
              'Most borrowed books',
            ),
            top.isEmpty
                ? Text(
                    tr('لا توجد بيانات', 'No data'),
                  )
                : Column(
                    children: [
                      for (final entry in top.take(5))
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              cover(entry.key, 34),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  entry.key.name,
                                  maxLines: 2,
                                  overflow:
                                      TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight:
                                        FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              tag(
                                '${entry.value}',
                                AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          );

          if (constraints.maxWidth < 750) {
            return Column(
              children: [
                statusPanel,
                const SizedBox(height: 16),
                booksPanel,
              ],
            );
          }

          return Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(child: statusPanel),
              const SizedBox(width: 16),
              Expanded(child: booksPanel),
            ],
          );
        },
      ),
    ]);
  }

  // ================= STAT CARD =================

  Widget _statCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBurgundy.withValues(
              alpha: .05,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '$value',
                  style: TextStyle(
                    fontSize: 32,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .10),
              borderRadius:
                  BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  // ================= STATUS BAR =================

  Widget _statusBar(OrderStatus status) {
    final count = store.orders
        .where((order) => order.status == status)
        .length;

    final progress = store.orders.isEmpty
        ? 0.0
        : count / store.orders.length;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(statusName(status)),
              ),
              Text(
                '$count',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(
              begin: 0.0,
              end: progress,
            ),
            duration: const Duration(milliseconds: 650),
            builder: (context, value, child) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 10,
                borderRadius:
                    BorderRadius.circular(8),
                backgroundColor: AppColors.border,
                color: statusColor(status),
              );
            },
          ),
        ],
      ),
    );
  }
}

Widget usersScreen(BuildContext context) {
  return const _UsersScreen();
}

class _UsersScreen extends StatefulWidget {
  const _UsersScreen();

  @override
  State<_UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<_UsersScreen> {
  String query = '';
  String filter = 'all';

  Future<void> _showOrders(AdminUserModel user) async {
    final future = store.loadDashboardOrders();

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(user.fullName),
        content: SizedBox(
          width: 500,
          child: FutureBuilder<void>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  heightFactor: 2,
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Text(tr(
                  'تعذر تحميل الطلبات',
                  'Unable to load orders',
                ));
              }

              final orders = store.orders
                  .where((o) => o.userId == user.id)
                  .toList()
                ..sort((a, b) =>
                    b.orderDate.compareTo(a.orderDate));

              if (orders.isEmpty) {
                return Text(AppStrings.noOrders);
              }

              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final order in orders)
                      ListTile(
                        title: Text(
                          '#${order.id} — ${day(order.orderDate)}',
                        ),
                        subtitle: Text(
                          order.items.map((item) =>
                            '${item.book.name} × ${item.quantity}'
                          ).join('\n'),
                        ),
                        trailing: tag(
                          statusName(order.status),
                          statusColor(order.status),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final borrowers = store.users
            .where((u) => !u.isAdmin).length;

        final owners = store.users
            .where((u) => u.isAdmin).length;

        final filtered = store.users.where((user) {
          final q = query.trim().toLowerCase();

          final matchesSearch =
              user.fullName.toLowerCase().contains(q) ||
              user.mobile.contains(q);

          final matchesRole =
              filter == 'all' ||
              (filter == 'owner' && user.isAdmin) ||
              (filter == 'borrower' && !user.isAdmin);

          return matchesSearch && matchesRole;
        }).toList();

        return page([
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('إدارة المستخدمين', 'Users Management'),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBurgundy,
                  ),
                ),
              ),

              OutlinedButton.icon(
                onPressed: store.usersLoading
                    ? null
                    : () => store.loadUsers(),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(tr('تحديث', 'Refresh')),
              ),
            ],
          ),

          if (store.usersLoading)
            const LinearProgressIndicator(),

          if (store.usersLoadFailed)
            Text(
              tr(
                'تعذر تحميل المستخدمين، حاولي التحديث',
                'Unable to load users. Try refreshing.',
              ),
              style: const TextStyle(
                color: AppColors.statusUnpaid,
              ),
            ),

          if (store.usersLoaded)
            LayoutBuilder(
              builder: (context, constraints) {
                final columns =
                    constraints.maxWidth >= 700 ? 3 : 1;

                final width =
                    (constraints.maxWidth -
                        (columns - 1) * 16) / columns;

                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: width,
                      child: _userStat(
                        tr('إجمالي المستخدمين', 'Total users'),
                        store.users.length,
                        Icons.groups_rounded,
                      ),
                    ),

                    SizedBox(
                      width: width,
                      child: _userStat(
                        tr('المستعيرون', 'Borrowers'),
                        borrowers,
                        Icons.person_outline_rounded,
                      ),
                    ),

                    SizedBox(
                      width: width,
                      child: _userStat(
                        tr('أصحاب المكتبة', 'Owners'),
                        owners,
                        Icons.admin_panel_settings_outlined,
                      ),
                    ),
                  ],
                );
              },
            ),

          TextField(
            onChanged: (value) {
              setState(() => query = value);
            },
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: tr(
                'البحث بالاسم أو رقم الهاتف',
                'Search by name or phone',
              ),
            ),
          ),

          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _filterChip('all', AppStrings.all),
              _filterChip(
                'borrower',
                tr('المستعيرون', 'Borrowers'),
              ),
              _filterChip(
                'owner',
                tr('أصحاب المكتبة', 'Owners'),
              ),
            ],
          ),

          if (store.usersLoaded)
            panel(
              tr('المستخدمون المسجلون', 'Registered users'),

              table(
                [
                  AppStrings.fullName,
                  AppStrings.phoneNumber,
                  tr('الدور', 'Role'),
                  tr('النقاط', 'Points'),
                  tr('تاريخ التسجيل', 'Joined'),
                  AppStrings.orders,
                ],

                [
                  for (final user in filtered)
                    [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircleAvatar(
                            radius: 19,
                            backgroundColor: AppColors.background,
                            child: Icon(
                              Icons.person_outline_rounded,
                              color: AppColors.primary,
                            ),
                          ),

                          const SizedBox(width: 10),

                          Text(
                            user.fullName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      Text(
                        user.mobile,
                        textDirection: TextDirection.ltr,
                      ),

                      tag(
                        user.isAdmin
                            ? tr('أدمن', 'Owner')
                            : tr('مستعير', 'Borrower'),
                        user.isAdmin
                            ? AppColors.primary
                            : AppColors.statusReceived,
                      ),

                      Text(
                        user.pointsBalance
                            .toStringAsFixed(4)
                            .replaceFirst(
                              RegExp(r'\.?0+$'),
                              '',
                            ),
                      ),

                      Text(
                        user.createdAt == null
                            ? '—'
                            : day(user.createdAt!),
                      ),

                      TextButton(
                        onPressed: user.ordersCount == 0
                            ? null
                            : () => _showOrders(user),
                        child: Text(
                          '${AppStrings.viewAll} '
                          '(${user.ordersCount})',
                        ),
                      ),
                    ],
                ],
              ),
            ),
        ]);
      },
    );
  }

  Widget _filterChip(String value, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: filter == value,
      onSelected: (_) {
        setState(() => filter = value);
      },
    );
  }

  Widget _userStat(
    String title,
    int count,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  '$count',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            icon,
            size: 32,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

Widget inventoryScreen(BuildContext context) {
  return const _InventoryScreen();
}

class _InventoryScreen extends StatefulWidget {
  const _InventoryScreen();

  @override
  State<_InventoryScreen> createState() =>
      _InventoryScreenState();
}

class _InventoryScreenState
    extends State<_InventoryScreen> {
  String search = '';
  int selectedFilter = 0;

  bool _refreshing = false;
  final Set<int> _busyIds = {};

  // ================= REFRESH =================

  Future<void> _refresh() async {
    if (_refreshing || _busyIds.isNotEmpty) return;

    setState(() => _refreshing = true);

    try {
      await store.loadCatalog();
    } catch (e) {
      if (!mounted) return;

      toast(
        context,
        tr('تعذر تحديث المخزون', 'Unable to refresh inventory'),
      );
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  // ================= UPDATE QUANTITY =================

  Future<void> _updateQuantity(
    BookModel book,
    int quantity,
  ) async {
    if (_refreshing || _busyIds.contains(book.id)) {
      return;
    }

    if (quantity < book.reservedQuantity ||
        quantity > 1000000) {
      toast(
        context,
        tr(
          'الكمية غير صالحة أو أقل من النسخ المحجوزة',
          'Invalid quantity or below reserved copies',
        ),
      );
      return;
    }

    if (quantity == book.quantity) return;

    setState(() => _busyIds.add(book.id));

    try {
      await store.updateQuantity(book, quantity);

      if (!mounted) return;

      toast(
        context,
        tr(
          'تم تحديث المخزون بنجاح',
          'Inventory updated successfully',
        ),
      );
    } catch (e) {
      debugPrint('Inventory update error: $e');

      if (!mounted) return;

      toast(
        context,
        tr(
          'تعذر تحديث الكمية',
          'Unable to update quantity',
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(book.id));
      }
    }
  }

  // ================= EDIT DIALOG =================

  Future<void> _editQuantity(BookModel book) async {
    final field = Field(
      tr('الكمية في المخزون', 'Stock quantity'),
      '${book.quantity}',
      type: int,
      min: book.reservedQuantity,
    );

    final confirmed = await editDialog(
      context,
      book.name,
      [field],
    );

    if (!mounted || !confirmed) return;

    final quantity = int.tryParse(field.value.trim());

    if (quantity == null) return;

    await _updateQuantity(book, quantity);
  }

  // ================= SCREEN =================

  @override
  Widget build(BuildContext context) {
    final allBooks = store.books;

    final available = allBooks.fold<int>(
      0,
      (sum, book) => sum + book.availableQuantity,
    );

    final reserved = allBooks.fold<int>(
      0,
      (sum, book) => sum + book.reservedQuantity,
    );

    final low = allBooks.where(
      (book) =>
          book.isAvailable &&
          book.availableQuantity <= Store.lowStock,
    ).length;

    final out = allBooks.where(
      (book) => !book.isAvailable,
    ).length;

    final query = search.trim().toLowerCase();

    final filtered = allBooks.where((book) {
      final matchesSearch =
          book.name.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);

      if (!matchesSearch) return false;

      switch (selectedFilter) {
        case 1:
          return book.isAvailable;
        case 2:
          return book.isAvailable &&
              book.availableQuantity <= Store.lowStock;
        case 3:
          return !book.isAvailable;
        default:
          return true;
      }
    }).toList()
      ..sort(
        (a, b) => a.availableQuantity.compareTo(
          b.availableQuantity,
        ),
      );

    final cards = [
      _stockCard(
        title: tr('النسخ المتوفرة', 'Available copies'),
        value: available,
        icon: Icons.check_circle_outline,
        color: AppColors.statusReceived,
      ),
      _stockCard(
        title: tr('النسخ المحجوزة', 'Reserved copies'),
        value: reserved,
        icon: Icons.bookmark_border,
        color: AppColors.statusPending,
      ),
      _stockCard(
        title: tr('عناوين قاربت على النفاد', 'Low stock titles'),
        value: low,
        icon: Icons.warning_amber_rounded,
        color: AppColors.statusPending,
      ),
      _stockCard(
        title: tr('عناوين غير متوفرة', 'Out of stock titles'),
        value: out,
        icon: Icons.inventory_2_outlined,
        color: AppColors.statusUnpaid,
      ),
    ];

    final filters = [
      tr('الكل', 'All'),
      tr('متوفر', 'Available'),
      tr('مخزون منخفض', 'Low stock'),
      tr('غير متوفر', 'Out of stock'),
    ];

    return page([
      // ================= HEADER =================

      Row(
        children: [
          Expanded(
            child: Text(
              tr('إدارة المخزون', 'Inventory management'),
              style: const TextStyle(
                color: AppColors.darkBurgundy,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          OutlinedButton.icon(
            onPressed:
                _refreshing || _busyIds.isNotEmpty
                    ? null
                    : _refresh,
            icon: _refreshing
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh_rounded),
            label: Text(tr('تحديث', 'Refresh')),
          ),
        ],
      ),

      // ================= STATISTICS =================

      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 900
              ? 4
              : constraints.maxWidth >= 460
                  ? 2
                  : 1;

          final width =
              (constraints.maxWidth -
                      (columns - 1) * 14) /
                  columns;

          return Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final card in cards)
                SizedBox(
                  width: width,
                  child: card,
                ),
            ],
          );
        },
      ),

      // ================= STOCK ALERT =================

      if (low + out > 0)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.statusPending
                .withValues(alpha: .09),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.statusPending
                  .withValues(alpha: .35),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.statusPending,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tr(
                    '$low عناوين قاربت على النفاد و$out غير متوفرة',
                    '$low titles low on stock and $out out of stock',
                  ),
                ),
              ),
            ],
          ),
        ),

      // ================= SEARCH =================

      TextField(
        onChanged: (value) {
          setState(() => search = value);
        },
        decoration: InputDecoration(
          hintText: tr(
            'ابحث عن كتاب أو مؤلف',
            'Search by book or author',
          ),
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
        ),
      ),

      // ================= FILTERS =================

      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (int i = 0; i < filters.length; i++)
            ChoiceChip(
              label: Text(filters[i]),
              selected: selectedFilter == i,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              checkmarkColor: AppColors.textOnDark,
              labelStyle: TextStyle(
                color: selectedFilter == i
                    ? AppColors.textOnDark
                    : AppColors.textPrimary,
              ),
              onSelected: (_) {
                setState(() => selectedFilter = i);
              },
            ),
        ],
      ),

      // ================= INVENTORY TABLE =================

      panel(
        tr('مخزون الكتب', 'Book inventory'),
        table(
          [
            AppStrings.bookTitle,
            tr('المخزون', 'In stock'),
            tr('المحجوزة', 'Reserved'),
            tr('المتوفرة', 'Available'),
            tr('الحالة', 'Status'),
            tr('الإجراءات', 'Actions'),
          ],
          [
            for (final book in filtered)
              [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    cover(book, 40),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 180,
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.name,
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            book.author,
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color:
                                  AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Text(
                  '${book.quantity}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  '${book.reservedQuantity}',
                  style: const TextStyle(
                    color: AppColors.statusPending,
                  ),
                ),

                Text(
                  '${book.availableQuantity}',
                  style: const TextStyle(
                    color: AppColors.statusReceived,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                stockTag(book),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: tr('إنقاص', 'Decrease'),
                      onPressed: _refreshing ||
                              _busyIds.contains(book.id) ||
                              book.quantity <=
                                  book.reservedQuantity
                          ? null
                          : () => _updateQuantity(
                                book,
                                book.quantity - 1,
                              ),
                      icon: const Icon(
                        Icons.remove_circle_outline,
                      ),
                      color: AppColors.primary,
                    ),

                    IconButton(
                      tooltip: tr('زيادة', 'Increase'),
                      onPressed: _refreshing ||
                              _busyIds.contains(book.id) ||
                              book.quantity >= 1000000
                          ? null
                          : () => _updateQuantity(
                                book,
                                book.quantity + 1,
                              ),
                      icon: const Icon(
                        Icons.add_circle_outline,
                      ),
                      color: AppColors.primary,
                    ),

                    IconButton(
                      tooltip: AppStrings.edit,
                      onPressed: _refreshing ||
                              _busyIds.contains(book.id)
                          ? null
                          : () => _editQuantity(book),
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 20,
                      ),
                    ),

                    if (_busyIds.contains(book.id))
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                  ],
                ),
              ],
          ],
        ),
      ),
    ]);
  }

  // ================= STATISTICS CARD =================

  Widget _stockCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBurgundy
                .withValues(alpha: .05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$value',
                  style: TextStyle(
                    color: color,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}