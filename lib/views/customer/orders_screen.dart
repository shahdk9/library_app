import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../models/order_model.dart';
import '../../models/order_item_model.dart';

class OrdersScreen extends StatelessWidget {
  final List<OrderModel> orders;

  const OrdersScreen({
    super.key,
    required this.orders,
  });

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String getOrderStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppStrings.statusPending;
      case OrderStatus.shipped:
        return AppStrings.statusShipped;
      case OrderStatus.received:
        return AppStrings.statusReceived;
    }
  }

  Color getOrderStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.statusPending;
      case OrderStatus.shipped:
        return AppColors.statusShipped;
      case OrderStatus.received:
        return AppColors.statusReceived;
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
      case PaymentMethod.cashOnDelivery:
        return AppStrings.cashOnDelivery;
      case PaymentMethod.card:
        return AppStrings.card;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),

            Expanded(
              child: orders.isEmpty
                  ? _buildEmptyOrders()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order =
                            orders[orders.length - 1 - index];

                        return _buildOrderCard(order);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: AppStrings.isArabic
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: Icon(
                  AppStrings.isArabic
                      ? Icons.arrow_forward
                      : Icons.arrow_back,
                  color: AppColors.gold,
                  size: 26,
                ),
              ),
            ],
          ),

          const Icon(
            Icons.receipt_long_outlined,
            size: 42,
            color: AppColors.textOnDark,
          ),

          const SizedBox(height: 12),

          Text(
            AppStrings.myOrders,
            style: const TextStyle(
              color: AppColors.textOnDark,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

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
                    '${AppStrings.orderNumber}: ${order.id ?? '-'}',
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                    color: getOrderStatusColor(order.status)
                        .withOpacity(0.15),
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

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          ],
        ),
      ),
    );
  }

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
                  AppStrings.price,
                  item.totalPrice.toStringAsFixed(2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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