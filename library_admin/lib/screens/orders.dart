import '../app.dart';

class OrdersScreen extends StatefulWidget {
  OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersState();
}

class _OrdersState extends State<OrdersScreen> {
  OrderStatus? filter;

  @override
  Widget build(BuildContext context) {
    final shown = store.orders.where((o) => filter == null || o.status == filter).toList();
    return page([
      Wrap(spacing: 8, children: [
        for (final s in [null, ...OrderStatus.values])
          ChoiceChip(label: Text(s == null ? AppStrings.all : statusName(s), style: TextStyle(color: filter == s ? AppColors.textOnDark : AppColors.textPrimary)), selected: filter == s, onSelected: (_) => setState(() => filter = s)),
      ]),
      if (shown.isEmpty) Text(AppStrings.noOrders),
      for (final o in shown)
        panel(
          '${AppStrings.orderNumber} #${o.id} — ${store.user(o.userId).fullName}',
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${AppStrings.orderDate}: ${day(o.orderDate)}  |  ${o.location}  |  ${o.paymentMethod == PaymentMethod.card ? AppStrings.card : AppStrings.cashOnDelivery}  |  ${AppStrings.total}: \$${o.totalPrice}'),
            table([AppStrings.bookTitle, AppStrings.quantity, AppStrings.returnDate], [
              for (final i in o.items) [Text(i.book.name), Text('${i.quantity}'), Text(day(i.dueDate))],
            ]),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              tag(approvalName(o.approval), o.approval == Approval.rejected ? AppColors.statusUnpaid : AppColors.primary),
              if (o.approval == Approval.waiting) ...[
                ElevatedButton(onPressed: () => store.update(() => o.approval = Approval.accepted), child: Text(tr('قبول', 'Accept'))),
                OutlinedButton(onPressed: () => store.update(() => o.approval = Approval.rejected), child: Text(tr('رفض', 'Reject'))),
              ],
              if (o.approval == Approval.accepted)
                DropdownButton<OrderStatus>(
                  value: o.status,
                  items: [for (final s in OrderStatus.values) DropdownMenuItem(value: s, child: tag(statusName(s), statusColor(s)))],
                  onChanged: (s) {
                    final error = store.setStatus(o, s!);
                    if (error != null) toast(context, error);
                  },
                ),
              if (o.approval != Approval.rejected)
                DropdownButton<PaymentStatus>(
                  value: o.paymentStatus,
                  items: [
                    DropdownMenuItem(value: PaymentStatus.paid, child: tag(AppStrings.paid, AppColors.statusReceived)),
                    DropdownMenuItem(value: PaymentStatus.unpaid, child: tag(AppStrings.unpaid, AppColors.statusUnpaid)),
                  ],
                  onChanged: (p) => store.update(() => o.paymentStatus = p!),
                ),
            ]),
          ]),
        ),
    ]);
  }
}
