import 'package:flutter/material.dart';

import 'tokens.dart';

/// 只做一件事：把原型里的 :root 令牌翻译成两套 ThemeData。
/// 页面里不允许出现自定义颜色。
class WTheme {
  WTheme._();

  static const _shapeCard = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(WRadius.r3)),
  );

  static ThemeData light() => _base(
        brightness: Brightness.light,
        scheme: const ColorScheme(
          brightness: Brightness.light,
          primary: WColor.primary,
          onPrimary: WColor.onPrimary,
          secondary: WColor.secondary,
          onSecondary: WColor.onPrimary,
          error: WColor.error,
          onError: WColor.onPrimary,
          surface: WColor.surface,
          onSurface: WColor.onSurface,
          outline: WColor.outline,
          surfaceContainerHighest: WColor.surfaceVariant,
        ),
        scaffold: WColor.surfaceVariant,
      );

  static ThemeData dark() => _base(
        brightness: Brightness.dark,
        scheme: const ColorScheme(
          brightness: Brightness.dark,
          primary: WColor.darkPrimary,
          onPrimary: WColor.darkSurface,
          secondary: WColor.darkPrimary,
          onSecondary: WColor.darkSurface,
          error: WColor.error,
          onError: WColor.darkOnSurface,
          surface: WColor.darkSurface,
          onSurface: WColor.darkOnSurface,
          outline: WColor.darkOutline,
          surfaceContainerHighest: WColor.darkSurfaceVariant,
        ),
        scaffold: WColor.darkSurfaceVariant,
      );

  static ThemeData _base({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color scaffold,
  }) {
    final text = TextTheme(
      displaySmall: WType.h1,
      headlineSmall: WType.h2,
      titleMedium: WType.title,
      bodyMedium: WType.body,
      bodySmall: WType.caption,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: text,
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: WSize.appBar,
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        titleTextStyle: WType.title.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: _shapeCard.copyWith(
          side: BorderSide(color: scheme.outline, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(WSize.button),
          shape: const StadiumBorder(),
          textStyle: WType.body.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(WSize.button),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.outline, width: 1),
          textStyle: WType.body,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: WSize.navBar,
        backgroundColor: scheme.surface,
        elevation: 0,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll(WType.caption),
      ),
      tabBarTheme: const TabBarThemeData(
        labelPadding: EdgeInsets.zero,
        indicatorSize: TabBarIndicatorSize.label,
      ),
      dividerTheme: DividerThemeData(color: scheme.outline, thickness: 1, space: 1),
    );
  }
}
