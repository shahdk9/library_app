import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/models/order_item_model.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';

class OrdersScreen extends StatefulWidget {
final int? initialOrderId;

const OrdersScreen({
  super.key,
  this.initialOrderId,
});
  @override
  State<OrdersScreen> createState() => _OrdersState();
}

class _OrdersState extends State<OrdersScreen> {
  OrderStatus? filter;
  String search = '';

  bool _isLoading = false;
  bool _hasError = false;

  final Set<int> _updatingOrderIds = {};
  final List<OrderModel> _orders = [];

  int _currentPage = 0;
  int _lastPage = 1;

  bool get _hasMore => _currentPage < _lastPage;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  // ================= LOAD ORDERS =================

  Future<void> _loadOrders({
    bool refresh = false,
  }) async {
    if (_isLoading || _updatingOrderIds.isNotEmpty) {
      return;
    }

    if (!refresh && !_hasMore) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
     final result = await store.loadOrdersPage(
  page: refresh ? 1 : _currentPage + 1,
  orderId: widget.initialOrderId,
);

      if (!mounted) return;

      setState(() {
        if (refresh) {
          _orders.clear();
        }

        for (final order in result.orders) {
          final index = _orders.indexWhere(
            (o) => o.id == order.id,
          );

          if (index == -1) {
            _orders.add(order);
          } else {
            _orders[index] = order;
          }
        }

        _currentPage = result.currentPage;
        _lastPage = result.lastPage;

        _orders.sort(
          (a, b) => b.orderDate.compareTo(a.orderDate),
        );
      });

      // Synchronize loaded orders with dashboard statistics.

      store.update(() {
        for (final order in result.orders) {
          final index = store.orders.indexWhere(
            (o) => o.id == order.id,
          );

          if (index == -1) {
            store.orders.add(order);
          } else {
            store.orders[index] = order;
          }
        }
      });
    } catch (e) {
      debugPrint('Admin orders error: $e');

      if (!mounted) return;

      setState(() => _hasError = true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ================= HELPERS =================

  String borrowerName(OrderModel order) {
    return order.userName ??
        tr('مستعير غير معروف', 'Unknown borrower');
  }

  void _replaceOrder(OrderModel order) {
    setState(() {
      final index = _orders.indexWhere(
        (o) => o.id == order.id,
      );

      if (index != -1) {
        _orders[index] = order;
      }
    });
  }

  void _showError(Object error) {
    if (!mounted) return;

    String? message;

    if (error is DioException) {
      final data = error.response?.data;

      if (data is Map) {
        message = data['message']?.toString();
      }
    }

    toast(
      context,
      message ??
          tr(
            'تعذر تنفيذ العملية',
            'Unable to complete operation',
          ),
    );
  }

  Future<bool> _confirm(
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            icon: const Icon(Icons.check),
            label: Text(AppStrings.confirm),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  // ================= CHANGE STATUS =================

  Future<void> changeStatus(
    OrderModel order,
    OrderStatus status,
  ) async {
    final orderId = order.id;

    if (orderId == null ||
        _isLoading ||
        _updatingOrderIds.contains(orderId)) {
      return;
    }

    if (order.status != OrderStatus.preparing) return;

    if (status == OrderStatus.sent &&
        !order.canBeSent) {
      return;
    }

    if (status == OrderStatus.cancelled &&
        !order.canBeCancelled) {
      return;
    }

    final confirmed = await _confirm(
      AppStrings.changeOrderStatus,
      status == OrderStatus.sent
          ? tr(
              'هل تريد تأكيد إرسال الطلب؟',
              'Confirm sending this order?',
            )
          : tr(
              'هل تريد إلغاء الطلب؟',
              'Cancel this order?',
            ),
    );

    if (!mounted || !confirmed) return;

    if (_isLoading ||
        _updatingOrderIds.contains(orderId)) {
      return;
    }

    setState(() {
      _updatingOrderIds.add(orderId);
    });

    try {
      final updatedOrder = await store.setStatus(
        order,
        status,
      );

      if (!mounted) return;

      _replaceOrder(updatedOrder);

      toast(
        context,
        tr(
          'تم تحديث حالة الطلب بنجاح',
          'Order updated successfully',
        ),
      );

      if (status == OrderStatus.sent) {
        try {
          await store.loadCatalog();
        } catch (e) {
          if (!mounted) return;

          toast(
            context,
            tr(
              'تم إرسال الطلب ولكن تعذر تحديث المخزون',
              'Order sent, but stock refresh failed',
            ),
          );
        }
      }
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) {
        setState(() {
          _updatingOrderIds.remove(orderId);
        });
      }
    }
  }

  // ================= RETURN BOOK =================

  Future<void> _returnItem(
    OrderModel order,
    OrderItemModel item,
  ) async {
    final orderId = order.id;
    final itemId = item.id;

    if (orderId == null ||
        itemId == null ||
        order.status != OrderStatus.received ||
        item.remainingQuantity <= 0 ||
        _isLoading ||
        _updatingOrderIds.contains(orderId)) {
      return;
    }

    final field = Field(
      tr(
        'عدد النسخ المُعادة',
        'Returned copies',
      ),
      '${item.remainingQuantity}',
      type: int,
      min: 1,
    );

    final confirmed = await editDialog(
      context,
      '${tr('إرجاع كتاب', 'Return book')} — ${item.book.name}',
      [field],
    );

    if (!mounted || !confirmed) return;

    final quantity = int.tryParse(
      field.value.trim(),
    );

    if (quantity == null ||
        quantity < 1 ||
        quantity > item.remainingQuantity) {
      toast(
        context,
        tr(
          'الكمية تتجاوز عدد النسخ المتبقية',
          'Quantity exceeds remaining copies',
        ),
      );
      return;
    }

    if (_isLoading ||
        _updatingOrderIds.contains(orderId)) {
      return;
    }

    setState(() {
      _updatingOrderIds.add(orderId);
    });

    try {
      final updatedOrder = await store.returnBook(
        order: order,
        itemId: itemId,
        quantity: quantity,
      );

      if (!mounted) return;

      _replaceOrder(updatedOrder);

      toast(
        context,
        tr(
          'تم إرجاع الكتب وتحديث المخزون',
          'Books returned and inventory updated',
        ),
      );
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) {
        setState(() {
          _updatingOrderIds.remove(orderId);
        });
      }
    }
  }

  // ================= MAIN SCREEN =================

  @override
  Widget build(BuildContext context) {
    final query = search.trim().toLowerCase();

    final shown = _orders.where((order) {
      final matchesStatus =
          filter == null || order.status == filter;

      final matchesSearch =
          '${order.id}'.contains(query) ||
          borrowerName(order)
              .toLowerCase()
              .contains(query) ||
          (order.userMobile ?? '').contains(query) ||
          order.items.any(
            (item) => item.book.name
                .toLowerCase()
                .contains(query),
          );

      return matchesStatus && matchesSearch;
    }).toList();

    return page([
      // ================= HEADER =================

      Row(
        children: [
          Expanded(
            child: Text(
              tr('إدارة الطلبات', 'Orders management'),
              style: const TextStyle(
                color: AppColors.darkBurgundy,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          OutlinedButton.icon(
            onPressed: _isLoading ||
                    _updatingOrderIds.isNotEmpty
                ? null
                : () => _loadOrders(refresh: true),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(tr('تحديث', 'Refresh')),
          ),
        ],
      ),

      // ================= SEARCH =================

      TextField(
        onChanged: (value) {
          setState(() => search = value);
        },
        decoration: InputDecoration(
          hintText: tr(
            'البحث برقم الطلب أو المستعير أو الكتاب',
            'Search by order, borrower or book',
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

      // ================= STATUS FILTER =================

      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final status in [
            null,
            ...OrderStatus.values,
          ])
            ChoiceChip(
              label: Text(
                status == null
                    ? AppStrings.all
                    : statusName(status),
              ),
              selected: filter == status,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              checkmarkColor: AppColors.textOnDark,
              labelStyle: TextStyle(
                color: filter == status
                    ? AppColors.textOnDark
                    : AppColors.textPrimary,
              ),
              onSelected: (_) {
                setState(() => filter = status);
              },
            ),
        ],
      ),

      if (shown.isEmpty &&
          !_isLoading &&
          !_hasError)
        Center(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Text(
              _hasMore
                  ? tr(
                      'لا توجد طلبات مطابقة ضمن الطلبات المحملة',
                      'No matching orders among loaded orders',
                    )
                  : AppStrings.noOrders,
            ),
          ),
        ),

      for (final order in shown)
        _buildOrderCard(order),

      if (_isLoading)
        const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(),
          ),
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
                onPressed: () {
                  _loadOrders(refresh: true);
                },
                child: Text(
                  tr('إعادة المحاولة', 'Retry'),
                ),
              ),
            ],
          ),
        ),

      if (_hasMore && !_isLoading && !_hasError)
        Center(
          child: OutlinedButton.icon(
            onPressed: _updatingOrderIds.isNotEmpty
                ? null
                : () => _loadOrders(),
            icon: const Icon(Icons.expand_more),
            label: Text(tr('عرض المزيد', 'Load more')),
          ),
        ),
    ]);
  }

  // ================= ORDER CARD =================

  Widget _buildOrderCard(OrderModel order) {
    final busy =
        _updatingOrderIds.contains(order.id);

    final paid =
        order.paymentStatus == PaymentStatus.paid;

    final fullyReturned =
        order.status == OrderStatus.received &&
        order.items.isNotEmpty &&
        order.items.every((item) => item.isReturned);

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
            color: AppColors.darkBurgundy
                .withValues(alpha: .05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.stretch,
        children: [
          // ================= ORDER HEADER =================

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppColors.primary
                      .withValues(alpha: .09),
                  borderRadius:
                      BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppStrings.orderNumber} #${order.id}',
                      style: const TextStyle(
                        color: AppColors.darkBurgundy,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      borrowerName(order),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              Flexible(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    tag(
                      statusName(order.status),
                      statusColor(order.status),
                    ),
                    tag(
                      paid
                          ? AppStrings.paid
                          : AppStrings.unpaid,
                      paid
                          ? AppColors.statusReceived
                          : AppColors.statusUnpaid,
                    ),
                    if (fullyReturned)
                      tag(
                        tr('تم الإرجاع', 'Returned'),
                        AppColors.statusReceived,
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),
          const Divider(color: AppColors.border),
          const SizedBox(height: 12),

          // ================= BORROWER DETAILS =================

          Wrap(
            spacing: 30,
            runSpacing: 16,
            children: [
              _info(
                Icons.calendar_today_outlined,
                AppStrings.orderDate,
                day(order.orderDate),
              ),
              _info(
                Icons.phone_outlined,
                tr('رقم الهاتف', 'Phone'),
                order.userMobile ?? '—',
              ),
              _info(
                Icons.location_on_outlined,
                AppStrings.deliveryLocation,
                order.location,
              ),
              _info(
                   Icons.credit_card_outlined,
                   AppStrings.paymentMethod,
                    switch (order.paymentMethod) {
                     PaymentMethod.card => AppStrings.card,
                      PaymentMethod.points => AppStrings.points,
                          null => tr('لم تحدد بعد', 'Not selected yet'),
  },
),
            ],
          ),

          const SizedBox(height: 22),

          // ================= ORDER BOOKS =================

          Text(
            tr('الكتب المطلوبة', 'Order books'),
            style: const TextStyle(
              color: AppColors.darkBurgundy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          table(
            [
              AppStrings.bookTitle,
              AppStrings.quantity,
              tr('المُعادة', 'Returned'),
              tr('المتبقية', 'Remaining'),
              AppStrings.returnDate,
              AppStrings.subtotal,
              tr('الإرجاع', 'Return'),
            ],
            [
              for (final item in order.items)
                [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      cover(item.book, 35),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 140,
                        child: Text(
                          item.book.name,
                          maxLines: 2,
                          overflow:
                              TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  Text('${item.quantity}'),

                  Text(
                    '${item.returnedQuantity}',
                    style: const TextStyle(
                      color: AppColors.statusReceived,
                    ),
                  ),

                  Text(
                    order.status == OrderStatus.sent ||
                            order.status ==
                                OrderStatus.received
                        ? '${item.remainingQuantity}'
                        : '—',
                    style: const TextStyle(
                      color: AppColors.statusPending,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(day(item.dueDate)),

                  Text(
                    '\$${item.totalPrice.toStringAsFixed(2)}',
                  ),

                  _returnAction(order, item),
                ],
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: AppColors.border),
          const SizedBox(height: 12),

          // ================= TOTAL & ACTIONS =================

          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment:
                WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: [
              Text(
                '${AppStrings.total}: '
                '\$${order.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (order.status == OrderStatus.preparing)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: !busy &&
                              !_isLoading &&
                              order.canBeSent
                          ? () => changeStatus(
                                order,
                                OrderStatus.sent,
                              )
                          : null,
                      icon: const Icon(
                        Icons.local_shipping_outlined,
                      ),
                      label: Text(
                        tr('إرسال الطلب', 'Send order'),
                      ),
                    ),

                    OutlinedButton.icon(
                      onPressed: !busy &&
                              !_isLoading &&
                              order.canBeCancelled
                          ? () => changeStatus(
                                order,
                                OrderStatus.cancelled,
                              )
                          : null,
                      icon: const Icon(
                        Icons.cancel_outlined,
                      ),
                      label: Text(
                        tr('إلغاء الطلب', 'Cancel order'),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          if (order.status == OrderStatus.preparing &&
              !paid)
            _notice(
              tr(
                'بانتظار إتمام الدفع الإلكتروني',
                'Waiting for electronic payment',
              ),
              AppColors.statusPending,
              Icons.credit_card_outlined,
            ),

          if (order.status == OrderStatus.sent)
            _notice(
              tr(
                'بانتظار تأكيد الاستلام من المستعير',
                'Waiting for borrower confirmation',
              ),
              AppColors.statusShipped,
              Icons.local_shipping_outlined,
            ),

          if (fullyReturned)
            _notice(
              tr(
                'تم إرجاع جميع الكتب إلى المخزون',
                'All books returned to inventory',
              ),
              AppColors.statusReceived,
              Icons.check_circle_outline,
            ),

          if (busy)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: LinearProgressIndicator(),
            ),
        ],
      ),
    );
  }

  // ================= RETURN ACTION =================

  Widget _returnAction(
    OrderModel order,
    OrderItemModel item,
  ) {
    if (order.status != OrderStatus.received) {
      return const Text('—');
    }

    if (item.isReturned) {
      return tag(
        tr('تم الإرجاع', 'Returned'),
        AppColors.statusReceived,
      );
    }

    return OutlinedButton.icon(
      onPressed:
          _updatingOrderIds.contains(order.id) ||
                  _isLoading ||
                  order.id == null ||
                  item.id == null
              ? null
              : () => _returnItem(order, item),
      icon: const Icon(
        Icons.assignment_return_outlined,
        size: 17,
      ),
      label: Text(tr('إرجاع', 'Return')),
    );
  }

  // ================= INFORMATION =================

  Widget _info(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 20,
        ),
        const SizedBox(width: 10),
        ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: 240),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= STATUS NOTICE =================

  Widget _notice(
    String message,
    Color color,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color),
            ),
          ),
        ],
      ),
    );
  }
}