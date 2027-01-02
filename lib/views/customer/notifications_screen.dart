
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/notification_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../models/notification_model.dart';

class NotificationsScreen extends StatefulWidget {
final Future<void> Function(int orderId)? onOpenOrder;

const NotificationsScreen({
  super.key,
  this.onOpenOrder,
});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {
  late final NotificationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = Get.find<NotificationController>();

    _controller.refreshNotifications();
  }

  // ================= DATE =================

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // ================= NOTIFICATION TITLE =================

  String _getTitle(NotificationModel notification) {
    switch (notification.type) {
      case NotificationType.newOrder:
        return AppStrings.newBorrowRequest;

      case NotificationType.orderSent:
        return AppStrings.orderSentNotification;

      case NotificationType.returnReminder:
        return AppStrings.returnReminder;

      case NotificationType.unknown:
        return AppStrings.unknownNotification;
    }
  }

  // ================= NOTIFICATION MESSAGE =================

  String _getMessage(NotificationModel notification) {
    switch (notification.type) {
      case NotificationType.newOrder:
        final orderId = notification.borrowRequestId;
        final borrowerName = notification.borrowerName;

        if (orderId == null || borrowerName == null) {
          return AppStrings.unknownNotificationMessage;
        }

        return AppStrings.newOrderNotificationMessage(
          borrowerName,
          orderId,
        );

      case NotificationType.orderSent:
        final orderId = notification.borrowRequestId;

        if (orderId == null) {
          return AppStrings.unknownNotificationMessage;
        }

        return AppStrings.orderSentNotificationMessage(
          orderId,
        );

      case NotificationType.returnReminder:
        final bookName = notification.bookName;
        final dueDate = notification.dueDate;

        if (bookName == null || dueDate == null) {
          return AppStrings.unknownNotificationMessage;
        }

        return AppStrings.returnReminderMessage(
          bookName,
          _formatDate(dueDate),
        );

      case NotificationType.unknown:
        return AppStrings.unknownNotificationMessage;
    }
  }

  // ================= NOTIFICATION ICON =================

  IconData _getIcon(NotificationType type) {
    switch (type) {
      case NotificationType.newOrder:
        return Icons.shopping_bag_outlined;

      case NotificationType.orderSent:
        return Icons.local_shipping_outlined;

      case NotificationType.returnReminder:
        return Icons.calendar_month_outlined;

      case NotificationType.unknown:
        return Icons.notifications_outlined;
    }
  }

  // ================= READ NOTIFICATION =================
Future<void> _openNotification(
  NotificationModel notification,
) async {
  if (!notification.isRead) {
    await _markAsRead(notification);
  }

  if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

  final orderId = notification.borrowRequestId;

  if (orderId != null) {
    await widget.onOpenOrder?.call(orderId);
  }
}


  Future<void> _markAsRead(
    NotificationModel notification,
  ) async {
    if (notification.isRead) return;

    final success = await _controller.markAsRead(
      notification.id,
    );

    if (!mounted) return;

    if (!success) {
      _showReadError();
    }
  }

  Future<void> _markAllAsRead() async {
    final success = await _controller.markAllAsRead();

    if (!mounted) return;

    if (!success) {
      _showReadError();
    }
  }

  void _showReadError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppStrings.notificationReadError,
        ),
      ),
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  Widget _buildWithKitabiTypography(
    BuildContext context,
  ) {
    return Directionality(
      textDirection: AppStrings.textDirection,

      child: Scaffold(
        backgroundColor: AppColors.background,

        appBar: AppBar(
          backgroundColor: AppColors.darkBurgundy,
          foregroundColor: AppColors.textOnDark,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,

          title: Text(
            AppStrings.notifications,

            style: TextStyle(
              color: AppColors.textOnDark,
              fontFamily: KitabiTypography.headingFamily,
              fontFamilyFallback:
                  KitabiTypography.headingFallback,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        body: Obx(() {
          final notifications =
              _controller.notifications.toList();

          final isLoading = _controller.isLoading.value;
          final isUpdating = _controller.isUpdating.value;
          final hasError = _controller.hasError.value;
          final hasMore = _controller.hasMore.value;
          final unreadCount = _controller.unreadCount.value;

          final isBusy = isLoading || isUpdating;

          return RefreshIndicator(
            color: AppColors.primary,

            onRefresh: _controller.refreshNotifications,

            child: ListView(
              padding: const EdgeInsets.all(16),

              physics:
                  const AlwaysScrollableScrollPhysics(),

              children: [
                // ================= SUMMARY =================

                if (notifications.isNotEmpty)
                  _buildSummary(
                    unreadCount: unreadCount,
                    isBusy: isBusy,
                  ),

                // ================= EMPTY STATE =================

                if (notifications.isEmpty &&
                    !isLoading &&
                    !hasError)
                  _buildEmptyState(),

                // ================= NOTIFICATIONS =================

                ...notifications.map(
                  (notification) =>
                      _buildNotificationCard(
                    notification,
                    isBusy: isBusy,
                  ),
                ),

                // ================= LOADING =================

                if (isLoading || isUpdating)
                  const Padding(
                    padding: EdgeInsets.all(24),

                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  ),

                // ================= ERROR =================

                if (hasError)
                  _buildErrorState(),

                // ================= PAGINATION =================

                if (hasMore &&
                    !isBusy &&
                    !hasError &&
                    notifications.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),

                    child: TextButton(
                      onPressed: () =>
                          _controller.loadNotifications(),

                      child: Text(
                        AppStrings.notificationsLoadMore,

                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ================= SUMMARY =================

  Widget _buildSummary({
    required int unreadCount,
    required bool isBusy,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: Row(
        children: [
          Expanded(
            child: Text(
              AppStrings.unreadNotificationsCount(
                unreadCount,
              ),

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          TextButton(
            onPressed: unreadCount == 0 || isBusy
                ? null
                : _markAllAsRead,

            child: Text(
              AppStrings.markAllAsRead,
            ),
          ),
        ],
      ),
    );
  }

  // ================= NOTIFICATION CARD =================

  Widget _buildNotificationCard(
    NotificationModel notification, {
    required bool isBusy,
  }) {
    final isUnread = !notification.isRead;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      child: Material(
        color: isUnread
            ? AppColors.surface
            : AppColors.background,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),

          side: BorderSide(
            color: isUnread
                ? AppColors.gold
                : AppColors.border,
          ),
        ),

        clipBehavior: Clip.antiAlias,

        child: InkWell(
         onTap: isBusy
    ? null
    : () => _openNotification(notification),

          child: Padding(
            padding: const EdgeInsets.all(14),

            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Container(
                  width: 48,
                  height: 48,

                  decoration: BoxDecoration(
                    color: isUnread
                        ? AppColors.primary
                        : AppColors.surface,

                    borderRadius:
                        BorderRadius.circular(14),
                  ),

                  child: Icon(
                    _getIcon(notification.type),

                    color: isUnread
                        ? AppColors.textOnDark
                        : AppColors.primary,

                    size: 25,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _getTitle(notification),

                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,

                                fontWeight: isUnread
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                              ),
                            ),
                          ),

                          if (isUnread)
                            Container(
                              width: 9,
                              height: 9,

                              decoration:
                                  const BoxDecoration(
                                color: AppColors.gold,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 7),

                      Text(
                        _getMessage(notification),

                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        _formatDate(
                          notification.createdAt.toLocal(),
                        ),

                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= EMPTY STATE =================

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 100,
        horizontal: 20,
      ),

      child: Column(
        children: [
          Container(
            width: 110,
            height: 110,

            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.primary,
              size: 58,
            ),
          ),

          const SizedBox(height: 22),

          Text(
            AppStrings.noNotifications,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            AppStrings.noNotificationsSubtitle,

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ================= ERROR STATE =================

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.all(24),

      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.statusUnpaid,
            size: 40,
          ),

          const SizedBox(height: 12),

          Text(
            AppStrings.notificationsLoadError,
            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textSecondary,
            ),
          ),

          TextButton(
            onPressed: _controller.refreshNotifications,

            child: Text(
              AppStrings.retry,
            ),
          ),
        ],
      ),
    );
  }
}
