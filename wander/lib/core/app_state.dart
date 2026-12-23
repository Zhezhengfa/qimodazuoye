import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'i18n.dart';

/// 全局设置：语言与主题。
///
/// 状态变化通过 [ChangeNotifier] 通知 [WScope] 的子树重建，
/// 并异步持久化到本地，下次启动自动恢复。
class AppSettingsModel extends ChangeNotifier {
  AppSettingsModel({this.lang = 'zh', this.themeMode = ThemeMode.light});

  static const langStorageKey = 'wander.lang.v1';
  static const themeStorageKey = 'wander.theme_mode.v1';

  String lang;
  ThemeMode themeMode;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLang = prefs.getString(langStorageKey);
      if (savedLang != null && AppStrings.supported.contains(savedLang)) {
        lang = savedLang;
      }

      final savedTheme = prefs.getString(themeStorageKey);
      if (savedTheme != null) {
        themeMode = ThemeMode.values.firstWhere(
          (mode) => mode.name == savedTheme,
          orElse: () => ThemeMode.system,
        );
      }
      notifyListeners();
    } on Object {
      // 本地存储不可用时使用默认设置，不阻断首帧。
    }
  }

  Future<void> setLang(String value) async {
    if (value == lang || !AppStrings.supported.contains(value)) return;
    lang = value;
    notifyListeners();
    await _saveString(langStorageKey, value);
  }

  Future<void> setTheme(ThemeMode mode) async {
    if (mode == themeMode) return;
    themeMode = mode;
    notifyListeners();
    await _saveString(themeStorageKey, mode.name);
  }

  Future<void> _saveString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } on Object {
      // 持久化失败不影响本次运行中的状态。
    }
  }
}

/// 语言 / 主题作用域。页面通过 `WScope.of(context)` 读取设置模型。
class WScope extends InheritedNotifier<AppSettingsModel> {
  const WScope({super.key, required this.model, required super.child})
    : super(notifier: model);

  final AppSettingsModel model;

  static AppSettingsModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WScope>();
    assert(scope != null, 'WScope 未挂载，检查 WanderApp 的 build');
    return scope!.model;
  }
}

/// 页面里统一用它取文案：context.tr('search')
extension WTranslate on BuildContext {
  String tr(String key) => AppStrings.of(WScope.of(this).lang, key);

  String get lang => WScope.of(this).lang;
}
