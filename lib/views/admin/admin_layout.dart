import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';
import 'package:library_app/views/admin/screens/books.dart';
import 'package:library_app/views/admin/screens/categories.dart';
import 'package:library_app/views/admin/screens/orders.dart';
import 'package:library_app/views/admin/screens/overview.dart';
import 'package:library_app/views/admin/screens/reports.dart';
import 'package:get/get.dart';
import 'package:library_app/controllers/auth_controller.dart';
import 'package:library_app/core/theme/kitabi_typography.dart';

import '../widgets/logout_dialog.dart';
import '../../controllers/notification_controller.dart';
import '../customer/notifications_screen.dart';

class AdminLayout extends StatefulWidget {
  const AdminLayout({super.key});
  static const Color _adminGold = Color(0xFFD8B365);

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  int index = 0;

  double textScale = 1;
  late Future<void> _catalogFuture;
  late final NotificationController _notificationController;

  @override
  void initState() {
    super.initState();

    _notificationController = Get.find<NotificationController>();

    _notificationController.refreshNotifications();
    _notificationController.startPolling();

    _catalogFuture = store.loadAdminData();
  }

  @override
  void dispose() {
    _notificationController.stopPolling();

    super.dispose();
  }

 Future<void> _openNotifications() async {
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => NotificationsScreen(
        onOpenOrder: (orderId) async {
          if (!mounted) return;

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                backgroundColor: AppColors.background,
                appBar: AppBar(
                  title: Text(
                    AppStrings.isArabic
                        ? 'الطلب رقم $orderId'
                        : 'Order #$orderId',
                  ),
                ),
                body: OrdersScreen(
                  initialOrderId: orderId,
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  if (!mounted) return;

  await _notificationController.refreshNotifications();
}
  Widget settings() {
    final auth = Get.find<AuthController>();

    Widget sectionTitle(String title) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      );
    }

    Widget settingsCard(Widget child) {
      return Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
    }

    Widget iconBox(IconData icon, {Color color = AppColors.primary}) {
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Admin account
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.darkBurgundy, AppColors.primary],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 36,
                      backgroundColor: AppColors.background,
                      child: Icon(
                        Icons.person_outline_rounded,
                        size: 38,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(width: 20),

                    Expanded(
                      child: Obx(() {
                        final user = auth.currentUser.value;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.fullName ??
                                  tr('مدير المكتبة', 'Administrator'),
                              style: const TextStyle(
                                color: AppColors.textOnDark,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              user?.mobile ?? '',
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                color: AppColors.textOnDark,
                                fontSize: 14,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              tr('مدير المكتبة', 'Library Manager'),
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              sectionTitle(tr('التفضيلات', 'Preferences')),

              settingsCard(
                Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      leading: iconBox(Icons.language_rounded),
                      title: Text(
                        AppStrings.language,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        tr('تغيير لغة عرض التطبيق', 'Change display language'),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppStrings.currentLangLabel,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                        ],
                      ),
                      onTap: () {
                        store.update(() {
                          AppStrings.toggleLanguage();
                        });
                      },
                    ),

                    const Divider(indent: 18, endIndent: 18),

                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              iconBox(Icons.text_fields_rounded),

                              const SizedBox(width: 14),

                              Expanded(
                                child: Text(
                                  tr('حجم الخط', 'Text size'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              Text(
                                '${(textScale * 100).round()}%',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          Slider(
                            value: textScale,
                            min: 0.9,
                            max: 1.3,
                            divisions: 4,
                            activeColor: AppColors.primary,
                            inactiveColor: AppColors.border,
                            onChanged: (value) {
                              setState(() {
                                textScale = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              sectionTitle(tr('الحساب', 'Account')),

              settingsCard(
                ListTile(
                  contentPadding: const EdgeInsets.all(18),
                  leading: iconBox(Icons.logout_rounded),
                  title: Text(
                    AppStrings.logout,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.primary,
                    size: 15,
                  ),
                  onTap: () {
                    showLogoutDialog(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final theme = KitabiTypography.mobileTheme(Theme.of(context));

        return Theme(
          data: theme.copyWith(
            dataTableTheme: theme.dataTableTheme.copyWith(
              headingTextStyle: TextStyle(
                fontFamily: KitabiTypography.bodyFamily,
                fontFamilyFallback: KitabiTypography.bodyFallback,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              dataTextStyle: TextStyle(
                fontFamily: KitabiTypography.bodyFamily,
                fontFamilyFallback: KitabiTypography.bodyFallback,
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),

            snackBarTheme: theme.snackBarTheme.copyWith(
              contentTextStyle: TextStyle(
                fontFamily: KitabiTypography.bodyFamily,
                fontFamilyFallback: KitabiTypography.bodyFallback,
                color: AppColors.textOnDark,
                fontSize: 14,
              ),
            ),
          ),

          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: Directionality(
              textDirection: AppStrings.textDirection,
              child: Builder(builder: shell),
            ),
          ),
        );
      },
    );
  }

  Widget shell(BuildContext context) {
    final items = [
      (Icons.dashboard, AppStrings.dashboard),
      (Icons.menu_book, AppStrings.manageBooks),
      (Icons.category, AppStrings.categories),
      (Icons.receipt_long, AppStrings.manageOrders),
      (Icons.people, tr('المستخدمون', 'Users')),
      (Icons.inventory_2, tr('المخزون', 'Inventory')),
      (Icons.bar_chart, AppStrings.reports),
      (Icons.settings, AppStrings.settings),
    ];

    Widget menu(BuildContext c) {
      return Material(
        color: AppColors.darkBurgundy,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            // Kitabi Logo
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.auto_stories_rounded,
                    color: AdminLayout._adminGold,
                    size: 38,
                  ),

                  const SizedBox(width: 12),

                  Text(
                    AppStrings.appName,
                    style: TextStyle(
                      fontFamily: KitabiTypography.headingFamily,
                      fontFamilyFallback: KitabiTypography.headingFallback,
                      color: AppColors.textOnDark,
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      letterSpacing: AppStrings.isArabic ? 0 : 1.5,
                    ),
                  ),
                ],
              ),
            ),

            Divider(color: AppColors.textOnDark.withValues(alpha: 0.18)),

            const SizedBox(height: 18),

            // Navigation items
            for (final (i, item) in items.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Material(
                  color: Colors.transparent,
                  child: ListTile(
                    dense: true,

                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),

                    selected: i == index,
                    selectedTileColor: AppColors.primary,

                    leading: Icon(
                      item.$1,
                      size: 22,
                      color: i == index
                          ? AdminLayout._adminGold
                          : AppColors.textOnDark,
                    ),

                    title: Text(
                      item.$2,
                      style: TextStyle(
                        fontFamily: KitabiTypography.bodyFamily,
                        fontFamilyFallback: KitabiTypography.bodyFallback,
                        color: AppColors.textOnDark,
                        fontSize: 14,
                        fontWeight: i == index
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),

                    onTap: () {
                      setState(() {
                        index = i;
                      });
                    },
                  ),
                ),
              ),
          ],
        ),
      );
    }

    final body = FutureBuilder<void>(
      future: _catalogFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr(
                    'تعذر تحميل بيانات المكتبة',
                    'Failed to load library data',
                  ),
                ),

                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _catalogFuture = store.loadAdminData();
                    });
                  },
                  child: Text(tr('إعادة المحاولة', 'Retry')),
                ),
              ],
            ),
          );
        }

        return switch (index) {
          0 => dashboardScreen(),
          1 => const BooksScreen(),
          2 => const CategoriesScreen(),
          3 => const OrdersScreen(),
          4 => usersScreen(context),
          5 => inventoryScreen(context),
          6 => const ReportsScreen(),
          _ => settings(),
        };
      },
    );

    return Scaffold(
      body: Row(
        children: [
          SizedBox(width: 250, child: menu(context)),
          Expanded(
            child: Scaffold(
              appBar: AppBar(
                title: Text('${AppStrings.appName} — ${items[index].$2}'),
                centerTitle: true,

                actions: [
                  Obx(() {
                    final count = _notificationController.unreadCount.value;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            tooltip: AppStrings.notifications,
                            onPressed: _openNotifications,
                            icon: const Icon(
                              Icons.notifications_outlined,
                              color: AppColors.primary,
                              size: 26,
                            ),
                          ),

                          if (count > 0)
                            PositionedDirectional(
                              top: 2,
                              end: 2,
                              child: IgnorePointer(
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 17,
                                    minHeight: 17,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 2,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: AppColors.gold,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    count > 99 ? '99+' : '$count',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.darkBurgundy,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
              body: body,
            ),
          ),
        ],
      ),
    );
  }
}
