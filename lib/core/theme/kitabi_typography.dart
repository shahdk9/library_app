import 'package:flutter/material.dart';

import 'app_strings.dart';

/// Typography for the reader's mobile screens only.
/// The welcome screen and admin dashboard keep the original AppTheme.
class KitabiTypography extends StatelessWidget {
  const KitabiTypography({super.key, required this.builder});

  final WidgetBuilder builder;

  static String get headingFamily =>
      AppStrings.isArabic ? 'KitabiAmiri' : 'KitabiCormorant';
  static String get bodyFamily =>
      AppStrings.isArabic ? 'KitabiPlexArabic' : 'KitabiLora';

  static List<String> get headingFallback => AppStrings.isArabic
      ? const ['KitabiCormorant', 'Cairo']
      : const ['KitabiAmiri', 'Cairo'];
  static List<String> get bodyFallback => AppStrings.isArabic
      ? const ['KitabiLora', 'Cairo']
      : const ['KitabiPlexArabic', 'Cairo'];

  static TextStyle? _body(TextStyle? style) => style?.copyWith(
        fontFamily: bodyFamily,
        fontFamilyFallback: bodyFallback,
      );

  static TextStyle? _heading(TextStyle? style) => style?.copyWith(
        fontFamily: headingFamily,
        fontFamilyFallback: headingFallback,
      );

  static TextTheme _textTheme(TextTheme old) => old.copyWith(
        displayLarge: _heading(old.displayLarge),
        displayMedium: _heading(old.displayMedium),
        displaySmall: _heading(old.displaySmall),
        headlineLarge: _heading(old.headlineLarge),
        headlineMedium: _heading(old.headlineMedium),
        headlineSmall: _heading(old.headlineSmall),
        titleLarge: _heading(old.titleLarge),
        titleMedium: _heading(old.titleMedium),
        titleSmall: _heading(old.titleSmall),
        bodyLarge: _body(old.bodyLarge),
        bodyMedium: _body(old.bodyMedium),
        bodySmall: _body(old.bodySmall),
        labelLarge: _body(old.labelLarge),
        labelMedium: _body(old.labelMedium),
        labelSmall: _body(old.labelSmall),
      );

  static WidgetStateProperty<TextStyle?>? _bodyStates(
    WidgetStateProperty<TextStyle?>? old,
  ) {
    if (old == null) return null;
    return WidgetStateProperty.resolveWith<TextStyle?>(
      (states) => _body(old.resolve(states)),
    );
  }

static ButtonStyle? _buttonStyle(ButtonStyle? old) {
  if (!AppStrings.isArabic) {
    return old?.copyWith(
      textStyle: _bodyStates(old.textStyle),
    );
  }

  return (old ?? const ButtonStyle()).copyWith(
    textStyle: WidgetStateProperty.resolveWith<TextStyle?>(
      (states) {
        final style =
            old?.textStyle?.resolve(states) ??
            const TextStyle();

        final size = style.fontSize ?? 14;

        return style.copyWith(
          fontFamily: 'KitabiAmiri',
          fontFamilyFallback: headingFallback,
          fontSize: size < 16 ? 16.0 : size,
          fontWeight: FontWeight.w700,
        );
      },
    ),
  );
}

  static ThemeData mobileTheme(ThemeData base) {
    final input = base.inputDecorationTheme;
    return base.copyWith(
      textTheme: _textTheme(base.textTheme),
      primaryTextTheme: _textTheme(base.primaryTextTheme),
      appBarTheme: base.appBarTheme.copyWith(
        titleTextStyle: _heading(base.appBarTheme.titleTextStyle),
        toolbarTextStyle: _body(base.appBarTheme.toolbarTextStyle),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _buttonStyle(base.elevatedButtonTheme.style),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _buttonStyle(base.outlinedButtonTheme.style),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _buttonStyle(base.textButtonTheme.style),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: _buttonStyle(base.filledButtonTheme.style),
      ),
      inputDecorationTheme: input.copyWith(
        hintStyle: _body(input.hintStyle),
        labelStyle: _body(input.labelStyle),
        floatingLabelStyle: _body(input.floatingLabelStyle),
        errorStyle: _body(input.errorStyle),
        helperStyle: _body(input.helperStyle),
        counterStyle: _body(input.counterStyle),
      ),
      navigationBarTheme: base.navigationBarTheme.copyWith(
        labelTextStyle: _bodyStates(base.navigationBarTheme.labelTextStyle),
      ),
      chipTheme: base.chipTheme.copyWith(
        labelStyle: _body(base.chipTheme.labelStyle),
        secondaryLabelStyle: _body(base.chipTheme.secondaryLabelStyle),
      ),
      snackBarTheme: base.snackBarTheme.copyWith(
        contentTextStyle: _body(base.snackBarTheme.contentTextStyle),
      ),
      listTileTheme: base.listTileTheme.copyWith(
        titleTextStyle: _body(base.listTileTheme.titleTextStyle),
        subtitleTextStyle: _body(base.listTileTheme.subtitleTextStyle),
        leadingAndTrailingTextStyle:
            _body(base.listTileTheme.leadingAndTrailingTextStyle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
        data: mobileTheme(Theme.of(context)),
        child: Builder(builder: builder),
      );
}
