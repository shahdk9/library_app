import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersState();
}

class _OrdersState extends State<OrdersScreen> {
  OrderStatus? filter;

  final List<OrderModel> _orders = [];

  int _currentPage = 0;
  int _lastPage = 1;

  bool _isLoading = false;
  bool _hasError = false;

  bool get _hasMore => _currentPage < _lastPage;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final result = await store.loadOrdersPage(
        page: _currentPage + 1,
      );

      if (!mounted) return;

      setState(() {
        _orders.addAll(
          result.orders.where(
            (order) => !_orders.any(
              (existing) => existing.id == order.id,
            ),
          ),
        );

        _currentPage = result.currentPage;
        _lastPage = result.lastPage;

        _orders.sort(
          (a, b) => b.orderDate.compareTo(a.orderDate),
        );
      });
    } catch (e) {
      debugPrint('Admin orders error: $e');

      if (!mounted) return;

      setState(() {
        _hasError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> changeStatus(
    OrderModel order,
    OrderStatus status,
  ) async {
    if (order.status != OrderStatus.preparing) {
      return;
    }

    if (status == OrderStatus.sent && !order.canBeSent) {
      toast(
        context,
        tr(
          'يجب دفع قيمة الطلب أولاً',
          'The order must be paid first',
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.changeOrderStatus),
        content: Text(
          status == OrderStatus.sent
              ? tr(
                  'هل تريد تأكيد إرسال الطلب؟',
                  'Confirm sending this order?',
                )
              : tr(
                  'هل تريد إلغاء الطلب؟',
                  'Cancel this order?',
                ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: Text(AppStrings.confirm),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    final error = store.setStatus(order, status);

    if (error != null) {
      toast(context, error);
      return;
    }

    setState(() {});
  }

  String borrowerName(OrderModel order) {
    return order.userName ??
        tr(
          'مستعير غير معروف',
          'Unknown borrower',
        );
  }

  @override
  Widget build(BuildContext context) {
    final shown = _orders.where((o) {
      return filter == null || o.status == filter;
    }).toList();

    return page([
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final s in [null, ...OrderStatus.values])
            ChoiceChip(
              label: Text(
                s == null
                    ? AppStrings.all
                    : statusName(s),
                style: TextStyle(
                  color: filter == s
                      ? AppColors.textOnDark
                      : AppColors.textPrimary,
                ),
              ),
              selected: filter == s,
              onSelected: (_) {
                setState(() => filter = s);
              },
            ),
        ],
      ),

      if (shown.isEmpty && !_isLoading && !_hasError)
        Text(
          _hasMore
              ? tr(
                  'لا توجد طلبات مطابقة ضمن الطلبات المحملة',
                  'No matching orders among loaded orders',
                )
              : AppStrings.noOrders,
        ),

      for (final o in shown)
        panel(
          '${AppStrings.orderNumber} #${o.id}'
          ' — ${borrowerName(o)}',

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppStrings.orderDate}: '
                '${day(o.orderDate)}',
              ),

              const SizedBox(height: 8),

              Text(
                '${tr('رقم الهاتف', 'Phone number')}: '
                '${o.userMobile ?? '-'}',
              ),

              const SizedBox(height: 8),

              Text(
                '${AppStrings.deliveryLocation}: '
                '${o.location}',
              ),

              const SizedBox(height: 8),

              Text(
                '${AppStrings.paymentMethod}: '
                '${AppStrings.card}',
              ),

              const SizedBox(height: 12),

              table(
                [
                  AppStrings.bookTitle,
                  AppStrings.quantity,
                  AppStrings.unitPrice,
                  AppStrings.returnDate,
                  AppStrings.subtotal,
                ],
                [
                  for (final i in o.items)
                    [
                      Text(i.book.name),

                      Text('${i.quantity}'),

                      Text(
                        '\$${i.unitPrice.toStringAsFixed(2)}',
                      ),

                      Text(day(i.dueDate)),

                      Text(
                        '\$${i.totalPrice.toStringAsFixed(2)}',
                      ),
                    ],
                ],
              ),

              const SizedBox(height: 12),

              Text(
                '${AppStrings.total}: '
                '\$${o.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(AppStrings.orderStatus),

                  tag(
                    statusName(o.status),
                    statusColor(o.status),
                  ),

                  Text(AppStrings.paymentStatus),

                  tag(
                    o.paymentStatus == PaymentStatus.paid
                        ? AppStrings.paid
                        : AppStrings.unpaid,
                    o.paymentStatus == PaymentStatus.paid
                        ? AppColors.statusReceived
                        : AppColors.statusUnpaid,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (o.status == OrderStatus.preparing)
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: null,
                      icon: const Icon(
                        Icons.local_shipping_outlined,
                      ),
                      label: Text(
                        tr(
                          'إرسال الطلب',
                          'Send order',
                        ),
                      ),
                    ),

                    OutlinedButton.icon(
                      onPressed: null,
                      icon: const Icon(
                        Icons.cancel_outlined,
                      ),
                      label: Text(
                        tr(
                          'إلغاء الطلب',
                          'Cancel order',
                        ),
                      ),
                    ),
                  ],
                ),

              if (o.status == OrderStatus.preparing &&
                  o.paymentStatus == PaymentStatus.unpaid)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    tr(
                      'بانتظار إتمام الدفع الإلكتروني',
                      'Waiting for electronic payment',
                    ),
                    style: const TextStyle(
                      color: AppColors.statusUnpaid,
                    ),
                  ),
                ),

              if (o.status == OrderStatus.sent)
                Text(
                  tr(
                    'بانتظار تأكيد الاستلام من المستعير',
                    'Waiting for borrower confirmation',
                  ),
                  style: const TextStyle(
                    color: AppColors.statusShipped,
                  ),
                ),
            ],
          ),
        ),

      if (_isLoading)
        const Center(
          child: CircularProgressIndicator(),
        ),

      if (_hasError)
        Center(
          child: Column(
            children: [
              Text(
                tr(
                  'تعذر تحميل الطلبات',
                  'Failed to load orders',
                ),
              ),

              const SizedBox(height: 8),

              OutlinedButton(
                onPressed: _loadOrders,
                child: Text(
                  tr(
                    'إعادة المحاولة',
                    'Retry',
                  ),
                ),
              ),
            ],
          ),
        ),

      if (_hasMore && !_isLoading && !_hasError)
        Center(
          child: OutlinedButton(
            onPressed: _loadOrders,
            child: Text(
              tr(
                'عرض المزيد',
                'Load more',
              ),
            ),
          ),
        ),
    ]);
  }
}