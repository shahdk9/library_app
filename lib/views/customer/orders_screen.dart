import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../models/order_model.dart';
import '../../models/order_item_model.dart';
import '../../services/order_service.dart';


class OrdersScreen extends StatefulWidget {
  final List<OrderModel> orders;
  final int currentPage;
  final int lastPage;
  final Future<OrdersPage> Function(int page) onLoadMore;
  final Future<OrderModel> Function(int orderId) onCancelOrder;
  final Future<void> Function(OrderModel order) onPayOrder;
  final Future<OrderModel> Function(int orderId) onConfirmReceipt;

  const OrdersScreen({
    super.key,
    required this.orders,
    required this.currentPage,
    required this.lastPage,
    required this.onLoadMore,
    required this.onCancelOrder,
    required this.onPayOrder,
    required this.onConfirmReceipt,
  });

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderStatus? _selectedStatus;

  late int _currentPage;
  late int _lastPage;

  bool _isLoadingMore = false;

  final Set<int> _cancellingOrderIds = {};
  final Set<int> _confirmingOrderIds = {};

  bool get _hasMore => _currentPage < _lastPage;

  @override
  void initState() {
    super.initState();

    _currentPage = widget.currentPage;
    _lastPage = widget.lastPage;
  }

  Future<void> _loadMoreOrders() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final result = await widget.onLoadMore(_currentPage + 1);

      if (!mounted) return;

      setState(() {
        widget.orders.addAll(result.orders);

        _currentPage = result.currentPage;
        _lastPage = result.lastPage;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.isArabic
                ? 'تعذر تحميل المزيد من الطلبات'
                : 'Unable to load more orders',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  List<OrderModel> get _filteredOrders {
    final filtered = widget.orders.where((order) {
      return _selectedStatus == null ||
          order.status == _selectedStatus;
    }).toList();

    filtered.sort(
      (a, b) => b.orderDate.compareTo(a.orderDate),
    );

    return filtered;
  }

  Widget _buildOrderFilters() {
    final filters = <OrderStatus?>[
      null,
      OrderStatus.preparing,
      OrderStatus.sent,
      OrderStatus.received,
      OrderStatus.cancelled,
    ];

    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        itemCount: filters.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = filters[index];
          final selected = _selectedStatus == status;

          return ChoiceChip(
            label: Text(
              status == null
                  ? AppStrings.all
                  : getOrderStatus(status),
            ),
            selected: selected,
            showCheckmark: false,
            selectedColor: const Color(0xFF69282B),
            backgroundColor: const Color(0xFFEBDFCE),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            labelStyle: TextStyle(
              color: selected
                  ? const Color(0xFFF8EBD9)
                  : const Color(0xFF69282B),
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) {
              setState(() {
                _selectedStatus = status;
              });
            },
          );
        },
      ),
    );
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String getOrderStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.preparing:
        return AppStrings.statusPreparing;

      case OrderStatus.sent:
        return AppStrings.statusSent;

      case OrderStatus.received:
        return AppStrings.statusReceived;

      case OrderStatus.cancelled:
        return AppStrings.statusCancelled;
    }
  }

  Color getOrderStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.preparing:
        return AppColors.statusPending;

      case OrderStatus.sent:
        return AppColors.statusShipped;

      case OrderStatus.received:
        return AppColors.statusReceived;

      case OrderStatus.cancelled:
        return AppColors.statusUnpaid;
    }
  }

  String getPaymentStatus(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.unpaid:
        return AppStrings.unpaid;

      case PaymentStatus.paid:
        return AppStrings.paid;
    }
  }

  String getPaymentMethod(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.card:
        return AppStrings.card;
    }
  }

  // ================= CANCEL ORDER =================

  Future<void> cancelOrder(OrderModel order) async {
    final orderId = order.id;

    if (orderId == null ||
        !order.canBeCancelled ||
        _cancellingOrderIds.contains(orderId)) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return Directionality(
          textDirection: AppStrings.textDirection,

          child: AlertDialog(
            title: Text(
              AppStrings.isArabic
                  ? 'إلغاء الطلب'
                  : 'Cancel Order',
            ),

            content: Text(
              AppStrings.isArabic
                  ? 'هل أنت متأكد من إلغاء هذا الطلب؟'
                  : 'Are you sure you want to cancel this order?',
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
      },
    );

    if (!mounted || confirmed != true) return;

    if (_cancellingOrderIds.contains(orderId)) return;

    setState(() {
      _cancellingOrderIds.add(orderId);
    });

    try {
      final updatedOrder =
          await widget.onCancelOrder(orderId);

      if (!mounted) return;

      setState(() {
        final index = widget.orders.indexWhere(
          (o) => o.id == orderId,
        );

        if (index != -1) {
          widget.orders[index] = updatedOrder;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.isArabic
                ? 'تم إلغاء الطلب بنجاح'
                : 'Order cancelled successfully',
          ),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;

      final data = e.response?.data;

      final message =
          data is Map ? data['message']?.toString() : null;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message ??
                (AppStrings.isArabic
                    ? 'تعذر إلغاء الطلب'
                    : 'Unable to cancel order'),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Cancel order error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.isArabic
                ? 'تعذر إلغاء الطلب'
                : 'Unable to cancel order',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cancellingOrderIds.remove(orderId);
        });
      }
    }
  }

  // ================= CONFIRM RECEIPT =================

  Future<void> confirmReceipt(OrderModel order) async {
  final orderId = order.id;

  if (orderId == null ||
      !order.canConfirmReceipt ||
      _confirmingOrderIds.contains(orderId)) {
    return;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => Directionality(
      textDirection: AppStrings.textDirection,
      child: AlertDialog(
        title: Text(AppStrings.confirmReceipt),
        content: Text(AppStrings.confirmReceiptMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppStrings.confirm),
          ),
        ],
      ),
    ),
  );

  if (!mounted || confirmed != true) return;
  if (_confirmingOrderIds.contains(orderId)) return;

  setState(() {
    _confirmingOrderIds.add(orderId);
  });

  try {
    final updatedOrder = await widget.onConfirmReceipt(orderId);

    if (!mounted) return;

    setState(() {
      final index = widget.orders.indexWhere(
        (item) => item.id == orderId,
      );

      if (index != -1) {
        widget.orders[index] = updatedOrder;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.receiptSuccess),
        duration: const Duration(seconds: 2),
      ),
    );
  } catch (error) {
    debugPrint('Confirm receipt error: $error');

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppStrings.isArabic
              ? 'تعذر تأكيد الاستلام'
              : 'Unable to confirm receipt',
        ),
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _confirmingOrderIds.remove(orderId);
      });
    }
  }
}
  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  Widget _buildWithKitabiTypography(BuildContext context) {
    return Directionality(
      textDirection: AppStrings.textDirection,

      child: Scaffold(
        backgroundColor: AppColors.background,

        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
          ),

          child: SafeArea(
            top: false,

            child: Column(
              children: [
                _buildHeader(context),

                _buildOrderFilters(),

                Expanded(
                  child: _filteredOrders.isEmpty && !_hasMore
                      ? _buildEmptyOrders()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),

                          itemCount: _filteredOrders.length +
                              (_hasMore ? 1 : 0),

                          itemBuilder: (context, index) {
                            if (index == _filteredOrders.length) {
                              return Padding(
                                padding: const EdgeInsets.all(12),

                                child: _isLoadingMore
                                    ? const Center(
                                        child:
                                            CircularProgressIndicator(),
                                      )
                                    : OutlinedButton(
                                        onPressed: _loadMoreOrders,

                                        child: Text(
                                          AppStrings.isArabic
                                              ? 'عرض المزيد'
                                              : 'Load more',
                                        ),
                                      ),
                              );
                            }

                            return _buildOrderCard(
                              _filteredOrders[index],
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= HEADER =================

  Widget _buildHeader(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,

      padding: EdgeInsets.fromLTRB(
        20,
        topInset + 10,
        20,
        24,
      ),

      decoration: const BoxDecoration(
        color: AppColors.darkBurgundy,

        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),

      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,

            child: BackButton(
              color: const Color(0xFFF8EBD9),

              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),

          const Icon(
            Icons.receipt_long_outlined,
            size: 36,
            color: Color(0xFFF8EBD9),
          ),

          const SizedBox(height: 8),

          Text(
            AppStrings.myOrders,

            style: TextStyle(
              color: const Color(0xFFF8EBD9),

              fontFamily: KitabiTypography.headingFamily,

              fontFamilyFallback:
                  KitabiTypography.headingFallback,

              fontSize: 24,

              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ================= EMPTY ORDERS =================

  Widget _buildEmptyOrders() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 80,
              color: AppColors.primary,
            ),

            const SizedBox(height: 16),

            Text(
              AppStrings.noOrders,

              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= ORDER CARD =================

  Widget _buildOrderCard(OrderModel order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),

      color: AppColors.surface,

      elevation: 2,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                const Icon(
                  Icons.receipt_long,
                  color: AppColors.primary,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    '${AppStrings.orderNumber}: '
                    '${order.id ?? '-'}',

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            _infoRow(
              AppStrings.orderDate,
              formatDate(order.orderDate),
            ),

            const Divider(height: 24),

            Text(
              AppStrings.orderDetails,

              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 10),

            ...order.items.map(
              (item) => _buildOrderItem(item),
            ),

            const Divider(height: 24),

            _infoRow(
              AppStrings.deliveryLocation,
              order.location,
            ),

            _infoRow(
              AppStrings.paymentMethod,
              getPaymentMethod(order.paymentMethod),
            ),

            _infoRow(
              AppStrings.paymentStatus,
              getPaymentStatus(order.paymentStatus),
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

              children: [
                Text(
                  AppStrings.orderStatus,

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),

                  decoration: BoxDecoration(
                    color: getOrderStatusColor(
                      order.status,
                    ).withAlpha(38),

                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    getOrderStatus(order.status),

                    style: TextStyle(
                      color: getOrderStatusColor(order.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            // ================= TOTAL =================

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

              children: [
                Text(
                  AppStrings.total,

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),

                Text(
                  order.totalPrice.toStringAsFixed(2),

                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),

            // ================= PAYMENT BUTTON =================

            if (order.canBeCancelled) ...[
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(
                 onPressed: order.id == null ||
                  _cancellingOrderIds.contains(order.id)
                  ? null
                : () async {
                 await widget.onPayOrder(order);

               if (mounted) {
               setState(() {});
        }
      },

                  icon: const Icon(Icons.credit_card),

                  label: Text(
                    AppStrings.isArabic
                        ? 'ادفع الآن'
                        : 'Pay Now',
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnDark,
                  ),
                ),
              ),

              // ================= CANCEL BUTTON =================

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,

                child: OutlinedButton.icon(
                  onPressed: order.id == null ||
                          _cancellingOrderIds.contains(order.id)
                      ? null
                      : () => cancelOrder(order),

                  icon: const Icon(Icons.cancel_outlined),

                  label: Text(
                    AppStrings.isArabic
                        ? 'إلغاء الطلب'
                        : 'Cancel Order',
                  ),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,

                    side: const BorderSide(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],

            if (_cancellingOrderIds.contains(order.id))
              const Padding(
                padding: EdgeInsets.only(top: 12),

                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),

            // ================= CONFIRM RECEIPT BUTTON =================

            if (order.canConfirmReceipt) ...[
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(
                 onPressed: order.id == null ||
               _confirmingOrderIds.contains(order.id)
                ? null
                : () => confirmReceipt(order),

                  icon: const Icon(Icons.check_circle_outline),

                  label: Text(AppStrings.confirmReceipt),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnDark,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ================= ORDER ITEM =================

  Widget _buildOrderItem(OrderItemModel item) {
    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(bottom: 10),

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: AppColors.background,

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: AppColors.border),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),

            child: item.book.image != null &&
                    item.book.image!.isNotEmpty
                ? Image.asset(
                    item.book.image!,

                    width: 75,

                    height: 100,

                    fit: BoxFit.contain,

                    errorBuilder: (context, error, stackTrace) {
                      return _buildImagePlaceholder();
                    },
                  )
                : _buildImagePlaceholder(),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  item.book.name,

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 6),

                _infoRow(
                  AppStrings.quantity,
                  item.quantity.toString(),
                ),

                _infoRow(
                  AppStrings.returnDate,
                  formatDate(item.dueDate),
                ),

                _infoRow(
                  AppStrings.unitPrice,
                  item.unitPrice.toStringAsFixed(2),
                ),

                _infoRow(
                  AppStrings.subtotal,
                  item.totalPrice.toStringAsFixed(2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= IMAGE PLACEHOLDER =================

  Widget _buildImagePlaceholder() {
    return Container(
      width: 75,

      height: 100,

      color: AppColors.surface,

      child: const Icon(
        Icons.auto_stories_rounded,
        size: 35,
        color: AppColors.primary,
      ),
    );
  }

  // ================= INFORMATION ROW =================

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(
            flex: 2,

            child: Text(
              title,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),

          Expanded(
            flex: 3,

            child: Text(
              value,

              textAlign: TextAlign.end,

              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}