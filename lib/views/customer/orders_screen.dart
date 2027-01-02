import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import '../../models/order_model.dart';
import '../../models/order_item_model.dart';

import '../../services/order_service.dart';
import '../widgets/book_cover.dart';

class OrdersScreen extends StatefulWidget {
  final List<OrderModel> orders;
  final int currentPage;
  final int lastPage;

  final Future<OrdersPage> Function(int page) onLoadMore;
  final Future<OrderModel> Function(int orderId) onCancelOrder;
  final Future<void> Function(OrderModel order) onPayOrder;
  final Future<OrderModel> Function(int orderId) onConfirmReceipt;
  final int? initialExpandedOrderId;

  const OrdersScreen({
    super.key,
    required this.orders,
    required this.currentPage,
    required this.lastPage,
    required this.onLoadMore,
    required this.onCancelOrder,
    required this.onPayOrder,
    required this.onConfirmReceipt,
    this.initialExpandedOrderId,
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

  // ================= LOAD MORE =================

  Future<void> _loadMoreOrders() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final result = await widget.onLoadMore(
        _currentPage + 1,
      );

      if (!mounted) return;

      setState(() {
        widget.orders.addAll(result.orders);

        _currentPage = result.currentPage;
        _lastPage = result.lastPage;
      });
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        AppStrings.isArabic
            ? 'تعذر تحميل المزيد من الطلبات'
            : 'Unable to load more orders',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  // ================= FILTERS =================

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

  String getPaymentMethod(PaymentMethod? method) {
    switch (method) {
      case PaymentMethod.card:
        return AppStrings.card;

      case PaymentMethod.points:
        return AppStrings.points;

      case null:
        return AppStrings.isArabic
            ? 'لم تحدد بعد'
            : 'Not selected yet';
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _updateOrder(OrderModel order) {
    if (!mounted) return;

    setState(() {
      final index = widget.orders.indexWhere(
        (item) => item.id == order.id,
      );

      if (index != -1) {
        widget.orders[index] = order;
      }
    });
  }

  Future<bool?> _confirmDialog(
    String title,
    String message,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: AppStrings.textDirection,
        child: AlertDialog(
          backgroundColor: AppColors.background,
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: Text(AppStrings.confirm),
            ),
          ],
        ),
      ),
    );
  }

  // ================= CANCEL ORDER =================

  Future<void> cancelOrder(OrderModel order) async {
    final orderId = order.id;

    if (orderId == null ||
        !order.canBeCancelled ||
        _cancellingOrderIds.contains(orderId)) {
      return;
    }

    final confirmed = await _confirmDialog(
      AppStrings.isArabic
          ? 'إلغاء الطلب'
          : 'Cancel Order',
      AppStrings.isArabic
          ? 'هل أنت متأكد من إلغاء هذا الطلب؟'
          : 'Are you sure you want to cancel this order?',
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

      _updateOrder(updatedOrder);

      _showMessage(
        AppStrings.isArabic
            ? 'تم إلغاء الطلب بنجاح'
            : 'Order cancelled successfully',
      );
    } on DioException catch (error) {
      if (!mounted) return;

      final data = error.response?.data;

      final message =
          data is Map ? data['message']?.toString() : null;

      _showMessage(
        message ??
            (AppStrings.isArabic
                ? 'تعذر إلغاء الطلب'
                : 'Unable to cancel order'),
      );
    } catch (error) {
      debugPrint('Cancel order error: $error');

      _showMessage(
        AppStrings.isArabic
            ? 'تعذر إلغاء الطلب'
            : 'Unable to cancel order',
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

    final confirmed = await _confirmDialog(
      AppStrings.confirmReceipt,
      AppStrings.confirmReceiptMessage,
    );

    if (!mounted || confirmed != true) return;
    if (_confirmingOrderIds.contains(orderId)) return;

    setState(() {
      _confirmingOrderIds.add(orderId);
    });

    try {
      final updatedOrder =
          await widget.onConfirmReceipt(orderId);

      if (!mounted) return;

      _updateOrder(updatedOrder);

      _showMessage(AppStrings.receiptSuccess);
    } catch (error) {
      debugPrint('Confirm receipt error: $error');

      _showMessage(
        AppStrings.isArabic
            ? 'تعذر تأكيد الاستلام'
            : 'Unable to confirm receipt',
      );
    } finally {
      if (mounted) {
        setState(() {
          _confirmingOrderIds.remove(orderId);
        });
      }
    }
  }

  // ================= SCREEN =================

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildScreen,
    );
  }

  Widget _buildScreen(BuildContext context) {
    final orders = _filteredOrders;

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
                  child: orders.isEmpty && !_hasMore
                      ? _buildEmptyOrders()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),

                          itemCount:
                              orders.length + (_hasMore ? 1 : 0),

                          itemBuilder: (context, index) {
                            if (index == orders.length) {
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
                              orders[index],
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
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: BackButton(
              color: AppColors.textOnDark,
            ),
          ),

          const Icon(
            Icons.receipt_long_outlined,
            size: 36,
            color: AppColors.textOnDark,
          ),

          const SizedBox(height: 8),

          Text(
            AppStrings.myOrders,
            style: TextStyle(
              color: AppColors.textOnDark,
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

  // ================= FILTER CHIPS =================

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

        separatorBuilder: (context, index) =>
            const SizedBox(width: 8),

        itemBuilder: (context, index) {
          final status = filters[index];

          final selected = status == _selectedStatus;

          return ChoiceChip(
            label: Text(
              status == null
                  ? AppStrings.all
                  : getOrderStatus(status),
            ),

            selected: selected,
            showCheckmark: false,

            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surface,

            side: BorderSide.none,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),

            labelStyle: TextStyle(
              color: selected
                  ? AppColors.textOnDark
                  : AppColors.primary,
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

  // ================= EXPANDABLE ORDER CARD =================

  Widget _buildOrderCard(OrderModel order) {
    final statusColor = getOrderStatusColor(
      order.status,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surface,
      elevation: 0,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(
          color: AppColors.border,
        ),
      ),

      clipBehavior: Clip.antiAlias,

      child: ExpansionTile(
        key: PageStorageKey(
          'order-${order.id ?? order.hashCode}',
        ),

initiallyExpanded:
    widget.initialExpandedOrderId != null &&
    widget.initialExpandedOrderId == order.id,
    
        tilePadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),

        childrenPadding: EdgeInsets.zero,

        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.primary,

        shape: const Border(),
        collapsedShape: const Border(),

        leading: Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.receipt_long_outlined,
            color: AppColors.primary,
            size: 23,
          ),
        ),

        title: Text(
          '${AppStrings.orderNumber} #${order.id ?? '-'}',
          style: TextStyle(
            fontFamily: KitabiTypography.headingFamily,
            fontFamilyFallback:
                KitabiTypography.headingFallback,
            color: AppColors.darkBurgundy,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatDate(order.orderDate),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 6),

              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),

                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Text(
                      getOrderStatus(order.status),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  Text(
                    order.totalPrice.toStringAsFixed(2),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        children: [
          const Divider(
            height: 1,
            color: AppColors.border,
          ),

          _buildOrderDetails(order),
        ],
      ),
    );
  }

  // ================= ORDER DETAILS =================

  Widget _buildOrderDetails(OrderModel order) {
    final cancelling =
        _cancellingOrderIds.contains(order.id);

    final confirming =
        _confirmingOrderIds.contains(order.id);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.orderDetails,
            style: TextStyle(
              fontFamily: KitabiTypography.headingFamily,
              fontFamilyFallback:
                  KitabiTypography.headingFallback,
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 12),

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

          const SizedBox(height: 16),

          _buildOrderTimeline(order.status),

          const Divider(height: 28),

          // ================= TOTAL =================

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.total,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                order.totalPrice.toStringAsFixed(2),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          // ================= PAYMENT =================

          if (order.canBeCancelled) ...[
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton.icon(
                onPressed: order.id == null || cancelling
                    ? null
                    : () async {
                        await widget.onPayOrder(order);

                        if (mounted) setState(() {});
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

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,

              child: OutlinedButton.icon(
                onPressed: order.id == null || cancelling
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

          // ================= CONFIRM RECEIPT =================

          if (order.canConfirmReceipt) ...[
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton.icon(
                onPressed: order.id == null || confirming
                    ? null
                    : () => confirmReceipt(order),

                icon: const Icon(
                  Icons.check_circle_outline,
                ),

                label: Text(AppStrings.confirmReceipt),

                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnDark,
                ),
              ),
            ),
          ],

          if (cancelling || confirming)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ================= ORDER TIMELINE =================

  Widget _buildOrderTimeline(OrderStatus status) {
    if (status == OrderStatus.cancelled) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.statusUnpaid.withAlpha(20),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cancel_outlined,
              color: AppColors.statusUnpaid,
            ),

            const SizedBox(width: 8),

            Expanded(
              child: Text(
                AppStrings.statusCancelled,
                style: const TextStyle(
                  color: AppColors.statusUnpaid,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final currentStep = switch (status) {
      OrderStatus.preparing => 0,
      OrderStatus.sent => 1,
      OrderStatus.received => 2,
      OrderStatus.cancelled => -1,
    };

    final labels = [
      AppStrings.statusPreparing,
      AppStrings.statusSent,
      AppStrings.statusReceived,
    ];

    final icons = [
      Icons.inventory_2_outlined,
      Icons.local_shipping_outlined,
      Icons.check_circle_outline,
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 16,
      ),

      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),

      child: Column(
        children: [
          Text(
            AppStrings.isArabic
                ? 'تتبع الطلب'
                : 'Order Progress',
            style: const TextStyle(
              color: AppColors.darkBurgundy,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 18),

          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  PositionedDirectional(
                    start: constraints.maxWidth / 6,
                    end: constraints.maxWidth / 6,
                    top: 18,

                    child: Row(
                      children: List.generate(2, (index) {
                        return Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(
                              milliseconds: 300,
                            ),
                            height: 2,
                            color: currentStep > index
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        );
                      }),
                    ),
                  ),

                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: List.generate(3, (index) {
                      final completed = index < currentStep;

                      final current = index == currentStep;

                      return Expanded(
                        child: Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(
                                milliseconds: 300,
                              ),

                              width: 38,
                              height: 38,

                              decoration: BoxDecoration(
                                shape: BoxShape.circle,

                                color: completed || current
                                    ? AppColors.primary
                                    : AppColors.surface,

                                border: Border.all(
                                  color: current
                                      ? AppColors.gold
                                      : AppColors.border,

                                  width: current ? 2 : 1,
                                ),
                              ),

                              child: Icon(
                                completed
                                    ? Icons.check_rounded
                                    : icons[index],

                                color: completed || current
                                    ? AppColors.textOnDark
                                    : AppColors.textSecondary,

                                size: 19,
                              ),
                            ),

                            const SizedBox(height: 9),

                            Text(
                              labels[index],

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                fontSize: 11,

                                fontWeight: current
                                    ? FontWeight.bold
                                    : FontWeight.normal,

                                color: completed || current
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ================= BOOK ITEM =================

  Widget _buildOrderItem(OrderItemModel item) {
    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(bottom: 10),

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: AppColors.background,

        borderRadius: BorderRadius.circular(12),

        border: Border.all(
          color: AppColors.border,
        ),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 65,
              height: 95,
              child: BookCover(
                book: item.book,
                fit: BoxFit.contain,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  item.book.name,
                  style: TextStyle(
                    fontFamily: KitabiTypography.headingFamily,
                    fontFamilyFallback:
                        KitabiTypography.headingFallback,
                    color: AppColors.darkBurgundy,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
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
                fontSize: 12,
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