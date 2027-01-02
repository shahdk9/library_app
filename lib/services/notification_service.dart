import '../core/network/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/notification_model.dart';

class NotificationsPage {
  final List<NotificationModel> notifications;
  final int unreadCount;
  final int currentPage;
  final int lastPage;

  const NotificationsPage({
    required this.notifications,
    required this.unreadCount,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;
}

class NotificationService {
  final ApiService _apiService;

  NotificationService(this._apiService);

  Future<NotificationsPage> getNotificationsPage({int page = 1}) async {
    final response = await _apiService.dio.get<Map<String, dynamic>>(
      ApiConstants.notifications,
      queryParameters: {'page': page, 'per_page': 10},
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('Empty notifications response');
    }

    final items = data['data'] as List;
    final meta = data['meta'] as Map;

    return NotificationsPage(
      notifications: items.map((item) {
        return NotificationModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList(),
      unreadCount: (data['unread_count'] as num).toInt(),
      currentPage: (meta['current_page'] as num).toInt(),
      lastPage: (meta['last_page'] as num).toInt(),
    );
  }

  Future<NotificationModel> markAsRead(String notificationId) async {
    final response = await _apiService.dio.patch<Map<String, dynamic>>(
      ApiConstants.readNotification(notificationId),
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('Empty notification response');
    }

    return NotificationModel.fromJson(data);
  }

  Future<void> markAllAsRead() async {
    await _apiService.dio.patch(ApiConstants.readAllNotifications);
  }
}
