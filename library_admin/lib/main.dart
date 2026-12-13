import 'package:flutter_localizations/flutter_localizations.dart';
import 'app.dart';
import 'core/theme/app_theme.dart';
import 'screens/books.dart';
import 'screens/categories.dart';
import 'screens/orders.dart';
import 'screens/overview.dart';
import 'screens/reports.dart';

void main() => runApp(const AdminApp());

class AdminApp extends StatefulWidget {
  const AdminApp({super.key});
  @override
  State<AdminApp> createState() => _AdminState();
}

class _AdminState extends State<AdminApp> {
  int index = 0;
  bool? rtl; // null = follow language
  double textScale = 1;

  Widget settings() => page([
        panel(AppStrings.language, SegmentedButton<bool>(
          segments: const [ButtonSegment(value: true, label: Text('العربية')), ButtonSegment(value: false, label: Text('English'))],
          selected: {AppStrings.isArabic},
          onSelectionChanged: (s) => store.update(() {
            AppStrings.isArabic = s.first;
            rtl = null;
          }),
        )),
        panel(tr('اتجاه الواجهة', 'Layout direction'), SwitchListTile(
          title: const Text('RTL'),
          value: rtl ?? AppStrings.isArabic,
          onChanged: (v) => setState(() => rtl = v),
        )),
        panel(tr('حجم الخط', 'Text size'), Slider(value: textScale, min: .9, max: 1.3, divisions: 4, label: '${(textScale * 100).round()}%', onChanged: (v) => setState(() => textScale = v))),
      ]);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (_, _) => MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: Locale(AppStrings.isArabic ? 'ar' : 'en'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(textScale)),
            child: Directionality(textDirection: (rtl ?? AppStrings.isArabic) ? TextDirection.rtl : TextDirection.ltr, child: child!),
          ),
          home: Builder(builder: shell),
        ),
      );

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
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    Widget menu(BuildContext c) => Material(
          color: AppColors.darkBurgundy,
          child: ListView(padding: const EdgeInsets.all(12), children: [
            Card(color: AppColors.background, child: Image.asset('assets/images/logo.png', height: 120)),
            for (final (i, item) in items.indexed)
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.buttonRadius)),
                selected: i == index,
                selectedTileColor: AppColors.primary,
                leading: Icon(item.$1, color: i == index ? AppColors.gold : AppColors.textOnDark),
                title: Text(item.$2, style: const TextStyle(color: AppColors.textOnDark)),
                onTap: () {
                  setState(() => index = i);
                  if (!wide) Navigator.pop(c);
                },
              ),
          ]),
        );
    final body = switch (index) {
      0 => dashboardScreen(),
      1 => BooksScreen(),
      2 => CategoriesScreen(),
      3 => OrdersScreen(),
      4 => usersScreen(context),
      5 => inventoryScreen(context),
      6 => ReportsScreen(),
      _ => settings(),
    };
    return Scaffold(
      appBar: AppBar(title: Text('${AppStrings.appName} — ${items[index].$2}')),
      drawer: wide ? null : Drawer(child: Builder(builder: menu)),
      body: Row(children: [
        if (wide) SizedBox(width: 250, child: menu(context)),
        Expanded(child: body),
      ]),
    );
  }
}
