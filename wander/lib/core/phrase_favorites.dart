import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 收藏的常用短语 ID。
class PhraseFavoritesModel extends ChangeNotifier {
  PhraseFavoritesModel({
    Set<String>? initialIds,
    this.storageKey = defaultStorageKey,
  }) : _ids = {...?initialIds};

  static const String defaultStorageKey = 'wander.phrase-favorites.v1';

  final String storageKey;
  final Set<String> _ids;

  Set<String> get ids => Set.unmodifiable(_ids);
  int get count => _ids.length;

  bool contains(String id) => _ids.contains(id);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(storageKey) ?? const <String>[];
      _ids
        ..clear()
        ..addAll(raw.where((id) => id.isNotEmpty));
      notifyListeners();
    } on Object {
      // 本地存储不可用时，当前会话仍可使用收藏。
    }
  }

  Future<bool> toggle(String id) async {
    final added = !_ids.contains(id);
    if (added) {
      _ids.add(id);
    } else {
      _ids.remove(id);
    }
    notifyListeners();
    await _persist();
    return added;
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(storageKey, _ids.toList());
    } on Object {
      // 收藏状态先保存在内存中，不阻塞界面反馈。
    }
  }
}

/// 短语收藏状态作用域。
class PhraseFavoritesScope extends InheritedNotifier<PhraseFavoritesModel> {
  const PhraseFavoritesScope({
    super.key,
    required this.model,
    required super.child,
  }) : super(notifier: model);

  final PhraseFavoritesModel model;

  static PhraseFavoritesModel of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<PhraseFavoritesScope>();
    assert(scope != null, 'PhraseFavoritesScope 未挂载');
    return scope!.model;
  }
}
