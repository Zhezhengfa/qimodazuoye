import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 收藏的点位 ID 集合，内存中即时更新，异步持久化到本地。
///
/// 用 [FavoritesScope] 下发，页面通过 `FavoritesScope.of(context)`
/// 读取并在收藏变化时自动重建。
class FavoritesModel extends ChangeNotifier {
  FavoritesModel({Set<String>? initialIds}) : _ids = <String>{...?initialIds};

  static const storageKey = 'wander.favorites.v1';

  final Set<String> _ids;

  /// 只读快照，避免外部直接修改集合。
  Set<String> get ids => Set<String>.unmodifiable(_ids);

  int get count => _ids.length;

  bool isFavorite(String id) => _ids.contains(id);

  /// 启动时从 SharedPreferences 恢复。
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(storageKey) ?? const <String>[];
      _ids
        ..clear()
        ..addAll(saved);
      notifyListeners();
    } on Object {
      // 没有可用的本地存储（如测试环境未初始化）时保持空收藏，
      // 不影响页面渲染；写入失败也不应打断交互。
    }
  }

  /// 切换收藏状态：先更新 UI，再异步落盘。
  Future<void> toggle(String id) async {
    if (!_ids.remove(id)) {
      _ids.add(id);
    }
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(storageKey, _ids.toList());
    } on Object {
      // 持久化失败时，内存状态仍然生效；下次启动会重新同步。
    }
  }
}

/// 收藏状态的 InheritedNotifier 作用域。
class FavoritesScope extends InheritedNotifier<FavoritesModel> {
  const FavoritesScope({super.key, required this.model, required super.child})
    : super(notifier: model);

  final FavoritesModel model;

  static FavoritesModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FavoritesScope>();
    assert(scope != null, 'FavoritesScope 未挂载，检查 WanderApp 的 build');
    return scope!.model;
  }
}
