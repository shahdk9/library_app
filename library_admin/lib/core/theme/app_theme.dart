
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Cairo',

      // نظام الألوان الأساسي
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.gold,
        surface: AppColors.surface,
        onPrimary: AppColors.textOnDark,
        onSurface: AppColors.textPrimary,
        error: AppColors.statusUnpaid,
      ),

      // شريط العنوان العلوي
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        iconTheme: IconThemeData(
          color: AppColors.primary,
          size: 24,
        ),
      ),

      // البطاقات
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: AppColors.border,
            width: 0.8,
          ),
        ),
      ),

      // الأزرار الأساسية
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnDark,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textSecondary,
          elevation: 0,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // الأزرار ذات الحدود
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(0, 48),
          side: const BorderSide(
            color: AppColors.primary,
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // الأزرار النصية
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // حقول الإدخال
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,

        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),

        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),

        floatingLabelStyle: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),

        prefixIconColor: AppColors.primary,
        suffixIconColor: AppColors.textSecondary,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.statusUnpaid,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.statusUnpaid,
            width: 1.5,
          ),
        ),

        errorStyle: const TextStyle(
          color: AppColors.statusUnpaid,
          fontSize: 12,
        ),
      ),

      // تنسيق النصوص
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: AppColors.darkBurgundy,
          fontSize: 36,
          fontWeight: FontWeight.bold,
        ),

        headlineLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),

        headlineMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),

        headlineSmall: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),

        titleLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),

        titleMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),

        titleSmall: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),

        bodyLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
        ),

        bodyMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
        ),

        bodySmall: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),

        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),

        labelSmall: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
        ),
      ),

      // شريط التنقل السفلي
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.border,
        elevation: 0,
        height: 70,

        iconTheme: WidgetStateProperty.resolveWith(
          (states) {
            final isSelected =
                states.contains(WidgetState.selected);

            return IconThemeData(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.textSecondary,
              size: 24,
            );
          },
        ),

        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) {
            final isSelected =
                states.contains(WidgetState.selected);

            return TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: isSelected
                  ? FontWeight.bold
                  : FontWeight.normal,
              color: isSelected
                  ? AppColors.primary
                  : AppColors.textSecondary,
            );
          },
        ),
      ),

      // أزرار التصنيفات
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary,
        disabledColor: AppColors.border,
        checkmarkColor: AppColors.textOnDark,

        labelStyle: const TextStyle(
          fontFamily: 'Cairo',
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),

        secondaryLabelStyle: const TextStyle(
          fontFamily: 'Cairo',
          color: AppColors.textOnDark,
          fontSize: 13,
        ),

        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),

        side: const BorderSide(
          color: AppColors.border,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),

      // الأيقونات
      iconTheme: const IconThemeData(
        color: AppColors.primary,
        size: 24,
      ),

      // الفواصل
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),

      // زر الإضافة العائم
      floatingActionButtonTheme:
          const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnDark,
        elevation: 2,
      ),

      // النوافذ المنبثقة
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),

      // اختيار التاريخ
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.darkBurgundy,
        headerForegroundColor: AppColors.textOnDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),

      // الرسائل المؤقتة
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkBurgundy,
        contentTextStyle: const TextStyle(
          fontFamily: 'Cairo',
          color: AppColors.textOnDark,
          fontSize: 14,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // القوائم المنسدلة المنبثقة
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // القوائم وعناصر الحساب
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.primary,
        textColor: AppColors.textPrimary,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 4,
        ),
      ),

      // الشريط الجانبي لصاحب المكتبة
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.darkBurgundy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      // الجداول في لوحة التحكم
      dataTableTheme: DataTableThemeData(
        headingRowColor: const WidgetStatePropertyAll(
          AppColors.surface,
        ),

        headingTextStyle: const TextStyle(
          fontFamily: 'Cairo',
          color: AppColors.textPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),

        dataTextStyle: const TextStyle(
          fontFamily: 'Cairo',
          color: AppColors.textPrimary,
          fontSize: 13,
        ),

        dividerThickness: 0.8,
        headingRowHeight: 56,
        dataRowMinHeight: 52,
        dataRowMaxHeight: 72,
        columnSpacing: 24,
        horizontalMargin: 16,
      ),
    );
  }
}
