import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationController extends GetxController
    with WidgetsBindingObserver {
  final NotificationService _notificationService;

  NotificationController(this._notificationService);

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;

  final RxInt unreadCount = 0.obs;

  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool hasError = false.obs;
  final RxBool hasMore = true.obs;

  int _currentPage = 0;
  int _sessionVersion = 0;
  int _readVersion = 0;

  Timer? _pollingTimer;

  bool _pollingEnabled = false;
  bool _isPolling = false;

  static const Duration _pollingInterval = Duration(seconds: 30);

  @override
  void onInit() {
    super.onInit();

    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> loadNotifications({bool refresh = false}) async {
    if (isLoading.value || isUpdating.value) return;

    if (!refresh && !hasMore.value) return;

    final session = _sessionVersion;

    _readVersion++;

    isLoading.value = true;
    hasError.value = false;

    try {
      final page = refresh ? 1 : _currentPage + 1;

      final result = await _notificationService.getNotificationsPage(
        page: page,
      );

      if (session != _sessionVersion) return;

      if (refresh) {
        notifications.assignAll(result.notifications);
      } else {
        final existingIds = notifications.map((item) => item.id).toSet();

        notifications.addAll(
          result.notifications.where((item) => !existingIds.contains(item.id)),
        );
      }

      unreadCount.value = result.unreadCount;

      _currentPage = result.currentPage;

      hasMore.value = result.hasMore;
    } catch (e) {
      if (session == _sessionVersion) {
        hasError.value = true;
      }
    } finally {
      if (session == _sessionVersion) {
        isLoading.value = false;
      }
    }
  }

  Future<void> refreshNotifications() async {
    await loadNotifications(refresh: true);
  }

  Future<void> _refreshUnreadCount() async {
    if (!_pollingEnabled || _isPolling || isLoading.value || isUpdating.value) {
      return;
    }

    final state = WidgetsBinding.instance.lifecycleState;

    if (state != null && state != AppLifecycleState.resumed) {
      return;
    }

    final session = _sessionVersion;
    final readVersion = _readVersion;

    _isPolling = true;

    try {
      final result = await _notificationService.getNotificationsPage(page: 1);

      if (session != _sessionVersion ||
          readVersion != _readVersion ||
          !_pollingEnabled ||
          isUpdating.value ||
          isLoading.value) {
        return;
      }

      final currentState = WidgetsBinding.instance.lifecycleState;

      if (currentState != null && currentState != AppLifecycleState.resumed) {
        return;
      }

      unreadCount.value = result.unreadCount;
    } catch (_) {
      // Retry automatically on the next polling cycle.
    } finally {
      if (session == _sessionVersion) {
        _isPolling = false;
      }
    }
  }

  void startPolling() {
    _pollingEnabled = true;

    final state = WidgetsBinding.instance.lifecycleState;

    if (state == null || state == AppLifecycleState.resumed) {
      _startTimer();
    }
  }

  void _startTimer() {
    if (!_pollingEnabled || (_pollingTimer?.isActive ?? false)) {
      return;
    }

    _pollingTimer = Timer.periodic(_pollingInterval, (_) {
      _refreshUnreadCount();
    });
  }

  void _cancelTimer() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  void stopPolling() {
    _pollingEnabled = false;

    _readVersion++;

    _cancelTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_pollingEnabled) {
        _refreshUnreadCount();
        _startTimer();
      }
    } else {
      _readVersion++;

      _cancelTimer();
    }
  }

  Future<bool> markAsRead(String notificationId) async {
    if (isUpdating.value || isLoading.value) {
      return false;
    }

    final index = notifications.indexWhere((item) => item.id == notificationId);

    if (index == -1) return false;

    if (notifications[index].isRead) return true;

    final session = _sessionVersion;

    _readVersion++;

    isUpdating.value = true;

    try {
      final updatedNotification = await _notificationService.markAsRead(
        notificationId,
      );

      if (session != _sessionVersion) {
        return false;
      }

      notifications[index] = updatedNotification;

      if (updatedNotification.isRead && unreadCount.value > 0) {
        unreadCount.value--;
      }
    } catch (e, stackTrace) {
      debugPrint('Mark notification as read error: $e');
      debugPrintStack(stackTrace: stackTrace);

      return false;
    } finally {
      if (session == _sessionVersion) {
        isUpdating.value = false;
      }
    }

    await refreshNotifications();

    return session == _sessionVersion;
  }

  Future<bool> markAllAsRead() async {
    if (isUpdating.value || isLoading.value) {
      return false;
    }

    if (unreadCount.value == 0) return true;

    final session = _sessionVersion;

    _readVersion++;

    isUpdating.value = true;

    try {
      await _notificationService.markAllAsRead();

      if (session != _sessionVersion) {
        return false;
      }

      unreadCount.value = 0;
    } catch (e) {
      return false;
    } finally {
      if (session == _sessionVersion) {
        isUpdating.value = false;
      }
    }

    await refreshNotifications();

    return session == _sessionVersion;
  }

  void reset() {
    stopPolling();

    _sessionVersion++;

    _isPolling = false;

    notifications.clear();

    unreadCount.value = 0;
    isLoading.value = false;
    isUpdating.value = false;
    hasError.value = false;
    hasMore.value = true;

    _currentPage = 0;
  }

  @override
  void onClose() {
    stopPolling();

    WidgetsBinding.instance.removeObserver(this);

    super.onClose();
  }
}
