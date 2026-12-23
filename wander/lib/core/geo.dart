import 'dart:math' as math;

/// 简化地理坐标。城市包和内置点位未提供坐标时，路线功能会降级为提示或直线估算。
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  factory GeoPoint.fromJson(Map<String, dynamic> json) {
    return GeoPoint(
      (json['lat'] ?? json['latitude'] ?? 0).toDouble(),
      (json['lng'] ?? json['lon'] ?? json['longitude'] ?? 0).toDouble(),
    );
  }

  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {'lat': latitude, 'lng': longitude};
}

/// 演示城市的稳定坐标目录。
///
/// 真实项目应让城市包的每个 spot 携带 `lat/lng`，或由地图地理编码服务返回；
/// 这里保留离线可用的东京示例坐标，避免课程演示依赖地理编码 API。
class GeoCatalog {
  GeoCatalog._();

  static const tokyoStation = GeoPoint(35.6812, 139.7671);

  static const _coordinates = <String, GeoPoint>{
    'city_tokyo': GeoPoint(35.6762, 139.6503),
    'spot_demo_tokyo_1': GeoPoint(35.7148, 139.7967),
    'spot_demo_tokyo_2': GeoPoint(35.6654, 139.7707),
    'spot_demo_tokyo_3': GeoPoint(35.6595, 139.7004),
    'tokyo_spot_1': GeoPoint(35.7148, 139.7967),
    'tokyo_spot_2': GeoPoint(35.6654, 139.7707),
    'tokyo_spot_3': GeoPoint(35.6595, 139.7004),
  };

  static GeoPoint? forId(String? id) {
    if (id == null || id.isEmpty) return null;
    return _coordinates[id];
  }
}

/// 路线规划使用的交通方式。
class RouteMode {
  const RouteMode({
    required this.key,
    this.osrmProfile,
    required this.speedKmh,
    this.detourFactor = 1.25,
  });

  final String key;
  final String? osrmProfile;
  final double speedKmh;
  final double detourFactor;

  static const walkKey = 'trip_transport_walk';

  static const walk = RouteMode(
    key: walkKey,
    osrmProfile: 'foot',
    speedKmh: 4.5,
    detourFactor: 1.15,
  );
  static const subway = RouteMode(
    key: 'trip_transport_subway',
    speedKmh: 32,
    detourFactor: 1.35,
  );
  static const bus = RouteMode(
    key: 'trip_transport_bus',
    speedKmh: 18,
    detourFactor: 1.3,
  );
  static const taxi = RouteMode(
    key: 'trip_transport_taxi',
    osrmProfile: 'driving',
    speedKmh: 28,
    detourFactor: 1.25,
  );
  static const car = RouteMode(
    key: 'trip_transport_car',
    osrmProfile: 'driving',
    speedKmh: 32,
    detourFactor: 1.25,
  );

  static const values = [walk, subway, bus, taxi, car];

  static RouteMode forKey(String? key) {
    return values.firstWhere((mode) => mode.key == key, orElse: () => walk);
  }
}

/// 一段相邻停靠点之间的路线。
class RouteLeg {
  const RouteLeg({
    required this.distanceMeters,
    required this.durationSeconds,
    this.geometry = const [],
  });

  final double distanceMeters;
  final double durationSeconds;
  final List<GeoPoint> geometry;
}

/// 完整路线结果。[online] 为 false 时表示使用直线/公共交通经验速度估算。
class RoutePlan {
  const RoutePlan({
    required this.points,
    required this.legs,
    required this.online,
    this.geometry = const [],
    this.source = 'estimate',
    this.cached = false,
    this.degraded = false,
  });

  final List<GeoPoint> points;
  final List<RouteLeg> legs;
  final List<GeoPoint> geometry;
  final bool online;
  final bool cached;
  final bool degraded;
  final String source;

  double get totalDistanceMeters =>
      legs.fold(0, (sum, leg) => sum + leg.distanceMeters);

  double get totalDurationSeconds =>
      legs.fold(0, (sum, leg) => sum + leg.durationSeconds);
}

class RouteException implements Exception {
  const RouteException(this.message);

  final String message;

  @override
  String toString() => 'RouteException($message)';
}

/// 大圆距离（Haversine），单位米。
double haversineMeters(GeoPoint a, GeoPoint b) {
  const earthRadius = 6371000.0;
  double toRadians(double degree) => degree * math.pi / 180;

  final dLat = toRadians(b.latitude - a.latitude);
  final dLng = toRadians(b.longitude - a.longitude);
  final lat1 = toRadians(a.latitude);
  final lat2 = toRadians(b.latitude);

  final h =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1) * math.cos(lat2) * math.sin(dLng / 2) * math.sin(dLng / 2);
  return 2 * earthRadius * math.asin(math.sqrt(h));
}
