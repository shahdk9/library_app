import 'package:flutter/material.dart';
import 'package:library_app/core/constants/app_sizes.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';
import 'package:library_app/views/admin/screens/books.dart';
import 'package:library_app/views/admin/screens/categories.dart';
import 'package:library_app/views/admin/screens/orders.dart';
import 'package:library_app/views/admin/screens/overview.dart';
import 'package:library_app/views/admin/screens/reports.dart';

import '../widgets/logout_dialog.dart';

class AdminLayout extends StatefulWidget {
  const AdminLayout({super.key});

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  int index = 0;

  bool? rtl;

  double textScale = 1;
    late Future<void> _catalogFuture;

  @override
  void initState() {
    super.initState();

    _catalogFuture = store.loadCatalog();
  }

  Widget settings() {
    return page([
      panel(
        AppStrings.language,
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('العربية')),
            ButtonSegment(value: false, label: Text('English')),
          ],
          selected: {AppStrings.isArabic},
          onSelectionChanged: (s) {
            store.update(() {
              AppStrings.isArabic = s.first;
              rtl = null;
            });
          },
        ),
      ),

      panel(
        tr('اتجاه الواجهة', 'Layout direction'),
        SwitchListTile(
          title: const Text('RTL'),
          value: rtl ?? AppStrings.isArabic,
          onChanged: (v) {
            setState(() => rtl = v);
          },
        ),
      ),

      panel(
        tr('حجم الخط', 'Text size'),
        Slider(
          value: textScale,
          min: .9,
          max: 1.3,
          divisions: 4,
          label: '${(textScale * 100).round()}%',
          onChanged: (v) {
            setState(() => textScale = v);
          },
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(
            textDirection: (rtl ?? AppStrings.isArabic)
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: Builder(builder: shell),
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
      padding: const EdgeInsets.all(12),

      children: [
        Card(
          color: AppColors.background,

          child: Image.asset(
            'assets/images/logo.png',

            height: 120,

            fit: BoxFit.contain,

            errorBuilder: (_, _, _) {
              return const SizedBox(
                height: 120,

                child: Icon(
                  Icons.menu_book,
                  size: 60,
                  color: AppColors.primary,
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        for (final (i, item) in items.indexed)
          Material(
            type: MaterialType.transparency,

            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  AppSizes.buttonRadius,
                ),
              ),

              selected: i == index,

              selectedTileColor: AppColors.primary,

              leading: Icon(
                item.$1,

                color: i == index
                    ? AppColors.gold
                    : AppColors.textOnDark,
              ),

              title: Text(
                item.$2,

                style: const TextStyle(
                  color: AppColors.textOnDark,
                ),
              ),

              onTap: () {
  setState(() => index = i);
},
            ),
          ),

        const SizedBox(height: 24),

        const Divider(
          color: AppColors.textOnDark,
          thickness: 0.5,
        ),

        Material(
          type: MaterialType.transparency,

          child: ListTile(
            leading: const Icon(
              Icons.logout,
              color: AppColors.textOnDark,
            ),

            title: Text(
              AppStrings.logout,

              style: const TextStyle(
                color: AppColors.textOnDark,
              ),
            ),

            onTap: () {
              showLogoutDialog(context);
            },
          ),
        ),
      ],
    ),
  );
}
final body = FutureBuilder<void>(
  future: _catalogFuture,
  builder: (context, snapshot) {
    if (snapshot.connectionState ==
        ConnectionState.waiting) {
      return const Center(
        child: CircularProgressIndicator(),
      );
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
                  _catalogFuture =
                      store.loadCatalog();
                });
              },
              child: Text(
                tr('إعادة المحاولة', 'Retry'),
              ),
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
              ),
              body: body,
            ),
          ),
        ],
      ),
    );
  }
}
