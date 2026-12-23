import 'package:flutter/widgets.dart';

import 'saved_places.dart';

/// 行程中的地点集合，持久化结构与收藏一致。
class TripModel extends PlaceCollection {
  TripModel({Set<String>? initialIds})
      : super(
          persistenceKey: storageKey,
          initialIds: initialIds,
        );

  static const storageKey = 'wander.trips.v1';
}

/// 行程状态的 InheritedNotifier 作用域。
class TripScope extends InheritedNotifier<TripModel> {
  const TripScope({
    super.key,
    required this.model,
    required super.child,
  }) : super(notifier: model);

  final TripModel model;

  static TripModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TripScope>();
    assert(scope != null, 'TripScope 未挂载，检查 WanderApp 的 build');
    return scope!.model;
  }
}
