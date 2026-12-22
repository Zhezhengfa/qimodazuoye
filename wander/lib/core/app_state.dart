import 'package:flutter/material.dart';

import 'i18n.dart';

/// 全局设置：语言 + 主题。用 InheritedWidget 下发，避免额外状态管理依赖。
class AppSettings {
  const AppSettings({this.lang = 'zh', this.themeMode = ThemeMode.light});

  final String lang;
  final ThemeMode themeMode;

  AppSettings copyWith({String? lang, ThemeMode? themeMode}) => AppSettings(
        lang: lang ?? this.lang,
        themeMode: themeMode ?? this.themeMode,
      );
}

class WScope extends InheritedWidget {
  const WScope({
    super.key,
    required this.settings,
    required this.setLang,
    required this.setTheme,
    required super.child,
  });

  final AppSettings settings;
  final void Function(String lang) setLang;
  final void Function(ThemeMode mode) setTheme;

  static WScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WScope>();
    assert(scope != null, 'WScope 未挂载，检查 WanderApp 的 build');
    return scope!;
  }

  @override
  bool updateShouldNotify(WScope old) =>
      old.settings.lang != settings.lang ||
      old.settings.themeMode != settings.themeMode;
}

/// 页面里统一用它取文案：context.tr('search')
extension WTranslate on BuildContext {
  String tr(String key) => AppStrings.of(WScope.of(this).settings.lang, key);

  String get lang => WScope.of(this).settings.lang;
}
