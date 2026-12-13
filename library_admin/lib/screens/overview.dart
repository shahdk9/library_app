import '../app.dart';

Widget dashboardScreen() {
  final loans = store.borrowed();
  final out = loans.values.fold(0, (a, b) => a + b);
  final stock = store.books.fold(0, (a, b) => a + b.quantity);
  final top = loans.entries.toList()..sort((a, b) => b.value - a.value);
  final latest = [...store.orders]..sort((a, b) => b.orderDate.compareTo(a.orderDate));
  return page([
    stats({
      AppStrings.totalBooks: stock + out,
      AppStrings.availableBooks: stock,
      AppStrings.borrowedBooksCount: out,
      tr('الطلبات الجديدة', 'New orders'): store.orders.where((o) => o.approval == Approval.waiting).length,
      tr('المستخدمون', 'Users'): store.users.length,
    }),
    panel(tr('أحدث الطلبات', 'Latest orders'), table(
      [AppStrings.orderNumber, AppStrings.borrowerName, AppStrings.orderDate, AppStrings.orderStatus],
      [
        for (final o in latest.take(5))
          [Text('#${o.id}'), Text(store.user(o.userId).fullName), Text(day(o.orderDate)), o.approval == Approval.accepted ? tag(statusName(o.status), statusColor(o.status)) : tag(approvalName(o.approval), AppColors.primary)],
      ],
    )),
    panel(tr('الأكثر استعارة', 'Most borrowed'), bars({for (final e in top.take(5)) e.key.name: e.value})),
    panel(tr('الطلبات حسب الحالة', 'Orders by status'), bars({
      for (final s in OrderStatus.values) statusName(s): store.orders.where((o) => o.approval != Approval.rejected && o.status == s).length,
    })),
  ]);
}

Widget usersScreen(BuildContext context) => page([
      panel(tr('المستخدمون', 'Users'), table(
        [AppStrings.fullName, AppStrings.phoneNumber, tr('الدور', 'Role'), AppStrings.orders],
        [
          for (final u in store.users)
            [
              Text(u.fullName),
              Text(u.mobile),
              Text(u.role == UserRole.owner ? tr('صاحب المكتبة', 'Owner') : tr('مستعير', 'Borrower')),
              TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => SimpleDialog(title: Text(u.fullName), children: [
                    if (!store.orders.any((o) => o.userId == u.id)) ListTile(title: Text(AppStrings.noOrders)),
                    for (final o in store.orders.where((o) => o.userId == u.id))
                      ListTile(
                        title: Text('#${o.id} — ${day(o.orderDate)}'),
                        subtitle: Text(o.items.map((i) => '${i.book.name} × ${i.quantity}').join('\n')),
                        trailing: Text(o.approval == Approval.accepted ? statusName(o.status) : approvalName(o.approval)),
                      ),
                  ]),
                ),
                child: Text('${AppStrings.viewAll} (${store.orders.where((o) => o.userId == u.id).length})'),
              ),
            ],
        ],
      )),
    ]);

Widget inventoryScreen(BuildContext context) {
  final sorted = [...store.books]..sort((a, b) => a.quantity - b.quantity);
  final low = sorted.where((b) => b.isAvailable && b.quantity <= Store.lowStock).length;
  final none = sorted.where((b) => !b.isAvailable).length;
  return page([
    if (low + none > 0)
      Card(child: ListTile(leading: const Icon(Icons.warning_amber, color: AppColors.statusPending), title: Text(tr('تنبيه: $low كتب قاربت على النفاد، و$none غير متوفرة', 'Alert: $low low on stock, $none out of stock')))),
    panel(tr('المخزون', 'Inventory'), table(
      [AppStrings.bookTitle, AppStrings.availableQuantity, tr('الحالة', 'Status'), AppStrings.edit],
      [
        for (final b in sorted)
          [
            Text(b.name),
            Text('${b.quantity}'),
            stockTag(b),
            Row(children: [
              IconButton(onPressed: b.isAvailable ? () => store.update(() => b.quantity--) : null, icon: const Icon(Icons.remove)),
              IconButton(onPressed: () => store.update(() => b.quantity++), icon: const Icon(Icons.add)),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () async {
                  final q = Field(AppStrings.quantity, '${b.quantity}', type: int);
                  if (await editDialog(context, b.name, [q])) store.update(() => b.quantity = int.parse(q.value.trim()));
                },
              ),
            ]),
          ],
      ],
    )),
  ]);
}
