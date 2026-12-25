import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/book_model.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/models/user_model.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';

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

Widget dashboardScreen() {
  final loans = store.borrowed();

  final out = loans.values.fold<int>(
    0,
    (a, b) => a + b,
  );

  final stock = store.books.fold<int>(
    0,
    (a, b) => a + b.quantity,
  );

  final top = loans.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final latest = [...store.orders]
    ..sort(
      (a, b) => b.orderDate.compareTo(a.orderDate),
    );

  return page([
    stats({
      AppStrings.totalBooks: stock + out,

      AppStrings.availableBooks: stock,

      AppStrings.borrowedBooksCount: out,

      AppStrings.totalOrders: store.orders.length,

      tr('الطلبات قيد التحضير', 'Preparing orders'):
          store.orders.where(
            (OrderModel o) =>
                o.status == OrderStatus.preparing,
          ).length,

      tr('المستخدمون', 'Users'): store.users.length,
    }),

    panel(
      tr('أحدث الطلبات', 'Latest orders'),

      table(
        [
          AppStrings.orderNumber,
          AppStrings.borrowerName,
          AppStrings.orderDate,
          AppStrings.orderStatus,
        ],
        [
          for (final o in latest.take(5))
            [
              Text('#${o.id}'),

              Text(getBorrowerName(o.userId)),

              Text(day(o.orderDate)),

              tag(
                statusName(o.status),
                statusColor(o.status),
              ),
            ],
        ],
      ),
    ),

    panel(
      tr('الأكثر استعارة حالياً', 'Most currently borrowed'),

      bars({
        for (final e in top.take(5))
          e.key.name: e.value,
      }),
    ),

    panel(
      tr('الطلبات حسب الحالة', 'Orders by status'),

      bars({
        for (final s in OrderStatus.values)
          statusName(s): store.orders.where(
            (OrderModel o) => o.status == s,
          ).length,
      }),
    ),
  ]);
}

Widget usersScreen(BuildContext context) {
  return page([
    panel(
      tr('المستخدمون', 'Users'),

      table(
        [
          AppStrings.fullName,
          AppStrings.phoneNumber,
          tr('الدور', 'Role'),
          AppStrings.orders,
        ],
        [
          for (final u in store.users)
            [
              Text(u.fullName),

              Text(u.mobile),

              Text(
                u.role == UserRole.admin
                    ? tr('صاحب المكتبة', 'Owner')
                    : tr('مستعير', 'Borrower'),
              ),

              TextButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => SimpleDialog(
                      title: Text(u.fullName),
                      children: [
                        if (!store.orders.any(
                          (OrderModel o) =>
                              o.userId == u.id,
                        ))
                          ListTile(
                            title: Text(AppStrings.noOrders),
                          ),

                        for (final o in store.orders.where(
                          (OrderModel o) =>
                              o.userId == u.id,
                        ))
                          ListTile(
                            title: Text(
                              '#${o.id} — ${day(o.orderDate)}',
                            ),

                            subtitle: Text(
                              o.items.map(
                                (i) =>
                                    '${i.book.name} × ${i.quantity}',
                              ).join('\n'),
                            ),

                            trailing: tag(
                              statusName(o.status),
                              statusColor(o.status),
                            ),
                          ),
                      ],
                    ),
                  );
                },

                child: Text(
                  '${AppStrings.viewAll} '
                  '(${store.orders.where(
                    (OrderModel o) => o.userId == u.id,
                  ).length})',
                ),
              ),
            ],
        ],
      ),
    ),
  ]);
}

void updateBookQuantity(
  BookModel book,
  int quantity,
) {
  if (quantity < 0) return;

  final index = store.books.indexWhere(
    (b) => b.id == book.id,
  );

  if (index == -1) return;

  final currentBook = store.books[index];

  final updatedBook = BookModel(
    id: currentBook.id,
    name: currentBook.name,
    author: currentBook.author,
    category: currentBook.category,
    quantity: quantity,
    pages: currentBook.pages,
    price: currentBook.price,
    descriptionAr: currentBook.descriptionAr,
    descriptionEn: currentBook.descriptionEn,
    image: currentBook.image,
  );

  store.update(() {
    store.books[index] = updatedBook;
  });
}

Widget inventoryScreen(BuildContext context) {
  final sorted = [...store.books]
    ..sort(
      (a, b) => a.quantity.compareTo(b.quantity),
    );

  final low = sorted.where(
    (b) =>
        b.isAvailable &&
        b.quantity <= Store.lowStock,
  ).length;

  final none = sorted.where(
    (b) => !b.isAvailable,
  ).length;

  return page([
    if (low + none > 0)
      Card(
        child: ListTile(
          leading: const Icon(
            Icons.warning_amber,
            color: AppColors.statusPending,
          ),

          title: Text(
            tr(
              'تنبيه: $low كتب قاربت على النفاد، '
              'و$none غير متوفرة',
              'Alert: $low low on stock, '
              '$none out of stock',
            ),
          ),
        ),
      ),

    panel(
      tr('المخزون', 'Inventory'),

      table(
        [
          AppStrings.bookTitle,
          AppStrings.availableQuantity,
          tr('الحالة', 'Status'),
          AppStrings.edit,
        ],
        [
          for (final b in sorted)
            [
              Text(b.name),

              Text('${b.quantity}'),

              stockTag(b),

              Row(
                children: [
                  IconButton(
                    onPressed: b.isAvailable
                        ? () => updateBookQuantity(
                              b,
                              b.quantity - 1,
                            )
                        : null,

                    icon: const Icon(Icons.remove),
                  ),

                  IconButton(
                    onPressed: () => updateBookQuantity(
                      b,
                      b.quantity + 1,
                    ),

                    icon: const Icon(Icons.add),
                  ),

                  IconButton(
                    icon: const Icon(Icons.edit),

                    onPressed: () async {
                      final q = Field(
                        AppStrings.quantity,
                        '${b.quantity}',
                        type: int,
                      );

                      final confirmed = await editDialog(
                        context,
                        b.name,
                        [q],
                      );

                      if (!context.mounted ||
                          !confirmed) {
                        return;
                      }

                      final quantity = int.tryParse(
                        q.value.trim(),
                      );

                      if (quantity == null ||
                          quantity < 0) {
                        toast(
                          context,
                          tr(
                            'الكمية غير صالحة',
                            'Invalid quantity',
                          ),
                        );
                        return;
                      }

                      updateBookQuantity(
                        b,
                        quantity,
                      );
                    },
                  ),
                ],
              ),
            ],
        ],
      ),
    ),
  ]);
}