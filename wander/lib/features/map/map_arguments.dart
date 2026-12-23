import '../../core/geo.dart';
import '../../core/saved_places.dart';

/// 从点位详情进入地图时携带的目标信息。
class MapArguments {
  const MapArguments({
    this.targetId,
    this.titleKey,
    this.localKey,
    this.romaKey,
    this.point,
    this.initialStops = const [],
  });

  factory MapArguments.fromPlace(SavedPlace place) {
    GeoPoint? point;
    if (place.latitude != null && place.longitude != null) {
      point = GeoPoint(place.latitude!.toDouble(), place.longitude!.toDouble());
    } else {
      point = GeoCatalog.forId(place.id);
    }
    return MapArguments(
      targetId: place.id,
      titleKey: place.titleKey,
      localKey: place.localKey,
      romaKey: place.romaKey,
      point: point,
    );
  }

  final String? targetId;
  final String? titleKey;
  final String? localKey;
  final String? romaKey;
  final GeoPoint? point;
  final List<MapStop> initialStops;
}

/// 地图上的一个停靠点；坐标为空时仍可显示名称，但不能参与距离计算。
class MapStop {
  const MapStop({
    required this.id,
    required this.titleKey,
    this.localKey,
    this.romaKey,
    this.point,
  });

  final String id;
  final String titleKey;
  final String? localKey;
  final String? romaKey;
  final GeoPoint? point;

  MapStop copyWith({GeoPoint? point}) {
    return MapStop(
      id: id,
      titleKey: titleKey,
      localKey: localKey,
      romaKey: romaKey,
      point: point ?? this.point,
    );
  }
}
