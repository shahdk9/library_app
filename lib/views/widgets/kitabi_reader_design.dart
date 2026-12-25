import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';

/// Reader-only visual layer. It inherits the installed KitabiTypography
/// and never changes the original dashboard/welcome theme.
class KitabiReaderDesign extends StatelessWidget {
  const KitabiReaderDesign({super.key, required this.builder});

  final WidgetBuilder builder;

  static const paper = Color(0xFFF8EBD9);
  static const card = Color(0xFFFFF8EE);
  static const softBorder = Color(0xFFE6D5C4);

  static OutlineInputBorder _border(Color color, [double width = .8]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  static ButtonStyle _pill(ButtonStyle? old, {bool filled = false}) {
    return (old ?? const ButtonStyle()).copyWith(
      minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      elevation: WidgetStatePropertyAll(filled ? 2.0 : 0.0),
      shadowColor: const WidgetStatePropertyAll(Color(0x336B2629)),
    );
  }

  static ThemeData readerTheme(ThemeData base) {
    final appBar = base.appBarTheme;
    return base.copyWith(
      scaffoldBackgroundColor: paper,
      appBarTheme: appBar.copyWith(
        backgroundColor: paper,
        foregroundColor: AppColors.darkBurgundy,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: (appBar.titleTextStyle ?? base.textTheme.titleLarge)
            ?.copyWith(
              color: AppColors.darkBurgundy,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
        iconTheme: const IconThemeData(
          color: AppColors.darkBurgundy,
          size: 22,
        ),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: card,
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0x25421518),
        elevation: 1.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: softBorder, width: .65),
        ),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: card,
        prefixIconColor: AppColors.textSecondary,
        suffixIconColor: AppColors.textSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: _border(softBorder),
        enabledBorder: _border(softBorder),
        focusedBorder: _border(AppColors.primary, 1.4),
        errorBorder: _border(AppColors.statusUnpaid),
        focusedErrorBorder: _border(AppColors.statusUnpaid, 1.4),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _pill(base.elevatedButtonTheme.style, filled: true),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _pill(base.outlinedButtonTheme.style),
      ),
      navigationBarTheme: base.navigationBarTheme.copyWith(
        backgroundColor: paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 62,
      ),
      dividerTheme: base.dividerTheme.copyWith(
        color: AppColors.border,
        thickness: .7,
        space: 1,
      ),
      listTileTheme: base.listTileTheme.copyWith(
        iconColor: AppColors.primary,
        textColor: AppColors.textPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
        data: readerTheme(Theme.of(context)),
        child: Builder(builder: builder),
      );
}

/// Quiet paper header for sections that previously had a large burgundy block.
class KitabiSectionHeader extends StatelessWidget {
  const KitabiSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.onBack,
    this.subtitle,
  });

  final String title;
  final IconData icon;
  final VoidCallback onBack;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: BackButton(
              color: AppColors.darkBurgundy,
              onPressed: onBack,
            ),
          ),
        ),
        Icon(icon, color: AppColors.primary, size: 32),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(
              color: AppColors.darkBurgundy,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
            child: Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ),
      ],
    );
  }
}

/// Decorative empty-state icon, without changing the existing empty-state text.
class KitabiEmptyIcon extends StatelessWidget {
  const KitabiEmptyIcon({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 108,
        height: 108,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [Color(0xFFEAD5C2), Color(0x00EAD5C2)],
            radius: .72,
          ),
        ),
        child: Icon(icon, size: 53, color: AppColors.textSecondary),
      );
}
