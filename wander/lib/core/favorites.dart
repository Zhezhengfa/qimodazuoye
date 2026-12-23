import 'package:flutter/widgets.dart';

import 'saved_places.dart';

/// 收藏的地点集合，内存中即时更新，异步持久化到本地。
///
/// 用 [FavoritesScope] 下发，页面通过 `FavoritesScope.of(context)`
/// 读取并在收藏变化时自动重建。
class FavoritesModel extends PlaceCollection {
  FavoritesModel({Set<String>? initialIds})
      : super(
          persistenceKey: storageKey,
          initialIds: initialIds,
        );

  static const storageKey = 'wander.favorites.v1';
}

/// 收藏状态的 InheritedNotifier 作用域。
class FavoritesScope extends InheritedNotifier<FavoritesModel> {
  const FavoritesScope({
    super.key,
    required this.model,
    required super.child,
  }) : super(notifier: model);

  final FavoritesModel model;

  static FavoritesModel of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<FavoritesScope>();
    assert(scope != null, 'FavoritesScope 未挂载，检查 WanderApp 的 build');
    return scope!.model;
  }
}
