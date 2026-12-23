import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 收藏、行程等“地点集合”页面所需的最小数据源。
abstract interface class SavedPlaceSource {
  List<SavedPlace> get places;

  Future<void> remove(String id);
}

/// 收藏或行程中的一个地点。
///
/// 标题、副标题等保存的是三语 i18n 键；运行时再按当前语言翻译。
/// 城市包新增的点位还会携带外文原名，保证离线列表不依赖网络。
enum SavedPlaceType { city, spot }

class SavedPlace {
  const SavedPlace({
    required this.id,
    required this.titleKey,
    this.localKey,
    this.romaKey,
    this.type = SavedPlaceType.spot,
    this.latitude,
    this.longitude,
  });

  factory SavedPlace.fromJson(Map<String, dynamic> json) {
    return SavedPlace(
      id: json['id']?.toString() ?? '',
      titleKey: json['titleKey']?.toString() ?? 'spot1',
      localKey: json['localKey']?.toString(),
      romaKey: json['romaKey']?.toString(),
      type: json['type'] == 'city' ? SavedPlaceType.city : SavedPlaceType.spot,
      latitude: (json['lat'] ?? json['latitude']) as num?,
      longitude: (json['lng'] ?? json['longitude']) as num?,
    );
  }

  /// 兼容旧版只保存 ID 的收藏数据：按已知 ID 推断标题。
  factory SavedPlace.fallback(String id) {
    if (id == 'city_tokyo') {
      return SavedPlace(
        id: id,
        titleKey: 'city_name',
        romaKey: 'city_roma',
        type: SavedPlaceType.city,
      );
    }
    if (id == 'spot_demo_tokyo_2') {
      return SavedPlace(id: id, titleKey: 'spot2', romaKey: 'spot2_roma');
    }
    if (id == 'spot_demo_tokyo_3') {
      return SavedPlace(id: id, titleKey: 'spot3', romaKey: 'spot3_roma');
    }
    return SavedPlace(id: id, titleKey: 'spot1', romaKey: 'p5_roma');
  }

  final String id;
  final String titleKey;
  final String? localKey;
  final String? romaKey;
  final SavedPlaceType type;
  final num? latitude;
  final num? longitude;

  Map<String, dynamic> toJson() => {
    'id': id,
    'titleKey': titleKey,
    if (localKey != null) 'localKey': localKey,
    if (romaKey != null) 'romaKey': romaKey,
    'type': type.name,
    if (latitude != null) 'lat': latitude,
    if (longitude != null) 'lng': longitude,
  };
}

/// 收藏、行程等“地点集合”的通用状态。
abstract class PlaceCollection extends ChangeNotifier
    implements SavedPlaceSource {
  PlaceCollection({required this.persistenceKey, Set<String>? initialIds}) {
    for (final id in initialIds ?? const <String>{}) {
      _places[id] = SavedPlace.fallback(id);
    }
  }

  final String persistenceKey;
  final Map<String, SavedPlace> _places = {};

  List<SavedPlace> get places => List<SavedPlace>.unmodifiable(_places.values);

  Set<String> get ids => _places.keys.toSet();

  int get count => _places.length;

  bool contains(String id) => _places.containsKey(id);

  /// 收藏模型的旧 API 名称。
  bool isFavorite(String id) => contains(id);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawItems = prefs.getStringList(persistenceKey) ?? const <String>[];
      _places
        ..clear()
        ..addEntries(
          rawItems.map((raw) {
            final trimmed = raw.trim();
            if (trimmed.startsWith('{')) {
              try {
                final json = jsonDecode(trimmed) as Map<String, dynamic>;
                final place = SavedPlace.fromJson(json);
                if (place.id.isNotEmpty) {
                  return MapEntry(place.id, place);
                }
              } on Object {
                // 单条损坏时回退为 ID 条目，不影响其余收藏。
              }
            }
            final place = SavedPlace.fallback(raw);
            return MapEntry(place.id, place);
          }),
        );
      notifyListeners();
    } on Object {
      // 无本地存储或解析失败时保持空集合，不阻断页面。
    }
  }

  /// 已存在则移除，不存在则新增。
  Future<void> togglePlace(SavedPlace place) async {
    final removed = _places.remove(place.id);
    if (removed == null) {
      _places[place.id] = place;
    }
    notifyListeners();
    await _persist();
  }

  /// 兼容只传 ID 的旧调用；新页面应尽量传完整 [SavedPlace]。
  Future<void> toggle(Object value) async {
    if (value is SavedPlace) {
      await togglePlace(value);
    } else if (value is String) {
      await togglePlace(SavedPlace.fallback(value));
    } else {
      throw ArgumentError('toggle 只接受 SavedPlace 或 String ID');
    }
  }

  Future<void> remove(String id) async {
    final removed = _places.remove(id);
    if (removed == null) return;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = _places.values
          .map((place) => jsonEncode(place.toJson()))
          .toList();
      await prefs.setStringList(persistenceKey, encoded);
    } on Object {
      // 持久化失败时内存状态仍可用于当前会话。
    }
  }
}
