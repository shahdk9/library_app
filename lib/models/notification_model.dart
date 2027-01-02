enum NotificationType { newOrder, orderSent, returnReminder, unknown }

class NotificationModel {
  final String id;
  final NotificationType type;
  final int? borrowRequestId;
  final String? borrowerName;
  final int? bookId;
  final String? bookName;
  final DateTime? dueDate;
  final int? daysLeft;
  final DateTime? readAt;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.type,
    this.borrowRequestId,
    this.borrowerName,
    this.bookId,
    this.bookName,
    this.dueDate,
    this.daysLeft,
    this.readAt,
    required this.createdAt,
  });

  bool get isRead => readAt != null;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};

    return NotificationModel(
      id: json['id'] as String,
      type: _parseType(json['type']),
      borrowRequestId: data['borrow_request_id'] as int?,
      borrowerName: data['borrower_name'] as String?,
      bookId: data['book_id'] as int?,
      bookName: data['book_name'] as String?,
      dueDate: DateTime.tryParse(data['due_date']?.toString() ?? ''),
      daysLeft: data['days_left'] as int?,
      readAt: DateTime.tryParse(json['read_at']?.toString() ?? ''),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  static NotificationType _parseType(String? type) {
    switch (type) {
      case 'new_order':
        return NotificationType.newOrder;
      case 'order_sent':
        return NotificationType.orderSent;
      case 'return_reminder':
        return NotificationType.returnReminder;
      default:
        return NotificationType.unknown;
    }
  }
}
