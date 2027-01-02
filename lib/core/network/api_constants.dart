class ApiConstants {
  static const String baseUrl = 'http://127.0.0.1:8000/api/';

  static const String login = 'login';
  static const String register = 'register';
  static const String logout = 'logout';

  static const String forgotPassword = 'forgot-password';
  static const String resetPassword = 'reset-password';

  static const String me = 'me';

  static const String books = 'books';
  static const String recentBooks = 'books/recent';
  static const String categories = 'categories';
  static const String favorites = 'favorites';
  static const String borrowRequests = 'borrow-requests';
  static const String points = 'points';
  static String payWithPoints(int orderId) =>
      '$borrowRequests/$orderId/pay-with-points';

  static String borrowRequestStatus(int id) => '$borrowRequests/$id/status';

  // Cart APIs
  static const String cart = 'cart';
  static const String cartCheckout = 'cart/checkout';
  static const String notifications = 'notifications';

  static const String readAllNotifications = 'notifications/read-all';

  static String readNotification(String notificationId) =>
      '$notifications/$notificationId/read';
}
