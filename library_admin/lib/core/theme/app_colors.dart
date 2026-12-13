import 'package:flutter/material.dart';

class AppColors {
  // الباليت الأساسية المعتمدة
  static const Color background = Color(0xFFF1E5D5);      // الخلفية العامة
  static const Color surface = Color(0xFFEDDBCD);         // البطاقات والحقول
  static const Color primary = Color(0xFF6B2629);         // العنابي الأساسي (الأزرار)
  static const Color darkBurgundy = Color(0xFF421518);    // العنابي الغامق (الهيدر والشريط الجانبي)
  static const Color gold = Color(0xFFC7A11C);            // الذهبي (التقييمات والتمييز)

  // ألوان النصوص
  static const Color textPrimary = Color(0xFF2B1A1D);     // النص الأساسي
  static const Color textSecondary = Color(0xFF6E5A5C);   // النص الثانوي
  static const Color textOnDark = Color(0xFFF1E5D5);      // النص فوق الخلفية العنابية

  // ألوان إضافية مساعدة (حدود ناعمة وحالات الطلبيات)
  static const Color border = Color(0xFFD9C5B4);
  static const Color statusPending = Color(0xFFD9822B);   // قيد التحضير
  static const Color statusShipped = Color(0xFF4A6FA5);   // تم الإرسال
  static const Color statusReceived = Color(0xFF3E7B52);  // مستلمة / مدفوع
  static const Color statusUnpaid = Color(0xFFB33A3A);    // غير مدفوع
}