import 'package:flutter/material.dart';

class AppStrings {
  // الحالة الحالية للغة (true = عربي، false = إنكليزي)
  static bool isArabic = true;

  // اتجاه النص والواجهة تلقائياً حسب اللغة
  static TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  // تبديل اللغة بين العربية والإنكليزية
  static void toggleLanguage() {
    isArabic = !isArabic;
  }

  // --- عام والتنقل ---
  static String get appName => isArabic ? 'المكتبة' : 'Book Library';
  static String get home => isArabic ? 'الرئيسية' : 'Home';
  static String get myBooks => isArabic ? 'كتبي' : 'My Books';
  static String get orders => isArabic ? 'الطلبات' : 'Orders';
  static String get myOrders => isArabic ? 'طلباتي' : 'My Orders';
  static String get profile => isArabic ? 'حسابي' : 'Profile';
  static String get favorites => isArabic ? 'المفضلة' : 'Favorites';
  static String get notifications => isArabic ? 'الإشعارات' : 'Notifications';
  static String get reports => isArabic ? 'التقارير' : 'Reports';
  static String get language => isArabic ? 'اللغة' : 'Language';
  static String get currentLangLabel => isArabic ? 'العربية' : 'English';
  static String get searchHint =>
      isArabic ? 'ابحث باسم الكتاب أو التصنيف...' : 'Search by book or category...';

  // --- تسجيل الدخول والحساب ---
  static String get login => isArabic ? 'تسجيل الدخول' : 'Login';
  static String get register => isArabic ? 'إنشاء حساب' : 'Create Account';
  static String get logout => isArabic ? 'تسجيل الخروج' : 'Logout';
  static String get phoneNumber => isArabic ? 'رقم الموبايل' : 'Phone Number';
  static String get password => isArabic ? 'كلمة المرور' : 'Password';
  static String get fullName => isArabic ? 'الاسم الكامل' : 'Full Name';

  // --- الكتب والسلة وطلب الاستعارة ---
  static String get bookDetails => isArabic ? 'تفاصيل الكتاب' : 'Book Details';
  static String get author => isArabic ? 'المؤلف' : 'Author';
  static String get category => isArabic ? 'التصنيف' : 'Category';
  static String get availableQuantity =>
      isArabic ? 'الكمية المتوفرة' : 'Available Copies';
  static String get price => isArabic ? 'السعر' : 'Price';
  static String get description => isArabic ? 'الوصف' : 'Description';
  static String get addToCart => isArabic ? 'إضافة إلى السلة' : 'Add to Cart';
  static String get borrowRequest => isArabic ? 'طلب الاستعارة' : 'Borrow Request';
  static String get returnDate => isArabic ? 'تاريخ الإرجاع' : 'Return Date';
  static String get deliveryLocation =>
      isArabic ? 'موقع التوصيل' : 'Delivery Location';
  static String get paymentMethod => isArabic ? 'طريقة الدفع' : 'Payment Method';
  static String get cashOnDelivery =>
      isArabic ? 'الدفع عند الاستلام' : 'Cash on Delivery';
  static String get card => isArabic ? 'بطاقة' : 'Card';
  static String get confirmOrder => isArabic ? 'تأكيد الطلب' : 'Confirm Order';
  static String get orderDetails => isArabic ? 'تفاصيل الطلب' : 'Order Details';

  // --- حالات الطلب والدفع ---
  static String get statusPending =>
      isArabic ? 'قيد التحضير' : 'Pending';
  static String get statusShipped =>
      isArabic ? 'تم الإرسال' : 'Shipped';
  static String get statusReceived =>
      isArabic ? 'مستلمة' : 'Received';
  static String get paid => isArabic ? 'مدفوع' : 'Paid';
  static String get unpaid => isArabic ? 'غير مدفوع' : 'Unpaid';

  // --- لوحة تحكم صاحب المكتبة (Dashboard) ---
  static String get dashboard => isArabic ? 'لوحة التحكم' : 'Dashboard';
  static String get manageBooks => isArabic ? 'إدارة الكتب' : 'Books Management';
  static String get addBook => isArabic ? 'إضافة كتاب جديد' : 'Add New Book';
  static String get manageOrders =>
      isArabic ? 'إدارة الطلبيات' : 'Orders Management';
  static String get totalBooks => isArabic ? 'إجمالي الكتب' : 'Total Books';
  static String get totalOrders => isArabic ? 'إجمالي الطلبيات' : 'Total Orders';
  static String get borrowedBooksCount =>
      isArabic ? 'عدد الكتب المستعارة' : 'Borrowed Books';
  static String get fromDate => isArabic ? 'من تاريخ' : 'From Date';
  static String get toDate => isArabic ? 'إلى تاريخ' : 'To Date';
}