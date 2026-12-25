import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsState();
}

class _ReportsState extends State<ReportsScreen> {
  DateTime from = DateUtils.dateOnly(
    DateTime.now().subtract(const Duration(days: 30)),
  );

  DateTime to = DateUtils.dateOnly(DateTime.now());

  Widget picker(
    String label,
    DateTime value,
    void Function(DateTime) set,
  ) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.date_range),
      label: Text('$label: ${day(value)}'),
      onPressed: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );

        if (d != null && mounted) {
          setState(() => set(d));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = store.orders.where((OrderModel o) {
      final d = DateUtils.dateOnly(o.orderDate);

      return !d.isBefore(from) && !d.isAfter(to);
    }).toList()
      ..sort(
        (a, b) => a.orderDate.compareTo(b.orderDate),
      );

    final loans = <String, int>{};
    final perDay = <String, int>{};

    int total = 0;

    for (final o in orders) {
      final date = day(o.orderDate);

      perDay[date] = (perDay[date] ?? 0) + 1;

      if (o.status != OrderStatus.sent &&
          o.status != OrderStatus.received) {
        continue;
      }

      for (final i in o.items) {
        loans[i.book.name] =
            (loans[i.book.name] ?? 0) + i.quantity;

        total += i.quantity;
      }
    }

    return page([
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          picker(
            AppStrings.fromDate,
            from,
            (d) {
              from = d;

              if (to.isBefore(d)) {
                to = d;
              }
            },
          ),

          picker(
            AppStrings.toDate,
            to,
            (d) {
              to = d;

              if (from.isAfter(d)) {
                from = d;
              }
            },
          ),
        ],
      ),

      stats({
        AppStrings.borrowedBooksCount: total,
        AppStrings.totalOrders: orders.length,
      }),

      panel(
        AppStrings.borrowedBooksReport,
        bars(loans),
      ),

      panel(
        AppStrings.ordersReport,
        bars(perDay),
      ),
    ]);
  }
}