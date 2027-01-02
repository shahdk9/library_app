import 'package:flutter/material.dart';

class AppStrings {
  // --- إعدادات اللغة ---

  static bool isArabic = false;

  static TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  static void toggleLanguage() {
    isArabic = !isArabic;
  }

  // --- عام والتنقل ---

  static String get appName => isArabic ? 'كتابي' : 'Kitabi';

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

  static String get searchHint => isArabic
      ? 'ابحث باسم الكتاب أو التصنيف...'
      : 'Search by book or category...';

  // --- واجهة الترحيب ---

  static String get welcomeTitle =>
      isArabic ? 'عالم من الكتب بين يديك' : 'Endless Stories, One Shelf Away';

  static String get welcomeSubtitle => isArabic
      ? 'اكتشف كتبك المفضلة واستعرها بسهولة'
      : ' Borrow the extraordinary.';

  // --- تسجيل الدخول وإنشاء الحساب ---

  static String get welcomeBack =>
      isArabic ? 'ركنك الدافئ' : 'Your cozy corner ';

  static String get loginSubtitle =>
      isArabic ? 'سجّل دخولك لاستعارة الكتب' : 'Sign in to borrow books';

  static String get registerSubtitle => isArabic
      ? 'أنشئ حسابك وابدأ رحلة القراءة'
      : 'Create your account and start reading';

  static String get login => isArabic ? 'تسجيل الدخول' : 'Login';

  static String get register => isArabic ? 'إنشاء حساب' : 'Create Account';

  static String get logout => isArabic ? 'تسجيل الخروج' : 'Logout';

  static String get phoneNumber => isArabic ? 'رقم الموبايل' : 'Phone Number';

  static String get password => isArabic ? 'كلمة المرور' : 'Password';

  static String get fullName => isArabic ? 'الاسم الكامل' : 'Full Name';

  static String get noAccount =>
      isArabic ? 'ليس لديك حساب؟' : "Don't have an account?";

  static String get haveAccount =>
      isArabic ? 'لديك حساب بالفعل؟' : 'Already have an account?';

  static String get confirmPassword =>
      isArabic ? 'تأكيد كلمة المرور' : 'Confirm Password';
  static String get forgotPassword =>
      isArabic ? 'نسيت كلمة المرور؟' : 'Forgot Password?';

  static String get forgotPasswordSubtitle => isArabic
      ? 'أدخل رقم الموبايل المرتبط بحسابك'
      : 'Enter the phone number linked to your account';

  static String get sendCode => isArabic ? 'إرسال رمز التحقق' : 'Send Code';

  static String get verificationCode =>
      isArabic ? 'رمز التحقق' : 'Verification Code';

  static String get resetPassword =>
      isArabic ? 'إعادة تعيين كلمة المرور' : 'Reset Password';

  static String get newPassword =>
      isArabic ? 'كلمة المرور الجديدة' : 'New Password';

  static String get confirmNewPassword =>
      isArabic ? 'تأكيد كلمة المرور الجديدة' : 'Confirm New Password';

  static String get resendCode =>
      isArabic ? 'إعادة إرسال الرمز' : 'Resend Code';

  static String get invalidCode =>
      isArabic ? 'رمز التحقق غير صحيح' : 'Invalid verification code';

  static String get invalidCodeFormat => isArabic
      ? 'يجب أن يتكون رمز التحقق من 6 أرقام'
      : 'Verification code must contain 6 digits';

  static String get expiredCode =>
      isArabic ? 'انتهت صلاحية رمز التحقق' : 'Verification code has expired';

  static String get passwordResetSuccess =>
      isArabic ? 'تم تغيير كلمة المرور بنجاح' : 'Password reset successfully';

  static String get resetPasswordSubtitle => isArabic
      ? 'أدخل رمز التحقق المرسل إلى رقمك وكلمة المرور الجديدة'
      : 'Enter the verification code and your new password';
  static String get invalidOrExpiredCode => isArabic
      ? 'رمز التحقق غير صحيح أو منتهي الصلاحية'
      : 'The verification code is invalid or has expired';

  static String get codeSendSuccess => isArabic
      ? 'إذا كان الرقم مسجلاً، سيتم إرسال رمز التحقق إليه'
      : 'If the number is registered, a verification code will be sent';

  static String get resendCodeWait => isArabic
      ? 'يرجى الانتظار دقيقة قبل إعادة إرسال الرمز'
      : 'Please wait one minute before requesting another code';

  static String get codeSendError => isArabic
      ? 'تعذر إرسال رمز التحقق، يرجى المحاولة لاحقاً'
      : 'Unable to send the verification code. Try again later';

  // --- التحقق من حقول الإدخال ---

  static String get requiredField =>
      isArabic ? 'هذا الحقل مطلوب' : 'This field is required';

  static String get invalidPhoneNumber => isArabic
      ? 'أدخل رقم موبايل من 10 أرقام يبدأ بـ 09'
      : 'Enter a 10-digit mobile number starting with 09';

  static String get passwordsDoNotMatch =>
      isArabic ? 'كلمتا المرور غير متطابقتين' : 'Passwords do not match';

  static String get shortPassword => isArabic
      ? 'كلمة المرور يجب ألا تقل عن 8 أحرف'
      : 'Password must be at least 8 characters';

  static String get mobileAlreadyExists => isArabic
      ? 'رقم الهاتف مسجل مسبقاً'
      : 'This phone number is already registered';

  // --- رسائل أخطاء الاتصال والمصادقة ---

  static String get invalidCredentials => isArabic
      ? 'رقم الهاتف أو كلمة المرور غير صحيحة'
      : 'Incorrect phone number or password';

  static String get invalidInput => isArabic
      ? 'يرجى التحقق من البيانات المدخلة'
      : 'Please check the entered information';

  static String get tooManyAttempts => isArabic
      ? 'محاولات كثيرة، يرجى المحاولة لاحقاً'
      : 'Too many attempts. Try again later';

  static String get serverError =>
      isArabic ? 'حدث خطأ في السيرفر' : 'Server error';

  static String get connectionError =>
      isArabic ? 'تعذر الاتصال بالسيرفر' : 'Unable to connect to the server';

  static String get unexpectedError =>
      isArabic ? 'حدث خطأ غير متوقع' : 'An unexpected error occurred';

  static String get sessionRestoreError => isArabic
      ? 'تعذر التحقق من جلسة تسجيل الدخول'
      : 'Unable to restore session';

  static String get sessionExpired =>
      isArabic ? 'انتهت جلسة تسجيل الدخول' : 'Your session has expired';

  static String get logoutError =>
      isArabic ? 'تعذر تسجيل الخروج' : 'Unable to log out';

  static String get confirmLogout => isArabic
      ? 'هل أنت متأكد أنك تريد تسجيل الخروج؟'
      : 'Are you sure you want to log out?';

  // --- رسائل مؤقتة قبل الربط مع الباك ---

  static String get loginDemo => isArabic
      ? 'تم التحقق من الحقول، الربط مع الباك لاحقاً'
      : 'Fields validated. Backend integration is pending';

  static String get registerDemo => isArabic
      ? 'تم التحقق من البيانات، إنشاء الحساب الفعلي لاحقاً'
      : 'Fields validated. Account creation is pending';

  static String get smsDemo => isArabic
      ? 'إرسال الرسائل متاح بعد الربط مع الباك'
      : 'SMS sending requires backend integration';

  static String get passwordResetDemo => isArabic
      ? 'تم التحقق من الحقول تجريبياً، لم تتغير كلمة المرور فعلياً'
      : 'Fields validated in demo mode. Password was not changed';

  // --- الكتب ---

  static String get availableBooks =>
      isArabic ? 'الكتب المتوفرة' : 'Available Books';

  static String get all => isArabic ? 'الكل' : 'All';

  static String get bookDetails => isArabic ? 'تفاصيل الكتاب' : 'Book Details';

  static String get bookTitle => isArabic ? 'اسم الكتاب' : 'Book Title';

  static String get author => isArabic ? 'المؤلف' : 'Author';

  static String get availableQuantity =>
      isArabic ? 'الكمية المتوفرة' : 'Available Copies';

  static String get price => isArabic ? 'السعر' : 'Price';

  static String get unitPrice => isArabic ? 'سعر النسخة' : 'Price per Copy';

  static String get description => isArabic ? 'الوصف' : 'Description';

  static String get outOfStock => isArabic ? 'غير متوفر' : 'Out of Stock';

  static String get noBooksFound => isArabic ? 'لا توجد كتب' : 'No Books Found';

  static String get bookImage => isArabic ? 'صورة الكتاب' : 'Book Image';

  // --- التصنيفات الديناميكية ---

  static String get category => isArabic ? 'التصنيف' : 'Category';

  static String get categories => isArabic ? 'التصنيفات' : 'Categories';

  static String get manageCategories =>
      isArabic ? 'إدارة التصنيفات' : 'Manage Categories';

  static String get addCategory => isArabic ? 'إضافة تصنيف' : 'Add Category';

  static String get categoryName => isArabic ? 'اسم التصنيف' : 'Category Name';

  static String get selectCategory =>
      isArabic ? 'اختيار التصنيف' : 'Select Category';

  static String get noCategories =>
      isArabic ? 'لا توجد تصنيفات' : 'No Categories';

  // --- الكميات والنسخ ---

  static String get quantity => isArabic ? 'الكمية' : 'Quantity';

  static String get requestedQuantity =>
      isArabic ? 'الكمية المطلوبة' : 'Requested Quantity';

  static String get copies => isArabic ? 'نسخ' : 'Copies';

  static String get maxQuantityReached => isArabic
      ? 'تم الوصول إلى الكمية المتوفرة'
      : 'Maximum available quantity reached';

  static String get insufficientQuantity => isArabic
      ? 'الكمية المطلوبة غير متوفرة'
      : 'Requested quantity is unavailable';

  static String get pages => isArabic ? 'عدد الصفحات' : 'Pages';

  static String get noDescription =>
      isArabic ? 'لا يوجد وصف' : 'No description available';

  // --- سلة الاستعارة ---

  static String get cart => isArabic ? 'سلة الاستعارة' : 'Borrowing Cart';

  static String get addToCart =>
      isArabic ? 'إضافة إلى سلة الاستعارة' : 'Add to Borrowing Cart';

  static String get emptyCart =>
      isArabic ? 'السلة فارغة' : 'Your cart is empty';

  static String get removeFromCart =>
      isArabic ? 'إزالة من السلة' : 'Remove from Cart';

  static String get addedToCart =>
      isArabic ? 'تمت الإضافة إلى سلة الاستعارة' : 'Added to Borrowing Cart';

  static String get returnDate => isArabic ? 'تاريخ الإرجاع' : 'Return Date';

  static String get selectReturnDate =>
      isArabic ? 'اختيار تاريخ الإرجاع' : 'Select Return Date';

  static String get returnDateRequired =>
      isArabic ? 'يجب تحديد تاريخ الإرجاع' : 'Return date is required';

  static String get total => isArabic ? 'الإجمالي' : 'Total';

  static String get subtotal => isArabic ? 'المجموع الفرعي' : 'Subtotal';

  static String get continueOrder =>
      isArabic ? 'متابعة الطلب' : 'Continue Order';

  // --- إتمام طلب الاستعارة ---

  static String get borrowRequest =>
      isArabic ? 'طلب الاستعارة' : 'Borrow Request';

  static String get checkout => isArabic ? 'إتمام الطلب' : 'Checkout';

  static String get deliveryLocation =>
      isArabic ? 'موقع التوصيل' : 'Delivery Location';

  static String get paymentMethod =>
      isArabic ? 'طريقة الدفع' : 'Payment Method';

  static String get cashOnDelivery =>
      isArabic ? 'الدفع عند الاستلام' : 'Cash on Delivery';

  static String get card => isArabic ? 'بطاقة' : 'Card';

  static String get confirmOrder => isArabic ? 'تأكيد الطلب' : 'Confirm Order';

  static String get orderSuccess => isArabic
      ? 'تم إرسال طلب الاستعارة بنجاح'
      : 'Borrow request submitted successfully';

  // --- تفاصيل الطلبات ---

  static String get orderDetails => isArabic ? 'تفاصيل الطلب' : 'Order Details';

  static String get orderNumber => isArabic ? 'رقم الطلب' : 'Order Number';

  static String get orderDate => isArabic ? 'تاريخ الطلب' : 'Order Date';

  static String get orderStatus => isArabic ? 'حالة الطلب' : 'Order Status';

  static String get paymentStatus => isArabic ? 'حالة الدفع' : 'Payment Status';

  static String get noOrders => isArabic ? 'لا توجد طلبات' : 'No Orders';

  // --- حالات الطلب والدفع ---

  static String get statusPending => isArabic ? 'قيد التحضير' : 'Pending';

  static String get statusShipped => isArabic ? 'تم الإرسال' : 'Shipped';

  static String get statusReceived => isArabic ? 'مستلمة' : 'Received';

  static String get paid => isArabic ? 'مدفوع' : 'Paid';

  static String get unpaid => isArabic ? 'غير مدفوع' : 'Unpaid';

  static String get statusPreparing => isArabic ? 'قيد التحضير' : 'Preparing';

  static String get statusSent => isArabic ? 'تم الإرسال' : 'Sent';

  static String get statusCancelled => isArabic ? 'ملغى' : 'Cancelled';

  // --- المفضلة ---

  static String get addToFavorites =>
      isArabic ? 'إضافة إلى المفضلة' : 'Add to Favorites';

  static String get removeFromFavorites =>
      isArabic ? 'إزالة من المفضلة' : 'Remove from Favorites';

  static String get emptyFavorites =>
      isArabic ? 'لا توجد كتب في المفضلة' : 'Your favorites are empty';

  // --- الإشعارات ---

  // --- الإشعارات ---

  static String get noNotifications =>
      isArabic ? 'لا توجد إشعارات' : 'No Notifications';

  static String get noNotificationsSubtitle => isArabic
      ? 'ستظهر إشعاراتك الجديدة هنا'
      : 'Your new notifications will appear here';

  static String get newBorrowRequest =>
      isArabic ? 'طلب استعارة جديد' : 'New Borrow Request';

  static String get returnReminder =>
      isArabic ? 'تذكير بموعد الإرجاع' : 'Return Reminder';

  static String get remainingDays =>
      isArabic ? 'الأيام المتبقية' : 'Remaining Days';

  static String get markAsRead => isArabic ? 'تحديد كمقروء' : 'Mark as Read';

  static String get markAllAsRead =>
      isArabic ? 'قراءة الكل' : 'Mark All as Read';

  static String get unreadNotifications =>
      isArabic ? 'إشعارات غير مقروءة' : 'Unread Notifications';

  static String get orderSentNotification =>
      isArabic ? 'تم إرسال طلبك' : 'Your Order Has Been Sent';

  static String get notificationsLoadError =>
      isArabic ? 'تعذر تحميل الإشعارات' : 'Unable to load notifications';

  static String get notificationReadError => isArabic
      ? 'تعذر تحديث حالة قراءة الإشعار'
      : 'Unable to update notification read status';

  static String get notificationsLoadMore =>
      isArabic ? 'عرض المزيد' : 'Load More';

  static String get unknownNotification =>
      isArabic ? 'إشعار جديد' : 'New Notification';

  static String get unknownNotificationMessage =>
      isArabic ? 'لديك تحديث جديد' : 'You have a new update';

  static String newOrderNotificationMessage(String borrowerName, int orderId) =>
      isArabic
      ? 'لديك طلب استعارة جديد رقم $orderId من $borrowerName.'
      : 'You have a new borrow request #$orderId from $borrowerName.';

  static String orderSentNotificationMessage(int orderId) => isArabic
      ? 'تم إرسال طلبك رقم $orderId.'
      : 'Your order #$orderId has been sent.';

  static String returnReminderMessage(String bookName, String dueDate) =>
      isArabic
      ? 'نذكّرك بإرجاع كتاب "$bookName" في موعده المحدد $dueDate.'
      : 'Remember to return "$bookName" by $dueDate.';

  static String unreadNotificationsCount(int count) => isArabic
      ? 'الإشعارات غير المقروءة: $count'
      : 'Unread notifications: $count';

  // --- الحساب الشخصي ---

  static String get personalInformation =>
      isArabic ? 'المعلومات الشخصية' : 'Personal Information';

  static String get editProfile => isArabic ? 'تعديل الحساب' : 'Edit Profile';

  static String get settings => isArabic ? 'الإعدادات' : 'Settings';

  // --- لوحة تحكم صاحب المكتبة ---

  static String get dashboard => isArabic ? 'لوحة التحكم' : 'Dashboard';

  static String get manageBooks =>
      isArabic ? 'إدارة الكتب' : 'Books Management';

  static String get addBook => isArabic ? 'إضافة كتاب جديد' : 'Add New Book';

  static String get editBook => isArabic ? 'تعديل الكتاب' : 'Edit Book';

  static String get manageOrders =>
      isArabic ? 'إدارة الطلبيات' : 'Orders Management';

  static String get changeOrderStatus =>
      isArabic ? 'تغيير حالة الطلب' : 'Change Order Status';

  static String get changePaymentStatus =>
      isArabic ? 'تغيير حالة الدفع' : 'Change Payment Status';

  static String get borrowerName => isArabic ? 'اسم المستعير' : 'Borrower Name';

  static String get totalBooks => isArabic ? 'إجمالي الكتب' : 'Total Books';

  static String get totalOrders =>
      isArabic ? 'إجمالي الطلبيات' : 'Total Orders';

  static String get borrowedBooksCount =>
      isArabic ? 'عدد الكتب المستعارة' : 'Borrowed Books';

  // --- التقارير ---

  static String get fromDate => isArabic ? 'من تاريخ' : 'From Date';

  static String get toDate => isArabic ? 'إلى تاريخ' : 'To Date';

  static String get generateReport =>
      isArabic ? 'عرض التقرير' : 'Generate Report';

  static String get borrowedBooksReport =>
      isArabic ? 'تقرير الكتب المستعارة' : 'Borrowed Books Report';

  static String get ordersReport =>
      isArabic ? 'تقرير الطلبيات' : 'Orders Report';

  // --- الأزرار العامة ---

  static String get save => isArabic ? 'حفظ' : 'Save';

  static String get cancel => isArabic ? 'إلغاء' : 'Cancel';

  static String get delete => isArabic ? 'حذف' : 'Delete';

  static String get edit => isArabic ? 'تعديل' : 'Edit';

  static String get confirm => isArabic ? 'تأكيد' : 'Confirm';

  static String get back => isArabic ? 'رجوع' : 'Back';

  static String get next => isArabic ? 'التالي' : 'Next';

  static String get viewAll => isArabic ? 'عرض الكل' : 'View All';

  static String get close => isArabic ? 'إغلاق' : 'Close';

  static String get retry => isArabic ? 'إعادة المحاولة' : 'Retry';

  static String get favoritesSubtitle => isArabic
      ? 'كتبك المفضلة في مكان واحد'
      : 'Your favorite books in one place';

  static String get emptyFavoritesSubtitle => isArabic
      ? 'أضف الكتب التي تعجبك بالضغط على أيقونة القلب'
      : 'Add books you like by tapping the heart icon';

  static String get confirmReceipt =>
      isArabic ? 'تأكيد الاستلام' : 'Confirm Receipt';

  static String get confirmReceiptMessage =>
      isArabic ? 'هل استلمت الطلب بالفعل؟' : 'Have you received your order?';

  static String get receiptSuccess => isArabic
      ? 'تم تأكيد استلام الطلب بنجاح'
      : 'Order receipt confirmed successfully';

  static String get stepInside => isArabic ? 'تفضّل بالدخول' : 'Step Inside';

  static String get skipIntro => isArabic ? 'تخطّي' : 'Skip';

  static String get authChoiceTitle =>
      isArabic ? 'رفّك بانتظارك' : 'Your shelf awaits.';

  static String get authChoiceSubtitle =>
      isArabic ? 'سجّل دخولك لتكمل حكايتك' : 'Sign in to continue your story.';

  static String get browseAsGuest =>
      isArabic ? 'تصفّح المكتبة كزائر' : 'Browse as a guest';

  static String get telegramLinkHint => isArabic
      ? 'لاستلام الرمز عبر تلغرام، اربط رقمك أولاً.'
      : 'Link your number first to receive codes via Telegram.';

  static String get linkTelegram => isArabic ? 'ربط تلغرام' : 'Link Telegram';

  static String get telegramOpenError =>
      isArabic ? 'تعذر فتح تلغرام' : 'Could not open Telegram';

  // ================= POINTS =================

  static String get points => isArabic ? 'النقاط' : 'Points';

  static String get myPoints => isArabic ? 'نقاطي' : 'My Points';

  static String get pointsBalance =>
      isArabic ? 'رصيد نقاطي' : 'My Points Balance';

  static String get pointsHistory => isArabic ? 'سجل النقاط' : 'Points History';

  static String get viewPointsHistory =>
      isArabic ? 'عرض سجل النقاط' : 'View Points History';

  static String get pointsEarned => isArabic ? 'اكتساب نقاط' : 'Points Earned';

  static String get pointsRedeemed =>
      isArabic ? 'استخدام نقاط' : 'Points Redeemed';

  static String get emptyPointsHistory =>
      isArabic ? 'لا توجد حركات نقاط حتى الآن' : 'No points transactions yet';

  static String get pointsLoadError =>
      isArabic ? 'تعذر تحميل النقاط' : 'Unable to load points';

  static String get pointsHowToEarn =>
      isArabic ? 'كيف أكتسب النقاط؟' : 'How do I earn points?';

  static String get pointsDescription => isArabic
      ? 'اكتسب 10% من قيمة الكتب المدفوعة بالبطاقة '
            'عند إرجاعها في موعدها. '
            'تنخفض النقاط عند التأخير، '
            'ويمكن استخدامها لدفع الطلبات القادمة.'
      : 'Earn 10% of the value of books paid by card '
            'when returned on time. '
            'Late returns reduce earned points. '
            'Use points to pay for future orders.';

  static String get pointsLoadMore => isArabic ? 'عرض المزيد' : 'Load More';

  // ================= PAYMENT =================

  static String get payWithPoints =>
      isArabic ? 'الدفع بالنقاط' : 'Pay with Points';

  static String get payWithCard =>
      isArabic ? 'الدفع بالبطاقة' : 'Pay with Card';

  static String get paymentAfterConfirmation =>
      isArabic ? 'الدفع بعد تأكيد الطلب' : 'Payment after order confirmation';

  static String get insufficientPoints =>
      isArabic ? 'رصيد النقاط غير كافٍ' : 'Insufficient points balance';

  static String get requiredPoints =>
      isArabic ? 'النقاط المطلوبة' : 'Required Points';

  static String get remainingPoints =>
      isArabic ? 'الرصيد بعد الدفع' : 'Balance after payment';

  static String get confirmPointsPayment =>
      isArabic ? 'تأكيد الدفع بالنقاط' : 'Confirm Points Payment';

  static String pointsPaymentMessage(double amount) => isArabic
      ? 'سيتم خصم ${amount.toStringAsFixed(2)} نقطة من رصيدك.'
      : '${amount.toStringAsFixed(2)} points will be deducted.';

  static String get pointsPaymentSuccess =>
      isArabic ? 'تم الدفع بالنقاط بنجاح' : 'Points payment successful';

  static String get paymentFailed => isArabic
      ? 'تعذر إتمام الدفع، تحققي من حالة الطلب'
      : 'Unable to complete payment. Check order status.';

  static String get createOrderError => isArabic
      ? 'تعذر إنشاء الطلب، تحققي من البيانات والكميات'
      : 'Unable to create order. Check details and quantities.';
}
